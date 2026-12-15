package id.treeal.pos.demo.ui.fragment;

import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.fragment.app.Fragment;

import java.util.ArrayList;
import java.util.List;

import id.treeal.pos.demo.R;
import id.treeal.pos.demo.ui.HomeActivity;

/** Collects the phone suffix requested by a palm-reading operation. */
public final class PhoneVerificationFragment extends Fragment {
    private static final String TIMEOUT_SECONDS = "timeout_seconds";
    private static final String IS_RETRY = "is_retry";
    private final Handler handler = new Handler(Looper.getMainLooper());
    private final StringBuilder phoneTail = new StringBuilder(4);
    private final Runnable countdown = this::updateCountdown;
    private long deadlineMillis;
    private TextView countdownView;
    private TextView errorView;
    private final List<TextView> digitBoxes = new ArrayList<>(4);
    private boolean submitted;

    public static PhoneVerificationFragment newInstance(int timeoutSeconds, boolean isRetry) {
        PhoneVerificationFragment fragment = new PhoneVerificationFragment();
        Bundle args = new Bundle();
        args.putInt(TIMEOUT_SECONDS, Math.max(0, timeoutSeconds));
        args.putBoolean(IS_RETRY, isRetry);
        fragment.setArguments(args);
        return fragment;
    }

    @Nullable @Override public View onCreateView(@NonNull LayoutInflater inflater,
            @Nullable ViewGroup container, @Nullable Bundle state) {
        return inflater.inflate(R.layout.fragment_palm_verify_input, container, false);
    }

    @Override public void onViewCreated(@NonNull View view, @Nullable Bundle state) {
        Bundle args = requireArguments();
        countdownView = view.findViewById(R.id.tv_verify_countdown);
        errorView = view.findViewById(R.id.tv_verify_error);
        errorView.setVisibility(args.getBoolean(IS_RETRY) ? View.VISIBLE : View.GONE);
        digitBoxes.add(view.findViewById(R.id.tv_verify_box_0));
        digitBoxes.add(view.findViewById(R.id.tv_verify_box_1));
        digitBoxes.add(view.findViewById(R.id.tv_verify_box_2));
        digitBoxes.add(view.findViewById(R.id.tv_verify_box_3));
        bindNumberKeys(view.findViewById(R.id.grid_verify_keypad));
        view.findViewById(R.id.key_backspace).setOnClickListener(ignored -> removeDigit());
        view.findViewById(R.id.ll_verify_close_capsule).setOnClickListener(
                ignored -> ((HomeActivity) requireActivity()).cancelPalm());
        deadlineMillis = SystemClock.elapsedRealtime() + args.getInt(TIMEOUT_SECONDS) * 1000L;
        updateDigits();
        updateCountdown();
    }

    private void bindNumberKeys(View view) {
        if (view instanceof TextView) {
            TextView key = (TextView) view;
            String digit = key.getText().toString();
            if (digit.matches("\\d")) key.setOnClickListener(ignored -> addDigit(digit));
        }
        if (view instanceof ViewGroup) {
            ViewGroup group = (ViewGroup) view;
            for (int index = 0; index < group.getChildCount(); index++) {
                bindNumberKeys(group.getChildAt(index));
            }
        }
    }

    private void addDigit(String digit) {
        if (submitted || phoneTail.length() == 4) return;
        phoneTail.append(digit);
        updateDigits();
        if (phoneTail.length() == 4) {
            submitted = true;
            ((HomeActivity) requireActivity()).verifyPhoneTail(phoneTail.toString());
        }
    }

    private void removeDigit() {
        if (submitted || phoneTail.length() == 0) return;
        phoneTail.deleteCharAt(phoneTail.length() - 1);
        updateDigits();
    }

    private void updateDigits() {
        for (int index = 0; index < digitBoxes.size(); index++) {
            digitBoxes.get(index).setText(index < phoneTail.length()
                    ? String.valueOf(phoneTail.charAt(index)) : "");
        }
    }

    private void updateCountdown() {
        if (!isAdded()) return;
        long remainingMillis = Math.max(0L, deadlineMillis - SystemClock.elapsedRealtime());
        long remainingSeconds = (remainingMillis + 999L) / 1000L;
        countdownView.setText(remainingSeconds + "s");
        if (remainingMillis > 0L) handler.postDelayed(countdown, 250L);
    }

    @Override public void onDestroyView() {
        handler.removeCallbacks(countdown);
        super.onDestroyView();
    }
}
