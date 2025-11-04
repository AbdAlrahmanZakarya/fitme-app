import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';

class Post {
  String postId;
  String userId;
  String text;
  String imageUrl;
  DateTime createAt;
  List<String> fans;

  Post({
    required this.userId,
    required this.text,
    required this.imageUrl,
    required this.createAt,
    required this.fans,
    this.postId = '',
  });

  final user = FirebaseAuth.instance.currentUser;

  bool get isFavorite {
    return fans.contains(user!.uid);
  }

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'imageUrl': imageUrl,
      'createAt': createAt.toString(),
      'userId': userId,
      'fans': fans,
    };
  }

  factory Post.fromMap(Map<String, dynamic> map, String postId) {
    return Post(
      postId: postId,
      userId: map['userId'],
      text: map['text'],
      imageUrl: map['imageUrl'],
      createAt: DateTime.parse(map['createAt']),
      fans: List<String>.from(map['fans']),
    );
  }

  String toJson() => json.encode(toMap());

  factory Post.fromJson(String source, String postId) =>
      Post.fromMap(json.decode(source), postId);
}
