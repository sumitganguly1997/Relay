#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
mkdir -p generated
flutter create --no-pub --platforms=android --org dev.relay --project-name relay_phone generated
curl -fL --retry 3 https://github.com/k2-fsa/sherpa-onnx/releases/download/speaker-recongition-models/3dspeaker_speech_eres2net_large_sv_zh-cn_3dspeaker_16k.onnx -o assets/voice.onnx
cp ../pdf*.js ../PDFJS-LICENSE.txt assets/
cp -R assets generated/
cp lib/main.dart generated/lib/
cd generated
flutter pub add sherpa_onnx webview_flutter permission_handler path_provider
python3 - <<'PY'
from pathlib import Path
g=Path('android/app/build.gradle.kts')
g.write_text(g.read_text().replace('flutter.compileSdkVersion','37'))
p=Path('pubspec.yaml')
p.write_text(p.read_text().replace('\nflutter:\n','\nflutter:\n  assets:\n    - assets/\n',1))
p=Path('android/app/src/main/AndroidManifest.xml')
p.write_text(p.read_text().replace('<application','<uses-permission android:name="android.permission.INTERNET"/>\n<uses-permission android:name="android.permission.RECORD_AUDIO"/>\n<application android:usesCleartextTraffic="true"'))
PY
flutter build apk --debug --target-platform android-arm64
cp build/app/outputs/flutter-apk/app-debug.apk ../Relay-debug.apk
