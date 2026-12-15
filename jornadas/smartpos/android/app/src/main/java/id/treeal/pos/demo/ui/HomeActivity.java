package id.treeal.pos.demo.ui;

import android.os.Bundle;

import androidx.fragment.app.Fragment;

import id.treeal.palm.api.PalmEnrollment;
import id.treeal.palm.api.PalmEnrollmentCallback;
import id.treeal.palm.api.PalmEnrollmentRequest;
import id.treeal.palm.api.PalmIdentity;
import id.treeal.palm.api.PalmPositionHint;
import id.treeal.palm.api.PalmQrEnrollmentCallback;
import id.treeal.palm.api.PalmReadCallback;
import id.treeal.palm.api.QrCodeCallback;
import id.treeal.palm.api.TreealPalmError;
import id.treeal.pos.demo.DemoPreferences;
import id.treeal.pos.demo.PalmHelper;
import id.treeal.pos.demo.R;
import id.treeal.pos.demo.ui.fragment.HomeFragment;
import id.treeal.pos.demo.ui.fragment.EnrollmentLoadingFragment;
import id.treeal.pos.demo.ui.fragment.PalmFailFragment;
import id.treeal.pos.demo.ui.fragment.PalmNotEnrolledFragment;
import id.treeal.pos.demo.ui.fragment.PhoneVerificationFragment;
import id.treeal.pos.demo.ui.fragment.PalmSuccessFragment;
import id.treeal.pos.demo.ui.fragment.RegisterInputFragment;
import id.treeal.pos.demo.ui.fragment.WaitPalmFragment;
import id.treeal.pos.demo.ui.fragment.WaitScanFragment;

/** Presents the supported palm and QR workflows using the existing sample screens. */
public final class HomeActivity extends BaseActivity {
    private enum Operation { READ_PALM, READ_QR, ENROLL_TERMINAL, ENROLL_QR }
    private Operation operation;
    private PalmPositionHint lastPalmPositionHint;

