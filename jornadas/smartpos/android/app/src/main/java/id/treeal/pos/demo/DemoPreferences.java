package id.treeal.pos.demo;

import android.content.Context;

/** Stores optional demo behaviors locally on the terminal. */
public final class DemoPreferences {
    private static final String PREFERENCES = "treeal_demo_preferences";
    private static final String PALM_POSITION_GUIDANCE = "palm_position_guidance";

    private DemoPreferences() { }

    public static boolean isPalmPositionGuidanceEnabled(Context context) {
        return context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
                .getBoolean(PALM_POSITION_GUIDANCE, false);
    }

    public static void setPalmPositionGuidanceEnabled(Context context, boolean enabled) {
        context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
                .edit()
                .putBoolean(PALM_POSITION_GUIDANCE, enabled)
                .apply();
    }
}
