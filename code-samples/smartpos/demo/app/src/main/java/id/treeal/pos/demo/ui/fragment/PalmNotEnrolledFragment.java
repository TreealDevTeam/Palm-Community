package id.treeal.pos.demo.ui.fragment;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.fragment.app.Fragment;

import id.treeal.pos.demo.R;
import id.treeal.pos.demo.ui.HomeActivity;

public final class PalmNotEnrolledFragment extends Fragment {
    public static PalmNotEnrolledFragment newInstance() { return new PalmNotEnrolledFragment(); }
    @Nullable @Override public View onCreateView(@NonNull LayoutInflater inflater,
            @Nullable ViewGroup container, @Nullable Bundle state) {
        return inflater.inflate(R.layout.fragment_palm_not_enrolled, container, false);
    }
    @Override public void onViewCreated(@NonNull View view, @Nullable Bundle state) {
        view.findViewById(R.id.btn_not_enrolled_done).setOnClickListener(
                v -> ((HomeActivity) requireActivity()).goInitialState());
    }
}
