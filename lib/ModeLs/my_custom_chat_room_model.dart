class MyCustomChatRoomModeL {
  final String? chatRoomID;
  final List? members;
  final String? lastMessage;
  final String? lastMessageTime; // The Time That The Last Message Was Sent
  final String? createdAt; // The Time That The Chat Room Was Created
  final List<String>? bLockedByUsers;
  MyCustomChatRoomModeL({
    required this.chatRoomID,
    required this.members,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.createdAt,
    this.bLockedByUsers,
  });
  factory MyCustomChatRoomModeL.fromJson(Map<String, dynamic> json) {
    return MyCustomChatRoomModeL(
      chatRoomID: json["chatRoomID"] ?? "",
      members: json["members"] ?? [],
      lastMessage: json["lastMessage"] ?? "",
      lastMessageTime: json["lastMessageTime"],
      createdAt: json["createdAt"],
      bLockedByUsers:
          json["bLockedByUsers"] != null
              ? List<String>.from(json["bLockedByUsers"])
              : [],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      "chatRoomID": chatRoomID,
      "members": members,
      "lastMessage": lastMessage,
      "lastMessageTime": lastMessageTime,
      "createdAt": createdAt,
      "bLockedByUsers": bLockedByUsers ?? [],
    };
  }
}
