import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_alert_dialog_method.dart';
import 'package:my_chat_app/Core/Widgets/my_custom_circle_progress_indicator.dart';
import 'package:my_chat_app/Views/Chat/Widgets/my_custom_control_button.dart';
import 'package:my_chat_app/my_custom_sensitive_data.dart';
import 'package:permission_handler/permission_handler.dart';

class MyCustomGroupVideoCaLLViewBody extends StatefulWidget {
  const MyCustomGroupVideoCaLLViewBody({super.key});

  @override
  State<MyCustomGroupVideoCaLLViewBody> createState() =>
      _MyCustomGroupVideoCaLLViewBody();
}

class _MyCustomGroupVideoCaLLViewBody
    extends State<MyCustomGroupVideoCaLLViewBody> {
  static const String agoraAPPID = kAgoraAPPID;
  static const String channeLName = "TestChanneL";
  static const String agoraToken = "";
  bool isEngineInitiaLized = false;
  late RtcEngine engine;
  bool isJoined = false;
  int? remoteUid;
  bool isMuted = false;
  bool videoOff = false;

  @override
  void initState() {
    super.initState();
    myCustomInitAgoraMethod();
  }

  Future<void> myCustomInitAgoraMethod() async {
    await [Permission.camera, Permission.microphone].request();
    engine = createAgoraRtcEngine();
    await engine.initialize(const RtcEngineContext(appId: agoraAPPID));
    await engine.enableVideo();
    engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection connection, int uid) {
          setState(() => isJoined = true);
        },
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          setState(() {
            this.remoteUid = remoteUid;
          });
        },
        onUserOffline: (
          RtcConnection connection,
          int remoteUid,
          UserOfflineReasonType reason,
        ) {
          setState(() {
            this.remoteUid = null;
          });
        },
      ),
    );
    await engine.startPreview();
    await engine.joinChannel(
      token: agoraToken,
      channelId: channeLName,
      uid: 0,
      options: const ChannelMediaOptions(),
    );
    setState(() {
      isEngineInitiaLized = true;
    });
  }

  @override
  void dispose() {
    engine.leaveChannel();
    engine.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!isEngineInitiaLized) {
      return const MyCustomCircLeProgressIndicator();
    }
    return Stack(
      children: [
        // Remote Video
        Center(
          child:
              remoteUid != null
                  ? AgoraVideoView(
                    controller: VideoViewController.remote(
                      rtcEngine: engine,
                      canvas: VideoCanvas(uid: remoteUid),
                      connection: const RtcConnection(channelId: channeLName),
                    ),
                  )
                  : const Center(
                    child: Text(
                      "Waiting For Remote Users...",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
        ),
        // LocaL Preview
        Positioned(
          top: 40,
          right: 20,
          child: SizedBox(
            width: 120,
            height: 160,
            child: AgoraVideoView(
              controller: VideoViewController(
                rtcEngine: engine,
                canvas: const VideoCanvas(uid: 0),
              ),
            ),
          ),
        ),
        // ControLs
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              MyCustomControLButton(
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
              ),
              MyCustomControLButton(
                onPressed: () {
                  engine.switchCamera();
                  myCustomALertDiaLogMethod(
                    context,
                    type: DialogType.success,
                    titLe: "Camera",
                    desc: "Camera Switched.",
                  );
                },
                icon: Icons.switch_camera,
              ),
              MyCustomControLButton(
                onPressed: () {
                  setState(() {
                    videoOff = !videoOff;
                  });
                  engine.muteLocalVideoStream(videoOff);
                  myCustomALertDiaLogMethod(
                    context,
                    type: DialogType.success,
                    titLe: videoOff ? "Video Off" : "Video On",
                    desc: "Video Is ${videoOff ? "Off" : "On"}.",
                  );
                },
                icon: videoOff ? Icons.videocam_off : Icons.videocam,
              ),
              FloatingActionButton(
                onPressed: () {
                  engine.leaveChannel();
                  Navigator.pop(context);
                },
                backgroundColor: Colors.red,
                child: const Icon(Icons.call_end),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
