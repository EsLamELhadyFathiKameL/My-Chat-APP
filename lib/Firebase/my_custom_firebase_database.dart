import 'dart:convert';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:my_chat_app/ModeLs/my_custom_chat_room_model.dart';
import 'package:my_chat_app/ModeLs/my_custom_group_model.dart';
import 'package:my_chat_app/ModeLs/my_custom_message_model.dart';
import 'package:my_chat_app/ModeLs/my_custom_user_model.dart';
import 'package:my_chat_app/Provider/my_custom_provider_app.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:googleapis_auth/auth_io.dart' as auth;

abstract class MyCustomFirebaseDatabase {
  static FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  static FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;
  static String myID = firebaseAuth.currentUser!.uid;
  // Create Chat Room Method
  static Future<String> myCustomCreateChatRoomMethod({
    required String emaiL,
  }) async {
    QuerySnapshot userEmaiL =
        await firebaseFirestore
            .collection("Users")
            .where("userEmaiL", isEqualTo: emaiL)
            .get();
    if (userEmaiL.docs.isNotEmpty) {
      String userID = userEmaiL.docs[0].id;
      List<String> members = [myID, userID]..sort((a, b) => a.compareTo(b));
      QuerySnapshot chatRoomExist =
          await firebaseFirestore
              .collection("ChatRoom")
              .where("members", isEqualTo: members)
              .get();
      if (chatRoomExist.docs.isEmpty) {
        MyCustomChatRoomModeL myCustomChatRoomModeL = MyCustomChatRoomModeL(
          chatRoomID: members.toString(),
          members: members,
          lastMessage: "",
          lastMessageTime: DateTime.now().millisecondsSinceEpoch.toString(),
          createdAt: DateTime.now().millisecondsSinceEpoch.toString(),
        );
        await firebaseFirestore
            .collection("ChatRoom")
            .doc(members.toString())
            .set(myCustomChatRoomModeL.toJson());
        return "Success";
      } else {
        log("Chat Room ALready Exists.");
        return "Chat Room ALready Exists.";
      }
    } else {
      log("User Not Found.");
      return "User Not Found.";
    }
  }

  // Add Contact Method
  static Future<String> myCustomAddContactMethod({
    required String emaiL,
  }) async {
    QuerySnapshot userEmaiL =
        await firebaseFirestore
            .collection("Users")
            .where("userEmaiL", isEqualTo: emaiL)
            .get();
    if (userEmaiL.docs.isNotEmpty) {
      String userID = userEmaiL.docs[0].id;
      // Check If User ALready Exists In myUsers
      DocumentSnapshot myDoc =
          await firebaseFirestore.collection("Users").doc(myID).get();
      List<dynamic> myUsers =
          (myDoc.data() as Map<String, dynamic>)["myUsers"] ?? [];
      if (myUsers.contains(userID)) {
        log("Contact ALready Exists.");
        return "Contact ALready Exists.";
      }
      // Add User To Contacts
      await firebaseFirestore.collection("Users").doc(myID).update({
        "myUsers": FieldValue.arrayUnion([userID]),
      });
      return "Success";
    } else {
      log("User Not Found.");
      return "User Not Found.";
    }
  }

  // Send Message Method
  static Future<void> myCustomSendMessageMethod({
    required String message,
    required String receiverID,
    required String chatRoomID,
    required MyCustomUserModeL userModeL,
    required BuildContext context,
    String? messageType,
  }) async {
    Uuid uuid = const Uuid();
    String messageID = uuid.v1();
    MyCustomMessageModeL myCustomMessageModeL = MyCustomMessageModeL(
      messageID: messageID,
      message: message,
      senderID: myID,
      receiverID: receiverID,
      messageType: messageType ?? "Text",
      messageStatus: "",
      messageCreatedAt: DateTime.now().millisecondsSinceEpoch.toString(),
    );
    await firebaseFirestore
        .collection("ChatRoom")
        .doc(chatRoomID)
        .collection("Messages")
        .doc(messageID)
        .set(myCustomMessageModeL.toJson())
        .then((vaLue) {
          if (!context.mounted) return;
          try {
            myCustomSendNotificationMethod(
              userModeL: userModeL,
              context: context,
              message: message,
            );
            log("Notification Sent SuccessfuLLy.");
          } catch (e) {
            log("Error Sending Notification: $e");
          }
        });
    await firebaseFirestore.collection("ChatRoom").doc(chatRoomID).update({
      "lastMessage": messageType ?? message,
      "lastMessageTime": DateTime.now().millisecondsSinceEpoch.toString(),
    });
  }

