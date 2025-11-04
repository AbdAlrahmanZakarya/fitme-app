import 'dart:convert';

class Publisher {
  String userId;
  String imageUrl;
  String fName;
  String lName;

  Publisher({
    required this.userId,
    required this.imageUrl,
    required this.fName,
    required this.lName,
  });

  String get fullName {
    return '$fName $lName';
  }

  Map<String, dynamic> toJson() {
    return {
      "userId": userId,
      "imageUrl": imageUrl,
      "fName": fName,
      "lName": lName,
    };
  }

  factory Publisher.fromJson(Map<String, dynamic> json) {
    return Publisher(
      userId: json["userId"],
      imageUrl: json["imageUrl"],
      fName: json["fName"],
      lName: json["lName"],
    );
  }

  factory Publisher.fromUserData(UserData userData, String id) {
    return Publisher(
      userId: id,
      imageUrl: userData.imageUrl,
      fName: userData.fName,
      lName: userData.lName,
    );
  }
//

}

class UserData {
  String userId;
  String fName;
  String lName;
  double weight;
  String weightUnit;
  double height;
  DateTime birthday;
  String imageUrl;

  UserData({
    this.userId = '',
    required this.fName,
    required this.lName,
    required this.weight,
    required this.weightUnit,
    required this.height,
    required this.birthday,
    this.imageUrl = '',
  });


  String get fullName {
    return '$fName $lName';
  }

  Map<String, dynamic> toMap(String url) {
    return {
      'fName': fName,
      'lName': lName,
      'weight': weight,
      'weightUnit': weightUnit,
      'height': height,
      'birthday': birthday.toString(),
      'imageUrl': url,
    };
  }

  factory UserData.fromMap(Map<String, dynamic> map, String userId) {
    return UserData(
      userId: userId,
      fName: map['fName'] ?? '',
      lName: map['lName'] ?? '',
      weight: map['weight']?.toDouble() ?? 0.0,
      weightUnit: map['weightUnit'] ?? '',
      height: map['height']?.toDouble() ?? 0.0,
      birthday: DateTime.parse(map['birthday']),
      imageUrl: map['imageUrl'] ?? '',
    );
  }
}
