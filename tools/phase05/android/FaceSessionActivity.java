package com.omnexa.oneflock.phase05android;

import android.Manifest;
import android.app.Activity;
import android.content.pm.PackageManager;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.ImageFormat;
import android.graphics.Matrix;
import android.hardware.camera2.*;
import android.media.ExifInterface;
import android.media.ImageReader;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.util.Size;
import android.view.View;
import android.view.WindowManager;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import java.io.ByteArrayInputStream;
import java.util.Arrays;
import java.util.Comparator;
import java.util.Locale;

public class FaceSessionActivity extends Activity {
    private static final long REFERENCE_TIMEOUT_MS = 10 * 60 * 1000L;
    private final Runnable expireReference = () -> {
        clear("Temporary reference expired. Start a fresh enrollment.");
        refresh();
    };
    private final Handler main = new Handler(Looper.getMainLooper());
    private CameraDevice camera;
    private CameraCaptureSession cameraSession;
    private ImageReader reader;
    private TextView status;
    private CheckBox consent;
    private Button firstButton;
    private Button secondButton;
    private Button acceptButton;
    private Button rejectButton;
    private final PrivateAttendanceRehearsal rehearsal = new PrivateAttendanceRehearsal();
    private static final String[] CASE_NAMES = {
        "Genuine", "Wrong person", "Printed photo", "Screen replay"
    };
    private android.widget.Spinner cases;
    private int capturedCase;
    private float[] reference;

    protected boolean measuresScores() { return false; }

