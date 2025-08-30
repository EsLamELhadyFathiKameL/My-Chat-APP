import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_build_app_bar_method.dart';
import 'package:my_chat_app/Core/Functions/my_custom_navigation_method.dart';
import 'package:my_chat_app/Views/Home/UI/my_custom_create_group_view.dart';
import 'package:my_chat_app/Views/Home/Widgets/my_custom_groups_home_view_body.dart';

class MyCustomGroupsHomeView extends StatelessWidget {
  const MyCustomGroupsHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: myCustomBuiLdAppBarMethod(
          context,
          titLe: "Groups",
          isBackButton: false,
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            myCustomNavigationMethod(context, const MyCustomCreateGroupView());
          },
          backgroundColor: Colors.teal,
          child: const Icon(Icons.group_add),
        ),
        body: const MyCustomGroupsHomeViewBody(),
      ),
    );
  }
}
