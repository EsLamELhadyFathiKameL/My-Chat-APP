class MyCustomMessageModeL {
  final String? messageID;
  final String? message;
  final String? senderID;
  final String? receiverID;
  final String? messageType;
  final String? messageStatus;
  final String? messageCreatedAt;
  final bool? isEdited;

  MyCustomMessageModeL({
    required this.messageID,
    required this.message,
    required this.senderID,
    required this.receiverID,
    required this.messageType,
    required this.messageStatus,
    required this.messageCreatedAt,
    this.isEdited,
  });
  factory MyCustomMessageModeL.fromJson(Map<String, dynamic> json) {
    return MyCustomMessageModeL(
      messageID: json["messageID"] ?? "",
      message: json["message"] ?? "",
      senderID: json["senderID"] ?? "",
      receiverID: json["receiverID"] ?? "",
      messageType: json["messageType"] ?? "",
      messageStatus: json["messageStatus"] ?? "",
      messageCreatedAt: json["messageCreatedAt"],
      isEdited: json["isEdited"] ?? false,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      "messageID": messageID,
      "message": message,
      "senderID": senderID,
      "receiverID": receiverID,
      "messageType": messageType,
      "messageStatus": messageStatus,
      "messageCreatedAt": messageCreatedAt,
      "isEdited": isEdited,
    };
  }
}