    protected FaceMath.Result measure(Bitmap frame, boolean comparison) throws Exception {
        return FaceMath.run(getAssets(), frame, comparison);
    }
    private boolean active;
    private boolean capturing;
    private boolean processing;
    private int generation;

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_SECURE |
                WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        ScrollView scroll = new ScrollView(this);
        LinearLayout content = new LinearLayout(this);
        content.setOrientation(LinearLayout.VERTICAL);
        content.setPadding(28, 68, 28, 28);
        scroll.addView(content);
        TextView heading = new TextView(this);
        heading.setTextSize(22);
        heading.setText(measuresScores() ? "Private face measurements" : "Private face attendance rehearsal");
        content.addView(heading);
        TextView instructions = new TextView(this);
        instructions.setText(measuresScores()
                ? "Enroll the reference participant, choose the case, then take a comparison. Only the person "
                    + "or approved test material for the selected case should be in view. Scores are exploratory. "
                    + "Leaving or canceling clears the reference and scores."
                : "Test alone. Hold the phone upright at eye level in even light and look at "
                + "the front camera. Enroll temporarily, then take a fresh comparison. The verification "
                + "decision is simulated. The only attendance is for Demo Attendee at Demo Worship Service. "
                + "Canceling or leaving clears the reference and test attendance.");
        content.addView(instructions);
        consent = new CheckBox(this);
        consent.setText(measuresScores()
                ? "Each adult involved has agreed to this temporary camera session."
                : "I am 18 or older and agree to a temporary camera test.");
        consent.setOnCheckedChangeListener((button, checked) -> {
            if (!checked) clear("Test ended. Temporary reference cleared.");
            refresh();
        });
        content.addView(consent);
        firstButton = addButton(content, "Enroll temporary reference", v -> capture(false));
        if (measuresScores()) {
            TextView caseLabel = new TextView(this);
            caseLabel.setText("Comparison case");
            content.addView(caseLabel);
            cases = new android.widget.Spinner(this);
            var options = new android.widget.ArrayAdapter<>(this,
                    android.R.layout.simple_spinner_item, CASE_NAMES);
            options.setDropDownViewResource(android.R.layout.simple_spinner_dropdown_item);
            cases.setAdapter(options);
            cases.setContentDescription("Comparison case");
            content.addView(cases);
        }
        secondButton = addButton(content, measuresScores() ? "Measure comparison"
                : "Compare face for demo check-in", v -> capture(true));
        if (!measuresScores()) {
            acceptButton = addButton(content, "Simulate acceptance and record demo check-in", v -> {
                if (!active || !consent.isChecked()) return;
                var receipt = rehearsal.confirmSimulatedOutcome(true);
                status.setText(switch (receipt) {
                    case RECORDED -> "Demo attendance recorded for Demo Attendee at Demo Worship Service.";
                    case ALREADY_RECORDED -> "Demo attendance was already recorded for this service.";
                    case NO_ACCEPTED_CHECK -> "Complete a fresh comparison before simulating acceptance.";
                });
                refresh();
            });
            rejectButton = addButton(content, "Simulate rejection", v -> {
                if (!active || !consent.isChecked()) return;
                rehearsal.confirmSimulatedOutcome(false);
                status.setText("Check rejected. No new demo attendance was recorded.");
                refresh();
            });
        }
        addButton(content, "Clear and cancel test", v -> {
            consent.setChecked(false);
            clear("Test ended. Temporary reference cleared.");
            refresh();
        });
        addButton(content, "Back to QR or staff lookup option", v -> {
            clear("Test ended.");
            finish();
        });
        status = new TextView(this);
        status.setAccessibilityLiveRegion(View.ACCESSIBILITY_LIVE_REGION_POLITE);
        status.setText("The camera is off.");
        content.addView(status);
        setContentView(scroll);
        refresh();
    }

    private Button addButton(LinearLayout base, String text, View.OnClickListener listener) {
        Button button = new Button(this);
        button.setText(text);
        button.setOnClickListener(listener);
        base.addView(button);
        return button;
    }

    @Override protected void onResume() {
        super.onResume();
        active = true;
        refresh();
    }

    @Override protected void onPause() {
        active = false;
        consent.setChecked(false);
        clear("Test ended because you left the screen.");
        refresh();
        super.onPause();
    }

    private void refresh() {
        boolean ready = active && consent.isChecked() && !capturing && !processing;
        firstButton.setEnabled(ready && reference == null &&
                !rehearsal.comparisonReady() && !rehearsal.recorded());
        secondButton.setEnabled(ready && reference != null);
        if (measuresScores()) {
            cases.setEnabled(ready && reference != null);
        } else {
            acceptButton.setEnabled(ready && (rehearsal.comparisonReady() || rehearsal.recorded()));
            rejectButton.setEnabled(ready && rehearsal.comparisonReady());
        }
    }

    private void clear(String message) {
        generation++;
        main.removeCallbacks(expireReference);
        capturing = false;
        closeCamera();
        rehearsal.clear();
        eraseReference();
        status.setText(message);
    }

    private void eraseReference() {
        if (reference != null) {
            Arrays.fill(reference, 0);
            reference = null;
        }
    }

    private boolean current(int ticket) { return active && ticket == generation && consent.isChecked(); }

    private void capture(boolean comparison) {
        if (!active || capturing || processing || !consent.isChecked()) return;
        if (checkSelfPermission(Manifest.permission.CAMERA) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(new String[]{Manifest.permission.CAMERA}, 1);
            status.setText("Camera permission is needed. After allowing it, tap again. You can cancel.");
            return;
        }
        if (measuresScores()) capturedCase = cases.getSelectedItemPosition();
        int ticket = ++generation;
        capturing = true;
        refresh();
        status.setText("Opening camera for one frame…");
        main.postDelayed(() -> {
            if (current(ticket) && capturing) {
                clear("Camera timed out. You can retry or use QR or staff lookup.");
                refresh();
            }
        }, 6000);
        try {
            CameraManager manager = getSystemService(CameraManager.class);
            for (String id : manager.getCameraIdList()) {
                CameraCharacteristics characteristics = manager.getCameraCharacteristics(id);
                Integer direction = characteristics.get(CameraCharacteristics.LENS_FACING);
                if (direction == null || direction != CameraCharacteristics.LENS_FACING_FRONT) continue;
                var configs = characteristics.get(CameraCharacteristics.SCALER_STREAM_CONFIGURATION_MAP);
                if (configs == null) continue;
                Size chosen = Arrays.stream(configs.getOutputSizes(ImageFormat.JPEG))
                        .filter(size -> size.getWidth() <= 1920 && size.getHeight() <= 1920)
                        .min(Comparator.comparingLong(size -> Math.abs(
                                (long) size.getWidth() * size.getHeight() - 1200000))).orElseThrow();
                Integer orientation = characteristics.get(CameraCharacteristics.SENSOR_ORIENTATION);
                int jpegRotation = orientation == null ? 0 : orientation;
                reader = ImageReader.newInstance(chosen.getWidth(), chosen.getHeight(), ImageFormat.JPEG, 1);
                reader.setOnImageAvailableListener(source -> readFrame(source, ticket, comparison), main);
                manager.openCamera(id, new CameraDevice.StateCallback() {
                    @Override public void onOpened(CameraDevice device) {
                        if (!current(ticket)) {
                            device.close();
                            return;
                        }
                        camera = device;
                        takeFrame(device, ticket, jpegRotation);
                    }
                    @Override public void onDisconnected(CameraDevice device) {
                        device.close();
                        fail(ticket, "Camera disconnected.");
                    }
                    @Override public void onError(CameraDevice device, int error) {
                        device.close();
                        fail(ticket, "Camera unavailable.");
                    }
                }, main);
                return;
            }
            fail(ticket, "This test requires a front camera.");
        } catch (Exception error) {
            fail(ticket, "Could not open the front camera.");
        }
    }

    private void takeFrame(CameraDevice device, int ticket, int orientation) {
        try {
            var surface = reader.getSurface();
            device.createCaptureSession(java.util.List.of(surface), new CameraCaptureSession.StateCallback() {
                @Override public void onConfigured(CameraCaptureSession session) {
                    if (!current(ticket)) {
                        session.close();
                        return;
                    }
                    cameraSession = session;
                    try {
                        CaptureRequest.Builder request = device.createCaptureRequest(CameraDevice.TEMPLATE_STILL_CAPTURE);
                        request.addTarget(surface);
                        request.set(CaptureRequest.JPEG_ORIENTATION, orientation);
                        session.capture(request.build(), null, main);
                    } catch (Exception error) {
                        fail(ticket, "Could not take a frame.");
                    }
                }
                @Override public void onConfigureFailed(CameraCaptureSession session) {
                    session.close();
                    fail(ticket, "Could not configure the camera.");
                }
            }, main);
        } catch (Exception error) {
            fail(ticket, "Could not configure the camera.");
        }
    }

    private void readFrame(ImageReader source, int ticket, boolean comparison) {
        if (!current(ticket) || !capturing) return;
        byte[] bytes;
        try (var image = source.acquireNextImage()) {
            if (image == null) return;
            var buffer = image.getPlanes()[0].getBuffer();
            bytes = new byte[buffer.remaining()];
            buffer.get(bytes);
        } catch (Exception error) {
            fail(ticket, "Could not read the frame.");
            return;
        }
        closeCamera();
        capturing = false;
        processing = true;
        refresh();
        status.setText("Camera closed. Processing this frame on the phone…");
        new Thread(() -> process(bytes, ticket, comparison), "private-face-check").start();
    }

    private void process(byte[] bytes, int ticket, boolean comparison) {
        Bitmap frame = null;
        FaceMath.Result result = null;
        String failure = null;
        try {
            var opts = new BitmapFactory.Options();
            opts.inMutable = true;
            frame = BitmapFactory.decodeByteArray(bytes, 0, bytes.length, opts);
            if (frame == null) throw new FaceMath.Retry("The camera frame could not be decoded.");
            int degrees = rotation(bytes);
            if (degrees != 0) {
                Matrix transform = new Matrix();
                transform.postRotate(degrees);
                Bitmap rotated = Bitmap.createBitmap(frame, 0, 0, frame.getWidth(), frame.getHeight(),
                        transform, true);
                if (rotated != frame) FaceMath.erase(frame);
                frame = rotated;
            }
            result = measure(frame, comparison);
        } catch (FaceMath.Retry error) {
            failure = error.getMessage();
        } catch (Exception | LinkageError error) {
            failure = "The test could not process this frame.";
        } finally {
            Arrays.fill(bytes, (byte) 0);
            if (frame != null) FaceMath.erase(frame);
        }
        FaceMath.Result finished = result;
        String message = failure;
        main.post(() -> finishFrame(ticket, comparison, finished, message));
    }

    private static int rotation(byte[] jpeg) throws Exception {
        int value = new ExifInterface(new ByteArrayInputStream(jpeg)).getAttributeInt(
                ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL);
        return switch (value) {
            case ExifInterface.ORIENTATION_ROTATE_90 -> 90;
            case ExifInterface.ORIENTATION_ROTATE_180 -> 180;
            case ExifInterface.ORIENTATION_ROTATE_270 -> 270;
            default -> 0;
        };
    }

    private void finishFrame(int ticket, boolean comparison, FaceMath.Result result, String failure) {
        processing = false;
        try {
            if (!current(ticket)) return;
            if (result == null) {
                status.setText(failure + " You can retry or cancel.");
                return;
            }
            if (!comparison && reference == null) {
                reference = result.vector().clone();
                if (measuresScores()) main.postDelayed(expireReference, REFERENCE_TIMEOUT_MS);
                status.setText("One temporary reference is ready. Take the comparison frame now.");
                return;
            }
            if (reference != null) {
                double similarity = 0;
                for (int i = 0; i < reference.length; i++) similarity += reference[i] * result.vector()[i];
                if (measuresScores()) {
                    status.setText(String.format(Locale.US,
                            "%s · identity similarity %.4f · spoof score %.4f. Exploratory measurement.",
                            CASE_NAMES[capturedCase], similarity, result.spoofScore()));
                    return;
                }
                String pad = result.padOutputFinite()
                        ? "Liveness model returned finite output. Liveness remains unverified."
                        : "Liveness output unavailable.";
                rehearsal.comparisonFinished(similarity, result.padOutputFinite());
                eraseReference();
                status.setText(String.format(Locale.US,
                        "Comparison computed. Similarity %.3f (uncalibrated). %s Temporary reference cleared. %s",
                        similarity, pad, rehearsal.comparisonReady()
                                ? "Choose a simulated outcome."
                                : "Enroll again to retry the comparison."));
            }
        } finally {
            if (result != null) Arrays.fill(result.vector(), 0);
            refresh();
        }
    }

    private void fail(int ticket, String message) {
        if (!current(ticket)) return;
        clear(message + " Use QR or ask staff if needed.");
        refresh();
    }

    private void closeCamera() {
        if (cameraSession != null) {
            cameraSession.close();
            cameraSession = null;
        }
        if (camera != null) {
            camera.close();
            camera = null;
        }
        if (reader != null) {
            reader.close();
            reader = null;
        }
    }
}
