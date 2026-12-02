import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const green=Color(0xFF168568), ink=Color(0xFF1D1C1A), paper=Color(0xFFFAF9F6);
void main()=>runApp(const AgentXApp());

class AgentXApp extends StatefulWidget {
 const AgentXApp({super.key});
 static final theme=ValueNotifier<ThemeMode>(ThemeMode.system);
 @override State<AgentXApp> createState()=>_AgentXAppState();
}
class _AgentXAppState extends State<AgentXApp>{
 @override void initState(){super.initState();SharedPreferences.getInstance().then((p){AgentXApp.theme.value=p.getBool('dark')==true?ThemeMode.dark:ThemeMode.light;});}
 @override Widget build(BuildContext context)=>ValueListenableBuilder<ThemeMode>(valueListenable:AgentXApp.theme,builder:(context,mode,_)=>
  MaterialApp(debugShowCheckedModeBanner:false,title:'AGENTX',themeMode:mode,
   theme:ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(seedColor:green),scaffoldBackgroundColor:paper),
   darkTheme:ThemeData(useMaterial3:true,brightness:Brightness.dark,colorScheme:ColorScheme.fromSeed(seedColor:green,brightness:Brightness.dark)),
   home:const HomePage()));
}
Future<String> getApiKey()async{final p=await SharedPreferences.getInstance();return p.getString('api_key')??'';}
Future<void> saveApiKey(String v)async{final p=await SharedPreferences.getInstance();await p.setString('api_key',v.trim());}
Future<void> setDark(bool v)async{final p=await SharedPreferences.getInstance();await p.setBool('dark',v);AgentXApp.theme.value=v?ThemeMode.dark:ThemeMode.light;}

class HomePage extends StatefulWidget{const HomePage({super.key});@override State<HomePage> createState()=>_HomePageState();}
class _HomePageState extends State<HomePage>{
 String? apkName;
 Future<void> chooseApp()async{
  final r=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['apk']);
  if(r==null)return;
  setState(()=>apkName=r.files.single.name);
  if(!mounted)return;
  Navigator.push(context,MaterialPageRoute(builder:(_)=>ChatPage(appName:r.files.single.name)));
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('AGENTX',style:TextStyle(fontSize:24,fontWeight:FontWeight.w900)),actions:[
  IconButton(tooltip:'الوضع الليلي',onPressed:()async{final dark=AgentXApp.theme.value!=ThemeMode.dark;await setDark(dark);},icon:ValueListenableBuilder<ThemeMode>(valueListenable:AgentXApp.theme,builder:(_,m,__)=>Icon(m==ThemeMode.dark?Icons.light_mode:Icons.dark_mode))),
  IconButton(tooltip:'مفتاح API',onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ApiPage())),icon:const Icon(Icons.key))
 ]),body:SafeArea(child:Padding(padding:const EdgeInsets.all(22),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  const SizedBox(height:34),const Text('ماذا نطوّر اليوم؟',textAlign:TextAlign.right,style:TextStyle(fontSize:31,fontWeight:FontWeight.bold)),
  const SizedBox(height:10),const Text('اختر تطبيق APK من هاتفك، ثم تحدث مع المساعد لتحديد التعديلات المطلوبة.',textAlign:TextAlign.right,style:TextStyle(fontSize:16,color:Colors.grey)),
  const SizedBox(height:30),FilledButton.icon(onPressed:chooseApp,icon:const Icon(Icons.android,size:28),label:const Text('اختر تطبيقًا من الهاتف',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold)),style:FilledButton.styleFrom(backgroundColor:ink,foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(vertical:22),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(22)))),
  if(apkName!=null)Padding(padding:const EdgeInsets.only(top:12),child:Text('آخر تطبيق اخترته: $apkName',textAlign:TextAlign.right)),
  const SizedBox(height:18),OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ChatPage())),icon:const Icon(Icons.chat_bubble_outline),label:const Text('ابدأ محادثة بدون اختيار تطبيق'),style:OutlinedButton.styleFrom(padding:const EdgeInsets.all(17))),
  const Spacer(),const Text('أدخل مفتاح OpenAI API مرة واحدة فقط من زر المفتاح. لا تحتاج إلى رابط أو اسم نموذج.',textAlign:TextAlign.center,style:TextStyle(color:Colors.grey,height:1.6))
 ]))));
}

