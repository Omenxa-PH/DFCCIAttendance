#!/bin/bash
set -euo pipefail
sources="$(cd "$(dirname "$0")" && pwd)"
out="$1"
python="$2"
sdk="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
tools="$sdk/build-tools/36.0.0"
android_jar="$sdk/platforms/android-36/android.jar"
ort_url=https://repo.maven.apache.org/maven2/com/microsoft/onnxruntime/onnxruntime-android/1.32.0/onnxruntime-android-1.32.0.aar
mkdir -p "$out"/{assets,classes,native,apk/lib/arm64-v8a,dex}
cd "$out"
curl -fsSL "$ort_url" -o runtime.aar
curl -fsSL "$ort_url.sha1" -o runtime.sha1
test "$(shasum runtime.aar | cut -d ' ' -f 1)" = "$(awk '{print $1}' runtime.sha1)"
unzip -q runtime.aar 'classes.jar' 'jni/arm64-v8a/*' -d native
cp native/jni/arm64-v8a/*.so apk/lib/arm64-v8a/
"$python" - <<'PY'
import onnx
from onnx import TensorProto, helper
graph = helper.make_graph(
    [helper.make_node("GlobalAveragePool", ["input"], ["output"])],
    "synthetic_tensor_probe",
    [helper.make_tensor_value_info("input", TensorProto.FLOAT, [1, 3, 112, 112])],
    [helper.make_tensor_value_info("output", TensorProto.FLOAT, [1, 3, 1, 1])],
)
model = helper.make_model(graph, opset_imports=[helper.make_opsetid("", 13)])
onnx.checker.check_model(model)
onnx.save(model, "assets/synthetic.onnx")
PY
if [ "$#" -ge 3 ]; then
    models="$3"
    for item in face_detection_yunet_2023mar.onnx face_recognition_sface_2021dec.onnx face_detection_yunet.LICENSE face_recognition_sface.LICENSE; do
        cp "$models/$item" assets/
    done
    test "$(shasum -a 256 assets/face_detection_yunet_2023mar.onnx | cut -d ' ' -f 1)" = 8f2383e4dd3cfbb4553ea8718107fc0423210dc964f9f4280604804ed2552fa4
    test "$(shasum -a 256 assets/face_recognition_sface_2021dec.onnx | cut -d ' ' -f 1)" = 0ba9fbfa01b5270c96627c4ef784da859931e02f04419c829e83484087c34e79
    if [ -f "$models/anti-spoof-mn3.onnx" ]; then
        cp "$models/anti-spoof-mn3.onnx" "$models/anti-spoof-mn3.LICENSE" assets/
        test "$(shasum -a 256 assets/anti-spoof-mn3.onnx | cut -d ' ' -f 1)" = c4c99af04603b62d7e44f6f4daeb33e0daeccc696008c0b1d62f6f5cebbb3262
    fi
fi
javac --release 17 -cp "$android_jar:native/classes.jar" -d classes "$sources/"*.java
jar -cf probe.jar -C classes .
"$tools/d8" --min-api 33 --lib "$android_jar" --output dex probe.jar native/classes.jar
"$tools/aapt" package -f -M "$sources/AndroidManifest.xml" -I "$android_jar" -A assets -F probe-raw.apk
cp dex/classes*.dex apk/
(cd apk && zip -q -r ../probe-raw.apk .)
"$tools/zipalign" -f -P 16 4 probe-raw.apk probe-aligned.apk
"$tools/apksigner" sign --ks "$HOME/.android/debug.keystore" --ks-pass pass:android --out oneflock-phase05-android-probe.apk probe-aligned.apk
"$tools/apksigner" verify oneflock-phase05-android-probe.apk
"$tools/aapt" dump permissions oneflock-phase05-android-probe.apk
shasum -a 256 runtime.aar assets/synthetic.onnx oneflock-phase05-android-probe.apk
