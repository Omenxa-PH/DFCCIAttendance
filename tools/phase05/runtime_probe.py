"""Run a synthetic tensor graph against the local ONNX Runtime CPU provider."""

import json
import resource
import statistics
import time

import numpy as np
import onnx
import onnxruntime as ort
from onnx import TensorProto, helper

graph = helper.make_graph(
    [helper.make_node("GlobalAveragePool", ["input"], ["output"])],
    "synthetic_tensor_probe",
    [helper.make_tensor_value_info("input", TensorProto.FLOAT, [1, 3, 112, 112])],
    [helper.make_tensor_value_info("output", TensorProto.FLOAT, [1, 3, 1, 1])],
)
model = helper.make_model(graph, opset_imports=[helper.make_opsetid("", 13)])
onnx.checker.check_model(model)
options = ort.SessionOptions()
options.intra_op_num_threads = 1
options.inter_op_num_threads = 1
start = time.perf_counter()
with_model = ort.InferenceSession(
    model.SerializeToString(), sess_options=options, providers=["CPUExecutionProvider"]
)
initialization_ms = (time.perf_counter() - start) * 1000
fixture = np.zeros((1, 3, 112, 112), dtype=np.float32)
fixture[:, 0] = 0.25
fixture[:, 1] = 0.5
fixture[:, 2] = 0.75
measurements = []
for iteration in range(110):
    start = time.perf_counter()
    result, = with_model.run(["output"], {"input": fixture})
    if iteration >= 10:
        measurements.append((time.perf_counter() - start) * 1000)
    np.testing.assert_allclose(result.reshape(3), [0.25, 0.5, 0.75])
try:
    with_model.run(["output"], {"input": fixture[:, :, :16, :16]})
except ort.capi.onnxruntime_pybind11_state.InvalidArgument:
    pass
else:
    raise AssertionError("Runtime accepted an incompatible input shape")

print(json.dumps({
    "onnx": onnx.__version__,
    "onnxruntime": ort.__version__,
    "provider": with_model.get_providers(),
    "session_initialization_ms": round(initialization_ms, 3),
    "warm_runs": len(measurements),
    "p50_ms": round(statistics.median(measurements), 4),
    "p95_ms": round(sorted(measurements)[94], 4),
    "process_peak_rss_native_units": resource.getrusage(resource.RUSAGE_SELF).ru_maxrss,
    "incompatible_shape_rejected": True,
}, indent=2))