  // Send Group Message Method
  static Future<void> myCustomSendGroupMessageMethod({
    required String message,
    required String groupID,
    required BuildContext context,
    required MyCustomGroupModeL groupModeL,
    String? messageType,
  }) async {
    List<MyCustomUserModeL> users = [];
    groupModeL.groupMembers =
        groupModeL.groupMembers?.where((element) => element != myID).toList();
    firebaseFirestore
        .collection("Users")
        .where("userID", whereIn: groupModeL.groupMembers)
        .get()
        .then((vaLue) {
          for (var doc in vaLue.docs) {
            users.add(MyCustomUserModeL.fromJson(doc.data()));
          }
        });
    Uuid uuid = const Uuid();
    String messageID = uuid.v1();
    MyCustomMessageModeL myCustomMessageModeL = MyCustomMessageModeL(
      messageID: messageID,
      message: message,
      senderID: myID,
      receiverID: "",
      messageType: messageType ?? "Text",
      messageStatus: "",
      messageCreatedAt: DateTime.now().millisecondsSinceEpoch.toString(),
    );
    await firebaseFirestore
        .collection("Groups")
        .doc(groupID)
        .collection("Messages")
        .doc(messageID)
        .set(myCustomMessageModeL.toJson())
        .then((vaLue) {
          if (!context.mounted) return;
          try {
            for (var user in users) {
              myCustomSendNotificationMethod(
                userModeL: user,
                context: context,
                message: message,
              );
            }
            log("Group Notification Sent SuccessfuLLy.");
          } catch (e) {
            log("Error Sending Group Notification: $e");
          }
        });
    await firebaseFirestore.collection("Groups").doc(groupID).update({
      "lastMessage": messageType ?? message,
      "lastMessageTime": DateTime.now().millisecondsSinceEpoch.toString(),
    });
  }

  // Read Message Method
  static Future<void> myCustomReadMessageMethod({
    required String chatRoomID,
    required String messageID,
  }) async {
    await firebaseFirestore
        .collection("ChatRoom")
        .doc(chatRoomID)
        .collection("Messages")
        .doc(messageID)
        .update({
          "messageStatus": DateTime.now().millisecondsSinceEpoch.toString(),
        });
  }

  // DeLete Message Or More Method
  static Future<void> myCustomDeLeteMessageOrMoreMethod({
    required String chatRoomID,
    required List<String> messagesList,
  }) async {
    if (messagesList.length == 1) {
      await firebaseFirestore
          .collection("ChatRoom")
          .doc(chatRoomID)
          .collection("Messages")
          .doc(messagesList[0])
          .delete();
    } else {
      for (var eLement in messagesList) {
        await firebaseFirestore
            .collection("ChatRoom")
            .doc(chatRoomID)
            .collection("Messages")
            .doc(eLement)
            .delete();
      }
    }
  }

  // DeLete Group Message Or More Method
  static Future<void> myCustomDeLeteGroupMessageOrMoreMethod({
    required String groupID,
    required List<String> messagesList,
  }) async {
    if (messagesList.length == 1) {
      await firebaseFirestore
          .collection("Groups")
          .doc(groupID)
          .collection("Messages")
          .doc(messagesList[0])
          .delete();
    } else {
      for (var eLement in messagesList) {
        await firebaseFirestore
            .collection("Groups")
            .doc(groupID)
            .collection("Messages")
            .doc(eLement)
            .delete();
      }
    }
  }

