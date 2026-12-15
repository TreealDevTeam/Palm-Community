package id.treeal.pos.demo.ui.fragment;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.fragment.app.Fragment;

import id.treeal.pos.demo.R;
import id.treeal.pos.demo.ui.HomeActivity;

public final class PalmFailFragment extends Fragment {
    private static final String MESSAGE = "message";
    private static final String CODE = "code";
    private static final String ENROLLMENT = "enrollment";
    public static PalmFailFragment newInstance(String message, String code, boolean enrollment) {
        PalmFailFragment fragment = new PalmFailFragment();
        Bundle args = new Bundle();
        args.putString(MESSAGE, message);
        args.putString(CODE, code);
        args.putBoolean(ENROLLMENT, enrollment);
        fragment.setArguments(args);
        return fragment;
    }
    @Nullable @Override public View onCreateView(@NonNull LayoutInflater inflater,
            @Nullable ViewGroup container, @Nullable Bundle state) {
        return inflater.inflate(R.layout.fragment_palm_fail, container, false);
    }
    @Override public void onViewCreated(@NonNull View view, @Nullable Bundle state) {
        Bundle args = getArguments();
        ((TextView) view.findViewById(R.id.tv_fail_msg)).setText(args.getString(MESSAGE));
        ((TextView) view.findViewById(R.id.tv_fail_code)).setText(args.getString(CODE));
        ((TextView) view.findViewById(R.id.tv_fail_sn)).setText("--");
        view.findViewById(R.id.btn_fail_retry).setOnClickListener(v ->
                ((HomeActivity) requireActivity()).onFailRetry(args.getBoolean(ENROLLMENT)));
    }
}
