import ai.onnxruntime.OnnxTensor;
import ai.onnxruntime.OrtEnvironment;
import ai.onnxruntime.OrtSession;
import java.io.File;
import java.nio.FloatBuffer;
import java.util.Map;
import org.tensorflow.lite.Interpreter;

/** Synthetic-only Android runtime check. No camera or attendance access. */
public final class OpenModelSmoke {
    public static void main(String[] args) throws Exception {
        var directory = new File(args[0]);
        try (var options = new OrtSession.SessionOptions()) {
            options.setIntraOpNumThreads(1);
            options.setInterOpNumThreads(1);
            var environment = OrtEnvironment.getEnvironment();
            try (var session = environment.createSession(
                    new File(directory, "auraface.onnx").getPath(), options);
                 var tensor = OnnxTensor.createTensor(environment,
                         FloatBuffer.allocate(3 * 112 * 112), new long[]{1, 3, 112, 112});
                 var result = session.run(Map.of("data", tensor))) {
                var features = (float[][]) result.get(0).getValue();
                if (features.length != 1 || features[0].length != 512) {
                    throw new AssertionError("Unexpected recognition output shape");
                }
                for (float feature : features[0]) {
                    if (!Float.isFinite(feature)) throw new AssertionError("Non-finite feature");
                }
                System.out.println("AuraFace produced 512 finite features from a blank tensor.");
            }
        }

        try (var interpreter = new Interpreter(new File(directory, "liveness.tflite"),
                new Interpreter.Options().setNumThreads(1))) {
            var input = new float[1][224][224][3];
            var output = new float[1][1];
            interpreter.run(input, output);
            float score = output[0][0];
            if (!Float.isFinite(score) || score < 0 || score > 1) {
                throw new AssertionError("Invalid liveness output");
            }
            System.out.println("Faceplugin produced a finite blank-input score: " + score);
        }
    }
}
