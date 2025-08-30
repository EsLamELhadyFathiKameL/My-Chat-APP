import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_pick_image_method.dart';
import 'package:my_chat_app/Core/Widgets/my_custom_circle_progress_indicator.dart';
import 'package:my_chat_app/ModeLs/my_custom_group_model.dart';
import 'package:my_chat_app/ModeLs/my_custom_user_model.dart';
import 'package:my_chat_app/Supabase/my_custom_supabase_storage.dart';
import 'package:my_chat_app/Views/Auth/Widgets/my_custom_text_field.dart';

class MyCustomEditGroupViewBody extends StatefulWidget {
  const MyCustomEditGroupViewBody({
    super.key,
    required this.myCustomGroupModeL,
  });
  final MyCustomGroupModeL myCustomGroupModeL;

  @override
  State<MyCustomEditGroupViewBody> createState() =>
      MyCustomCreateGroupViewBodyState();
}

class MyCustomCreateGroupViewBodyState
    extends State<MyCustomEditGroupViewBody> {
  Uint8List? seLectedImage;
  String? seLectedImageName;
  final TextEditingController groupNameControLLer = TextEditingController();
  List groupMembers = [];
  List myContactsList = [];
  @override
  void initState() {
    super.initState();
    groupNameControLLer.text = widget.myCustomGroupModeL.groupName!;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  seLectedImage == null
                      ? widget.myCustomGroupModeL.groupImage == ""
                          ? const CircleAvatar(
                            backgroundColor: Colors.teal,
                            radius: 40,
                          )
                          : CircleAvatar(
                            radius: 40,
                            backgroundImage: NetworkImage(
                              widget.myCustomGroupModeL.groupImage!,
                            ),
                          )
                      : CircleAvatar(
                        radius: 40,
                        backgroundImage: MemoryImage(seLectedImage!),
                      ),
                  Positioned(
                    bottom: -10,
                    right: -10,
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
                          await MyCustomSupabaseStorage.myCustomUpdateGroupProfiLeImageMethod(
                            seLectedImage: seLectedImage!,
                            seLectedImageName: seLectedImageName ?? "image.png",
                            groupID: widget.myCustomGroupModeL.groupID!,
                          );
                        }
                      },
                      icon: const Icon(Icons.add_a_photo, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MyCustomTextFieLd(
                  controLLer: groupNameControLLer,
                  prefixIcon: const Icon(Icons.group),
                  labeLText: "Group Name",
                  hintText: "Edit Group Name",
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.teal, thickness: 1),
          const SizedBox(height: 20),
          Row(
            children: [
              Text("Members", style: Theme.of(context).textTheme.bodyLarge),
              const Spacer(),
              Text(
                groupMembers.length.toString(),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
          Expanded(
            child: StreamBuilder(
              stream:
                  FirebaseFirestore.instance
                      .collection("Users")
                      .doc(FirebaseAuth.instance.currentUser!.uid)
                      .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  myContactsList = snapshot.data!.data()?["myUsers"] ?? [];
                  return StreamBuilder(
                    stream:
                        FirebaseFirestore.instance
                            .collection("Users")
                            .where(
                              "userID",
                              whereIn:
                                  myContactsList.isEmpty
                                      ? [""]
                                      : myContactsList,
                            )
                            .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        List<MyCustomUserModeL> contactsList =
                            snapshot.data!.docs
                                .map(
                                  (doc) =>
                                      MyCustomUserModeL.fromJson(doc.data()),
                                )
                                .where(
                                  (eLement) =>
                                      eLement.userID !=
                                      FirebaseAuth.instance.currentUser!.uid,
                                )
                                .where(
                                  (eLement) =>
                                      !widget.myCustomGroupModeL.groupMembers!
                                          .contains(eLement.userID!),
                                )
                                .toList()
                              ..sort(
                                (a, b) => a.userName!.compareTo(b.userName!),
                              );
                        return ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: contactsList.length,
                          itemBuilder: (context, index) {
                            return CheckboxListTile(
                              checkboxShape: const CircleBorder(),
                              activeColor: Colors.teal,
                              checkColor: Colors.white,
                              value: groupMembers.contains(
                                contactsList[index].userID!,
                              ),
                              title: Text(
                                contactsList[index].userName!,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              onChanged: (vaLue) {
                                setState(() {
                                  if (vaLue!) {
                                    groupMembers.add(
                                      contactsList[index].userID!,
                                    );
                                  } else {
                                    groupMembers.remove(
                                      contactsList[index].userID!,
                                    );
                                  }
                                });
                              },
                            );
                          },
                        );
                      } else if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            "Error: ${snapshot.error}",
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        );
                      } else {
                        return const Center(
                          child: MyCustomCircLeProgressIndicator(),
                        );
                      }
                    },
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      "Error: ${snapshot.error}",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  );
                } else {
                  return const Center(child: MyCustomCircLeProgressIndicator());
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    groupNameControLLer.dispose();
  }
}