    @Override protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_home);
        goInitialState();
    }

    public void goInitialState() {
        operation = null;
        lastPalmPositionHint = null;
        show(new HomeFragment());
    }

    public void startPalmRecognize() {
        operation = Operation.READ_PALM;
        lastPalmPositionHint = null;
        showWaitPalm();
        PalmHelper.getInstance().getSdk().readPalm(new PalmReadCallback() {
            @Override public void onPalm(PalmIdentity identity) { showRecognition(identity); }
            @Override public void onNotEnrolled() { show(PalmNotEnrolledFragment.newInstance()); }
            @Override public void onPalmPositionHint(PalmPositionHint hint,
                    int vendorCode, String vendorMessage) { showPalmPositionHint(hint); }
            @Override public void onPhoneVerificationRequired(int timeoutSeconds, boolean isRetry) {
                show(PhoneVerificationFragment.newInstance(timeoutSeconds, isRetry));
            }
            @Override public void onError(TreealPalmError error) { showError(error, false); }
        });
    }

    public void verifyPhoneTail(String phoneTail) {
        PalmHelper.getInstance().getSdk().verifyPhoneTail(phoneTail);
    }

    public void startQrRead() {
        operation = Operation.READ_QR;
        show(WaitScanFragment.newInstance("", 40, "Read QR code"));
        PalmHelper.getInstance().getSdk().readQrCode(new QrCodeCallback() {
            @Override public void onQrCode(String scanCode) {
                show(PalmSuccessFragment.newInstance("QR code", scanCode, "QR code read"));
            }
            @Override public void onError(TreealPalmError error) { showError(error, false); }
        });
    }

    public void startTerminalEnrollment() {
        operation = Operation.ENROLL_TERMINAL;
        show(RegisterInputFragment.newInstance());
    }

    public void submitPalmBind(String userName, String email, String phone) {
        operation = Operation.ENROLL_TERMINAL;
        lastPalmPositionHint = null;
        show(new EnrollmentLoadingFragment());
        PalmHelper.getInstance().getSdk().enrollByTerminal(
                new PalmEnrollmentRequest(userName, email, phone), new PalmEnrollmentCallback() {
                    @Override public void onWaitingForPalm() { showWaitPalm(); }
                    @Override public void onPalmPositionHint(PalmPositionHint hint,
                            int vendorCode, String vendorMessage) { showPalmPositionHint(hint); }
                    @Override public void onAlreadyEnrolled(PalmIdentity identity) {
                        show(PalmSuccessFragment.newInstance(identity.getUserName(), identity.getUserId(),
                                PalmSuccessFragment.TITLE_ALREADY_ENROLLED));
                    }
                    @Override public void onEnrollmentComplete(PalmEnrollment enrollment) {
                        show(PalmSuccessFragment.newInstance(userName, enrollment.getUserId(),
                                PalmSuccessFragment.TITLE_ENROLL_SUCCESS));
                    }
                    @Override public void onError(TreealPalmError error) { showError(error, true); }
                });
    }

    public void startQrEnrollment() {
        operation = Operation.ENROLL_QR;
        lastPalmPositionHint = null;
        show(new EnrollmentLoadingFragment());
        PalmHelper.getInstance().getSdk().enrollByQrCode(new PalmQrEnrollmentCallback() {
            @Override public void onWaitingForPalm() { showWaitPalm(); }
            @Override public void onPalmPositionHint(PalmPositionHint hint,
                    int vendorCode, String vendorMessage) { showPalmPositionHint(hint); }
            @Override public void onWaitingForQrCode() {
                show(WaitScanFragment.newInstance("", 40, "Escaneie o QR Code"));
            }
            @Override public void onAlreadyEnrolled(PalmIdentity identity) {
                show(PalmSuccessFragment.newInstance(identity.getUserName(), identity.getUserId(),
                        PalmSuccessFragment.TITLE_ALREADY_ENROLLED));
            }
            @Override public void onEnrollmentComplete(PalmEnrollment enrollment) {
                show(PalmSuccessFragment.newInstance("", enrollment.getUserId(),
                        PalmSuccessFragment.TITLE_ENROLL_SUCCESS));
            }
            @Override public void onError(TreealPalmError error) { showError(error, true); }
        });
    }

    public void cancelPalm() {
        PalmHelper.getInstance().getSdk().cancelCurrentOperation();
        goInitialState();
    }

    private void showWaitPalm() {
        show(WaitPalmFragment.newInstance(lastPalmPositionHint));
    }

    private void showPalmPositionHint(PalmPositionHint hint) {
        if (!DemoPreferences.isPalmPositionGuidanceEnabled(this)) return;
        lastPalmPositionHint = hint;
        getSupportFragmentManager().executePendingTransactions();
        Fragment fragment = getSupportFragmentManager().findFragmentById(R.id.fragment_container);
        if (fragment instanceof WaitPalmFragment) {
            ((WaitPalmFragment) fragment).showPalmPositionHint(hint);
        }
    }

    public void onFailRetry(boolean enrollment) {
        if (enrollment && operation == Operation.ENROLL_TERMINAL) {
            startTerminalEnrollment();
        } else if (operation == Operation.READ_PALM) {
            startPalmRecognize();
        } else if (operation == Operation.READ_QR) {
            startQrRead();
        } else if (operation == Operation.ENROLL_QR) {
            startQrEnrollment();
        } else {
            goInitialState();
        }
    }

    private void showRecognition(PalmIdentity identity) {
        show(PalmSuccessFragment.newInstance(identity.getUserName(), identity.getUserId()));
    }

    private void showError(TreealPalmError error, boolean enrollment) {
        show(PalmFailFragment.newInstance(error.getMessage(), String.valueOf(error.getErrorCode()), enrollment));
    }

    private void show(Fragment fragment) {
        if (isFinishing() || isDestroyed()) return;
        getSupportFragmentManager().beginTransaction()
                .replace(R.id.fragment_container, fragment)
                .commitAllowingStateLoss();
    }

    @Override protected void onDestroy() {
        if (isFinishing()) PalmHelper.getInstance().close();
        super.onDestroy();
    }
}
