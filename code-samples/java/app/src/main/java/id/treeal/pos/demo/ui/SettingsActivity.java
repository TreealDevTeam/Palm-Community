package id.treeal.pos.demo.ui;

import android.os.Bundle;

import id.treeal.pos.demo.R;
import id.treeal.pos.demo.ui.fragment.SettingsMenuFragment;

/** Hosts the system settings entry points supported by the sample. */
public final class SettingsActivity extends BaseActivity {
    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        setContentView(R.layout.activity_settings);
        findViewById(R.id.btn_settings_back).setOnClickListener(v -> finish());
        getSupportFragmentManager().beginTransaction()
                .replace(R.id.settings_fragment_container, new SettingsMenuFragment())
                .commit();
    }
}
