package id.treeal.pos.demo.ui.fragment;

import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.fragment.app.Fragment;

import id.treeal.pos.demo.R;
import id.treeal.pos.demo.ui.HomeActivity;

public final class PalmSuccessFragment extends Fragment {
    public static final String TITLE_ALREADY_ENROLLED = "Biometria validada com sucesso!";
    public static final String TITLE_ENROLL_SUCCESS = "Biometria registrada\ncom sucesso!";
    private final Handler handler = new Handler(Looper.getMainLooper());
    private Runnable returnHome;

    public static PalmSuccessFragment newInstance(String name, String id) {
        return newInstance(name, id, "Biometria validada com sucesso!");
    }
    public static PalmSuccessFragment newInstance(String name, String id, String title) {
        PalmSuccessFragment fragment = new PalmSuccessFragment();
        Bundle args = new Bundle();
        args.putString("name", name);
        args.putString("id", id);
        args.putString("title", title);
        fragment.setArguments(args);
        return fragment;
    }
    @Nullable @Override public View onCreateView(@NonNull LayoutInflater inflater,
            @Nullable ViewGroup container, @Nullable Bundle state) {
        return inflater.inflate(R.layout.fragment_palm_success, container, false);
    }
    @Override public void onViewCreated(@NonNull View view, @Nullable Bundle state) {
        Bundle args = getArguments();
        ((TextView) view.findViewById(R.id.tv_success_title)).setText(args.getString("title"));
        ((TextView) view.findViewById(R.id.tv_success_name)).setText(args.getString("name"));
        ((TextView) view.findViewById(R.id.tv_success_id)).setText(args.getString("id"));
        TextView done = view.findViewById(R.id.btn_got_it);
        done.setOnClickListener(v -> returnHome());
        returnHome = this::returnHome;
        handler.postDelayed(returnHome, 3000L);
    }
    private void returnHome() {
        if (isAdded()) ((HomeActivity) requireActivity()).goInitialState();
    }
    @Override public void onDestroyView() {
        if (returnHome != null) handler.removeCallbacks(returnHome);
        super.onDestroyView();
    }
}
