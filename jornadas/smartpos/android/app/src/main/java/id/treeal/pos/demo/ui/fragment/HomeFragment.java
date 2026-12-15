package id.treeal.pos.demo.ui.fragment;

import android.content.Intent;
import android.animation.ObjectAnimator;
import android.animation.ValueAnimator;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.animation.AccelerateDecelerateInterpolator;
import android.view.animation.AlphaAnimation;
import android.view.animation.Animation;
import android.view.animation.TranslateAnimation;
import android.widget.ImageView;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.fragment.app.Fragment;

import id.treeal.pos.demo.R;
import id.treeal.pos.demo.ui.HomeActivity;

/** Main menu for the public sample operations. */
public final class HomeFragment extends Fragment {
    @Nullable @Override public View onCreateView(@NonNull LayoutInflater inflater,
            @Nullable ViewGroup container, @Nullable Bundle state) {
        return inflater.inflate(R.layout.fragment_home, container, false);
    }

    @Override public void onViewCreated(@NonNull View view, @Nullable Bundle state) {
        HomeActivity activity = (HomeActivity) requireActivity();
        View readPalm = view.findViewById(R.id.btn_start_palm);
        TextView unusedReadQr = view.findViewById(R.id.btn_start_palm_scan);
        TextView unusedEnrollment = view.findViewById(R.id.btn_start_palm_dis_scan);
        View newRegistration = view.findViewById(R.id.btn_register_palm);
        ImageView settings = view.findViewById(R.id.btn_settings);
        settings.setVisibility(View.VISIBLE);
        settings.setOnClickListener(v ->
                startActivity(new Intent(requireActivity(), id.treeal.pos.demo.ui.SettingsActivity.class)));
        unusedReadQr.setVisibility(View.GONE);
        unusedEnrollment.setVisibility(View.GONE);
        readPalm.setOnClickListener(v -> activity.startPalmRecognize());
        newRegistration.setOnClickListener(v -> new TreealEnrollMethodDialogFragment()
                .show(getParentFragmentManager(), "registration_method"));
        animateEntrance(view);
        getParentFragmentManager().setFragmentResultListener(
                TreealEnrollMethodDialogFragment.RESULT_KEY, getViewLifecycleOwner(), (key, result) -> {
                    if (TreealEnrollMethodDialogFragment.METHOD_TERMINAL.equals(
                            result.getString(TreealEnrollMethodDialogFragment.RESULT_METHOD))) {
                        activity.startTerminalEnrollment();
                    } else {
                        activity.startQrEnrollment();
                    }
                });
    }

    private void animateEntrance(View root) {
        View header = root.findViewById(R.id.home_header);
        View palm = root.findViewById(R.id.home_palm_art);
        View actions = root.findViewById(R.id.home_actions);

        header.startAnimation(translate(-80f, 0f, 400L));
        palm.startAnimation(alpha(0f, 0.30f, 1200L));
        actions.startAnimation(translate(244f, -11f, 400L));
        ObjectAnimator rotation = ObjectAnimator.ofFloat(
                root.findViewById(R.id.home_palm_ring), View.ROTATION, 0f, 360f);
        rotation.setDuration(5000L);
        rotation.setRepeatCount(ValueAnimator.INFINITE);
        rotation.setInterpolator(new android.view.animation.LinearInterpolator());
        rotation.start();
    }

    private Animation translate(float fromY, float toY, long duration) {
        TranslateAnimation animation = new TranslateAnimation(
                Animation.RELATIVE_TO_SELF, 0f, Animation.RELATIVE_TO_SELF, 0f,
                Animation.ABSOLUTE, fromY, Animation.ABSOLUTE, toY);
        animation.setDuration(duration);
        animation.setInterpolator(new AccelerateDecelerateInterpolator());
        animation.setFillAfter(true);
        return animation;
    }

    private Animation alpha(float from, float to, long duration) {
        AlphaAnimation animation = new AlphaAnimation(from, to);
        animation.setDuration(duration);
        animation.setFillAfter(true);
        return animation;
    }

}
