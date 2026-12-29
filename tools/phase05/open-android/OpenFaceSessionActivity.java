package com.omnexa.oneflock.phase05android;

import ai.onnxruntime.OnnxTensor;
import ai.onnxruntime.OrtEnvironment;
import ai.onnxruntime.OrtSession;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Paint;
import java.io.FileInputStream;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.channels.FileChannel;
import java.util.Arrays;
import java.util.Map;
import org.tensorflow.lite.Interpreter;

public final class OpenFaceSessionActivity extends FaceSessionActivity {
    @Override protected boolean measuresScores() { return true; }

    private ByteBuffer model(String asset) throws Exception {
        try (var descriptor = getAssets().openFd(asset);
             var stream = new FileInputStream(descriptor.getFileDescriptor())) {
            return stream.getChannel().map(FileChannel.MapMode.READ_ONLY,
                    descriptor.getStartOffset(), descriptor.getLength());
        }
    }

    @Override protected FaceMath.Result measure(Bitmap frame, boolean comparison) throws Exception {
        try (var options = new OrtSession.SessionOptions()) {
            options.setIntraOpNumThreads(1);
            options.setInterOpNumThreads(1);
            var input = FaceMath.letterbox(frame);
            try {
                var face = FaceMath.locate(getAssets(), options, input);
                var aligned = Bitmap.createBitmap(112, 112, Bitmap.Config.ARGB_8888);
                try {
                    new Canvas(aligned).drawBitmap(input, FaceMath.alignment(face.landmarks()),
                            new Paint(Paint.FILTER_BITMAP_FLAG));
                    float score = comparison ? spoofScore(frame) : Float.NaN;
                    return new FaceMath.Result(embedding(aligned, options), comparison, score);
                } finally {
                    Arrays.fill(face.landmarks(), 0);
                    FaceMath.erase(aligned);
                }
            } finally {
                FaceMath.erase(input);
            }
        }
    }

    private float[] embedding(Bitmap aligned, OrtSession.SessionOptions options) throws Exception {
        int size = 112, plane = size * size;
        int[] pixels = new int[plane];
        var input = ByteBuffer.allocateDirect(3 * plane * Float.BYTES)
                .order(ByteOrder.nativeOrder()).asFloatBuffer();
        try {
            aligned.getPixels(pixels, 0, size, 0, 0, size, size);
            for (int shift : new int[]{16, 8, 0}) {
                for (int pixel : pixels) input.put((((pixel >> shift) & 255) - 127.5f) / 127.5f);
            }
            input.rewind();
            var runtime = OrtEnvironment.getEnvironment();
            try (var session = runtime.createSession(model("auraface.onnx"), options);
                 var tensor = OnnxTensor.createTensor(runtime, input, new long[]{1, 3, size, size});
                 var result = session.run(Map.of("data", tensor))) {
                var vector = ((float[][]) result.get(0).getValue())[0];
                try {
                    if (vector.length != 512) throw new FaceMath.Retry("Unexpected feature size.");
                    double squared = 0;
                    for (float value : vector) squared += (double) value * value;
                    if (!Double.isFinite(squared) || squared < 1e-12) {
                        throw new FaceMath.Retry("The frame did not produce a usable feature.");
                    }
                    var normalized = new float[vector.length];
                    for (int i = 0; i < vector.length; i++) {
                        normalized[i] = (float) (vector[i] / Math.sqrt(squared));
                    }
                    return normalized;
                } finally {
                    Arrays.fill(vector, 0);
                }
            }
        } finally {
            Arrays.fill(pixels, 0);
            input.clear();
            while (input.hasRemaining()) input.put(0f);
        }
    }

    private float spoofScore(Bitmap frame) throws Exception {
        int size = FacepluginInput.EDGE;
        int width = frame.getWidth();
        int height = frame.getHeight();
        int[] pixels = new int[width * height];
        var input = ByteBuffer.allocateDirect(size * size * 3 * Float.BYTES)
                .order(ByteOrder.nativeOrder());
        try {
            frame.getPixels(pixels, 0, width, 0, 0, width, height);
            FacepluginInput.write(pixels, width, height, input);
            input.rewind();
            try (var interpreter = new Interpreter(model("liveness.tflite"),
                    new Interpreter.Options().setNumThreads(1))) {
                var output = new float[1][1];
                interpreter.run(input, output);
                float score = output[0][0];
                if (!Float.isFinite(score) || score < 0 || score > 1) {
                    throw new FaceMath.Retry("Liveness scoring was unavailable.");
                }
                return score;
            }
        } finally {
            Arrays.fill(pixels, 0);
            input.clear();
            while (input.hasRemaining()) input.put((byte) 0);
        }
    }
}
