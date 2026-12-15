package id.treeal.pos.demo.ui.fragment;

import android.os.Bundle;
import android.os.CountDownTimer;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.fragment.app.Fragment;

import id.treeal.pos.demo.R;
import id.treeal.pos.demo.ui.HomeActivity;

public final class WaitScanFragment extends Fragment {
    private CountDownTimer timer;
    public static WaitScanFragment newInstance(String sessionId, int timeout, String title) {
        WaitScanFragment fragment = new WaitScanFragment();
        Bundle args = new Bundle();
        args.putInt("timeout", timeout);
        args.putString("title", title);
        fragment.setArguments(args);
        return fragment;
    }
    @Nullable @Override public View onCreateView(@NonNull LayoutInflater inflater,
            @Nullable ViewGroup container, @Nullable Bundle state) {
        return inflater.inflate(R.layout.fragment_wait_scan, container, false);
    }
    @Override public void onViewCreated(@NonNull View view, @Nullable Bundle state) {
        Bundle args = getArguments();
        int timeout = args == null ? 40 : args.getInt("timeout", 40);
        ((TextView) view.findViewById(R.id.wait_scan_title)).setText(
                args == null ? "Scan QR code" : args.getString("title", "Scan QR code"));
        TextView countdown = view.findViewById(R.id.wait_scan_countdown);
        view.findViewById(R.id.btn_wait_scan_cancel).setOnClickListener(
                v -> ((HomeActivity) requireActivity()).cancelPalm());
        timer = new CountDownTimer(timeout * 1000L, 1000L) {
            @Override public void onTick(long left) { countdown.setText(((left + 500) / 1000) + "s"); }
            @Override public void onFinish() { countdown.setText("0s"); }
        }.start();
    }
    @Override public void onDestroyView() {
        if (timer != null) timer.cancel();
        super.onDestroyView();
    }
}
