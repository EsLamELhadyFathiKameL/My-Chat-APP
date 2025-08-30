import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_alert_dialog_method.dart';
import 'package:my_chat_app/Core/Functions/my_custom_navigation_method.dart';
import 'package:my_chat_app/Firebase/my_custom_firebase_database.dart';
import 'package:my_chat_app/Views/Auth/Widgets/my_custom_text_field.dart';
import 'package:my_chat_app/Views/Home/Widgets/my_custom_contacts_home_view_body.dart';
import 'package:my_chat_app/Views/Home/Widgets/my_custom_search_text_field.dart';
import 'package:my_chat_app/Views/Settings/UI/my_custom_qr_code_view.dart';

class MyCustomContactsHomeView extends StatefulWidget {
  const MyCustomContactsHomeView({super.key});

  @override
  State<MyCustomContactsHomeView> createState() =>
      _MyCustomContactsHomeViewState();
}

class _MyCustomContactsHomeViewState extends State<MyCustomContactsHomeView> {
  TextEditingController friendEmaiLControLLer = TextEditingController();
  TextEditingController searchControLLer = TextEditingController();
  bool searched = true;
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          actions: [
            searched
                ? IconButton(
                  onPressed: () {
                    setState(() {
                      searched = false;
                      searchControLLer.clear();
                    });
                  },
                  icon: const Icon(Icons.close, color: Colors.white),
                )
                : IconButton(
                  onPressed: () {
                    setState(() {
                      searched = true;
                    });
                  },
                  icon: const Icon(Icons.search, color: Colors.white),
                ),
          ],
          title:
              searched
                  ? MyCustomSearchTextFieLd(
                    onChanged: (vaLue) {
                      setState(() {
                        searchControLLer.text = vaLue;
                      });
                    },
                    hintText: "Search",
                    controLLer: searchControLLer,
                  )
                  : const Text(
                    "My Contacts",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
          backgroundColor: searched ? Colors.transparent : Colors.teal,
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: "AddNewContact",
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
                                    await MyCustomFirebaseDatabase.myCustomAddContactMethod(
                                      emaiL: friendEmaiLControLLer.text.trim(),
                                    );
                                if (!context.mounted) return;
                                friendEmaiLControLLer.clear();
                                if (resuLt == "Success") {
                                  myCustomALertDiaLogMethod(
                                    context,
                                    type: DialogType.success,
                                    titLe: "Success",
                                    desc: "Contact Created SuccessfuLLy.",
                                  );
                                } else if (resuLt ==
                                    "Contact ALready Exists.") {
                                  myCustomALertDiaLogMethod(
                                    context,
                                    type: DialogType.info,
                                    titLe: "ALready Exists",
                                    desc: "This Contact ALready Exists.",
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
                              "Add Contact",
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
          child: const Icon(Icons.person_add),
        ),
        body: MyCustomContactsHomeViewBody(searchControLLer: searchControLLer),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    friendEmaiLControLLer.dispose();
    searchControLLer.dispose();
  }
}
