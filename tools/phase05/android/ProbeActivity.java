package com.omnexa.oneflock.phase05android;

import ai.onnxruntime.OnnxTensor;
import ai.onnxruntime.OrtEnvironment;
import ai.onnxruntime.OrtSession;
import android.Manifest;
import android.app.Activity;
import android.content.pm.PackageManager;
import android.hardware.camera2.CameraDevice;
import android.hardware.camera2.CameraManager;
import android.os.Bundle;
import android.util.Log;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.nio.FloatBuffer;
import java.util.Arrays;
import java.util.Map;

public final class ProbeActivity extends Activity {
    private static final String TAG = "OneFlockPhase05";
    private CameraDevice camera;
    private boolean resumed;
    private TextView status;

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        LinearLayout content = new LinearLayout(this);
        content.setOrientation(LinearLayout.VERTICAL);
        content.setPadding(32, 64, 32, 32);
        status = new TextView(this);
        status.setText("OneFlock Phase 05 · Synthetic runtime and camera lifecycle");
        content.addView(status);
        Button cameraButton = new Button(this);
        cameraButton.setText("Test camera");
        cameraButton.setOnClickListener(v -> startCamera());
        content.addView(cameraButton);
        Button privateTest = new Button(this);
        privateTest.setText("Open private face attendance rehearsal");
        privateTest.setOnClickListener(v -> startActivity(
                new android.content.Intent(this, FaceSessionActivity.class)));
        content.addView(privateTest);
        setContentView(content);
        new Thread(this::runInference, "synthetic-inference").start();
    }

    @Override protected void onResume() {
        super.onResume();
        resumed = true;
        if (getIntent().getBooleanExtra("cameraProbe", false)) {
            getIntent().removeExtra("cameraProbe");
            startCamera();
        }
    }

    @Override protected void onPause() {
        resumed = false;
        closeCamera();
        super.onPause();
    }

    private void startCamera() {
        if (!resumed || camera != null) return;
        if (checkSelfPermission(Manifest.permission.CAMERA) != PackageManager.PERMISSION_GRANTED) {
            report("CAMERA_PERMISSION_DENIED");
            return;
        }
        try {
            CameraManager manager = getSystemService(CameraManager.class);
            String[] ids = manager.getCameraIdList();
            if (ids.length == 0) {
                report("CAMERA_UNAVAILABLE");
                return;
            }
            manager.openCamera(ids[0], new CameraDevice.StateCallback() {
                @Override public void onOpened(CameraDevice device) {
                    if (!resumed) {
                        device.close();
                        return;
                    }
                    camera = device;
                    report("CAMERA_OPEN");
                }
                @Override public void onClosed(CameraDevice device) {
                    report("CAMERA_CLOSED");
                }
                @Override public void onDisconnected(CameraDevice device) {
                    device.close();
                    if (camera == device) camera = null;
                    report("CAMERA_DISCONNECTED");
                }
                @Override public void onError(CameraDevice device, int error) {
                    device.close();
                    if (camera == device) camera = null;
                    report("CAMERA_ERROR " + error);
                }
            }, new android.os.Handler(getMainLooper()));
        } catch (Exception failure) {
            report("CAMERA_ERROR " + failure.getClass().getSimpleName());
        }
    }

    private void closeCamera() {
        if (camera == null) return;
        CameraDevice opened = camera;
        camera = null;
        opened.close();
    }

    private void runInference() {
        try (var stream = getAssets().open("synthetic.onnx");
             var options = new OrtSession.SessionOptions()) {
            options.setIntraOpNumThreads(1);
            options.setInterOpNumThreads(1);
            OrtEnvironment environment = OrtEnvironment.getEnvironment();
            long started = System.nanoTime();
            try (var session = environment.createSession(stream.readAllBytes(), options)) {
                double setupMs = millis(System.nanoTime() - started);
                float[] input = new float[3 * 112 * 112];
                int plane = 112 * 112;
                Arrays.fill(input, 0, plane, .25f);
                Arrays.fill(input, plane, plane * 2, .5f);
                Arrays.fill(input, plane * 2, plane * 3, .75f);
                long[] times = new long[100];
                try (var tensor = OnnxTensor.createTensor(environment, FloatBuffer.wrap(input),
                        new long[]{1, 3, 112, 112})) {
                    for (int i = 0; i < 110; i++) {
                        long start = System.nanoTime();
                        try (var result = session.run(Map.of("input", tensor))) {
                            long elapsed = System.nanoTime() - start;
                            float[][][][] value = (float[][][][]) result.get(0).getValue();
                            if (value[0][0][0][0] != .25f || value[0][1][0][0] != .5f ||
                                    value[0][2][0][0] != .75f) {
                                throw new IllegalStateException("runtime output mismatch");
                            }
                            if (i >= 10) times[i - 10] = elapsed;
                        }
                    }
                }
                Arrays.sort(times);
                report("INFERENCE_PASS runs=100 initMs=" + setupMs
                        + " p50Ms=" + millis(times[49]) + " p95Ms=" + millis(times[94]));
            }
            if (Arrays.asList(getAssets().list("")).contains("face_detection_yunet_2023mar.onnx")) {
                String detector = testCandidate(environment, options,
                        "face_detection_yunet_2023mar.onnx", "input", 640, 12, 0);
                String embedding = testCandidate(environment, options,
                        "face_recognition_sface_2021dec.onnx", "data", 112, 1, 128);
                if (Arrays.asList(getAssets().list("")).contains("anti-spoof-mn3.onnx")) {
                    String pad = testCandidate(environment, options,
                            "anti-spoof-mn3.onnx", "actual_input_1", 128, 1, 2);
                    report("PAD_SMOKE_PASS " + pad);
                }
                report("MODEL_SMOKE_PASS\nYuNet " + detector + "\nSFace " + embedding);
            }
        } catch (Exception | LinkageError failure) {
            report("INFERENCE_FAIL " + failure.getClass().getSimpleName());
        }
    }

    private String testCandidate(OrtEnvironment environment, OrtSession.SessionOptions options,
            String asset, String inputName, int size, int outputs, int dimensions) throws Exception {
        try (var stream = getAssets().open(asset)) {
            byte[] model = stream.readAllBytes();
            long start = System.nanoTime();
            try (var session = environment.createSession(model, options);
                 var input = OnnxTensor.createTensor(environment, FloatBuffer.allocate(3 * size * size),
                         new long[]{1, 3, size, size})) {
                double init = millis(System.nanoTime() - start);
                long[] durations = new long[30];
                for (int i = 0; i < 35; i++) {
                    long tick = System.nanoTime();
                    try (var result = session.run(Map.of(inputName, input))) {
                        long elapsed = System.nanoTime() - tick;
                        if (result.size() != outputs) throw new IllegalStateException("Unexpected output count");
                        for (int j = 0; j < outputs; j++) {
                            Object value = result.get(j).getValue();
                            if (dimensions > 0) {
                                float[][] vector = (float[][]) value;
                                if (vector.length != 1 || vector[0].length != dimensions) {
                                    throw new IllegalStateException("Unexpected vector dimensions");
                                }
                                checkFinite(vector[0]);
                            } else {
                                for (float[][] batch : (float[][][]) value) {
                                    for (float[] row : batch) checkFinite(row);
                                }
                            }
                        }
                        if (i >= 5) durations[i - 5] = elapsed;
                    }
                }
                Arrays.sort(durations);
                return "initMs=" + init + " p50Ms=" + millis(durations[14]) + " p95Ms=" + millis(durations[28]);
            }
        }
    }

    private static void checkFinite(float[] values) {
        for (float value : values) {
            if (!Float.isFinite(value)) throw new IllegalStateException("Nonfinite output");
        }
    }

    private static double millis(long nanos) { return nanos / 1_000_000.0; }

    private void report(String message) {
        Log.i(TAG, message);
        try (var report = openFileOutput("probe-results.txt", MODE_APPEND)) {
            report.write((message + "\n").getBytes(java.nio.charset.StandardCharsets.UTF_8));
        } catch (java.io.IOException failure) {
            Log.w(TAG, "Aggregate report unavailable");
        }
        runOnUiThread(() -> status.setText(message));
    }
}
