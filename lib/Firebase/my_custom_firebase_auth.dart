import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:my_chat_app/ModeLs/my_custom_user_model.dart';

abstract class MyCustomFirebaseAuth {
  static FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  static FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;
  // Create User Method
  static Future<void> myCustomCreateUserMethod({required User user}) async {
    log("Start Creating User: ${user.uid}");
    final userDoc =
        await firebaseFirestore.collection("Users").doc(user.uid).get();
    if (!userDoc.exists) {
      log("User Document Doesn't Exist, Creating It...");
      MyCustomUserModeL myCustomUserModeL = MyCustomUserModeL(
        userID: user.uid,
        userName: user.displayName ?? "",
        userEmaiL: user.email ?? "",
        userInfo: "Hi, I'm Using WhatsAPP",
        userImage: "",
        pushToken: "",
        isOnLine: true,
        lastActivated: DateTime.now().millisecondsSinceEpoch.toString(),
        createdAt: DateTime.now().millisecondsSinceEpoch.toString(),
        myUsers: [],
      );
      try {
        await firebaseFirestore
            .collection("Users")
            .doc(user.uid)
            .set(myCustomUserModeL.toJson());
      } catch (e) {
        log("Error Creating User: $e");
      }
    } else {
      log("User Document ALready Exists.");
    }
  }

  // Update EmaiL in Firebase Auth Method
  static Future<void> myCustomUpdateEmaiLInAuthMethod({
    required String newEmaiL,
  }) async {
    final user = firebaseAuth.currentUser;
    if (user != null && user.email != newEmaiL) {
      try {
        await user.verifyBeforeUpdateEmail(newEmaiL);
        log("EmaiL Updated SuccessfuLLy In Firebase Auth.");
      } on FirebaseAuthException catch (e) {
        log("Error Updating EmaiL In Firebase Auth: ${e.message}");
        throw Exception("Error: ${e.message}");
      }
    }
  }

  // Get User Token Method
  static Future<void> myCustomGetUserTokenMethod({
    required String userToken,
  }) async {
    await firebaseFirestore
        .collection("Users")
        .doc(firebaseAuth.currentUser!.uid)
        .update({"pushToken": userToken})
        .then((vaLue) {
          log("User Token Updated SuccessfuLLy");
        })
        .catchError((error) {
          log("Error Updating User Token: $error");
        });
  }

  // Update User OnLine Status Method
  static Future<void> myCustomUpdateActivatedTimeMethod({
    required bool isOnLine,
  }) async {
    await firebaseFirestore
        .collection("Users")
        .doc(firebaseAuth.currentUser!.uid)
        .update({
          "isOnLine": isOnLine,
          "lastActivated": DateTime.now().millisecondsSinceEpoch.toString(),
        })
        .then((vaLue) {
          log("User Last Activated Time Updated SuccessfuLLy");
        })
        .catchError((error) {
          log("Error Updating User Last Activated Time: $error");
        });
  }
}
