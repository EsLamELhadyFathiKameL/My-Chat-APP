import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_chat_app/Core/Functions/my_custom_get_token_method.dart';
import 'package:my_chat_app/Core/Functions/my_custom_request_permissions_method.dart';
import 'package:my_chat_app/Provider/my_custom_provider_app.dart';
import 'package:my_chat_app/Views/Auth/UI/my_custom_login_view.dart';
import 'package:my_chat_app/Views/Auth/UI/my_custom_setup_profile_view.dart';
import 'package:my_chat_app/Views/Home/UI/my_custom_home_view.dart';
import 'package:my_chat_app/firebase_options.dart';
import 'package:my_chat_app/my_custom_sensitive_data.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  await Supabase.initialize(url: kProjectUrL, anonKey: kAnonKey);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  myCustomGetTokenMethod();
  myCustomRequestPermissionsMethod();
  runApp(const MyChatAPP());
}

class MyChatAPP extends StatelessWidget {
  const MyChatAPP({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => MyCustomProviderAPP(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          textTheme: GoogleFonts.lumanosimoTextTheme().apply(
            bodyColor: Colors.white,
            displayColor: Colors.white,
          ),
          brightness: Brightness.dark,
        ),
        home:
            FirebaseAuth.instance.currentUser == null
                ? const MyCustomLoginView()
                : FirebaseAuth.instance.currentUser!.displayName == "" ||
                    FirebaseAuth.instance.currentUser!.displayName == null
                ? const MyCustomSetupProfiLeView()
                : const MyCustomHomeView(),
      ),
    );
  }
}
