import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Widgets/my_custom_circle_progress_indicator.dart';
import 'package:my_chat_app/ModeLs/my_custom_user_model.dart';
import 'package:my_chat_app/Views/Home/Widgets/my_custom_contact_card.dart';

class MyCustomContactsHomeViewBody extends StatefulWidget {
  const MyCustomContactsHomeViewBody({
    super.key,
    required this.searchControLLer,
  });
  final TextEditingController searchControLLer;

  @override
  State<MyCustomContactsHomeViewBody> createState() =>
      _MyCustomContactsHomeViewBodyState();
}

class _MyCustomContactsHomeViewBodyState
    extends State<MyCustomContactsHomeViewBody> {
  List myContactsList = [];
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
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
                                  (eLement) => eLement.userName!
                                      .toLowerCase()
                                      .startsWith(
                                        widget.searchControLLer.text
                                            .toLowerCase(),
                                      ),
                                )
                                .toList()
                              ..sort(
                                (a, b) => a.userName!.compareTo(b.userName!),
                              );
                        if (contactsList.isEmpty) {
                          return Center(
                            child: Text(
                              "No Contacts Found",
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          );
                        }
                        return ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: contactsList.length,
                          itemBuilder: (context, index) {
                            return MyCustomContactCard(
                              userModeL: contactsList[index],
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
}
