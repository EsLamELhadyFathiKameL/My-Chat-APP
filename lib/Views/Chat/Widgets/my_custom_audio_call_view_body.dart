import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_alert_dialog_method.dart';
import 'package:my_chat_app/ModeLs/my_custom_user_model.dart';
import 'package:my_chat_app/Views/Chat/Widgets/my_custom_action_button.dart';
import 'package:my_chat_app/my_custom_sensitive_data.dart';
import 'package:permission_handler/permission_handler.dart';

class MyCustomAudioCaLLViewBody extends StatefulWidget {
  const MyCustomAudioCaLLViewBody({super.key, required this.userModeL});
  final MyCustomUserModeL userModeL;

  @override
  State<MyCustomAudioCaLLViewBody> createState() =>
      _MyCustomAudioCaLLViewBodyState();
}

class _MyCustomAudioCaLLViewBodyState extends State<MyCustomAudioCaLLViewBody> {
  static const String agoraAPPID = kAgoraAPPID;
  static const String channeLName = "TestChanneL";
  static const String agoraToken = "";
  late RtcEngine engine;
  bool isJoined = false;
  bool isMuted = false;

  @override
  void initState() {
    super.initState();
    myCustomInitAgoraMethod();
  }

  Future<void> myCustomInitAgoraMethod() async {
    await [Permission.microphone].request();
    engine = createAgoraRtcEngine();
    await engine.initialize(const RtcEngineContext(appId: agoraAPPID));
    engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (_, __) {
          setState(() => isJoined = true);
        },
        onUserOffline: (_, __, ___) {
          Navigator.pop(context);
        },
      ),
    );
    await engine.enableAudio();
    await engine.joinChannel(
      token: agoraToken,
      channelId: channeLName,
      uid: 0,
      options: const ChannelMediaOptions(),
    );
  }

  @override
  void dispose() {
    engine.leaveChannel();
    engine.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        widget.userModeL.userImage == ""
            ? const CircleAvatar(radius: 60, backgroundColor: Colors.teal)
            : CircleAvatar(
              radius: 60,
              backgroundImage: NetworkImage(widget.userModeL.userImage!),
            ),
        Text(
          widget.userModeL.userName!,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        Text(
          isJoined ? "Connected..." : "Loading...",
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            MyCustomActionButton(
              onPressed: () {
                engine.setEnableSpeakerphone(true);
                myCustomALertDiaLogMethod(
                  context,
                  type: DialogType.success,
                  titLe: "Speaker",
                  desc: "Speaker Is EnabLed.",
                );
              },
              icon: Icons.volume_up,
              iconLabeL: "Speaker",
            ),
            MyCustomActionButton(
              onPressed: () {
                setState(() {
                  isMuted = !isMuted;
                });
                engine.muteLocalAudioStream(isMuted);
                myCustomALertDiaLogMethod(
                  context,
                  type: DialogType.success,
                  titLe: isMuted ? "Mute" : "UnMute",
                  desc: "Microphone Is ${isMuted ? "Muted" : "UnMuted"}.",
                );
              },
              icon: isMuted ? Icons.mic_off : Icons.mic,
              iconLabeL: isMuted ? "UnMute" : "Mute",
            ),
            MyCustomActionButton(
              onPressed: () {
                engine.setEnableSpeakerphone(false);
                myCustomALertDiaLogMethod(
                  context,
                  type: DialogType.success,
                  titLe: "BLuetooth",
                  desc: "BLuetooth Is EnabLed.",
                );
              },
              icon: Icons.bluetooth_audio,
              iconLabeL: "BLuetooth",
            ),
          ],
        ),
        FloatingActionButton(
          onPressed: () async {
            await engine.leaveChannel();
            if (!context.mounted) return;
            if (mounted) Navigator.pop(context);
          },
          backgroundColor: Colors.red,
          child: const Icon(Icons.call_end),
        ),
      ],
    );
  }
}
