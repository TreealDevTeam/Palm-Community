package id.treeal.pos.demo.ui;

import android.os.Bundle;
import android.widget.TextView;

import id.treeal.pos.demo.R;
import id.treeal.pos.demo.ui.fragment.GeneralSettingsFragment;
import id.treeal.pos.demo.ui.fragment.SettingsMenuFragment;

/** Hosts the demo settings and system-information entry point. */
public final class SettingsActivity extends BaseActivity {
    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        setContentView(R.layout.activity_settings);
        findViewById(R.id.btn_settings_back).setOnClickListener(v -> goBack());
        setTitle("Configurações");
        getSupportFragmentManager().beginTransaction()
                .replace(R.id.settings_fragment_container, new SettingsMenuFragment())
                .commit();
    }

    public void showGeneralSettings() {
        setTitle("Configurações gerais");
        getSupportFragmentManager().beginTransaction()
                .replace(R.id.settings_fragment_container, new GeneralSettingsFragment())
                .addToBackStack(null)
                .commit();
    }

    private void goBack() {
        if (getSupportFragmentManager().getBackStackEntryCount() == 0) {
            finish();
            return;
        }
        getSupportFragmentManager().popBackStack();
        setTitle("Configurações");
    }

    @Override public void onBackPressed() {
        goBack();
    }

    private void setTitle(String title) {
        ((TextView) findViewById(R.id.tv_settings_title)).setText(title);
    }
}