class ApiPage extends StatefulWidget{const ApiPage({super.key});@override State<ApiPage> createState()=>_ApiPageState();}
class _ApiPageState extends State<ApiPage>{
 final c=TextEditingController();bool hide=true,loading=true;
 @override void initState(){super.initState();getApiKey().then((v){if(mounted)setState((){c.text=v;loading=false;});});}
 @override void dispose(){c.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('مفتاح API')),body:loading?const Center(child:CircularProgressIndicator()):Padding(padding:const EdgeInsets.all(22),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  const Text('ضع مفتاح OpenAI API فقط',textAlign:TextAlign.right,style:TextStyle(fontSize:21,fontWeight:FontWeight.bold)),
  const SizedBox(height:8),const Text('يُحفظ المفتاح على هاتفك ويُستخدم للاتصال بـ OpenAI. يلزم مفتاح صالح ورصيد/خطة API فعالة.',textAlign:TextAlign.right,style:TextStyle(color:Colors.grey)),
  const SizedBox(height:22),TextField(controller:c,obscureText:hide,textDirection:TextDirection.ltr,decoration:InputDecoration(hintText:'sk-...',border:const OutlineInputBorder(),suffixIcon:IconButton(onPressed:()=>setState(()=>hide=!hide),icon:Icon(hide?Icons.visibility:Icons.visibility_off)))),
  const SizedBox(height:20),FilledButton(onPressed:()async{await saveApiKey(c.text);if(mounted){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم حفظ المفتاح')));Navigator.pop(context);}},child:const Text('حفظ المفتاح'))
 ])));
}

