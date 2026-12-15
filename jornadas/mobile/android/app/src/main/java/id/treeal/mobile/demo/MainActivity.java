package id.treeal.mobile.demo;

import android.Manifest;
import android.animation.ObjectAnimator;
import android.animation.ValueAnimator;
import android.content.pm.PackageManager;
import android.os.Bundle;
import android.view.View;
import android.view.animation.LinearInterpolator;
import android.widget.EditText;
import android.widget.NumberPicker;

import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.appcompat.app.AlertDialog;
import androidx.appcompat.app.AppCompatActivity;
import androidx.core.content.ContextCompat;
import androidx.core.view.ViewCompat;
import androidx.core.view.WindowCompat;
import androidx.core.view.WindowInsetsControllerCompat;
import androidx.core.view.WindowInsetsCompat;

import id.treeal.palm.mobile.TreealPalmAuth;
import id.treeal.palm.mobile.TreealPalmCallback;
import id.treeal.palm.mobile.TreealPalmError;
import id.treeal.palm.mobile.TreealPalmMobileSdk;

import org.json.JSONException;
import org.json.JSONObject;

import okhttp3.Call;
import okhttp3.Callback;
import okhttp3.Credentials;
import okhttp3.MediaType;
import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;

import java.io.IOException;

public final class MainActivity extends AppCompatActivity {
    private static final String MOBILE_SDK_AUTH_ENDPOINT = "https://api.treeal.id/v1/palms/mobile_sdk";
    private static final MediaType JSON = MediaType.get("application/json; charset=utf-8");
    private static final String E164_PHONE_PATTERN = "^\\+[1-9][0-9]{7,14}$";

    private final OkHttpClient httpClient = new OkHttpClient();

