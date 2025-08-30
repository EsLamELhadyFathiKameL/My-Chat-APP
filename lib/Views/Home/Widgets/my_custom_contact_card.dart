import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_navigation_method.dart';
import 'package:my_chat_app/Firebase/my_custom_firebase_database.dart';
import 'package:my_chat_app/ModeLs/my_custom_user_model.dart';
import 'package:my_chat_app/Views/Chat/UI/my_custom_chat_view.dart';

class MyCustomContactCard extends StatelessWidget {
  const MyCustomContactCard({super.key, required this.userModeL});
  final MyCustomUserModeL userModeL;
  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading:
            userModeL.userImage == ""
                ? const CircleAvatar(backgroundColor: Colors.teal)
                : CircleAvatar(
                  backgroundImage: NetworkImage(userModeL.userImage!),
                ),
        title: Text(
          userModeL.userName!,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          userModeL.userInfo!,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          onPressed: () async {
            List<String> members = [
              userModeL.userID!,
              FirebaseAuth.instance.currentUser!.uid,
            ]..sort((a, b) => a.compareTo(b));
            await MyCustomFirebaseDatabase.myCustomCreateChatRoomMethod(
              emaiL: userModeL.userEmaiL!,
            );
            if (!context.mounted) return;
            myCustomNavigationMethod(
              context,
              MyCustomChatView(
                chatRoomID: members.toString(),
                userModeL: userModeL,
              ),
            );
          },
          icon: const Icon(Icons.message),
        ),
      ),
    );
  }
}
