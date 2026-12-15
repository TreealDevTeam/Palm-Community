package id.treeal.pos.demo.ui.fragment;

import android.content.Intent;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.fragment.app.Fragment;

import id.treeal.pos.demo.R;
import id.treeal.pos.demo.ui.InformationActivity;
import id.treeal.pos.demo.ui.SettingsActivity;

/** The two settings entries that do not require device configuration APIs. */
public final class SettingsMenuFragment extends Fragment {
    @Nullable @Override public View onCreateView(@NonNull LayoutInflater inflater,
            @Nullable ViewGroup container, @Nullable Bundle state) {
        return inflater.inflate(R.layout.fragment_settings_menu, container, false);
    }

    @Override public void onViewCreated(@NonNull View view, @Nullable Bundle state) {
        view.findViewById(R.id.menu_general_settings).setOnClickListener(
                v -> ((SettingsActivity) requireActivity()).showGeneralSettings());
        view.findViewById(R.id.menu_system_information).setOnClickListener(
                v -> startActivity(new Intent(requireActivity(), InformationActivity.class)));
    }
}
