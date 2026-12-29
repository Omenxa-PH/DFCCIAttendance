"""Convert the pinned Faceplugin reference model and check synthetic parity."""

import argparse
import hashlib
import importlib.util
from pathlib import Path
import sys

import numpy as np
import tensorflow as tf
from ai_edge_litert.interpreter import Interpreter
from tensorflow.python.framework.convert_to_constants import convert_variables_to_constants_v2


REFERENCE_HASH = "efa8a54bd73ffcb15efc2287f387ab88ffdf5045cf345c07f0795f03c40adf23"
WEIGHTS_HASH = "3959f4d4979a1943f99bbb24fa77d07d2844abea2388524ba0d4bee887e121ca"


def sha256(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def load_reference(path, weights):
    if sha256(path) != REFERENCE_HASH or sha256(weights) != WEIGHTS_HASH:
        raise SystemExit("The supplied files do not match the pinned publisher artifacts.")
    spec = importlib.util.spec_from_file_location("faceplugin_reference", path)
    reference = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = reference
    spec.loader.exec_module(reference)
    return reference.LivenessDetector(str(weights))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path)
    parser.add_argument("weights", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    detector = load_reference(args.reference, args.weights)

    @tf.function(input_signature=[tf.TensorSpec((1, 224, 224, 3), tf.float32, name="rgb")])
    def predict(rgb):
        return detector.model(rgb, training=False)

    frozen = convert_variables_to_constants_v2(predict.get_concrete_function())
    converter = tf.lite.TFLiteConverter.from_concrete_functions([frozen])
    lite_model = converter.convert()

    interpreter = Interpreter(model_content=lite_model, num_threads=1)
    interpreter.allocate_tensors()
    (input_detail,) = interpreter.get_input_details()
    (output_detail,) = interpreter.get_output_details()
    assert input_detail["shape"].tolist() == [1, 224, 224, 3]
    assert output_detail["shape"].tolist() == [1, 1]
    assert input_detail["dtype"] == output_detail["dtype"] == np.float32

    rng = np.random.default_rng(1729)
    fixtures = [
        np.full((256, 192, 3), value, dtype=np.uint8) for value in (0, 64, 128, 192, 255)
    ]
    fixtures.extend(rng.integers(0, 256, (256, 192, 3), dtype=np.uint8) for _ in range(12))

    maximum_difference = 0.0
    for image in fixtures:
        batch = detector.preprocess(image)
        reference = detector.model(batch, training=False).numpy()
        interpreter.set_tensor(input_detail["index"], batch)
        interpreter.invoke()
        converted = interpreter.get_tensor(output_detail["index"])
        assert np.isfinite(reference).all() and np.isfinite(converted).all()
        np.testing.assert_allclose(converted, reference, atol=1e-5, rtol=1e-4)
        maximum_difference = max(maximum_difference, float(np.max(np.abs(converted - reference))))

    with args.output.open("xb") as stream:
        stream.write(lite_model)
    print(f"Synthetic fixtures passed: {len(fixtures)}")
    print(f"Maximum absolute score difference: {maximum_difference:.8g}")
    print(f"TFLite SHA-256: {sha256(args.output)}")


if __name__ == "__main__":
    main()
