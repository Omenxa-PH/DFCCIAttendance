package com.omnexa.oneflock.phase05android;

import ai.onnxruntime.*;
import android.content.res.AssetManager;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.Rect;
import android.graphics.RectF;
import java.nio.FloatBuffer;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Comparator;
import java.util.Map;

final class FaceMath {
    private static final int EDGE = 640;
    private static final float[] ALIGNED = {
        38.2946f, 51.6963f, 73.5318f, 51.5014f, 56.0252f, 71.7366f,
        41.5493f, 92.3655f, 70.7299f, 92.2041f
    };

    record Face(RectF bounds, float[] landmarks, float score) {}
    record Result(float[] vector, boolean padOutputFinite, float spoofScore) {
        Result(float[] vector, boolean padOutputFinite) {
            this(vector, padOutputFinite, Float.NaN);
        }
    }
    static final class Retry extends Exception {
        Retry(String message) { super(message); }
    }

    private static OrtSession load(AssetManager assets, String name, OrtSession.SessionOptions options)
            throws Exception {
        try (var stream = assets.open(name)) {
            return OrtEnvironment.getEnvironment().createSession(stream.readAllBytes(), options);
        }
    }

    static Result run(AssetManager assets, Bitmap frame, boolean evaluatePad) throws Exception {
        try (var options = new OrtSession.SessionOptions()) {
            options.setInterOpNumThreads(1);
            options.setIntraOpNumThreads(1);
            Bitmap input = letterbox(frame);
            try {
                Face face = locate(assets, options, input);
                Bitmap aligned = Bitmap.createBitmap(112, 112, Bitmap.Config.ARGB_8888);
                boolean padFinite = false;
                try {
                    new Canvas(aligned).drawBitmap(input, alignment(face.landmarks()),
                            new Paint(Paint.FILTER_BITMAP_FLAG));
                    if (evaluatePad) {
                        Bitmap crop = Bitmap.createBitmap(128, 128, Bitmap.Config.ARGB_8888);
                        try {
                            Rect bounds = new Rect();
                            face.bounds().roundOut(bounds);
                            new Canvas(crop).drawBitmap(input, bounds, new Rect(0, 0, 128, 128),
                                    new Paint(Paint.FILTER_BITMAP_FLAG));
                            try (var pad = load(assets, "anti-spoof-mn3.onnx", options);
                                 var tensor = tensor(crop, false, true);
                                 var result = pad.run(Map.of("actual_input_1", tensor))) {
                                float[] output = ((float[][]) result.get(0).getValue())[0];
                                try {
                                    padFinite = output.length == 2 && Float.isFinite(output[0])
                                            && Float.isFinite(output[1]);
                                } finally {
                                    Arrays.fill(output, 0);
                                }
                            }
                        } finally {
                            erase(crop);
                        }
                    }
                    try (var model = load(assets, "face_recognition_sface_2021dec.onnx", options);
                         var tensor = tensor(aligned, false, false);
                         var result = model.run(Map.of("data", tensor))) {
                        float[] vector = ((float[][]) result.get(0).getValue())[0];
                        try {
                            if (vector.length != 128) throw new Retry("Unexpected feature size.");
                            double sum = 0;
                            for (float value : vector) sum += (double) value * value;
                            if (!Double.isFinite(sum) || sum < 1e-12) {
                                throw new Retry("The frame did not produce a usable feature.");
                            }
                            float[] normalized = new float[128];
                            for (int i = 0; i < 128; i++) normalized[i] = (float) (vector[i] / Math.sqrt(sum));
                            return new Result(normalized, padFinite);
                        } finally {
                            Arrays.fill(vector, 0);
                        }
                    }
                } finally {
                    Arrays.fill(face.landmarks(), 0);
                    erase(aligned);
                }
            } finally {
                erase(input);
            }
        }
    }

    static Bitmap letterbox(Bitmap frame) {
        Bitmap result = Bitmap.createBitmap(EDGE, EDGE, Bitmap.Config.ARGB_8888);
        float scale = Math.min((float) EDGE / frame.getWidth(), (float) EDGE / frame.getHeight());
        float width = frame.getWidth() * scale;
        float height = frame.getHeight() * scale;
        RectF box = new RectF((EDGE - width) / 2, (EDGE - height) / 2,
                (EDGE + width) / 2, (EDGE + height) / 2);
        new Canvas(result).drawBitmap(frame, null, box, new Paint(Paint.FILTER_BITMAP_FLAG));
        return result;
    }

    // The tensor owns its native copy. Clear the Java array as soon as it is created.
    private static OnnxTensor tensor(Bitmap image, boolean bgr, boolean pad) throws Exception {
        int size = image.getWidth(), plane = size * size;
        int[] pixels = new int[plane];
        float[] values = new float[3 * plane];
        float[] mean = {151.2405f, 119.5950f, 107.8395f};
        float[] scale = {63.0105f, 56.4570f, 55.0035f};
        try {
            image.getPixels(pixels, 0, size, 0, 0, size, size);
            for (int c = 0; c < 3; c++) {
                int shift = 8 * (bgr ? c : 2 - c);
                for (int i = 0; i < plane; i++) {
                    int sample = (pixels[i] >> shift) & 255;
                    values[c * plane + i] = pad ? (sample - mean[c]) / scale[c] : sample;
                }
            }
            return OnnxTensor.createTensor(OrtEnvironment.getEnvironment(), FloatBuffer.wrap(values),
                    new long[]{1, 3, size, size});
        } finally {
            Arrays.fill(pixels, 0);
            Arrays.fill(values, 0);
        }
    }

