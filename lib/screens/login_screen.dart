import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure = true;
  String? _error;

  void _login() {
    HapticFeedback.lightImpact();
    final input = _phoneCtrl.text.trim().toLowerCase();
    final pass  = _passCtrl.text;
    if (input.isEmpty || pass.isEmpty) {
      setState(() => _error = 'Please enter your phone/email and password.');
      return;
    }
    final state = context.read<AppState>();
    if (input == 'admin' || input == 'admin@parkease.in') {
      state.loginAdmin();
    } else if (input == 'owner' || input == 'rafi@parkease.in') {
      state.loginOwner();
    } else if (input == 'manager' || input == 'slot') {
      state.loginManager();
    } else {
      state.loginDriver();
    }
  }

  void _showCreateAccount() {
    final nameCtrl  = TextEditingController();
    final phoneCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl  = TextEditingController();
    final pass2Ctrl = TextEditingController();
    String? err;

    showAppSheet(context, child: StatefulBuilder(builder: (ctx, setS) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20,12,20,32),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width:40,height:4,decoration:BoxDecoration(color:AppColors.border,borderRadius:BorderRadius.circular(2)))),
          const SizedBox(height:16),
          const Text('Create account',style:TextStyle(fontSize:17,fontWeight:FontWeight.w700)),
          const SizedBox(height:4),
          const Text("Join ParkEase — it's free",style:TextStyle(fontSize:13,color:AppColors.text2)),
          const SizedBox(height:16),
          _field('Full name *',nameCtrl,hint:'Priya Nair'),
          _field('Phone number *',phoneCtrl,hint:'+91 94470 12345',type:TextInputType.phone),
          _field('Email',emailCtrl,hint:'priya@example.com',type:TextInputType.emailAddress),
          _field('Password *',passCtrl,hint:'Min 6 characters',obscure:true),
          _field('Confirm password *',pass2Ctrl,hint:'Re-enter password',obscure:true),
          if (err != null) ...[
            Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:AppColors.dangerLight,borderRadius:BorderRadius.circular(10)),
              child:Text(err!,style:const TextStyle(fontSize:13,color:AppColors.danger))),
            const SizedBox(height:10),
          ],
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty || phoneCtrl.text.trim().isEmpty || passCtrl.text.isEmpty) {
                setS(()=>err='Please fill in all required fields.'); return;
              }
              if (passCtrl.text.length < 6) { setS(()=>err='Password must be at least 6 characters.'); return; }
              if (passCtrl.text != pass2Ctrl.text) { setS(()=>err='Passwords do not match.'); return; }
              context.read<AppState>().createAccount(
                name:nameCtrl.text.trim(),phone:phoneCtrl.text.trim(),email:emailCtrl.text.trim());
              Navigator.pop(ctx);
              showAppToast(context,'Welcome to ParkEase, ${nameCtrl.text.split(' ').first}!');
            },
            child: const Text('Create account'),
          ),
          const SizedBox(height:8),
          OutlinedButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Back to sign in')),
        ]),
      );
    }));
  }

  Widget _field(String label, TextEditingController ctrl, {String? hint, bool obscure=false, TextInputType? type}) {
    return Padding(padding:const EdgeInsets.only(bottom:12), child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(label,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w500,color:AppColors.text2)),
      const SizedBox(height:5),
      TextField(controller:ctrl,obscureText:obscure,keyboardType:type,decoration:InputDecoration(hintText:hint)),
    ]));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: SingleChildScrollView(padding:const EdgeInsets.all(24), child:Column(
        crossAxisAlignment: CrossAxisAlignment.start, children:[
        const SizedBox(height:40),
        Row(children:[
          Container(width:48,height:48,decoration:BoxDecoration(color:AppColors.primary,borderRadius:BorderRadius.circular(12)),
            child:const Center(child:Text('P',style:TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.w800)))),
          const SizedBox(width:12),
          const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('ParkEase',style:TextStyle(fontSize:24,fontWeight:FontWeight.w800,color:AppColors.text1)),
            Text('Smart Parking',style:TextStyle(fontSize:13,color:AppColors.text2)),
          ]),
        ]),
        const SizedBox(height:48),
        const Text('Welcome back',style:TextStyle(fontSize:28,fontWeight:FontWeight.w800)),
        const SizedBox(height:6),
        const Text('Sign in to continue',style:TextStyle(fontSize:15,color:AppColors.text2)),
        const SizedBox(height:32),
        const Text('Phone / Email',style:TextStyle(fontSize:12,fontWeight:FontWeight.w500,color:AppColors.text2)),
        const SizedBox(height:5),
        TextField(controller:_phoneCtrl,keyboardType:TextInputType.emailAddress,
          decoration:const InputDecoration(hintText:'+91 9xxxx xxxxx or email')),
        const SizedBox(height:12),
        const Text('Password',style:TextStyle(fontSize:12,fontWeight:FontWeight.w500,color:AppColors.text2)),
        const SizedBox(height:5),
        TextField(
          controller:_passCtrl, obscureText:_obscure,
          decoration:InputDecoration(
            hintText:'Your password',
            suffixIcon:IconButton(
              icon:Icon(_obscure?Icons.visibility_off_outlined:Icons.visibility_outlined,color:AppColors.text2),
              onPressed:()=>setState(()=>_obscure=!_obscure),
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height:10),
          Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:AppColors.dangerLight,borderRadius:BorderRadius.circular(10)),
            child:Text(_error!,style:const TextStyle(fontSize:13,color:AppColors.danger))),
        ],
        const SizedBox(height:20),
        ElevatedButton(onPressed:_login,child:const Text('Sign in')),
        const SizedBox(height:12),
        OutlinedButton(onPressed:_showCreateAccount,child:const Text('Create account')),
        const SizedBox(height:24),
        // Demo hint box
        Container(
          padding:const EdgeInsets.all(14),
          decoration:BoxDecoration(color:AppColors.primaryLight,borderRadius:BorderRadius.circular(12),border:Border.all(color:AppColors.primary.withOpacity(0.3))),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            const Text('💡 Demo credentials',style:TextStyle(fontSize:12,fontWeight:FontWeight.w700,color:AppColors.primaryDark)),
            const SizedBox(height:8),
            _demoRow('Driver','+91 94470 12345 (any password)'),
            _demoRow('Admin','admin'),
            _demoRow('Lot Owner','owner'),
            _demoRow('Slot Manager','manager'),
          ]),
        ),
      ]))),
    );
  }

  Widget _demoRow(String role, String cred) => Padding(
    padding:const EdgeInsets.only(bottom:4),
    child:Row(children:[
      Container(width:80,child:Text(role,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w600,color:AppColors.primaryDark))),
      Expanded(child:Text(cred,style:const TextStyle(fontSize:11,color:AppColors.primary,fontFamily:'monospace'))),
    ]),
  );
}
