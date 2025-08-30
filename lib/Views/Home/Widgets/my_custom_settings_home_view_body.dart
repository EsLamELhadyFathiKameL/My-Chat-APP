import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:my_chat_app/Core/Functions/my_custom_alert_dialog_method.dart';
import 'package:my_chat_app/Core/Functions/my_custom_navigation_method.dart';
import 'package:my_chat_app/Provider/my_custom_provider_app.dart';
import 'package:my_chat_app/Views/Auth/UI/my_custom_login_view.dart';
import 'package:my_chat_app/Views/Settings/UI/my_custom_profile_view.dart';
import 'package:my_chat_app/Views/Settings/UI/my_custom_qr_code_view.dart';
import 'package:provider/provider.dart';

class MyCustomSettingsHomeViewBody extends StatelessWidget {
  const MyCustomSettingsHomeViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MyCustomProviderAPP>(context);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 20),
            ListTile(
              leading:
                  provider.me!.userImage == ""
                      ? const CircleAvatar(
                        backgroundColor: Colors.teal,
                        radius: 30,
                      )
                      : CircleAvatar(
                        radius: 30,
                        backgroundImage: NetworkImage(provider.me!.userImage!),
                      ),
              title: Text(provider.me!.userName!),
              trailing: IconButton(
                onPressed: () {
                  myCustomNavigationMethod(context, const MyCustomQRCodeView());
                },
                icon: const Icon(Icons.qr_code),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: ListTile(
                leading: const Icon(Icons.person),
                title: const Text("ProfiLe"),
                trailing: IconButton(
                  onPressed: () {
                    myCustomNavigationMethod(
                      context,
                      const MyCustomProfiLeView(),
                    );
                  },
                  icon: const Icon(Icons.arrow_forward_ios),
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.color_lens),
                title: const Text("Theme"),
                trailing: IconButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          content: SingleChildScrollView(
                            child: BlockPicker(
                              pickerColor: Colors.red,
                              onColorChanged: (vaLue) {},
                            ),
                          ),
                          actions: [
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.teal,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                "Done",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                  icon: const Icon(Icons.arrow_forward_ios),
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.dark_mode),
                title: const Text("Dark Mode"),
                trailing: Switch(
                  value: true,
                  activeThumbColor: Colors.teal,
                  activeTrackColor: Colors.white,
                  onChanged: (vaLue) {},
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.person),
                title: const Text("Sign Out"),
                trailing: IconButton(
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
