package id.treeal.pos.demo.ui;

import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.os.Bundle;
import android.widget.TextView;

import id.treeal.palm.TreealPalmSdk;
import id.treeal.palm.api.TreealModuleInfo;
import id.treeal.palm.api.TreealModuleInfoCallback;
import id.treeal.palm.api.TreealPalmError;
import id.treeal.pos.demo.PalmHelper;
import id.treeal.pos.demo.R;

/** Displays module and application versions using the public SDK API. */
public final class InformationActivity extends BaseActivity {
    private TextView serialNumber;
    private TextView moduleAppVersion;
    private TextView deviceRomVersion;

    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        setContentView(R.layout.activity_information);
        findViewById(R.id.img_info_close).setOnClickListener(v -> finish());
        serialNumber = findViewById(R.id.tv_module_sn);
        moduleAppVersion = findViewById(R.id.tv_module_app_version);
        deviceRomVersion = findViewById(R.id.tv_module_rom_version);
        ((TextView) findViewById(R.id.tv_palm_sdk_version)).setText("V" + TreealPalmSdk.getVersion());
        ((TextView) findViewById(R.id.tv_info_demo_version)).setText("V" + appVersion());
        PalmHelper.getInstance().getSdk().getModuleInfo(new TreealModuleInfoCallback() {
            @Override public void onModuleInfo(TreealModuleInfo info) {
                serialNumber.setText(valueOrDash(info.getSerialNumber()));
                moduleAppVersion.setText(versionOrDash(info.getModuleAppVersion()));
                deviceRomVersion.setText(versionOrDash(info.getDeviceRomVersion()));
            }
            @Override public void onError(TreealPalmError error) { }
        });
    }

    private String appVersion() {
        try {
            PackageInfo info = getPackageManager().getPackageInfo(getPackageName(), 0);
            return info.versionName;
        } catch (PackageManager.NameNotFoundException error) {
            return "--";
        }
    }

    private static String valueOrDash(String value) {
        return value == null || value.trim().isEmpty() ? "--" : value;
    }

    private static String versionOrDash(String value) {
        String result = valueOrDash(value);
        return "--".equals(result) ? result : "V" + result;
    }
}
