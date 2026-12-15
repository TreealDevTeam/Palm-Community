package id.treeal.pos.demo;

import android.content.Context;

import id.treeal.palm.TreealPalmSdk;
import id.treeal.palm.api.TreealInitializationCallback;

/** Owns the single SDK instance used by the sample. */
public final class PalmHelper {
    private static final PalmHelper INSTANCE = new PalmHelper();
    private TreealPalmSdk sdk;

    private PalmHelper() { }

    public static PalmHelper getInstance() {
        return INSTANCE;
    }

    public void initialize(Context context, TreealInitializationCallback callback) {
        if (sdk == null) {
            sdk = TreealPalmSdk.create(BuildConfig.TREEAL_API_KEY, BuildConfig.TREEAL_API_SECRET);
        }
        sdk.initialize(context.getApplicationContext(), callback);
    }

    public TreealPalmSdk getSdk() {
        if (sdk == null) {
            throw new IllegalStateException("Initialize the SDK before starting an operation.");
        }
        return sdk;
    }

    public void close() {
        if (sdk != null) {
            sdk.close();
            sdk = null;
        }
    }
}
