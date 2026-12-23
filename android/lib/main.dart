import 'dart:convert';
import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as onnx;
import 'package:webview_flutter/webview_flutter.dart';

Future<void> main() async {
 WidgetsFlutterBinding.ensureInitialized();
 runApp(const MaterialApp(home: Scaffold(body: Center(child: CircularProgressIndicator()))));
 try {
 onnx.initBindings();
 final dir=await getApplicationSupportDirectory();
 final model=File('${dir.path}/voice.onnx');
 if(!await model.exists()){
 final tmp=File('${model.path}.partial');
 await tmp.writeAsBytes((await rootBundle.load('assets/voice.onnx')).buffer.asUint8List(),flush:true);
 await tmp.rename(model.path);
 }
 final net=onnx.SpeakerEmbeddingExtractor(config:onnx.SpeakerEmbeddingExtractorConfig(model:model.path,numThreads:2,debug:false));
 final server=await HttpServer.bind(InternetAddress.loopbackIPv4,0);
 final origin='http://127.0.0.1:${server.port}';
 server.listen((req) async {
 final name=req.uri.pathSegments.join('/');
 if(!['mobile.html','pdf.min.js','pdf.worker.min.js'].contains(name)){
 req.response.statusCode=404;
 }else{
 req.response.headers.contentType=ContentType.parse(name.endsWith('.js')?'application/javascript':'text/html; charset=utf-8');
 req.response.add((await rootBundle.load('assets/$name')).buffer.asUint8List());
 }
 await req.response.close();
 });
 final web=WebViewController(onPermissionRequest:(r) async {
 if(r.types.length==1&&r.types.contains(WebViewPermissionResourceType.microphone)&&(await Permission.microphone.request()).isGranted){await r.grant();}else{await r.deny();}
 });
 await web.setJavaScriptMode(JavaScriptMode.unrestricted);
 final android=web.platform as AndroidWebViewController;
 await android.setOnShowFileSelector((params) async {
   try {
     if(await web.currentUrl()!='$origin/mobile.html') return <String>[];
     const documents=XTypeGroup(label:'Résumé',extensions:['pdf','docx','txt'],
       mimeTypes:['application/pdf','application/vnd.openxmlformats-officedocument.wordprocessingml.document','text/plain']);
     final selected=await openFile(acceptedTypeGroups:const [documents]);
     if(selected==null) return <String>[];
     if(!RegExp(r'\.(pdf|docx|txt)(NavigationDelegate(onNavigationRequest:(r)=>r.url=='$origin/mobile.html'?NavigationDecision.navigate:NavigationDecision.prevent));
 await web.addJavaScriptChannel('Voice',onMessageReceived:(msg) async {
 final data=jsonDecode(msg.message);
 final id=data[0] as int;
 List<double> vector=[];
 final stream=net.createStream();
 try{
 final pcm=base64Decode(data[1] as String);
 final samples=Int16List.view(pcm.buffer,pcm.offsetInBytes+44,(pcm.length-44)~/2);
 stream.acceptWaveform(samples:Float32List.fromList(samples.map((x)=>x/32768.0).toList()),sampleRate:16000);
 stream.inputFinished();
 if(net.isReady(stream)){vector=net.compute(stream).toList();}
 }catch(_){vector=[];}finally{stream.free();}
 await web.runJavaScript('window.voiceDone($id,${jsonEncode(vector)})');
 });
 runApp(MaterialApp(home:Scaffold(body:SafeArea(child:WebViewWidget(controller:web)))));
 await web.loadRequest(Uri.parse('$origin/mobile.html'));
 }catch(_){runApp(const MaterialApp(home:Scaffold(body:Center(child:Text('Could not load the local voice model.')))));}
}
,caseSensitive:false).hasMatch(selected.name) ||
         await selected.length()>5*1024*1024){
       await web.runJavaScript("document.getElementById('cvState').textContent='Choose a PDF, DOCX or TXT up to 5 MB.'");
       return <String>[];
     }
     return [Uri.file(selected.path).toString()];
   } catch (_) {
     await web.runJavaScript("document.getElementById('cvState').textContent='Could not open file. Save it to Downloads and retry.'");
     return <String>[];
   }
 });
 await web.setNavigationDelegate(NavigationDelegate(onNavigationRequest:(r)=>r.url=='$origin/mobile.html'?NavigationDecision.navigate:NavigationDecision.prevent));
 await web.addJavaScriptChannel('Voice',onMessageReceived:(msg) async {
 final data=jsonDecode(msg.message);
 final id=data[0] as int;
 List<double> vector=[];
 final stream=net.createStream();
 try{
 final pcm=base64Decode(data[1] as String);
 final samples=Int16List.view(pcm.buffer,pcm.offsetInBytes+44,(pcm.length-44)~/2);
 stream.acceptWaveform(samples:Float32List.fromList(samples.map((x)=>x/32768.0).toList()),sampleRate:16000);
 stream.inputFinished();
 if(net.isReady(stream)){vector=net.compute(stream).toList();}
 }catch(_){vector=[];}finally{stream.free();}
 await web.runJavaScript('window.voiceDone($id,${jsonEncode(vector)})');
 });
 runApp(MaterialApp(home:Scaffold(body:SafeArea(child:WebViewWidget(controller:web)))));
 await web.loadRequest(Uri.parse('$origin/mobile.html'));
 }catch(_){runApp(const MaterialApp(home:Scaffold(body:Center(child:Text('Could not load the local voice model.')))));}
}
