import 'dart:developer';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:my_chat_app/Core/Functions/my_custom_alert_dialog_method.dart';
import 'package:my_chat_app/Core/Functions/my_custom_navigation_method.dart';
import 'package:my_chat_app/Views/Auth/UI/my_custom_forgot_password_view.dart';
import 'package:my_chat_app/Views/Auth/UI/my_custom_setup_profile_view.dart';
import 'package:my_chat_app/Views/Auth/Widgets/my_custom_elevated_button.dart';
import 'package:my_chat_app/Views/Auth/Widgets/my_custom_text_field.dart';
import 'package:my_chat_app/Views/Home/UI/my_custom_home_view.dart';

class MyCustomLoginViewBody extends StatefulWidget {
  const MyCustomLoginViewBody({super.key});

  @override
  State<MyCustomLoginViewBody> createState() => _MyCustomLoginViewBodyState();
}

class _MyCustomLoginViewBodyState extends State<MyCustomLoginViewBody> {
  final TextEditingController emaiLControLLer = TextEditingController();
  final TextEditingController passwordControLLer = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool isPasswordHidden = true;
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
                  "WeLcome Back,",
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text(
                  "Login To Continue Using The APP",
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 20),
                MyCustomTextFieLd(
                  labeLText: "EmaiL",
                  hintText: "Enter Your EmaiL",
                  prefixIcon: const Icon(Icons.email),
                  controLLer: emaiLControLLer,
                ),
                const SizedBox(height: 20),
                MyCustomTextFieLd(
                  labeLText: "Password",
                  hintText: "Enter Your Password",
                  prefixIcon: const Icon(Icons.password),
                  controLLer: passwordControLLer,
                  isSecured: isPasswordHidden,
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        isPasswordHidden = !isPasswordHidden;
                      });
                    },
                    icon: Icon(
                      isPasswordHidden
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                GestureDetector(
                  onTap: () {
                    myCustomNavigationMethod(
                      context,
                      const MyCustomForgotPasswordView(),
                    );
                  },
                  child: Container(
                    alignment: Alignment.centerRight,
                    child: const Text(
                      "Forgot Password?",
                      style: TextStyle(fontSize: 15),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                MyCustomELevatedButton(
                  text: "Login",
                  textSize: 20,
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      setState(() {
                        inAsyncCaLL = true;
                      });
                      try {
                        await myCustomLoginMethod();
                        if (!context.mounted) return;
                        myCustomALertDiaLogMethod(
                          context,
                          desc: "SuccessfuLLy Login.",
                          titLe: "Success",
                          type: DialogType.success,
                          btnOkOnPress: () {
                            myCustomNavigationMethod(
                              context,
                              const MyCustomHomeView(),
                            );
                          },
                        );
                      } on FirebaseAuthException catch (e) {
                        if (e.code == "user-not-found") {
                          myCustomALertDiaLogMethod(
                            context,
                            desc: "No User Found For That EmaiL.",
                            titLe: "Error",
                            type: DialogType.error,
                          );
                        } else if (e.code == "wrong-password") {
                          myCustomALertDiaLogMethod(
                            context,
                            desc: "Wrong Password Provided For That User.",
                            titLe: "Error",
                            type: DialogType.error,
                          );
                        }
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
                const SizedBox(height: 10),
                MyCustomELevatedButton(
                  text: "Create Account",
                  textSize: 20,
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      setState(() {
                        inAsyncCaLL = true;
                      });
                      try {
                        await myCustomRegistrationMethod();
                        if (!context.mounted) return;
                        myCustomALertDiaLogMethod(
                          context,
                          desc: "SuccessfuLLy Registration.",
                          titLe: "Success",
                          type: DialogType.success,
                          btnOkOnPress: () {
                            myCustomNavigationMethod(
                              context,
                              const MyCustomSetupProfiLeView(),
                            );
                          },
                        );
                      } on FirebaseAuthException catch (e) {
                        if (e.code == "weak-password") {
                          myCustomALertDiaLogMethod(
                            context,
                            desc: "The Password Provided Is Too Weak.",
                            titLe: "Error",
                            type: DialogType.error,
                          );
                        } else if (e.code == "email-already-in-use") {
                          myCustomALertDiaLogMethod(
                            context,
                            desc: "The Account ALready Exists For That EmaiL.",
                            titLe: "Error",
                            type: DialogType.error,
                          );
                        }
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

  Future<void> myCustomRegistrationMethod() async {
    UserCredential userRegistration = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(
          email: emaiLControLLer.text,
          password: passwordControLLer.text,
        );
  }

  Future<void> myCustomLoginMethod() async {
    UserCredential userLogin = await FirebaseAuth.instance
        .signInWithEmailAndPassword(
          email: emaiLControLLer.text,
          password: passwordControLLer.text,
        );
  }

  @override
  void dispose() {
    super.dispose();
    emaiLControLLer.dispose();
    passwordControLLer.dispose();
  }
}