class Msg{final String text;final bool user;Msg(this.text,this.user);}
class ChatPage extends StatefulWidget{final String? appName;const ChatPage({super.key,this.appName});@override State<ChatPage> createState()=>_ChatPageState();}
class _ChatPageState extends State<ChatPage>{
 final input=TextEditingController(),scroll=ScrollController();final messages=<Msg>[];bool busy=false;
 String? selectedApk;
 Future<void> pickApk()async{
  final r=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['apk']);
  if(r==null)return;
  setState(()=>selectedApk=r.files.single.name);
 }
 @override void dispose(){input.dispose();scroll.dispose();super.dispose();}
 Future<void> send()async{
  final t=input.text.trim();if(t.isEmpty||busy)return;
  final key=await getApiKey();if(key.isEmpty){if(mounted)Navigator.push(context,MaterialPageRoute(builder:(_)=>const ApiPage()));return;}
  setState((){messages.add(Msg(t,true));input.clear();busy=true;});
  try{
   final list=<Map<String,String>>[
    {'role':'system','content':'أنت مساعد عربي متخصص في فهم تطبيقات Android ومساعدة المستخدم على تخطيط التعديلات وكتابة الكود. لا تدّع أنك عدّلت ملف APK فعلياً ما لم يتم ذلك فعلاً. ${(selectedApk??widget.appName)==null?'':'اسم ملف APK المختار: ${selectedApk??widget.appName}. ناقش التطبيق مع المستخدم دون الادعاء أنك فحصت محتوى الملف.'}'}
   ];
   list.addAll(messages.map((m)=>{'role':m.user?'user':'assistant','content':m.text}));
   final res=await http.post(Uri.parse('https://api.openai.com/v1/chat/completions'),headers:{'Content-Type':'application/json','Authorization':'Bearer $key'},body:jsonEncode({'model':'gpt-4o-mini','messages':list})).timeout(const Duration(seconds:90));
   if(res.statusCode<200||res.statusCode>=300){String e='HTTP ${res.statusCode}';try{e=jsonDecode(res.body)['error']['message']??e;}catch(_){}throw Exception(e);}
   final answer=jsonDecode(utf8.decode(res.bodyBytes))['choices'][0]['message']['content'].toString();
   if(mounted)setState(()=>messages.add(Msg(answer,false)));
  }catch(e){if(mounted)setState(()=>messages.add(Msg('تعذر الحصول على رد: ${e.toString().replaceFirst('Exception: ','')}',false)));}
  finally{if(mounted){setState(()=>busy=false);WidgetsBinding.instance.addPostFrameCallback((_){if(scroll.hasClients)scroll.animateTo(scroll.position.maxScrollExtent,duration:const Duration(milliseconds:250),curve:Curves.easeOut);});}}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Column(crossAxisAlignment:CrossAxisAlignment.end,children:[const Text('AGENTX',style:TextStyle(fontWeight:FontWeight.bold)),if((selectedApk??widget.appName)!=null)Text(selectedApk??widget.appName!,style:const TextStyle(fontSize:11,color:Colors.grey))]),actions:[IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ApiPage())),icon:const Icon(Icons.key))]),body:SafeArea(child:Column(children:[
  Expanded(child:messages.isEmpty?Center(child:Padding(padding:const EdgeInsets.all(24),child:Text((selectedApk??widget.appName)==null?'اكتب ما تريد وسأساعدك.':'تم اختيار ${selectedApk??widget.appName}. اكتب التعديلات التي تريدها.',textAlign:TextAlign.center,style:const TextStyle(fontSize:19)))):ListView.builder(controller:scroll,padding:const EdgeInsets.all(14),itemCount:messages.length+(busy?1:0),itemBuilder:(c,i){if(i==messages.length)return const Padding(padding:EdgeInsets.all(12),child:LinearProgressIndicator());final m=messages[i];return Align(alignment:m.user?Alignment.centerRight:Alignment.centerLeft,child:Container(margin:const EdgeInsets.symmetric(vertical:6),padding:const EdgeInsets.all(14),constraints:BoxConstraints(maxWidth:MediaQuery.of(context).size.width*.88),decoration:BoxDecoration(color:m.user?Theme.of(context).colorScheme.primaryContainer:Theme.of(context).colorScheme.surfaceContainerHighest,borderRadius:BorderRadius.circular(18)),child:SelectableText(m.text,textDirection:TextDirection.rtl,style:const TextStyle(height:1.5))));})),
  Padding(padding:const EdgeInsets.all(12),child:Column(mainAxisSize:MainAxisSize.min,children:[
  if((selectedApk??widget.appName)!=null)Container(width:double.infinity,padding:const EdgeInsets.symmetric(horizontal:12,vertical:8),margin:const EdgeInsets.only(bottom:8),decoration:BoxDecoration(color:Theme.of(context).colorScheme.secondaryContainer,borderRadius:BorderRadius.circular(12)),child:Row(children:[const Icon(Icons.android),const SizedBox(width:8),Expanded(child:Text(selectedApk??widget.appName!,maxLines:1,overflow:TextOverflow.ellipsis)),IconButton(onPressed:()=>setState(()=>selectedApk=null),icon:const Icon(Icons.close))])),
  Row(crossAxisAlignment:CrossAxisAlignment.end,children:[IconButton(onPressed:busy?null:send,icon:const Icon(Icons.arrow_upward),style:IconButton.styleFrom(backgroundColor:green,foregroundColor:Colors.white)),IconButton(tooltip:'اختيار ملف APK',onPressed:busy?null:pickApk,icon:const Icon(Icons.attach_file)),const SizedBox(width:4),Expanded(child:TextField(controller:input,minLines:1,maxLines:5,textDirection:TextDirection.rtl,onSubmitted:(_)=>send(),decoration:InputDecoration(hintText:'اكتب ما تريده...',filled:true,border:OutlineInputBorder(borderRadius:BorderRadius.circular(20),borderSide:BorderSide.none))))])
 ]))
 ])));
}
