import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_alert_dialog_method.dart';
import 'package:my_chat_app/Core/Functions/my_custom_navigation_method.dart';
import 'package:my_chat_app/Views/Auth/UI/my_custom_login_view.dart';
import 'package:my_chat_app/Views/Auth/Widgets/my_custom_setup_profile_view_body.dart';

class MyCustomSetupProfiLeView extends StatelessWidget {
  const MyCustomSetupProfiLeView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                if (!context.mounted) return;
                myCustomALertDiaLogMethod(
                  context,
                  desc: "SuccessfuLLy Sign Out.",
                  titLe: "Success",
                  type: DialogType.success,
                  btnOkOnPress: () {
                    myCustomNavigationMethod(
                      context,
                      const MyCustomLoginView(),
                    );
                  },
                );
              },
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        body: const MyCustomSetupProfiLeViewBody(),
      ),
    );
  }
}
