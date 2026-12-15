package id.treeal.pos.demo.ui.fragment;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Switch;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.fragment.app.Fragment;

import id.treeal.pos.demo.DemoPreferences;
import id.treeal.pos.demo.R;

/** Controls optional behaviors exposed by the demo application. */
public final class GeneralSettingsFragment extends Fragment {
    @Nullable @Override public View onCreateView(@NonNull LayoutInflater inflater,
            @Nullable ViewGroup container, @Nullable Bundle state) {
        return inflater.inflate(R.layout.fragment_general_settings, container, false);
    }

    @Override public void onViewCreated(@NonNull View view, @Nullable Bundle state) {
        Switch guidanceSwitch = view.findViewById(R.id.switch_palm_position_guidance);
        guidanceSwitch.setChecked(DemoPreferences.isPalmPositionGuidanceEnabled(requireContext()));
        guidanceSwitch.setOnCheckedChangeListener((buttonView, enabled) ->
                DemoPreferences.setPalmPositionGuidanceEnabled(requireContext(), enabled));
        view.findViewById(R.id.row_palm_position_guidance).setOnClickListener(
                ignored -> guidanceSwitch.setChecked(!guidanceSwitch.isChecked()));
    }
}
