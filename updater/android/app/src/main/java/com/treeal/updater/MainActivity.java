package com.treeal.updater;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Intent;
import android.content.pm.PackageInfo;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.provider.Settings;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;

import androidx.core.content.FileProvider;

import android.widget.SearchView;
import java.text.Normalizer;
import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.security.DigestOutputStream;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.Locale;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

public final class MainActivity extends Activity {
    private static final int BRAND = Color.rgb(32, 50, 36);
    private static final int BRAND_LIGHT = Color.rgb(101, 154, 113);
    private static final int YELLOW = Color.rgb(231, 218, 16);
    private static final int CLOUD = Color.rgb(245, 245, 245);
    private static final int BORDER = Color.rgb(223, 226, 224);
    private static final int TEXT = Color.rgb(41, 48, 42);
    private static final int MUTED = Color.rgb(105, 114, 106);
    private static final String CATALOG_URL = "https://raw.githubusercontent.com/TreealDevTeam/Palm-Community/main/updater/catalog.json";
    private static final int UNKNOWN_SOURCES_REQUEST = 4102;
    private static final long MAX_CATALOG_BYTES = 1024 * 1024;

    private final ExecutorService io = Executors.newSingleThreadExecutor();
    private final Handler main = new Handler(Looper.getMainLooper());
    private final ArrayList<AppRelease> releases = new ArrayList<>();
    private LinearLayout catalogContent;
    private LinearLayout detailContent;
    private LinearLayout catalogScreen;
    private LinearLayout detailScreen;
    private TextView installButton;
    private TextView detailStatus;
    private ProgressBar progress;
    private AppRelease selected;
    private AppRelease activeInstall;
    private boolean installerOpened;
    private ScrollView scroll;
    private SearchView search;
    private int catalogOffset;
    private String query = "";
    private boolean waitingForInstallPermission;

    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setStatusBarColor(BRAND);
        getWindow().setNavigationBarColor(BRAND);
        if (Build.VERSION.SDK_INT >= 29) getWindow().getDecorView().setSystemUiVisibility(0);
        setContentView(buildScreen());
        loadBundledCatalog();
        renderCatalog();
    }

    @Override protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode == UNKNOWN_SOURCES_REQUEST && waitingForInstallPermission) {
            waitingForInstallPermission = false;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && getPackageManager().canRequestPackageInstalls()) {
                beginDownload(activeInstall);
            } else {
                activeInstall = null;
                showMessage("A permissão para instalar pelo Treeal Updater não foi habilitada.");
            }
        }
    }

    @Override protected void onDestroy() {
        io.shutdownNow();
        main.removeCallbacksAndMessages(null);
        super.onDestroy();
    }

    @Override protected void onResume() {
        super.onResume();
        refreshCatalog();
        if (installerOpened) finishInstall();
        else if (activeInstall == null) refreshActions();
    }

    private void finishInstall() {
        installerOpened = false;
        activeInstall = null;
        refreshActions();
    }

    private void refreshActions() {
        renderCatalog();
        if (selected != null) updateInstalledStatus(selected);
    }

    @Override public void onBackPressed() {
        if (selected != null) showCatalog();
        else super.onBackPressed();
    }

    private View buildScreen() {
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setBackgroundColor(CLOUD);

        LinearLayout header = new LinearLayout(this);
        header.setOrientation(LinearLayout.VERTICAL);
        header.setPadding(dp(22), dp(18), dp(22), dp(25));
        header.setBackgroundColor(BRAND);

        LinearLayout brandRow = new LinearLayout(this);
        brandRow.setGravity(Gravity.CENTER_VERTICAL);
        ImageView logo = new ImageView(this);
        logo.setImageResource(R.drawable.logo_treeal_white);
        logo.setScaleType(ImageView.ScaleType.FIT_START);
        brandRow.addView(logo, new LinearLayout.LayoutParams(dp(122), dp(34)));
        TextView productName = text("Updater", 21, YELLOW, false);
        productName.setTypeface(getResources().getFont(R.font.clash_display_semibold));
        productName.setIncludeFontPadding(false);
        productName.setGravity(Gravity.END | Gravity.CENTER_VERTICAL);
        brandRow.addView(productName, new LinearLayout.LayoutParams(0, -2, 1));
        header.addView(brandRow);
        root.addView(header);

        scroll = new ScrollView(this);
        scroll.setFillViewport(true);
        LinearLayout content = new LinearLayout(this);
        content.setOrientation(LinearLayout.VERTICAL);
        content.setPadding(dp(16), dp(19), dp(16), dp(22));
        scroll.addView(content);

        catalogScreen = new LinearLayout(this);
        catalogScreen.setOrientation(LinearLayout.VERTICAL);
        catalogScreen.setFocusableInTouchMode(true);
        catalogScreen.addView(sectionHeader("Aplicativos", "Catálogo da Treeal"));
        search = new SearchView(this);
        search.setIconifiedByDefault(false);
        search.setQueryHint("Buscar aplicativos");
        search.setBackground(round(Color.WHITE, dp(16), BORDER, dp(1)));
        search.setMinimumHeight(dp(52));
        search.setOnQueryTextListener(new SearchView.OnQueryTextListener() {
            @Override public boolean onQueryTextSubmit(String value) {
                search.clearFocus();
                return true;
            }

            @Override public boolean onQueryTextChange(String value) {
                query = normalize(value);
                renderCatalog();
                scroll.scrollTo(0, 0);
                return true;
            }
        });
        catalogScreen.addView(search, new LinearLayout.LayoutParams(-1, -2));
        catalogContent = new LinearLayout(this);
        catalogContent.setOrientation(LinearLayout.VERTICAL);
        catalogScreen.addView(catalogContent);
        detailScreen = new LinearLayout(this);
        detailScreen.setOrientation(LinearLayout.VERTICAL);
        detailScreen.setVisibility(View.GONE);
        detailContent = detailScreen;
        content.addView(catalogScreen, new LinearLayout.LayoutParams(-1, -2));
        content.addView(detailScreen, new LinearLayout.LayoutParams(-1, -2));
        root.addView(scroll, new LinearLayout.LayoutParams(-1, 0, 1));

        TextView footer = text("Treeal Updater  ·  Distribuição privada para terminais Treeal", 9, MUTED, false);
        footer.setGravity(Gravity.CENTER);
        footer.setPadding(dp(12), dp(12), dp(12), dp(17));
        root.addView(footer);
        return root;
    }

    private void renderCatalog() {
        catalogContent.removeAllViews();

        if (releases.isEmpty()) {
            TextView empty = text("Não foi possível carregar o catálogo. Verifique a conexão e tente novamente.", 13, MUTED, false);
            empty.setPadding(dp(4), dp(18), dp(4), dp(18));
            catalogContent.addView(empty);
            TextView retry = actionButton("Tentar novamente", true);
            retry.setOnClickListener(v -> refreshCatalog());
            catalogContent.addView(retry);
            return;
        }
        for (AppRelease release : releases) {
            if (!query.isEmpty() && !normalize(release.id + " " + release.name + " " + release.description).contains(query)) continue;
            LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(-1, -2);
            params.topMargin = dp(12);
            catalogContent.addView(appCard(release), params);
        }
        if (catalogContent.getChildCount() == 0) {
            TextView empty = text("Nenhum aplicativo encontrado. Tente outro nome.", 15, MUTED, false);
            empty.setPadding(dp(4), dp(20), dp(4), dp(20));
            catalogContent.addView(empty);
        }
    }

    private static String normalize(String value) {
        return Normalizer.normalize(value.trim().toLowerCase(Locale.ROOT), Normalizer.Form.NFD)
                .replaceAll("\\p{M}+", "");
    }

    private View appCard(AppRelease release) {
        LinearLayout card = card();
        card.setOrientation(LinearLayout.VERTICAL);
        LinearLayout row = new LinearLayout(this);
        row.setGravity(Gravity.CENTER_VERTICAL);
        row.addView(appIcon(release), new LinearLayout.LayoutParams(dp(46), dp(46)));
        LinearLayout copy = new LinearLayout(this);
        copy.setOrientation(LinearLayout.VERTICAL);
        copy.addView(text(release.name, 15, TEXT, true));
        String size = release.sizeBytes > 0 ? "  ·  " + formatSize(release.sizeBytes) : "";
        TextView description = text("Versão " + release.latestVersion + size, 13, MUTED, false);
        LinearLayout.LayoutParams desc = new LinearLayout.LayoutParams(-1, -2);
        desc.topMargin = dp(4);
        copy.addView(description, desc);
        LinearLayout.LayoutParams copyParams = new LinearLayout.LayoutParams(0, -2, 1);
        copyParams.leftMargin = dp(12);
        row.addView(copy, copyParams);
        card.addView(row);
        LinearLayout actions = new LinearLayout(this);
        actions.setPadding(0, dp(14), 0, 0);
        TextView details = secondaryButton("Ver detalhes");
        details.setOnClickListener(v -> showDetails(release));
        actions.addView(details, new LinearLayout.LayoutParams(0, -1, 1));
        TextView install = actionButton("", true);
        configureInstall(install, release);
        LinearLayout.LayoutParams primary = new LinearLayout.LayoutParams(0, -2, 1);
        primary.leftMargin = dp(8);
        actions.addView(install, primary);
        card.addView(actions);
        return card;
    }

    private void showDetails(AppRelease release) {
        if (selected == null) catalogOffset = scroll.getScrollY();
        search.clearFocus();
        selected = release;
        scroll.scrollTo(0, 0);
        catalogScreen.setVisibility(View.GONE);
        detailScreen.setVisibility(View.VISIBLE);
        detailContent.removeAllViews();
        TextView back = secondaryButton("←  Voltar aos aplicativos");
        back.setTextSize(17);
        back.setMinHeight(dp(56));
        back.setOnClickListener(v -> showCatalog());
        LinearLayout.LayoutParams backParams = new LinearLayout.LayoutParams(-1, -2);
        backParams.bottomMargin = dp(14);
        detailContent.addView(back, backParams);

        LinearLayout card = card();
        card.setOrientation(LinearLayout.VERTICAL);
        LinearLayout row = new LinearLayout(this);
        row.setGravity(Gravity.CENTER_VERTICAL);
        row.addView(appIcon(release), new LinearLayout.LayoutParams(dp(46), dp(46)));
        LinearLayout titleBox = new LinearLayout(this);
        titleBox.setOrientation(LinearLayout.VERTICAL);
        titleBox.addView(text(release.name, 16, TEXT, true));
        TextView subtitle = text("Jornada Treeal", 11, MUTED, false);
        LinearLayout.LayoutParams sub = new LinearLayout.LayoutParams(-1, -2);
        sub.topMargin = dp(4);
        titleBox.addView(subtitle, sub);
        LinearLayout.LayoutParams titleParams = new LinearLayout.LayoutParams(0, -2, 1);
        titleParams.leftMargin = dp(12);
        row.addView(titleBox, titleParams);
        detailStatus = text("", 9, MUTED, false);
        row.addView(detailStatus);
        card.addView(row);

        TextView desc = text(release.description, 12, MUTED, false);
        desc.setLineSpacing(dp(2), 1f);
        LinearLayout.LayoutParams descParams = new LinearLayout.LayoutParams(-1, -2);
        descParams.topMargin = dp(16);
        card.addView(desc, descParams);
        LinearLayout facts = new LinearLayout(this);
        facts.setPadding(0, dp(14), 0, dp(14));
        LinearLayout.LayoutParams factsParams = new LinearLayout.LayoutParams(-1, -2);
        factsParams.topMargin = dp(14);
        card.addView(divider(), new LinearLayout.LayoutParams(-1, dp(1)));
        addStat(facts, "VERSÃO DISPONÍVEL", release.latestVersion, 1f);
        addStat(facts, "TAMANHO DO APK", release.sizeBytes > 0 ? formatSize(release.sizeBytes) : "A definir", 1f);
        card.addView(facts, factsParams);

        LinearLayout notes = new LinearLayout(this);
        notes.setOrientation(LinearLayout.VERTICAL);
        notes.setPadding(dp(13), dp(12), dp(13), dp(12));
        notes.setBackground(round(Color.rgb(243, 245, 241), dp(13), 0, 0));
        notes.addView(text("Sobre esta versão", 11, TEXT, true));
        TextView noteText = text(release.releaseNotes, 11, MUTED, false);
        noteText.setLineSpacing(dp(2), 1f);
        LinearLayout.LayoutParams noteParams = new LinearLayout.LayoutParams(-1, -2);
        noteParams.topMargin = dp(5);
        notes.addView(noteText, noteParams);
        LinearLayout.LayoutParams notesParams = new LinearLayout.LayoutParams(-1, -2);
        notesParams.topMargin = dp(4);
        card.addView(notes, notesParams);

        installButton = actionButton("", true);
        LinearLayout.LayoutParams installParams = new LinearLayout.LayoutParams(-1, -2);
        installParams.topMargin = dp(14);
        card.addView(installButton, installParams);
        TextView hint = text(releaseAvailable(release)
                ? "O Android pedirá sua confirmação para instalar."
                : "O APK será disponibilizado quando a publicação estiver pronta.", 10, MUTED, false);
        hint.setGravity(Gravity.CENTER);
        LinearLayout.LayoutParams hintParams = new LinearLayout.LayoutParams(-1, -2);
        hintParams.topMargin = dp(10);
        card.addView(hint, hintParams);
        progress = new ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal);
        progress.setIndeterminate(true);
        progress.setVisibility(View.GONE);
        LinearLayout.LayoutParams progressParams = new LinearLayout.LayoutParams(-1, dp(4));
        progressParams.topMargin = dp(12);
        card.addView(progress, progressParams);
        detailContent.addView(card);
        updateInstalledStatus(release);
    }

    private void showCatalog() {
        selected = null;
        detailScreen.setVisibility(View.GONE);
        catalogScreen.setVisibility(View.VISIBLE);
        renderCatalog();
        scroll.post(() -> scroll.scrollTo(0, catalogOffset));
    }

    private void confirmInstall(AppRelease release) {
        if (!releaseAvailable(release)) {
            showMessage("O APK ainda está sendo preparado para publicação.");
            return;
        }
        if (isInstalledAndCurrent(release)) {
            showMessage("Este aplicativo já está na versão mais recente.");
            return;
        }
        search.clearFocus();
        String action = isInstalled(release) ? "atualizar" : "instalar";
        new AlertDialog.Builder(this)
                .setTitle(capitalize(action) + " " + release.name + "?")
                .setMessage("O Android pedirá sua confirmação para instalar o aplicativo.")
                .setNegativeButton("Agora não", (d, w) -> d.dismiss())
                .setPositiveButton("Continuar", (d, w) -> checkInstallPermission(release))
                .show();
    }

    private void checkInstallPermission(AppRelease release) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !getPackageManager().canRequestPackageInstalls()) {
            waitingForInstallPermission = true;
            activeInstall = release;
            Intent settings = new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:" + getPackageName()));
            try {
                startActivityForResult(settings, UNKNOWN_SOURCES_REQUEST);
            } catch (Exception error) {
                waitingForInstallPermission = false;
                activeInstall = null;
                showMessage("Abra as configurações do Android e permita instalações pelo Treeal Updater.");
            }
            return;
        }
        beginDownload(release);
    }

    private void beginDownload(AppRelease release) {
        if (release == null || (activeInstall != null && activeInstall != release)) return;
        activeInstall = release;
        refreshActions();
        io.execute(() -> {
            File apk = null;
            try {
                apk = downloadAndVerify(release);
                File verifiedApk = apk;
                main.post(() -> openAndroidInstaller(release, verifiedApk));
            } catch (Exception error) {
                if (apk != null) //noinspection ResultOfMethodCallIgnored
                    apk.delete();
                main.post(() -> {
                    finishInstall();
                    showError("Não foi possível preparar a instalação", error.getMessage());
                });
            }
        });
    }

    private File downloadAndVerify(AppRelease release) throws Exception {
        if (!release.apkUrl.startsWith("https://")) throw new IllegalStateException("O link seguro do APK não está configurado.");
        if (!release.sha256.matches("(?i)[0-9a-f]{64}")) throw new IllegalStateException("O catálogo ainda não tem o SHA-256 válido deste APK.");
        File dir = new File(getExternalFilesDir("Download"), "treeal-updater");
        if (!dir.exists() && !dir.mkdirs()) throw new IllegalStateException("Não foi possível criar a pasta temporária do download.");
        String safeId = release.id.replaceAll("[^a-zA-Z0-9._-]", "_");
        File partial = new File(dir, safeId + ".apk.part");
        File apk = new File(dir, safeId + ".apk");
        HttpURLConnection connection = (HttpURLConnection) new URL(release.apkUrl).openConnection();
        connection.setConnectTimeout(15000);
        connection.setReadTimeout(45000);
        connection.setInstanceFollowRedirects(true);
        connection.setRequestProperty("User-Agent", "Treeal-Updater/1.0");
        try {
            connection.connect();
            int code = connection.getResponseCode();
            if (code < 200 || code >= 300) throw new IllegalStateException("O servidor respondeu HTTP " + code + ".");
            long contentLength = connection.getContentLengthLong();
            if (release.sizeBytes > 0 && contentLength > 0 && contentLength != release.sizeBytes) {
                throw new IllegalStateException("O tamanho do arquivo não corresponde ao catálogo.");
            }
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            long copied = 0;
            try (InputStream input = connection.getInputStream();
                 FileOutputStream file = new FileOutputStream(partial);
                 DigestOutputStream output = new DigestOutputStream(file, digest)) {
                byte[] buffer = new byte[32 * 1024];
                int read;
                while ((read = input.read(buffer)) != -1) {
                    copied += read;
                    if (copied > 300L * 1024 * 1024) throw new IllegalStateException("O APK ultrapassou o limite de tamanho permitido.");
                    output.write(buffer, 0, read);
                }
                output.flush();
                file.getFD().sync();
            }
            String actualHash = toHex(digest.digest());
            if (!actualHash.equalsIgnoreCase(release.sha256)) throw new SecurityException("A verificação de integridade falhou; o arquivo foi descartado.");
            if (release.sizeBytes > 0 && copied != release.sizeBytes) throw new IllegalStateException("O download ficou incompleto.");
            PackageInfo apkInfo = getPackageManager().getPackageArchiveInfo(partial.getAbsolutePath(), 0);
            if (apkInfo == null || !release.packageName.equals(apkInfo.packageName)) {
                throw new SecurityException("O APK baixado não corresponde ao aplicativo deste item do catálogo.");
            }
            long apkVersion = Build.VERSION.SDK_INT >= 28 ? apkInfo.getLongVersionCode() : apkInfo.versionCode;
            if (apkVersion != release.versionCode) throw new SecurityException("A versão do APK não corresponde ao catálogo.");
            if (apk.exists() && !apk.delete()) throw new IllegalStateException("Não foi possível substituir o APK temporário anterior.");
            if (!partial.renameTo(apk)) throw new IllegalStateException("Não foi possível finalizar o APK baixado.");
            return apk;
        } finally {
            connection.disconnect();
            if (partial.exists()) //noinspection ResultOfMethodCallIgnored
                partial.delete();
        }
    }

    private void openAndroidInstaller(AppRelease release, File apk) {
        try {
            Uri uri = FileProvider.getUriForFile(this, getPackageName() + ".files", apk);
            Intent intent = new Intent(Intent.ACTION_VIEW);
            intent.setDataAndType(uri, "application/vnd.android.package-archive");
            intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(intent);
            installerOpened = true;
            refreshActions();
            showMessage("Confirme a instalação na janela do Android.");
        } catch (Exception error) {
            finishInstall();
            showError("O instalador do Android não abriu", error.getMessage());
        }
    }

    private void refreshCatalog() {
        io.execute(() -> {
            HttpURLConnection connection = null;
            try {
                connection = (HttpURLConnection) new URL(CATALOG_URL).openConnection();
                connection.setUseCaches(false);
                connection.setConnectTimeout(8000);
                connection.setReadTimeout(10000);
                connection.setRequestProperty("Accept", "application/json");
                connection.setRequestProperty("User-Agent", "Treeal-Updater/1.0");
                connection.connect();
                if (connection.getResponseCode() != HttpURLConnection.HTTP_OK) throw new java.io.IOException();
                byte[] bytes;
                try (InputStream input = connection.getInputStream(); ByteArrayOutputStream output = new ByteArrayOutputStream()) {
                    byte[] buffer = new byte[4096];
                    int read;
                    while ((read = input.read(buffer)) != -1) {
                        if (output.size() + read > MAX_CATALOG_BYTES) throw new IllegalStateException("Catálogo muito grande.");
                        output.write(buffer, 0, read);
                    }
                    bytes = output.toByteArray();
                }
                ArrayList<AppRelease> latest = parseCatalog(new String(bytes, "UTF-8"));
                if (latest.isEmpty()) throw new java.io.IOException();
                main.post(() -> {
                    if (isDestroyed() || isFinishing()) return;
                    releases.clear();
                    releases.addAll(latest);
                    renderCatalog();
                    if (selected != null && detailScreen.getVisibility() == View.VISIBLE) {
                        AppRelease refreshed = findById(selected.id);
                        if (refreshed != null) showDetails(refreshed);
                        else showCatalog();
                    }
                });
            } catch (Exception ignored) {
                main.post(() -> {
                    if (!isDestroyed() && !isFinishing()) {
                        showMessage("Falha ao atualizar o catálogo. Verifique a conexão e reabra o aplicativo.");
                    }
                });
            } finally {
                if (connection != null) connection.disconnect();
            }
        });
    }

    private void loadBundledCatalog() {
        try (InputStream input = getAssets().open("catalog.json"); ByteArrayOutputStream output = new ByteArrayOutputStream()) {
            byte[] buffer = new byte[4096];
            int read;
            while ((read = input.read(buffer)) != -1) output.write(buffer, 0, read);
            releases.addAll(parseCatalog(new String(output.toByteArray(), "UTF-8")));
        } catch (Exception ignored) {
            releases.clear();
        }
    }

    private ArrayList<AppRelease> parseCatalog(String json) throws Exception {
        JSONObject root = new JSONObject(json);
        if (root.optInt("schemaVersion") != 1) throw new IllegalArgumentException("Versão do catálogo incompatível.");
        JSONArray apps = root.getJSONArray("apps");
        if (apps.length() > 100) throw new IllegalArgumentException("Catálogo contém entradas demais.");
        ArrayList<AppRelease> parsed = new ArrayList<>();
        for (int i = 0; i < apps.length(); i++) {
            JSONObject item = apps.getJSONObject(i);
            String id = item.getString("id");
            String packageName = item.getString("packageName");
            if (!id.matches("[a-zA-Z0-9._-]{1,80}") || !packageName.matches("[A-Za-z0-9_]+(\\.[A-Za-z0-9_]+)+")) continue;
            String iconKey = item.optString("iconKey", iconKeyForId(id));
            if (!isKnownIconKey(iconKey)) iconKey = iconKeyForId(id);
            parsed.add(new AppRelease(id, item.getString("name"), item.optString("description"), packageName,
                    item.optString("latestVersion"), item.optLong("versionCode"), item.optString("apkUrl"),
                    item.optString("sha256"), item.optLong("sizeBytes"), item.optString("releaseNotes"), iconKey));
        }
        return parsed;
    }

    private void updateInstalledStatus(AppRelease release) {
        boolean installed = isInstalled(release);
        if (detailStatus != null) {
            detailStatus.setText(installed ? "Instalado" : releaseAvailable(release) ? "Disponível" : "Em preparação");
            detailStatus.setPadding(dp(8), dp(6), dp(8), dp(6));
            detailStatus.setBackground(round(Color.rgb(239, 242, 238), dp(16), 0, 0));
        }
        configureInstall(installButton, release);
        progress.setVisibility(isActive(release) ? View.VISIBLE : View.GONE);
    }

    private boolean isInstalled(AppRelease release) {
        return installedVersionCode(release) > 0;
    }

    private long installedVersionCode(AppRelease release) {
        if (release == null) return -1;
        try {
            PackageInfo info = getPackageManager().getPackageInfo(release.packageName, 0);
            return Build.VERSION.SDK_INT >= 28 ? info.getLongVersionCode() : info.versionCode;
        } catch (Exception ignored) {
            return -1;
        }
    }

    private boolean isInstalledAndCurrent(AppRelease release) {
        long installed = installedVersionCode(release);
        return installed > 0 && installed >= release.versionCode;
    }

    private boolean releaseAvailable(AppRelease release) {
        return release != null && release.versionCode > 0 && release.sizeBytes > 0
                && release.apkUrl.startsWith("https://") && release.sha256.matches("(?i)[0-9a-f]{64}");
    }

    private boolean isActive(AppRelease release) {
        return activeInstall != null && activeInstall.id.equals(release.id);
    }

    private void configureInstall(TextView button, AppRelease release) {
        long installed = installedVersionCode(release);
        boolean available = releaseAvailable(release);
        boolean current = installed > 0 && installed >= release.versionCode;
        boolean enabled = activeInstall == null && available && !current;
        String label = installed > 0 ? "Atualizar" : "Instalar";
        if (!available) label = "Em breve";
        else if (current) label = "Atualizado";
        if (isActive(release)) label = installerOpened ? "Aguardando…" : "Baixando…";
        button.setText(label);
        button.setTextSize(15);
        button.setTextColor(enabled ? BRAND : MUTED);
        button.setBackground(round(enabled ? YELLOW : CLOUD, dp(13), 0, 0));
        button.setOnClickListener(v -> confirmInstall(release));
        button.setEnabled(enabled);
    }

    private AppRelease findById(String id) {
        for (AppRelease release : releases) if (release.id.equals(id)) return release;
        return releases.isEmpty() ? null : releases.get(0);
    }

    private LinearLayout sectionHeader(String title, String subtitle) {
        LinearLayout row = new LinearLayout(this);
        row.setGravity(Gravity.CENTER_VERTICAL);
        TextView left = text(title, 15, TEXT, true);
        row.addView(left, new LinearLayout.LayoutParams(0, -2, 1));
        row.addView(text(subtitle, 10, MUTED, false));
        LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(-1, -2);
        params.bottomMargin = dp(12);
        row.setLayoutParams(params);
        return row;
    }

    private View appIcon(AppRelease release) {
        FrameLayout tile = new FrameLayout(this);
        tile.setBackground(round(iconBackground(release.iconKey), dp(14), 0, 0));
        ImageView image = new ImageView(this);
        image.setImageResource(iconResource(release.iconKey));
        image.setScaleType(ImageView.ScaleType.FIT_CENTER);
        int iconSize = "parking".equals(release.iconKey) ? 40 : 34;
        FrameLayout.LayoutParams imageParams = new FrameLayout.LayoutParams(dp(iconSize), dp(iconSize), Gravity.CENTER);
        tile.addView(image, imageParams);
        tile.setContentDescription(release.name);
        return tile;
    }

    private int iconResource(String iconKey) {
        switch (iconKey) {
            case "parking": return R.drawable.ic_app_parking;
            case "turnstile": return R.drawable.ic_app_turnstile;
            case "mobile": return R.drawable.ic_app_mobile;
            case "smartpos": return R.drawable.ic_app_smartpos;
            case "sus": return R.drawable.ic_app_sus;
            case "updater": return R.drawable.ic_updater_foreground;
            default: return R.drawable.treeal_icon;
        }
    }

    private int iconBackground(String iconKey) {
        switch (iconKey) {
            case "parking": return BRAND;
            case "turnstile": return Color.rgb(233, 234, 220);
            case "mobile": return Color.rgb(233, 240, 250);
            case "smartpos": return Color.rgb(239, 238, 242);
            case "sus": return Color.rgb(228, 241, 231);
            case "updater": return Color.rgb(233, 244, 233);
            default: return Color.rgb(239, 244, 233);
        }
    }

    private static boolean isKnownIconKey(String iconKey) {
        return "parking".equals(iconKey) || "turnstile".equals(iconKey) || "mobile".equals(iconKey)
                || "smartpos".equals(iconKey) || "sus".equals(iconKey) || "updater".equals(iconKey);
    }

    private static String iconKeyForId(String id) {
        String value = id.toLowerCase(Locale.ROOT);
        if (value.contains("updater")) return "updater";
        if (value.contains("estacionamento") || value.contains("parking")) return "parking";
        if (value.contains("catraca") || value.contains("turnstile")) return "turnstile";
        if (value.contains("mobile") || value.contains("celular")) return "mobile";
        if (value.contains("smartpos") || value.contains("smart-pos") || value.equals("pos")) return "smartpos";
        if (value.contains("sus") || value.contains("saude") || value.contains("saúde")) return "sus";
        return "generic";
    }

    private LinearLayout card() {
        LinearLayout card = new LinearLayout(this);
        card.setPadding(dp(15), dp(15), dp(15), dp(15));
        card.setBackground(round(Color.WHITE, dp(18), BORDER, dp(1)));
        return card;
    }

    private TextView secondaryButton(String label) {
        TextView button = actionButton(label, true);
        button.setTextSize(14);
        button.setPadding(dp(6), dp(12), dp(6), dp(12));
        button.setBackground(round(Color.WHITE, dp(13), BRAND_LIGHT, dp(1)));
        return button;
    }

    private TextView actionButton(String label, boolean enabled) {
        TextView button = text(label, 13, BRAND, true);
        button.setGravity(Gravity.CENTER);
        button.setMinHeight(dp(48));
        button.setPadding(dp(12), dp(12), dp(12), dp(12));
        button.setBackground(round(enabled ? YELLOW : Color.rgb(239, 238, 242), dp(13), 0, 0));
        button.setEnabled(enabled);
        if (!enabled) button.setTextColor(MUTED);
        return button;
    }

    private void addStat(LinearLayout row, String label, String value, float weight) {
        LinearLayout box = new LinearLayout(this);
        box.setOrientation(LinearLayout.VERTICAL);
        box.addView(text(label, 9, MUTED, false));
        TextView valueView = text(value, 11, TEXT, true);
        LinearLayout.LayoutParams valueParams = new LinearLayout.LayoutParams(-1, -2);
        valueParams.topMargin = dp(4);
        box.addView(valueView, valueParams);
        row.addView(box, new LinearLayout.LayoutParams(0, -2, weight));
    }

    private TextView text(String value, int size, int color, boolean bold) {
        TextView view = new TextView(this);
        view.setText(value);
        view.setTextSize(size);
        view.setTextColor(color);
        if (bold) view.setTypeface(Typeface.DEFAULT, Typeface.BOLD);
        return view;
    }

    private GradientDrawable round(int color, int radius, int strokeColor, int strokeWidth) {
        GradientDrawable drawable = new GradientDrawable();
        drawable.setColor(color);
        drawable.setCornerRadius(radius);
        if (strokeWidth > 0) drawable.setStroke(strokeWidth, strokeColor);
        return drawable;
    }

    private View divider() {
        View line = new View(this);
        line.setBackgroundColor(BORDER);
        return line;
    }

    private void showMessage(String message) {
        Toast.makeText(this, message, Toast.LENGTH_LONG).show();
    }

    private void showError(String title, String message) {
        new AlertDialog.Builder(this).setTitle(title).setMessage(message == null ? "Tente novamente." : message)
                .setPositiveButton("OK", null).show();
    }

    private int dp(float value) { return Math.round(value * getResources().getDisplayMetrics().density); }

    private static String capitalize(String value) {
        return value.substring(0, 1).toUpperCase(Locale.forLanguageTag("pt-BR")) + value.substring(1);
    }

    private static String formatSize(long bytes) {
        return String.format(Locale.forLanguageTag("pt-BR"), "%.0f MB", bytes / (1024.0 * 1024.0));
    }

    private static String toHex(byte[] bytes) {
        StringBuilder output = new StringBuilder(bytes.length * 2);
        for (byte value : bytes) output.append(String.format(Locale.ROOT, "%02x", value & 0xff));
        return output.toString();
    }

    private static final class AppRelease {
        final String id, name, description, packageName, latestVersion, apkUrl, sha256, releaseNotes, iconKey;
        final long versionCode, sizeBytes;
        AppRelease(String id, String name, String description, String packageName, String latestVersion,
                   long versionCode, String apkUrl, String sha256, long sizeBytes, String releaseNotes, String iconKey) {
            this.id = id;
            this.name = name;
            this.description = description;
            this.packageName = packageName;
            this.latestVersion = latestVersion;
            this.versionCode = versionCode;
            this.apkUrl = apkUrl;
            this.sha256 = sha256;
            this.sizeBytes = sizeBytes;
            this.releaseNotes = releaseNotes;
            this.iconKey = iconKey;
        }
    }
}