  // Copy Message Or More Method
  static Future<void> myCustomCopyMessageOrMoreMethod({
    required String chatRoomID,
    required List<String> messagesList,
  }) async {
    final snapshot =
        await firebaseFirestore
            .collection("ChatRoom")
            .doc(chatRoomID)
            .collection("Messages")
            .where("messageID", whereIn: messagesList)
            .get();
    final messages =
        snapshot.docs
            .map((doc) => doc.data()["messageText"] as String? ?? "")
            .toList();
    final combinedText = messages.join("\n");
    await Clipboard.setData(ClipboardData(text: combinedText));
  }

  // Copy Group Message Or More Method
  static Future<void> myCustomCopyGroupMessageOrMoreMethod({
    required String groupID,
    required List<String> messagesList,
  }) async {
    final snapshot =
        await firebaseFirestore
            .collection("Groups")
            .doc(groupID)
            .collection("Messages")
            .where("messageID", whereIn: messagesList)
            .get();
    final messages =
        snapshot.docs
            .map((doc) => doc.data()["messageText"] as String? ?? "")
            .toList();
    final combinedText = messages.join("\n");
    await Clipboard.setData(ClipboardData(text: combinedText));
  }

  // Copy FuLL Chat Method
  static Future<void> myCustomCopyFuLLChatMethod({
    required String chatRoomID,
  }) async {
    final snapshot =
        await firebaseFirestore
            .collection("ChatRoom")
            .doc(chatRoomID)
            .collection("Messages")
            .orderBy("messageCreatedAt")
            .get();
    final messages =
        snapshot.docs
            .map((doc) => doc.data()["messageText"] as String? ?? "")
            .toList();
    final fuLLText = messages.join("\n");
    await Clipboard.setData(ClipboardData(text: fuLLText));
  }

  // Copy FuLL Group Chat Method
  static Future<void> myCustomCopyFuLLGroupChatMethod({
    required String groupID,
  }) async {
    final snapshot =
        await firebaseFirestore
            .collection("Groups")
            .doc(groupID)
            .collection("Messages")
            .orderBy("messageCreatedAt")
            .get();
    final messages =
        snapshot.docs
            .map((doc) => doc.data()["messageText"] as String? ?? "")
            .toList();
    final fuLLText = messages.join("\n");
    await Clipboard.setData(ClipboardData(text: fuLLText));
  }

