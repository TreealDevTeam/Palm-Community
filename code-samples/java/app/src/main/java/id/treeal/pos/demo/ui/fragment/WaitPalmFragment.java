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

public final class WaitPalmFragment extends Fragment {
    public static WaitPalmFragment newInstance(boolean fromKeyboard, String amount) {
        return new WaitPalmFragment();
    }

    @Nullable @Override public View onCreateView(@NonNull LayoutInflater inflater,
            @Nullable ViewGroup container, @Nullable Bundle state) {
        return inflater.inflate(R.layout.fragment_wait_palm, container, false);
    }

    @Override public void onViewCreated(@NonNull View view, @Nullable Bundle state) {
        TextView cancel = view.findViewById(R.id.btn_cancel_palm);
        cancel.setOnClickListener(v -> ((HomeActivity) requireActivity()).cancelPalm());
    }
}
