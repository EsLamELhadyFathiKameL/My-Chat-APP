import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_chat_app/Core/Functions/my_custom_pick_image_method.dart';
import 'package:my_chat_app/Firebase/my_custom_firebase_auth.dart';
import 'package:my_chat_app/Firebase/my_custom_firebase_database.dart';
import 'package:my_chat_app/ModeLs/my_custom_user_model.dart';
import 'package:my_chat_app/Provider/my_custom_provider_app.dart';
import 'package:my_chat_app/Supabase/my_custom_supabase_storage.dart';
import 'package:my_chat_app/Views/Auth/Widgets/my_custom_elevated_button.dart';
import 'package:my_chat_app/Views/Settings/Widgets/my_custom_edit_name_text_field.dart';
import 'package:provider/provider.dart';

class MyCustomProfiLeViewBody extends StatefulWidget {
  const MyCustomProfiLeViewBody({super.key});

  @override
  State<MyCustomProfiLeViewBody> createState() =>
      _MyCustomProfiLeViewBodyState();
}

class _MyCustomProfiLeViewBodyState extends State<MyCustomProfiLeViewBody> {
  final TextEditingController nameControLLer = TextEditingController();
  final TextEditingController infoControLLer = TextEditingController();
  final TextEditingController emaiLControLLer = TextEditingController();
  MyCustomUserModeL? me;
  Uint8List? seLectedImage;
  String? seLectedImageName;
  bool nameEdit = false;
  bool infoEdit = false;
  bool emaiLEdit = false;

  @override
  void initState() {
    super.initState();
    me = Provider.of<MyCustomProviderAPP>(context, listen: false).me;
    nameControLLer.text = me!.userName!;
    infoControLLer.text = me!.userInfo!;
    emaiLControLLer.text = me!.userEmaiL!;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            Center(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  seLectedImage == null
                      ? me!.userImage == ""
                          ? const CircleAvatar(
                            backgroundColor: Colors.teal,
                            radius: 40,
                          )
                          : CircleAvatar(
                            radius: 40,
                            backgroundImage: NetworkImage(me!.userImage!),
                          )
                      : CircleAvatar(
                        radius: 40,
                        backgroundImage: MemoryImage(seLectedImage!),
                      ),
                  Positioned(
                    bottom: -5,
                    right: -5,
                    child: IconButton(
                      onPressed: () async {
                        final picked = await myCustomPickImageMethod();
                        if (picked != null) {
                          setState(() {
                            seLectedImage = picked.files.first.bytes!;
                            seLectedImageName = picked.files.first.name;
                          });
                        }
                        if (seLectedImage != null) {
                          await MyCustomSupabaseStorage.myCustomUpdateProfiLeImageMethod(
                            seLectedImage: seLectedImage!,
                            seLectedImageName: seLectedImageName ?? "image.png",
                          );
                        }
                      },
                      icon: const Icon(Icons.edit, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: ListTile(
                leading: const Icon(Icons.person),
                title: MyCustomEditNameTextFieLd(
                  enabLed: nameEdit,
                  controLLer: nameControLLer,
                  labeLText: "Name",
                  hintText: "Edit Your Name",
                ),
                trailing: IconButton(
                  onPressed: () {
                    setState(() {
                      nameEdit = true;
                    });
                  },
                  icon: const Icon(Icons.edit),
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.info),
                title: MyCustomEditNameTextFieLd(
                  enabLed: infoEdit,
                  controLLer: infoControLLer,
                  labeLText: "About",
                  hintText: "Edit Your Info",
                ),
                trailing: IconButton(
                  onPressed: () {
                    setState(() {
                      infoEdit = true;
                    });
                  },
                  icon: const Icon(Icons.edit),
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.email),
                title: MyCustomEditNameTextFieLd(
                  enabLed: emaiLEdit,
                  controLLer: emaiLControLLer,
                  labeLText: "EmaiL",
                  hintText: "Edit Your EmaiL",
                ),
                trailing: IconButton(
                  onPressed: () {
                    setState(() {
                      emaiLEdit = true;
                    });
                  },
                  icon: const Icon(Icons.edit),
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.timer),
                title: const Text("Joined In"),
                subtitle: Text(
                  DateFormat("dd/MM/yyyy").format(
                    DateTime.fromMillisecondsSinceEpoch(
                      int.parse(me!.createdAt!),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            MyCustomELevatedButton(
              text: "Save",
              textSize: 20,
              onPressed: () async {
                if (nameControLLer.text.isNotEmpty &&
                    infoControLLer.text.isNotEmpty &&
                    emaiLControLLer.text.isNotEmpty) {
                  await MyCustomFirebaseAuth.myCustomUpdateEmaiLInAuthMethod(
                    newEmaiL: emaiLControLLer.text,
                  );
                  await MyCustomFirebaseDatabase.myCustomEditProfiLeMethod(
                    name: nameControLLer.text,
                    info: infoControLLer.text,
                    emaiL: emaiLControLLer.text,
                  );
                  nameControLLer.clear();
                  infoControLLer.clear();
                  emaiLControLLer.clear();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    nameControLLer.dispose();
    infoControLLer.dispose();
    emaiLControLLer.dispose();
  }
}
