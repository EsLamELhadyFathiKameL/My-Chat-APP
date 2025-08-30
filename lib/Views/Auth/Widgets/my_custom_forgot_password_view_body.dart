import 'dart:developer';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:my_chat_app/Core/Functions/my_custom_alert_dialog_method.dart';
import 'package:my_chat_app/Core/Functions/my_custom_navigation_method.dart';
import 'package:my_chat_app/Views/Auth/UI/my_custom_login_view.dart';
import 'package:my_chat_app/Views/Auth/Widgets/my_custom_elevated_button.dart';
import 'package:my_chat_app/Views/Auth/Widgets/my_custom_text_field.dart';

class MyCustomForgotPasswordViewBody extends StatefulWidget {
  const MyCustomForgotPasswordViewBody({super.key});

  @override
  State<MyCustomForgotPasswordViewBody> createState() =>
      _MyCustomLoginViewBodyState();
}

class _MyCustomLoginViewBodyState
    extends State<MyCustomForgotPasswordViewBody> {
  final TextEditingController emaiLControLLer = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool inAsyncCaLL = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 25),
      child: ModalProgressHUD(
        inAsyncCall: inAsyncCaLL,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: SvgPicture.asset(
                    "Images/n_logo.svg",
                    height: 150,
                    width: 150,
                    colorFilter: const ColorFilter.mode(
                      Colors.teal,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "WeLcome,",
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text(
                  "PLease, Enter Your EmaiL",
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 20),
                MyCustomTextFieLd(
                  labeLText: "EmaiL",
                  hintText: "Enter Your EmaiL",
                  prefixIcon: const Icon(Icons.email),
                  controLLer: emaiLControLLer,
                ),
                const SizedBox(height: 40),
                MyCustomELevatedButton(
                  text: "Send EmaiL",
                  textSize: 20,
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      setState(() {
                        inAsyncCaLL = true;
                      });
                      try {
                        await myCustomPasswordResetMethod();
                        if (!context.mounted) return;
                        myCustomALertDiaLogMethod(
                          context,
                          desc: "EmaiL Sent SuccessfuLLy.",
                          titLe: "Success",
                          type: DialogType.success,
                          btnOkOnPress: () {
                            myCustomNavigationMethod(
                              context,
                              const MyCustomLoginView(),
                            );
                          },
                        );
                      } catch (e) {
                        log(e.toString());
                        myCustomALertDiaLogMethod(
                          context,
                          desc: "An Error Occurred, PLease Try Again.",
                          titLe: "Error",
                          type: DialogType.error,
                        );
                      } finally {
                        setState(() {
                          inAsyncCaLL = false;
                        });
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> myCustomPasswordResetMethod() async {
    await FirebaseAuth.instance.sendPasswordResetEmail(
      email: emaiLControLLer.text,
    );
  }

  @override
  void dispose() {
    super.dispose();
    emaiLControLLer.dispose();
  }
}
