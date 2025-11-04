// ignore_for_file: avoid_print

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fitme_app/models/post.dart';
import 'package:fitme_app/models/user.dart';
import 'package:flutter/material.dart';

class PostProvider with ChangeNotifier {
  List<Post>? posts = [];
  Map<String, Publisher> publishersData = {};

  Future<void> getPosts() async {
    try {
      posts = [];
      final postsData = await FirebaseFirestore.instance
          .collection('posts')
          .orderBy('createAt', descending: true)
          .get();
      final List<Post> _loadedPosts = [];
      for (var element in postsData.docs) {
        if (!publishersData.containsKey(element.data()['userId'])) {
          publishersData[element.data()['userId']] = Publisher.fromUserData(
            await getUserById(element.data()['userId']),
            element.id,
          );
        }
        _loadedPosts.add(Post.fromMap(element.data(), element.id));
      }

      posts = _loadedPosts;
      notifyListeners();
    } catch (e) {
      print(e);
      posts = null;
      notifyListeners();
    }
  }

  addPost() async {
    var y = {
      'text': 'post1',
      'imageUrl':
          'https://firebasestorage.googleapis.com/v0/b/fitme-app-55303.appspot.com/o/Users%20Images%2F38GQ0iKXB7Sa8jmrIZYPtv4XSd32.jpg?alt=media&token=65708b41-eb29-45ab-be9c-1f859a7a782f',
      'createAt': DateTime.now(),
      'userId': 'Tv9cUo1vhvPQUAPN0Bl2It9A4Sa2',
      'fans': [],
    };
    var post1 = Post(
      userId: 'Tv9cUo1vhvPQUAPN0Bl2It9A4Sa2',
      text: 'post1',
      imageUrl:
          'https://firebasestorage.googleapis.com/v0/b/fitme-app-55303.appspot.com/o/Users%20Images%2FAQqCDqb1kCP387zpR7MB0eRQt8b2.jpg?alt=media&token=5bfb7ac8-7030-4f04-bc72-1d8d66712bb1',
      createAt: DateTime.now(),
      fans: [],
    );

    var x1 =
        await FirebaseFirestore.instance.collection('posts').add(post1.toMap());
    post1.postId = x1.id;
    posts!.add(post1);

    var post2 = Post(
      userId: '38GQ0iKXB7Sa8jmrIZYPtv4XSd32',
      text: 'post2',
      imageUrl:
          'https://firebasestorage.googleapis.com/v0/b/fitme-app-55303.appspot.com/o/Users%20Images%2F38GQ0iKXB7Sa8jmrIZYPtv4XSd32.jpg?alt=media&token=65708b41-eb29-45ab-be9c-1f859a7a782f',
      createAt: DateTime.now(),
      fans: [],
    );

    var x2 =
        await FirebaseFirestore.instance.collection('posts').add(post2.toMap());
    post2.postId = x2.id;
    posts!.add(post2);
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

  Future<void> toggleFavoriteStatue(String postId) async {
    String userId = FirebaseAuth.instance.currentUser!.uid;
    final postDoc = FirebaseFirestore.instance.collection('posts').doc(postId);
    final postIndex = posts!.indexWhere((post) => post.postId == postId);
    final bool oldVal = posts![postIndex].isFavorite;

    if (oldVal) {
      try {
        posts![postIndex].fans.removeWhere((element) => element == userId);
        notifyListeners();
        await postDoc.update({
          'fans': FieldValue.arrayRemove([userId])
        });
        print('OK1');
      } catch (e) {
        print('2' + e.toString());
        posts![postIndex].fans.add(userId);
      }
    } else {
      try {
        posts![postIndex].fans.add(userId);
        notifyListeners();
        await postDoc.update({
          'fans': FieldValue.arrayUnion([userId])
        });
        print('OK2');
      } catch (e) {
        print('2' + e.toString());
        posts![postIndex].fans.removeWhere((element) => element == userId);
      }
    }
    notifyListeners();
    print('OK');
  }

  List<Post> getUserPosts(String userId) {
    return posts!.where((element) => element.userId == userId).toList();
  }
}
