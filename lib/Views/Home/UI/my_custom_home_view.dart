import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:my_chat_app/Core/Widgets/my_custom_circle_progress_indicator.dart';
import 'package:my_chat_app/Firebase/my_custom_firebase_auth.dart';
import 'package:my_chat_app/ModeLs/my_custom_user_model.dart';
import 'package:my_chat_app/Provider/my_custom_provider_app.dart';
import 'package:my_chat_app/Views/Home/UI/my_custom_chats_home_view.dart';
import 'package:my_chat_app/Views/Home/UI/my_custom_contacts_home_view.dart';
import 'package:my_chat_app/Views/Home/UI/my_custom_groups_home_view.dart';
import 'package:my_chat_app/Views/Home/UI/my_custom_settings_home_view.dart';
import 'package:provider/provider.dart';

class MyCustomHomeView extends StatefulWidget {
  const MyCustomHomeView({super.key});

  @override
  State<MyCustomHomeView> createState() => _MyCustomHomeViewState();
}

class _MyCustomHomeViewState extends State<MyCustomHomeView> {
  int currentIndex = 0;
  final PageController pageControLLer = PageController();
  @override
  void initState() {
    super.initState();
    Provider.of<MyCustomProviderAPP>(
      context,
      listen: false,
    ).myCustomGetUserDataMethod();
    SystemChannels.lifecycle.setMessageHandler((message) {
      if (message.toString() == "AppLifecycleState.resumed") {
        MyCustomFirebaseAuth.myCustomUpdateActivatedTimeMethod(isOnLine: true);
      } else if (message.toString() == "AppLifecycleState.paused" ||
          message.toString() == "AppLifecycleState.inactive") {
        MyCustomFirebaseAuth.myCustomUpdateActivatedTimeMethod(isOnLine: false);
      }
      log("LifecycLe Message: $message");
      return Future.value(message);
    });
  }

  @override
  Widget build(BuildContext context) {
    MyCustomUserModeL? me = Provider.of<MyCustomProviderAPP>(context).me;
    return Scaffold(
      body:
          me == null
              ? const MyCustomCircLeProgressIndicator()
              : PageView(
                onPageChanged:
                    (vaLue) => setState(() {
                      currentIndex = vaLue;
                    }),
                physics: const BouncingScrollPhysics(),
                controller: pageControLLer,
                children: const [
                  MyCustomChatsHomeView(),
                  MyCustomGroupsHomeView(),
                  MyCustomContactsHomeView(),
                  MyCustomSettingsHomeView(),
                ],
              ),
      bottomNavigationBar: BottomNavigationBar(
        elevation: 0,
        selectedLabelStyle: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 15),
        backgroundColor: Colors.black,
        type: BottomNavigationBarType.fixed,
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
            pageControLLer.jumpToPage(index);
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: "Chats"),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: "Groups"),
          BottomNavigationBarItem(
            icon: Icon(Icons.contact_page),
            label: "Contacts",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: "Settings",
          ),
        ],
      ),
    );
  }
}
