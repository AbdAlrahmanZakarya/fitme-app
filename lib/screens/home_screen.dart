import 'package:firebase_auth/firebase_auth.dart';
import 'package:fitme_app/models/post.dart';
import 'package:fitme_app/providers/post_provider.dart';
import 'package:fitme_app/widgets/post_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<PostProvider>(context, listen: false).getPosts();
  }

  @override
  Widget build(BuildContext context) {
    List<Post>? posts = Provider.of<PostProvider>(context).posts;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        // elevation: 1,
        actions: [
          IconButton(
            onPressed: () async {
              try {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                await GoogleSignIn().signOut();
                await FirebaseAuth.instance.signOut();

                Navigator.of(context).pushReplacementNamed('signIn');
              } catch (e) {
                print(e);

                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('There are an error. Please try again'),
                ));
              }
            },
            icon: const Icon(Icons.exit_to_app),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          return Provider.of<PostProvider>(context, listen: false).getPosts();
        },
        child: posts == null
            ? const Center(child: Text('we can\'t get the post '))
            : posts.isEmpty
                ? const Center(
                    child: CircularProgressIndicator.adaptive(),
                  )
                : ListView.builder(
          padding: const EdgeInsets.only(top: 4),
                    itemBuilder: (ctx, index) {
                      return PostListTile(
                        post: posts[index],
                      );
                    },
                    itemCount: posts.length,
                  ),
      ),
    );
  }
}
