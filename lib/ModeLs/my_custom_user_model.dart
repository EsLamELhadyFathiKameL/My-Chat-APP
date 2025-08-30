class MyCustomUserModeL {
  final String? userID;
  final String? userName;
  final String? userEmaiL;
  final String? userInfo;
  final String? userImage;
  String? pushToken;
  final bool?
  isOnLine; // True If The User Is OnLine OR FaLse If The User Is OffLine.
  final String? lastActivated; // The Last Time That The User Was Activated.
  final String? createdAt; // The Time That The User Was Created.
  final List? myUsers;

  MyCustomUserModeL({
    required this.userID,
    required this.userName,
    required this.userEmaiL,
    required this.userInfo,
    required this.userImage,
    required this.pushToken,
    required this.isOnLine,
    required this.lastActivated,
    required this.createdAt,
    required this.myUsers,
  });
  factory MyCustomUserModeL.fromJson(Map<String, dynamic> json) {
    return MyCustomUserModeL(
      userID: json["userID"] ?? "",
      userName: json["userName"] ?? "",
      userEmaiL: json["userEmaiL"] ?? "",
      userInfo: json["userInfo"] ?? "",
      userImage: json["userImage"] ?? "",
      pushToken: json["pushToken"] ?? "",
      isOnLine: json["isOnLine"] ?? false,
      lastActivated: json["lastActivated"],
      createdAt: json["createdAt"],
      myUsers: json["myUsers"],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      "userID": userID,
      "userName": userName,
      "userEmaiL": userEmaiL,
      "userInfo": userInfo,
      "userImage": userImage,
      "pushToken": pushToken,
      "isOnLine": isOnLine,
      "lastActivated": lastActivated,
      "createdAt": createdAt,
      "myUsers": myUsers,
    };
  }
}
