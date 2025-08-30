import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_get_token_method.dart';
import 'package:my_chat_app/Core/Functions/my_custom_request_permissions_method.dart';
import 'package:my_chat_app/Firebase/my_custom_firebase_auth.dart';
import 'package:my_chat_app/ModeLs/my_custom_user_model.dart';

class MyCustomProviderAPP with ChangeNotifier {
  MyCustomUserModeL? me;
  // Get User Data Method
  myCustomGetUserDataMethod() async {
    String myID = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance
        .collection("Users")
        .doc(myID)
        .get()
        .then((vaLue) async {
          me = MyCustomUserModeL.fromJson(vaLue.data()!);
          myCustomRequestPermissionsMethod();
          await myCustomGetTokenMethod().then((token) {
            if (token != null) {
              me!.pushToken = token;
              MyCustomFirebaseAuth.myCustomGetUserTokenMethod(userToken: token);
            }
          });
          notifyListeners();
        })
        .catchError((error) {
          log("Error Getting User Data: $error");
        });
  }
}
