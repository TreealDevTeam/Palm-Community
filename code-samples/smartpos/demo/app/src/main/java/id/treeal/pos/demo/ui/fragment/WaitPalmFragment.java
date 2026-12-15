package id.treeal.pos.demo.ui.fragment;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.fragment.app.Fragment;

import id.treeal.palm.api.PalmPositionHint;
import id.treeal.pos.demo.R;
import id.treeal.pos.demo.ui.HomeActivity;

public final class WaitPalmFragment extends Fragment {
    private static final String POSITION_HINT = "position_hint";
    private TextView title;
    private TextView description;

    public static WaitPalmFragment newInstance(boolean fromKeyboard, String amount) {
        return newInstance(null);
    }

    public static WaitPalmFragment newInstance(@Nullable PalmPositionHint hint) {
        WaitPalmFragment fragment = new WaitPalmFragment();
        Bundle args = new Bundle();
        if (hint != null) args.putString(POSITION_HINT, hint.name());
        fragment.setArguments(args);
        return fragment;
    }

    @Nullable @Override public View onCreateView(@NonNull LayoutInflater inflater,
            @Nullable ViewGroup container, @Nullable Bundle state) {
        return inflater.inflate(R.layout.fragment_wait_palm, container, false);
    }

    @Override public void onViewCreated(@NonNull View view, @Nullable Bundle state) {
        title = view.findViewById(R.id.wait_palm_text_title);
        description = view.findViewById(R.id.wait_palm_text_money);
        TextView cancel = view.findViewById(R.id.btn_cancel_palm);
        cancel.setOnClickListener(v -> ((HomeActivity) requireActivity()).cancelPalm());
        String hintName = requireArguments().getString(POSITION_HINT);
        if (hintName != null) showPalmPositionHint(PalmPositionHint.valueOf(hintName));
    }

    public void showPalmPositionHint(PalmPositionHint hint) {
        if (title == null || description == null) return;
        title.setText("Ajuste a posição da mão");
        description.setText(messageFor(hint));
    }

    private String messageFor(PalmPositionHint hint) {
        switch (hint) {
            case MOVE_FURTHER: return "Afaste a mão do leitor.";
            case MOVE_CLOSER: return "Aproxime a mão do leitor.";
            case HOLD_STILL: return "Mantenha a mão imóvel.";
            case ALIGN_PALM: return "Centralize a palma no leitor.";
            case PRESENT_PALM: return "Posicione a palma sobre o leitor.";
            case PULL_SLEEVE: return "Afaste a manga da mão.";
            case RETRY: return "Reposicione a mão e tente novamente.";
            default: return "Ajuste a posição da mão.";
        }
    }
}