    private EditText userName;
    private NumberPicker countryCodePicker;
    private NumberPicker areaCodePicker;
    private EditText phone;
    private View loadingOverlay;
    private ObjectAnimator palmRotation;
    private final TreealPalmMobileSdk palmSdk = TreealPalmMobileSdk.getInstance();
    private final ActivityResultLauncher<String> cameraPermission = registerForActivityResult(
            new ActivityResultContracts.RequestPermission(), granted -> {
                if (granted) startEnrollment();
                else showErrorDialog("CAMERA_PERMISSION_DENIED", getString(R.string.camera_permission_denied), null);
            }
    );
    private Call authCall;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);
        bindViews();
        hideStatusBar();
        applySystemBarInsets();
        configurePhonePickers();

        findViewById(R.id.btn_start_enrollment).setOnClickListener(view -> startEnrollment());
        initializeSdk();
    }

    private void bindViews() {
        userName = findViewById(R.id.et_user_name);
        countryCodePicker = findViewById(R.id.np_country_code);
        areaCodePicker = findViewById(R.id.np_area_code);
        phone = findViewById(R.id.et_phone);
        loadingOverlay = findViewById(R.id.loading_overlay);
    }

    private void configurePhonePickers() {
        countryCodePicker.setMinValue(1);
        countryCodePicker.setMaxValue(999);
        countryCodePicker.setWrapSelectorWheel(true);
        String[] countryCodeLabels = new String[999];
        for (int value = 1; value <= 999; value++) {
            countryCodeLabels[value - 1] = "+" + value;
        }
        countryCodePicker.setDisplayedValues(countryCodeLabels);
        countryCodePicker.setValue(55);

        areaCodePicker.setMinValue(11);
        areaCodePicker.setMaxValue(99);
        areaCodePicker.setValue(11);
        areaCodePicker.setWrapSelectorWheel(true);
        areaCodePicker.setFormatter(value -> String.valueOf(value));
    }

    private void startPalmAnimation() {
        if (palmRotation != null) palmRotation.cancel();
        palmRotation = ObjectAnimator.ofFloat(findViewById(R.id.palm_ring), View.ROTATION, 0f, 360f);
        palmRotation.setDuration(5000L);
        palmRotation.setRepeatCount(ValueAnimator.INFINITE);
        palmRotation.setInterpolator(new LinearInterpolator());
        palmRotation.start();
    }

    private void applySystemBarInsets() {
        View content = findViewById(R.id.main_content);
        ViewCompat.setOnApplyWindowInsetsListener(content, (view, insets) -> {
            int bottomInset = insets.getInsets(
                    WindowInsetsCompat.Type.systemBars() | WindowInsetsCompat.Type.ime()
            ).bottom;
            view.setPadding(0, 0, 0, bottomInset);
            return insets;
        });
        ViewCompat.requestApplyInsets(content);
    }

    private void hideStatusBar() {
        WindowInsetsControllerCompat controller = WindowCompat.getInsetsController(getWindow(), getWindow().getDecorView());
        if (controller != null) controller.hide(WindowInsetsCompat.Type.statusBars());
    }

    private void initializeSdk() {
        try {
            palmSdk.initialize(getApplicationContext());
        } catch (Exception error) {
            showErrorDialog("SDK_INIT_ERROR", "Não foi possível inicializar o SDK: " + safeMessage(error), this::initializeSdk);
        }
    }

    private void startEnrollment() {
        String userNameValue;
        String phoneValue;
        try {
            userNameValue = required(userName, "O nome completo");
            phoneValue = buildPhoneNumber();
        } catch (IllegalArgumentException exception) {
            showErrorDialog("VALIDATION_ERROR", safeMessage(exception), null);
            return;
        }

        if (BuildConfig.TREEAL_API_KEY.isEmpty() || BuildConfig.TREEAL_API_SECRET.isEmpty()) {
            showErrorDialog("API_CONFIGURATION_ERROR", "As credenciais da API não estão configuradas nesta versão do aplicativo.", null);
            return;
        }

        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA) != PackageManager.PERMISSION_GRANTED) {
            cameraPermission.launch(Manifest.permission.CAMERA);
            return;
        }

        showLoading(true);
        requestAuthParams(userNameValue, phoneValue);
    }

    private void requestAuthParams(String userNameValue, String phoneValue) {
        try {
            JSONObject payload = new JSONObject();
            payload.put("user_name", userNameValue);
            payload.put("phone", phoneValue);

            Request request = new Request.Builder()
                    .url(MOBILE_SDK_AUTH_ENDPOINT)
                    .header("Authorization", Credentials.basic(
                            BuildConfig.TREEAL_API_KEY,
                            BuildConfig.TREEAL_API_SECRET
                    ))
                    .post(RequestBody.create(payload.toString(), JSON))
                    .build();
            authCall = httpClient.newCall(request);
            authCall.enqueue(new Callback() {
                @Override public void onFailure(Call call, IOException error) {
                    if (!call.isCanceled()) {
                        showErrorDialog("NETWORK_ERROR", "Erro de rede: " + safeMessage(error), MainActivity.this::startEnrollment);
                    }
                }

                @Override public void onResponse(Call call, Response response) throws IOException {
                    try (Response apiResponse = response) {
                        String responseBody = apiResponse.body() == null ? "" : apiResponse.body().string();
                        if (!apiResponse.isSuccessful()) {
                            showErrorDialog("API_" + apiResponse.code(), describeApiError(apiResponse.code(), responseBody), MainActivity.this::startEnrollment);
                            return;
                        }
                        startPalmEnrollment(parseAuthParams(responseBody));
                    } catch (JSONException | IllegalArgumentException error) {
                        showErrorDialog("INVALID_AUTH_RESPONSE", "Resposta de autenticação inválida: " + safeMessage(error), MainActivity.this::startEnrollment);
                    } catch (Exception error) {
                        showErrorDialog("API_REQUEST_ERROR", "Não foi possível processar a resposta da API: " + safeMessage(error), MainActivity.this::startEnrollment);
                    }
                }
            });
        } catch (JSONException error) {
            showErrorDialog("REQUEST_PREPARATION_ERROR", "Não foi possível preparar a solicitação: " + safeMessage(error), null);
        }
    }

    private TreealPalmAuth parseAuthParams(String json) throws JSONException {
        JSONObject payload = new JSONObject(json);
        return new TreealPalmAuth(
                payload.getString("app_id"),
                payload.getString("user_id"),
                payload.getString("user_name"),
                payload.getString("phone_no"),
                payload.getLong("timestamp"),
                payload.getString("nonce"),
                payload.getString("signature")
        );
    }

    private void startPalmEnrollment(TreealPalmAuth auth) {
        runOnUiThread(() -> {
            if (isFinishing() || isDestroyed()) return;
            try {
                palmSdk.enroll(this, auth, new TreealPalmCallback() {
                    @Override public void onSuccess() {
                        showLoading(false);
                        showSuccessDialog();
                    }
                    @Override public void onError(TreealPalmError error) {
                        showErrorDialog(String.valueOf(error.getCode()), safeMessage(error.getMessage()), MainActivity.this::startEnrollment);
                    }
                });
            } catch (Exception error) {
                showErrorDialog("SDK_ENROLL_ERROR", "Não foi possível iniciar o pré-cadastro: " + safeMessage(error), MainActivity.this::startEnrollment);
            }
        });
    }

    private String describeApiError(int statusCode, String responseBody) {
        try {
            JSONObject error = new JSONObject(responseBody).getJSONObject("error");
            String traceId = error.optString("trace_id");
            return "Erro da API " + statusCode + " — " + error.optString("code") + ": "
                    + error.optString("message") + (traceId.isEmpty() ? "" : "\nTrace: " + traceId);
        } catch (JSONException ignored) {
            return "Erro da API " + statusCode + ".";
        }
    }

    private String required(EditText field, String label) {
        String value = valueOf(field);
        if (value.isEmpty()) throw new IllegalArgumentException(label + " é obrigatório.");
        return value;
    }

    private String valueOf(EditText field) {
        return field.getText().toString().trim();
    }

    private String buildPhoneNumber() {
        String countryCodeValue = String.valueOf(countryCodePicker.getValue());
        String areaCodeValue = String.valueOf(areaCodePicker.getValue());
        String phoneValue = required(phone, "O número de telefone");
        String phoneNumber = "+" + countryCodeValue + areaCodeValue + phoneValue;
        if (!countryCodeValue.matches("^[1-9][0-9]{0,2}$")
                || !areaCodeValue.matches("^[0-9]{2}$")
                || !phoneValue.matches("^[0-9]{8,9}$")
                || !phoneNumber.matches(E164_PHONE_PATTERN)) {
            throw new IllegalArgumentException(
                    "Informe um telefone válido: país com até 3 dígitos, DDD com 2 dígitos e número com 8 ou 9 dígitos."
            );
        }
        return phoneNumber;
    }

    private void showErrorDialog(String code, String message, Runnable retryAction) {
        runOnUiThread(() -> showErrorDialogOnUiThread(code, message, retryAction));
    }

    private void showSuccessDialog() {
        if (isFinishing() || isDestroyed()) return;
        new AlertDialog.Builder(this)
                .setTitle(R.string.success_title)
                .setMessage(R.string.success_message)
                .setPositiveButton(R.string.dismiss_button, null)
                .show();
    }

    private void showErrorDialogOnUiThread(String code, String message, Runnable retryAction) {
        showLoading(false);
        if (isFinishing() || isDestroyed()) return;
        AlertDialog.Builder dialog = new AlertDialog.Builder(this)
                .setTitle(R.string.error_title)
                .setMessage(getString(R.string.error_details, code, message))
                .setCancelable(false);
        if (retryAction == null) {
            dialog.setPositiveButton(R.string.dismiss_button, null);
        } else {
            dialog.setNegativeButton(R.string.close_button, null);
            dialog.setPositiveButton(R.string.retry_button, (ignored, which) -> retryAction.run());
        }
        dialog.show();
    }

    private void showLoading(boolean visible) {
        runOnUiThread(() -> loadingOverlay.setVisibility(visible ? View.VISIBLE : View.GONE));
    }

    private String safeMessage(Throwable error) {
        String message = error.getMessage();
        return message == null || message.trim().isEmpty() ? error.getClass().getSimpleName() : message;
    }

    private String safeMessage(String message) {
        return message == null || message.trim().isEmpty() ? "O SDK não informou uma descrição para este erro." : message;
    }

    @Override
    protected void onResume() {
        super.onResume();
        startPalmAnimation();
    }

    @Override
    protected void onPause() {
        if (palmRotation != null) palmRotation.cancel();
        super.onPause();
    }

    @Override
    protected void onDestroy() {
        if (authCall != null) authCall.cancel();
        palmSdk.close();
        super.onDestroy();
    }
}
