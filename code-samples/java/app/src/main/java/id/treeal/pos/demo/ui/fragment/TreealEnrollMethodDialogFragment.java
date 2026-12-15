package id.treeal.pos.demo.ui.fragment;

import android.app.Dialog;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.graphics.Color;
import android.graphics.drawable.ColorDrawable;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.fragment.app.DialogFragment;

import id.treeal.pos.demo.R;

/** Lets the operator choose the enrollment method. */
public final class TreealEnrollMethodDialogFragment extends DialogFragment {
    public static final String RESULT_KEY = "registration_method";
    public static final String RESULT_METHOD = "method";
    public static final String METHOD_TERMINAL = "terminal";
    public static final String METHOD_QR_CODE = "qr_code";

    @NonNull @Override public Dialog onCreateDialog(@Nullable Bundle state) {
        Dialog dialog = new Dialog(requireContext(), android.R.style.Theme_Translucent_NoTitleBar);
        View view = LayoutInflater.from(requireContext())
                .inflate(R.layout.dialog_treeal_enroll_method, null, false);
        view.findViewById(R.id.btn_terminal).setOnClickListener(v -> select(METHOD_TERMINAL));
        view.findViewById(R.id.btn_qr_code).setOnClickListener(v -> select(METHOD_QR_CODE));
        view.findViewById(R.id.btn_cancel).setOnClickListener(v -> dismiss());
        dialog.setContentView(view);
        dialog.setCanceledOnTouchOutside(true);
        return dialog;
    }

    @Override public void onStart() {
        super.onStart();
        if (getDialog() != null && getDialog().getWindow() != null) {
            getDialog().getWindow().setLayout(
                    ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT);
            getDialog().getWindow().setBackgroundDrawable(new ColorDrawable(Color.TRANSPARENT));
        }
    }

    private void select(String method) {
        Bundle result = new Bundle();
        result.putString(RESULT_METHOD, method);
        getParentFragmentManager().setFragmentResult(RESULT_KEY, result);
        dismiss();
    }
}
