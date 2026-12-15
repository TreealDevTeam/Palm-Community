package id.treeal.pos.demo.ui;

import android.content.Intent;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.view.View;
import android.view.WindowManager;

import id.treeal.palm.api.TreealInitializationCallback;
import id.treeal.palm.api.TreealPalmError;
import id.treeal.pos.demo.PalmHelper;
import id.treeal.pos.demo.R;

/** Initializes the reader before entering the sample's main flow. */
public final class MainActivity extends BaseActivity {
    private static final long SPLASH_MIN_DURATION_MS = 3000L;
    private final Handler handler = new Handler(Looper.getMainLooper());
    private long startedAt;
    private View initializing;
    private View disconnected;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        setContentView(R.layout.activity_main);
        initializing = findViewById(R.id.layout_initializing);
        disconnected = findViewById(R.id.layout_disconnect);
        startedAt = System.currentTimeMillis();
        showInitializing();
        PalmHelper.getInstance().initialize(this, new TreealInitializationCallback() {
            @Override public void onReady() { openHomeAfterSplash(); }
            @Override public void onError(TreealPalmError error) { showDisconnected(); }
        });
    }

    private void openHomeAfterSplash() {
        long delay = Math.max(0L, SPLASH_MIN_DURATION_MS - (System.currentTimeMillis() - startedAt));
        handler.postDelayed(() -> {
            startActivity(new Intent(this, HomeActivity.class));
            finish();
        }, delay);
    }

    private void showInitializing() {
        initializing.setVisibility(View.VISIBLE);
        disconnected.setVisibility(View.GONE);
    }

    private void showDisconnected() {
        initializing.setVisibility(View.GONE);
        disconnected.setVisibility(View.VISIBLE);
    }

    @Override protected void onDestroy() {
        handler.removeCallbacksAndMessages(null);
        super.onDestroy();
    }
}
