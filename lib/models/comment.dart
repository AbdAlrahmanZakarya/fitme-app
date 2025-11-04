import 'package:firebase_auth/firebase_auth.dart';

class Comment {
  String commentId;
  String userId;
  String text;
  DateTime createAt;
  List<String> fans;
  Map<String, Reply> replies;

  Comment({
    required this.userId,
    required this.text,
    required this.createAt,
    this.commentId = '',
    required this.replies,
    required this.fans,
  });

  final uid = FirebaseAuth.instance.currentUser!.uid;

  bool get isFavorite {
    return fans.contains(uid);
  }

  Map<String, dynamic> toMap() {
    Map<String, dynamic> repliesMap = {};
    replies.forEach((key, value) {
      repliesMap[key] = value.toMap();
    });
    return {
      'userId': userId,
      'text': text,
      'createAt': createAt.toString(),
      'replies': repliesMap,
      'fans': fans,
    };
  }

  factory Comment.fromMap(Map<String, dynamic> map, String id) {
    Map<String, Reply> replies = {};
    Map<String, dynamic>.from(map['replies']).forEach((key, value) {
      replies[key] = Reply.fromMap(value, key);
    });
    return Comment(
      commentId: id,
      userId: map['userId'],
      text: map['text'] ?? '',
      createAt: DateTime.parse(map['createAt']),
      replies: replies,
      fans: List<String>.from(map['fans']),
    );
  }
}

class Reply {
  String id;
  String userId;
  String text;
  DateTime createAt;
  List<String> fans;

  // List replies;

  Reply({
    required this.id,
    required this.userId,
    required this.text,
    required this.createAt,
    required this.fans,
  });

  final uid = FirebaseAuth.instance.currentUser!.uid;

  bool get isFavorite {
    return fans.contains(uid);
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'text': text,
      'createAt': createAt.toString(),
      'fans': fans ,
    };
  }

  factory Reply.fromMap(Map<String, dynamic> map, replyId) {
    return Reply(
      id: replyId,
      userId: map['userId'],
      text: map['text'] ?? '',
      createAt: DateTime.parse(map['createAt']),
      fans: List<String>.from(map['fans']),
    );
  }
}