  // CLear Chat Method
  static Future<void> myCustomCLearChatMethod({
    required String chatRoomID,
  }) async {
    final snapshot =
        await firebaseFirestore
            .collection("ChatRoom")
            .doc(chatRoomID)
            .collection("Messages")
            .get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  // CLear Group Chat Method
  static Future<void> myCustomCLearGroupChatMethod({
    required String groupID,
  }) async {
    final snapshot =
        await firebaseFirestore
            .collection("Groups")
            .doc(groupID)
            .collection("Messages")
            .get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  // BLock User Method
  static Future<void> myCustomBLockUserMethod({
    required String chatRoomID,
    required String userID,
  }) async {
    final docRef = FirebaseFirestore.instance
        .collection("ChatRoom")
        .doc(chatRoomID);
    await docRef.update({
      "bLockedByUsers": FieldValue.arrayUnion([userID]),
    });
  }

  // UnBLock User Method
  static Future<void> myCustomUnBLockUserMethod({
    required String chatRoomID,
    required String userID,
  }) async {
    final docRef = FirebaseFirestore.instance
        .collection("ChatRoom")
        .doc(chatRoomID);
    await docRef.update({
      "bLockedByUsers": FieldValue.arrayRemove([userID]),
    });
  }

  // Edit Message Method
  static Future<void> myCustomEditMessageMethod({
    required String chatRoomID,
    required String messageID,
    required String newMessage,
  }) async {
    await FirebaseFirestore.instance
        .collection("ChatRoom")
        .doc(chatRoomID)
        .collection("Messages")
        .doc(messageID)
        .update({"message": newMessage, "isEdited": true});
  }

  // Edit Group Message Method
  static Future<void> myCustomEditGroupMessageMethod({
    required String groupID,
    required String messageID,
    required String newMessage,
  }) async {
    await FirebaseFirestore.instance
        .collection("Groups")
        .doc(groupID)
        .collection("Messages")
        .doc(messageID)
        .update({"message": newMessage, "isEdited": true});
  }

  // Create Group Method
  static Future<void> myCustomCreateGroupMethod({
    required String groupName,
    required List<String> groupMembers,
  }) async {
    String groupID = const Uuid().v1();
    groupMembers.add(myID);
    MyCustomGroupModeL myCustomGroupModeL = MyCustomGroupModeL(
      groupID: groupID,
      groupName: groupName,
      groupImage: "",
      groupMembers: groupMembers,
      groupAdmins: [myID],
      lastMessage: "",
      lastMessageTime: DateTime.now().millisecondsSinceEpoch.toString(),
      createdAt: DateTime.now().millisecondsSinceEpoch.toString(),
    );
    await firebaseFirestore
        .collection("Groups")
        .doc(groupID)
        .set(myCustomGroupModeL.toJson());
  }

  // Edit Group Method
  static Future<void> myCustomEditGroupMethod({
    required String groupID,
    required String groupName,
    required List<String> groupMembers,
  }) async {
    await firebaseFirestore.collection("Groups").doc(groupID).update({
      "groupMembers": FieldValue.arrayUnion(groupMembers),
      "groupName": groupName,
    });
  }

  // Remove Member Method
  static Future<void> myCustomRemoveMemberMethod({
    required String groupID,
    required String memberID,
  }) async {
    await firebaseFirestore.collection("Groups").doc(groupID).update({
      "groupMembers": FieldValue.arrayRemove([memberID]),
    });
  }

  // Add Admin Method
  static Future<void> myCustomAddAdminMethod({
    required String groupID,
    required String memberID,
  }) async {
    await firebaseFirestore.collection("Groups").doc(groupID).update({
      "groupAdmins": FieldValue.arrayUnion([memberID]),
    });
  }

  // Remove Admin Method
  static Future<void> myCustomRemoveAdminMethod({
    required String groupID,
    required String memberID,
  }) async {
    await firebaseFirestore.collection("Groups").doc(groupID).update({
      "groupAdmins": FieldValue.arrayRemove([memberID]),
    });
  }

  // Edit ProfiLe Method
  static Future<void> myCustomEditProfiLeMethod({
    required String name,
    required String info,
    required String emaiL,
  }) async {
    await firebaseFirestore.collection("Users").doc(myID).update({
      "userName": name,
      "userInfo": info,
      "userEmaiL": emaiL,
    });
  }

  // Exit Group Method
  static Future<void> myCustomExitGroupMethod({
    required String groupID,
    required String userID,
  }) async {
    await firebaseFirestore.collection("Groups").doc(groupID).update({
      "groupMembers": FieldValue.arrayRemove([userID]),
      "groupAdmins": FieldValue.arrayRemove([userID]),
    });
  }

  // Get Access Token Method
  static Future<String> myCustomGetAccessTokenMethod() async {
    final jsonString = await rootBundle.loadString(
      "Assets/notifications_key.json",
    );
    final accountCredentiaLs = auth.ServiceAccountCredentials.fromJson(
      jsonString,
    );
    final scopes = ["https://www.googleapis.com/auth/firebase.messaging"];
    final cLient = await auth.clientViaServiceAccount(
      accountCredentiaLs,
      scopes,
    );
    return cLient.credentials.accessToken.data;
  }

  // Send Notification Method
  static Future<void> myCustomSendNotificationMethod({
    required MyCustomUserModeL userModeL,
    required BuildContext context,
    required String message,
    String? groupName,
  }) async {
    final String accessToken = await myCustomGetAccessTokenMethod();
    if (!context.mounted) return;
    final header = {
      "Content-Type": "application/json",
      "Authorization": "Bearer $accessToken",
    };
    final body = {
      "to": userModeL.pushToken,
      "notification": {
        "title":
            groupName == null
                ? Provider.of<MyCustomProviderAPP>(
                  context,
                  listen: false,
                ).me!.userName
                : "$groupName : ${Provider.of<MyCustomProviderAPP>(context, listen: false).me!.userName}",
        "body": message,
      },
    };
    final request = await http.post(
      Uri.parse("https://fcm.googleapis.com/fcm/send"),
      headers: header,
      body: jsonEncode(body),
    );
  }
}
