import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';

class MyCustomEmojiPicker extends StatelessWidget {
  const MyCustomEmojiPicker({super.key, required this.messageControLLer});

  final TextEditingController messageControLLer;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: EmojiPicker(
          onEmojiSelected: (category, emoji) {
            messageControLLer.text += emoji.emoji;
          },
          config: const Config(
            height: 250,
            categoryViewConfig: CategoryViewConfig(
              backgroundColor: Colors.blue,
              indicatorColor: Colors.white,
              iconColor: Colors.white,
              iconColorSelected: Colors.white,
            ),
            searchViewConfig: SearchViewConfig(
              backgroundColor: Colors.blue,
              buttonIconColor: Colors.white,
              hintText: "Search Emoji",
              hintTextStyle: TextStyle(color: Colors.white, fontSize: 20),
            ),
            emojiViewConfig: EmojiViewConfig(
              columns: 7,
              emojiSizeMax: 35,
              backgroundColor: Colors.transparent,
              noRecents: Text(
                "No Recents",
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
