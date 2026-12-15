package id.treeal.pos.demo.ui.fragment;

import android.os.Bundle;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.EditText;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.fragment.app.Fragment;

import id.treeal.pos.demo.R;
import id.treeal.pos.demo.ui.HomeActivity;

public final class RegisterInputFragment extends Fragment {
    public static RegisterInputFragment newInstance() { return new RegisterInputFragment(); }
    @Nullable @Override public View onCreateView(@NonNull LayoutInflater inflater,
            @Nullable ViewGroup container, @Nullable Bundle state) {
        return inflater.inflate(R.layout.fragment_register_input, container, false);
    }
    @Override public void onViewCreated(@NonNull View view, @Nullable Bundle state) {
        EditText name = view.findViewById(R.id.et_nickname);
        EditText email = view.findViewById(R.id.et_email);
        EditText phone = view.findViewById(R.id.et_phone);
        TextView error = view.findViewById(R.id.tv_register_error);
        view.findViewById(R.id.tv_register_countdown).setVisibility(View.GONE);
        view.findViewById(R.id.img_register_close).setOnClickListener(
                v -> ((HomeActivity) requireActivity()).goInitialState());
        View.OnClickListener submit = v -> {
            String userName = name.getText().toString().trim();
            if (TextUtils.isEmpty(userName)) {
                error.setText("Enter a name to continue");
                error.setVisibility(View.VISIBLE);
                return;
            }
            ((HomeActivity) requireActivity()).submitPalmBind(userName,
                    email.getText().toString().trim(), phone.getText().toString().trim());
        };
        view.findViewById(R.id.btn_submit_register).setOnClickListener(submit);
    }
}
