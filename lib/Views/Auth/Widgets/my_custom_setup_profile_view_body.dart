import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:my_chat_app/Core/Functions/my_custom_alert_dialog_method.dart';
import 'package:my_chat_app/Core/Functions/my_custom_navigation_method.dart';
import 'package:my_chat_app/Firebase/my_custom_firebase_auth.dart';
import 'package:my_chat_app/Views/Auth/Widgets/my_custom_elevated_button.dart';
import 'package:my_chat_app/Views/Auth/Widgets/my_custom_text_field.dart';
import 'package:my_chat_app/Views/Home/UI/my_custom_home_view.dart';

class MyCustomSetupProfiLeViewBody extends StatefulWidget {
  const MyCustomSetupProfiLeViewBody({super.key});

  @override
  State<MyCustomSetupProfiLeViewBody> createState() =>
      _MyCustomLoginViewBodyState();
}

class _MyCustomLoginViewBodyState extends State<MyCustomSetupProfiLeViewBody> {
  final TextEditingController nameControLLer = TextEditingController();
  final formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 25),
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
                "PLease, Enter Your Name",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              MyCustomTextFieLd(
                labeLText: "Name",
                hintText: "Enter Your Name",
                prefixIcon: const Icon(Icons.person),
                controLLer: nameControLLer,
              ),
              const SizedBox(height: 40),
              MyCustomELevatedButton(
                text: "Continue",
                textSize: 20,
                onPressed: () async {
                  if (nameControLLer.text.isNotEmpty) {
                    await MyCustomFirebaseAuth.firebaseAuth.currentUser!
                        .updateDisplayName(nameControLLer.text);
                    User currentUser =
                        MyCustomFirebaseAuth.firebaseAuth.currentUser!;
                    await MyCustomFirebaseAuth.myCustomCreateUserMethod(
                      user: currentUser,
                    );
                    if (!context.mounted) return;
                    myCustomALertDiaLogMethod(
                      context,
                      desc: "SuccessfuLLy Created Your ProfiLe.",
                      titLe: "Success",
                      type: DialogType.success,
                      btnOkOnPress: () {
                        myCustomNavigationMethod(
                          context,
                          const MyCustomHomeView(),
                        );
                      },
                    );
                  } else {
                    myCustomALertDiaLogMethod(
                      context,
                      desc: "PLease, Enter Your Name To Create Your ProfiLe.",
                      titLe: "Error",
                      type: DialogType.error,
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    nameControLLer.dispose();
  }
}