    static Face locate(AssetManager assets, OrtSession.SessionOptions options, Bitmap input)
            throws Exception {
        ArrayList<Face> proposals = new ArrayList<>();
        try {
            try (var detector = load(assets, "face_detection_yunet_2023mar.onnx", options);
                 var frame = tensor(input, true, false);
                 var output = detector.run(Map.of("input", frame))) {
                for (int stride : new int[]{8, 16, 32}) {
                    int grid = EDGE / stride;
                    float[][] cls = rows(output, "cls_", stride);
                    float[][] obj = rows(output, "obj_", stride);
                    float[][] boxes = rows(output, "bbox_", stride);
                    float[][] kps = rows(output, "kps_", stride);
                    try {
                        for (int at = 0; at < grid * grid; at++) {
                            float score = (float) Math.sqrt(clamp(cls[at][0]) * clamp(obj[at][0]));
                            if (!(score >= .80f)) continue;
                            int x = at % grid, y = at / grid;
                            float cx = (x + boxes[at][0]) * stride;
                            float cy = (y + boxes[at][1]) * stride;
                            float w = (float) Math.exp(boxes[at][2]) * stride;
                            float h = (float) Math.exp(boxes[at][3]) * stride;
                            if (!Float.isFinite(cx + cy + w + h) || w <= 0 || h <= 0) continue;
                            RectF box = new RectF(cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2);
                            float[] points = new float[10];
                            for (int k = 0; k < 5; k++) {
                                points[2*k] = (x + kps[at][2*k]) * stride;
                                points[2*k+1] = (y + kps[at][2*k+1]) * stride;
                            }
                            proposals.add(new Face(box, points, score));
                        }
                    } finally {
                        for (float[][] group : new float[][][]{cls,obj,boxes,kps}) {
                            for (float[] row : group) Arrays.fill(row, 0);
                        }
                    }
                }
            }
            proposals.sort(Comparator.comparing(Face::score).reversed());
            if (proposals.isEmpty()) throw new Retry("No clear face. Use even light and look toward the camera.");
            Face best = proposals.get(0);
            for (int i = 1; i < proposals.size(); i++) {
                if (overlap(best.bounds(), proposals.get(i).bounds()) < .30f) {
                    throw new Retry("More than one face detected. Test alone.");
                }
            }
            RectF box = best.bounds();
            if (box.width() < 80 || box.height() < 80 || box.left < 0 || box.top < 0 ||
                    box.right >= EDGE || box.bottom >= EDGE) {
                throw new Retry("Center your whole face closer to the camera.");
            }
            return new Face(new RectF(box), best.landmarks().clone(), best.score());
        } finally {
            for (Face item : proposals) Arrays.fill(item.landmarks(), 0);
        }
    }

    private static float[][] rows(OrtSession.Result result, String prefix, int stride) throws Exception {
        return ((float[][][]) result.get(prefix + stride).orElseThrow().getValue())[0];
    }

    private static float clamp(float value) { return Math.max(0, Math.min(1, value)); }

    private static float overlap(RectF a, RectF b) {
        float shared = Math.max(0, Math.min(a.right, b.right) - Math.max(a.left, b.left))
                * Math.max(0, Math.min(a.bottom, b.bottom) - Math.max(a.top, b.top));
        return shared / (a.width() * a.height() + b.width() * b.height() - shared);
    }

    static Matrix alignment(float[] source) throws Retry {
        double sx = 0, sy = 0, dx = 0, dy = 0;
        for (int i = 0; i < 5; i++) {
            sx += source[2*i] / 5.0;
            sy += source[2*i+1] / 5.0;
            dx += ALIGNED[2*i] / 5.0;
            dy += ALIGNED[2*i+1] / 5.0;
        }
        double sum = 0, a = 0, b = 0;
        for (int i = 0; i < 5; i++) {
            double x = source[2*i] - sx, y = source[2*i+1] - sy;
            double u = ALIGNED[2*i] - dx, v = ALIGNED[2*i+1] - dy;
            sum += x*x + y*y;
            a += x*u + y*v;
            b += x*v - y*u;
        }
        if (!Double.isFinite(sum) || sum < 1) throw new Retry("Face alignment was unavailable.");
        a /= sum;
        b /= sum;
        Matrix matrix = new Matrix();
        matrix.setValues(new float[]{(float)a, (float)-b, (float)(dx-a*sx+b*sy),
                (float)b, (float)a, (float)(dy-b*sx-a*sy), 0, 0, 1});
        return matrix;
    }

    static void erase(Bitmap bitmap) {
        if (bitmap.isMutable()) bitmap.eraseColor(0);
        bitmap.recycle();
    }
}
