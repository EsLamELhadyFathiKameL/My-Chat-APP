class MyCustomGroupModeL {
  final String? groupID;
  final String? groupName;
  final String? groupImage;
  List<String>? groupMembers;
  final List<String>? groupAdmins;
  final String? lastMessage;
  final String? lastMessageTime;
  final String? createdAt;

  MyCustomGroupModeL({
    required this.groupID,
    required this.groupName,
    required this.groupImage,
    required this.groupMembers,
    required this.groupAdmins,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.createdAt,
  });

  factory MyCustomGroupModeL.fromJson(Map<String, dynamic> json) {
    return MyCustomGroupModeL(
      groupID: json["groupID"] ?? "",
      groupName: json["groupName"] ?? "",
      groupImage: json["groupImage"] ?? "",
      groupMembers:
          (json["groupMembers"] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList(),
      groupAdmins:
          (json["groupAdmins"] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList(),
      lastMessage: json["lastMessage"] ?? "",
      lastMessageTime: json["lastMessageTime"],
      createdAt: json["createdAt"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "groupID": groupID,
      "groupName": groupName,
      "groupImage": groupImage,
      "groupMembers": groupMembers,
      "groupAdmins": groupAdmins,
      "lastMessage": lastMessage,
      "lastMessageTime": lastMessageTime,
      "createdAt": createdAt,
    };
  }
}
