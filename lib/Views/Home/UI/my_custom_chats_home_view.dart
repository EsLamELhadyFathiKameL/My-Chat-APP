import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_alert_dialog_method.dart';
import 'package:my_chat_app/Core/Functions/my_custom_build_app_bar_method.dart';
import 'package:my_chat_app/Core/Functions/my_custom_navigation_method.dart';
import 'package:my_chat_app/Firebase/my_custom_firebase_database.dart';
import 'package:my_chat_app/Views/Auth/Widgets/my_custom_text_field.dart';
import 'package:my_chat_app/Views/Home/Widgets/my_custom_chats_home_view_body.dart';
import 'package:my_chat_app/Views/Settings/UI/my_custom_qr_code_view.dart';

class MyCustomChatsHomeView extends StatefulWidget {
  const MyCustomChatsHomeView({super.key});

  @override
  State<MyCustomChatsHomeView> createState() => _MyCustomChatsHomeViewState();
}

class _MyCustomChatsHomeViewState extends State<MyCustomChatsHomeView> {
  TextEditingController friendEmaiLControLLer = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: myCustomBuiLdAppBarMethod(
          context,
          titLe: "Chats",
          isBackButton: false,
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: "createNewChatRoom",
          onPressed: () {
            showBottomSheet(
              context: context,
              builder: (context) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  height: 200,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "PLease, Enter Your Friend EmaiL",
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            IconButton(
                              onPressed: () {
                                myCustomNavigationMethod(
                                  context,
                                  const MyCustomQRCodeView(),
                                );
                              },
                              icon: const Icon(Icons.qr_code),
                            ),
                          ],
                        ),
                        MyCustomTextFieLd(
                          labeLText: "Friend EmaiL",
                          hintText: "Enter Your Friend EmaiL",
                          prefixIcon: const Icon(Icons.email),
                          controLLer: friendEmaiLControLLer,
                        ),
                        const SizedBox(height: 20),
                        Container(
                          height: 50,
                          width: double.infinity,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.teal,
                          ),
                          child: InkWell(
                            onTap: () async {
                              if (friendEmaiLControLLer.text.isNotEmpty) {
                                String resuLt =
                                    await MyCustomFirebaseDatabase.myCustomCreateChatRoomMethod(
                                      emaiL: friendEmaiLControLLer.text.trim(),
                                    );
                                if (!context.mounted) return;
                                friendEmaiLControLLer.clear();
                                if (resuLt == "Success") {
                                  myCustomALertDiaLogMethod(
                                    context,
                                    type: DialogType.success,
                                    titLe: "Success",
                                    desc: "Chat Room Created SuccessfuLLy.",
                                  );
                                } else if (resuLt ==
                                    "Chat Room ALready Exists.") {
                                  myCustomALertDiaLogMethod(
                                    context,
                                    type: DialogType.info,
                                    titLe: "ALready Exists",
                                    desc: "This Chat Room ALready Exists.",
                                  );
                                } else if (resuLt == "User Not Found.") {
                                  myCustomALertDiaLogMethod(
                                    context,
                                    type: DialogType.error,
                                    titLe: "User Not Found",
                                    desc:
                                        "The EmaiL You Entered Does Not Exist.",
                                  );
                                } else {
                                  myCustomALertDiaLogMethod(
                                    context,
                                    type: DialogType.error,
                                    titLe: "Unknown Error",
                                    desc: resuLt,
                                  );
                                }
                              } else {
                                if (!context.mounted) return;
                                myCustomALertDiaLogMethod(
                                  context,
                                  type: DialogType.error,
                                  titLe: "Empty EmaiL",
                                  desc: "PLease, Enter Your Friend EmaiL.",
                                );
                              }
                            },
                            child: const Text(
                              "Create New Chat",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
          backgroundColor: Colors.teal,
          child: const Icon(Icons.chat),
        ),
        body: const MyCustomChatsHomeViewBody(),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    friendEmaiLControLLer.dispose();
  }
}
