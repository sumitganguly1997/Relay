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
flutter pub add sherpa_onnx webview_flutter permission_handler path_provider file_selector webview_flutter_android
python3 - <<'PY'
from pathlib import Path
g=Path('android/app/build.gradle.kts')
g.write_text(g.read_text().replace('flutter.compileSdkVersion','37').replace('defaultConfig {','defaultConfig {\n        applicationIdSuffix = ".documents"'))
p=Path('pubspec.yaml')
p.write_text(p.read_text().replace('\nflutter:\n','\nflutter:\n  assets:\n    - assets/\n',1))
p=Path('android/app/src/main/AndroidManifest.xml')
p.write_text(p.read_text().replace('android:label="relay_phone"', 'android:label="Relay Documents"').replace('<application','<uses-permission android:name="android.permission.INTERNET"/>\n<uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS"/>\n<uses-permission android:name="android.permission.RECORD_AUDIO"/>\n<application android:usesCleartextTraffic="true"'))
page=Path('assets/mobile.html')
s=page.read_text()
start=s.index(' const mic=await navigator.mediaDevices.getUserMedia')
stop=s.index(' if(id!==session)',start)
s=s[:start]+""" let mic
 for(let attempt=0;attempt<3;attempt++){
 if(id!==session)return
 try{
 mic=await navigator.mediaDevices.getUserMedia({audio:attempt===0?{channelCount:1,echoCancellation:false,noiseSuppression:true}:true,video:false})
 break
 }catch(err){
 if(err.name==='NotAllowedError')throw Error('Allow microphone access for Relay in Android Settings and enable the system mic switch.')
 if(attempt===2)throw Error('Android could not open the microphone ('+err.name+'). Close other audio apps, disconnect Bluetooth and retry.')
 await new Promise(resolve=>setTimeout(resolve,attempt===0?500:1200))
 }
 }
"""+s[stop:]
page.write_text(s)
PY
flutter build apk --debug --target-platform android-arm64
cp build/app/outputs/flutter-apk/app-debug.apk ../Relay-debug.apk
