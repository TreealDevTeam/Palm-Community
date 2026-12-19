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
    private boolean downloadInProgress;
    private boolean waitingForInstallPermission;

    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setStatusBarColor(BRAND);
        getWindow().setNavigationBarColor(BRAND);
        if (Build.VERSION.SDK_INT >= 29) getWindow().getDecorView().setSystemUiVisibility(0);
        setContentView(buildScreen());
        loadBundledCatalog();
        renderCatalog();
        refreshCatalog();
    }

    @Override protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode == UNKNOWN_SOURCES_REQUEST && waitingForInstallPermission) {
            waitingForInstallPermission = false;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && getPackageManager().canRequestPackageInstalls()) {
                beginDownload(selected);
            } else {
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
        if (selected != null && downloadInProgress && !waitingForInstallPermission) {
            downloadInProgress = false;
            if (progress != null) progress.setVisibility(View.GONE);
            updateInstalledStatus(selected);
        }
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
        TextView terminal = text("Terminal conectado", 10, Color.WHITE, false);
        terminal.setGravity(Gravity.CENTER);
        terminal.setPadding(dp(10), dp(7), dp(10), dp(7));
        terminal.setBackground(round(Color.rgb(57, 75, 60), dp(18), 0, 0));
        LinearLayout.LayoutParams chip = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, dp(31));
        chip.gravity = Gravity.RIGHT | Gravity.CENTER_VERTICAL;
        chip.leftMargin = dp(10);
        brandRow.addView(terminal, chip);
        header.addView(brandRow);

        TextView eyebrow = text("TREEAL UPDATER", 10, YELLOW, true);
        eyebrow.setLetterSpacing(0.14f);
        LinearLayout.LayoutParams eyebrowParams = new LinearLayout.LayoutParams(-1, -2);
        eyebrowParams.topMargin = dp(25);
        header.addView(eyebrow, eyebrowParams);
        TextView title = text("Seus aplicativos,\nsempre à mão.", 27, Color.WHITE, true);
        title.setLetterSpacing(-0.035f);
        LinearLayout.LayoutParams titleParams = new LinearLayout.LayoutParams(-1, -2);
        titleParams.topMargin = dp(7);
        header.addView(title, titleParams);
        TextView subtitle = text("Instale ou atualize os aplicativos deste terminal em um só lugar.", 13, Color.rgb(237, 241, 237), false);
        subtitle.setLineSpacing(dp(3), 1f);
        LinearLayout.LayoutParams subtitleParams = new LinearLayout.LayoutParams(-1, -2);
        subtitleParams.topMargin = dp(8);
        header.addView(subtitle, subtitleParams);
        root.addView(header);

        ScrollView scroll = new ScrollView(this);
        scroll.setFillViewport(true);
        LinearLayout content = new LinearLayout(this);
        content.setOrientation(LinearLayout.VERTICAL);
        content.setPadding(dp(16), dp(19), dp(16), dp(22));
        scroll.addView(content);

        catalogScreen = new LinearLayout(this);
        catalogScreen.setOrientation(LinearLayout.VERTICAL);
        catalogContent = catalogScreen;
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
        catalogContent.addView(sectionHeader("Aplicativos", "Catálogo da Treeal"));
        if (releases.isEmpty()) {
            TextView empty = text("Não foi possível carregar o catálogo. Verifique a conexão e tente novamente.", 13, MUTED, false);
            empty.setPadding(dp(4), dp(18), dp(4), dp(18));
            catalogContent.addView(empty);
            TextView retry = actionButton("Tentar novamente", true);
            retry.setOnClickListener(v -> refreshCatalog());
            catalogContent.addView(retry);
            return;
        }
        for (AppRelease release : releases) catalogContent.addView(appCard(release));
        LinearLayout coming = horizontalCard();
        TextView plus = text("＋", 22, BRAND, true);
        plus.setGravity(Gravity.CENTER);
        plus.setBackground(round(Color.rgb(239, 238, 242), dp(11), 0, 0));
        coming.addView(plus, new LinearLayout.LayoutParams(dp(36), dp(36)));
        LinearLayout comingCopy = new LinearLayout(this);
        comingCopy.setOrientation(LinearLayout.VERTICAL);
        comingCopy.addView(text("Mais jornadas em breve", 12, TEXT, true));
        TextView comingDescription = text("Novos aplicativos aparecerão aqui.", 10, MUTED, false);
        LinearLayout.LayoutParams copyDesc = new LinearLayout.LayoutParams(-1, -2);
        copyDesc.topMargin = dp(4);
        comingCopy.addView(comingDescription, copyDesc);
        LinearLayout.LayoutParams comingCopyParams = new LinearLayout.LayoutParams(0, -2, 1);
        comingCopyParams.leftMargin = dp(11);
        coming.addView(comingCopy, comingCopyParams);
        TextView soon = text("EM BREVE", 9, MUTED, true);
        coming.addView(soon);
        LinearLayout.LayoutParams comingParams = new LinearLayout.LayoutParams(-1, -2);
        comingParams.topMargin = dp(13);
        catalogContent.addView(coming, comingParams);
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
        TextView description = text("Jornada Treeal", 11, MUTED, false);
        LinearLayout.LayoutParams desc = new LinearLayout.LayoutParams(-1, -2);
        desc.topMargin = dp(4);
        copy.addView(description, desc);
        LinearLayout.LayoutParams copyParams = new LinearLayout.LayoutParams(0, -2, 1);
        copyParams.leftMargin = dp(12);
        row.addView(copy, copyParams);
        TextView state = text(releaseAvailable(release) ? "Disponível" : "Em preparação", 9, MUTED, false);
        state.setPadding(dp(8), dp(6), dp(8), dp(6));
        state.setBackground(round(Color.rgb(239, 242, 238), dp(16), 0, 0));
        row.addView(state);
        card.addView(row);

        TextView descriptionText = text(release.description, 12, MUTED, false);
        descriptionText.setLineSpacing(dp(2), 1f);
        LinearLayout.LayoutParams body = new LinearLayout.LayoutParams(-1, -2);
        body.topMargin = dp(14);
        card.addView(descriptionText, body);

        LinearLayout stats = new LinearLayout(this);
        stats.setOrientation(LinearLayout.HORIZONTAL);
        stats.setPadding(0, dp(12), 0, dp(13));
        LinearLayout.LayoutParams statsParams = new LinearLayout.LayoutParams(-1, -2);
        statsParams.topMargin = dp(12);
        View statsDivider = divider();
        LinearLayout.LayoutParams statsDividerParams = new LinearLayout.LayoutParams(-1, dp(1));
        statsDividerParams.topMargin = dp(12);
        card.addView(statsDivider, statsDividerParams);
        addStat(stats, "VERSÃO", release.latestVersion, 1f);
        addStat(stats, "TAMANHO", release.sizeBytes > 0 ? formatSize(release.sizeBytes) : "—", 1f);
        addStat(stats, "PACOTE", "Android", 1f);
        card.addView(stats, statsParams);

        TextView details = actionButton("Ver detalhes", true);
        details.setOnClickListener(v -> showDetails(release));
        card.addView(details);
        return card;
    }

    private void showDetails(AppRelease release) {
        selected = release;
        catalogScreen.setVisibility(View.GONE);
        detailScreen.setVisibility(View.VISIBLE);
        detailContent.removeAllViews();
        TextView back = text("‹   Voltar aos aplicativos", 12, BRAND, true);
        back.setPadding(dp(2), dp(7), dp(2), dp(13));
        back.setOnClickListener(v -> showCatalog());
        detailContent.addView(back);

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

        installButton = actionButton(buttonLabel(release), releaseAvailable(release));
        installButton.setOnClickListener(v -> confirmInstall(release));
        LinearLayout.LayoutParams installParams = new LinearLayout.LayoutParams(-1, dp(48));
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
        detailScreen.setVisibility(View.GONE);
        catalogScreen.setVisibility(View.VISIBLE);
        renderCatalog();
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
        String action = isInstalled(release) ? "atualizar" : "instalar";
        new AlertDialog.Builder(this)
                .setTitle(capitalize(action) + " " + release.name + "?")
                .setMessage("O instalador do Android será aberto para você revisar e confirmar a " + action + " do aplicativo.")
                .setNegativeButton("Agora não", (d, w) -> d.dismiss())
                .setPositiveButton("Continuar", (d, w) -> checkInstallPermission(release))
                .show();
    }

    private void checkInstallPermission(AppRelease release) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !getPackageManager().canRequestPackageInstalls()) {
            waitingForInstallPermission = true;
            selected = release;
            Intent settings = new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:" + getPackageName()));
            try {
                startActivityForResult(settings, UNKNOWN_SOURCES_REQUEST);
            } catch (Exception error) {
                waitingForInstallPermission = false;
                showMessage("Abra as configurações do Android e permita instalações pelo Treeal Updater.");
            }
            return;
        }
        beginDownload(release);
    }

    private void beginDownload(AppRelease release) {
        if (release == null || downloadInProgress) return;
        downloadInProgress = true;
        selected = release;
        installButton.setEnabled(false);
        installButton.setText("Baixando aplicativo…");
        installButton.setTextColor(BRAND);
        installButton.setBackground(round(YELLOW, dp(13), 0, 0));
        progress.setVisibility(View.VISIBLE);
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
                    downloadInProgress = false;
                    installButton.setEnabled(true);
                    installButton.setText(buttonLabel(release));
                    progress.setVisibility(View.GONE);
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
            installButton.setText("Aguardando confirmação do Android");
            showMessage("Confirme a instalação na janela do Android.");
        } catch (Exception error) {
            downloadInProgress = false;
            installButton.setEnabled(true);
            installButton.setText(buttonLabel(release));
            progress.setVisibility(View.GONE);
            showError("O instalador do Android não abriu", error.getMessage());
        }
    }

    private void refreshCatalog() {
        io.execute(() -> {
            HttpURLConnection connection = null;
            try {
                connection = (HttpURLConnection) new URL(CATALOG_URL).openConnection();
                connection.setConnectTimeout(8000);
                connection.setReadTimeout(10000);
                connection.setRequestProperty("Accept", "application/json");
                connection.setRequestProperty("User-Agent", "Treeal-Updater/1.0");
                connection.connect();
                if (connection.getResponseCode() != HttpURLConnection.HTTP_OK) return;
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
                main.post(() -> {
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
                // The bundled catalog stays available when the public repository is offline.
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
        if (installButton != null && !downloadInProgress) {
            installButton.setText(buttonLabel(release));
            installButton.setEnabled(releaseAvailable(release) && !isInstalledAndCurrent(release));
        }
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

    private String buttonLabel(AppRelease release) {
        if (!releaseAvailable(release)) return "Em preparação";
        if (isInstalledAndCurrent(release)) return "Já está atualizado";
        return isInstalled(release) ? "Atualizar aplicativo" : "Instalar aplicativo";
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

    private LinearLayout horizontalCard() {
        LinearLayout card = card();
        card.setOrientation(LinearLayout.HORIZONTAL);
        card.setGravity(Gravity.CENTER_VERTICAL);
        card.setPadding(dp(13), dp(12), dp(13), dp(12));
        card.setBackground(round(CLOUD, dp(15), BORDER, dp(1)));
        return card;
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
