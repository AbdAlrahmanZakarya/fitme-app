// ignore_for_file: avoid_print

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fitme_app/models/comment.dart';
import 'package:fitme_app/models/user.dart';
import 'package:flutter/material.dart';

class CommentProvider with ChangeNotifier {
  String currentUser = FirebaseAuth.instance.currentUser!.uid;
  List<Comment>? comments = [];
  Map<String, Publisher> repliersData = {};
  bool isLoading = false;

  Future<void> addComment(String postId, String userId, String text) async {
    String _randomId = FirebaseFirestore.instance.collection('test').doc().id;
    try {
      var comment = Comment(
        commentId: _randomId,
        userId: userId,
        text: text,
        createAt: DateTime.now(),
        replies: {},
        fans: [],
      );

      await FirebaseFirestore.instance.collection('comments').doc(postId).set(
        {
          _randomId: comment.toMap(),
        },
        SetOptions(merge: true),
      );
      comments!.add(comment);
      notifyListeners();
    } catch (e) {
      print(e);
      //Toast(e.toString);
      notifyListeners();
    }
  }

  Future<void> addReply(
      String postId, String commentId, String userId, String text) async {
    String _randomId = FirebaseFirestore.instance.collection('test').doc().id;
    try {
      var reply = Reply(
        id: _randomId,
        userId: userId,
        text: text,
        createAt: DateTime.now(),
        fans: [],
      );

      await FirebaseFirestore.instance.collection('comments').doc(postId).set({
        commentId: {
          'replies': {_randomId: reply.toMap()}
        },
      }, SetOptions(merge: true));
      print('OK1');
      var commentIndex =
          comments!.indexWhere((comment) => comment.commentId == commentId);
      print('OK2');
      comments![commentIndex].replies[_randomId] = reply;
      print('OK3');
      notifyListeners();
    } catch (e) {
      print(' ______________________$e ');
      notifyListeners();
    }
  }

  Future<void> getComments(String postId) async {
    try {
      comments = [];
      isLoading = true;
      final commentsData = await FirebaseFirestore.instance
          .collection('comments')
          .doc(postId)
          .get();
      if (!repliersData.containsKey(currentUser)) {
        repliersData[currentUser] =
            Publisher.fromUserData(await getUserById(currentUser), currentUser);
      }

      List<Comment> _loadedComments = [];
      if (commentsData.exists) {
        commentsData.data()!.forEach((key, value) {
          _loadedComments.add(Comment.fromMap(value, key));
        });

        for (var comment in _loadedComments) {
          if (!repliersData.containsKey(comment.userId)) {
            repliersData[comment.userId] = Publisher.fromUserData(
                await getUserById(comment.userId), comment.userId);
          }
          await Future.forEach(comment.replies.values, (Reply value) async {
            if (!repliersData.containsKey(value.userId)) {
              repliersData[value.userId] = Publisher.fromUserData(
                await getUserById(value.userId),
                value.userId,
              );
            }
          });
        }
      }

      comments = _loadedComments;
      comments!.sort((a, b) {
        return a.createAt.compareTo(b.createAt);
      });
      isLoading = false;
      notifyListeners();
    } catch (e) {
      print(e);
      isLoading = false;
      comments = null;
      notifyListeners();
    }
  }

  Future<UserData> getUserById(String id) async {
    try {
      final user =
          await FirebaseFirestore.instance.collection('users').doc(id).get();
      if (user.data() != null) {
        return UserData.fromMap(user.data()!, id);
      } else {
        throw 'User not found';
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> toggleCommentFavoriteStatue(String postId, String commentId,
      [String? replyId]) async {
    final postDoc =
        FirebaseFirestore.instance.collection('comments').doc(postId);

    var commentIndex =
        comments!.indexWhere((comment) => comment.commentId == commentId);
    bool oldVal = replyId == null
        ? comments![commentIndex].isFavorite
        : comments![commentIndex].replies[replyId]!.isFavorite;

    if (oldVal) {
      try {
        if (replyId == null) {
          comments![commentIndex]
              .fans
              .removeWhere((element) => element == currentUser);
        } else {
          comments![commentIndex]
              .replies[replyId]!
              .fans
              .removeWhere((element) => element == currentUser);
        }
        notifyListeners();
        await postDoc.update({
          replyId == null
                  ? '$commentId.fans'
                  : '$commentId.replies.$replyId.fans':
              FieldValue.arrayRemove([currentUser])
        });
      } catch (e) {
        comments![commentIndex].fans.add(currentUser);
      }
    } else {
      try {
        if (replyId == null) {
          comments![commentIndex].fans.add(currentUser);
        } else {
          comments![commentIndex].replies[replyId]!.fans.add(currentUser);
        }
        notifyListeners();
        await postDoc.update({
          replyId == null
                  ? '$commentId.fans'
                  : '$commentId.replies.$replyId.fans':
              FieldValue.arrayUnion([currentUser])
        });
      } catch (e) {
        print(e);
        comments![commentIndex]
            .fans
            .removeWhere((element) => element == currentUser);
      }
    }
    notifyListeners();
  }
}
