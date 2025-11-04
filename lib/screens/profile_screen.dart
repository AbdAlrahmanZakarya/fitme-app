import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitme_app/models/user.dart';
import 'package:fitme_app/providers/post_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key, required this.userId}) : super(key: key);
  final String userId;

  Future<UserData> getUser(context) {
    return Provider.of<PostProvider>(context).getUserById(userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<UserData>(
        future: getUser(context),
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator.adaptive(),
            );
          } else if (snapshot.hasData) {
            return ProfileForm(userData: snapshot.data!);
          } else {
            return const Center(
              child: Text('There are an error. Please try again later.'),
            );
          }
        },
      ),
    );
  }
}

class ProfileForm extends StatelessWidget {
  const ProfileForm({Key? key, required this.userData}) : super(key: key);

  final UserData userData;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ClipOval(
                child: CachedNetworkImage(
                  imageUrl: userData.imageUrl,
                  placeholder: (context, url) => Image.asset('assets/images/profile.png'),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                  fit: BoxFit.cover,
                ),
              ),
              rowItem('0', 'Posts'),
              rowItem('0', 'Followers'),
              rowItem('0', 'Following'),
            ],
          ),
          Text(userData.fullName,style: const TextStyle(fontWeight: FontWeight.bold),),
        ],
      ),
    );
  }

  Widget rowItem(String topTxt, String bottomTxt) {
    return Column(
      children: [
        Text(topTxt),
        Text(bottomTxt),
      ],
    );
  }

// @override
// Widget build(BuildContext context) {
//   List<Post> posts = Provider.of<PostProvider>(context).getUserPosts(userData.userId);
//   var padding = MediaQuery.of(context).padding;
//   return CustomScrollView(
//     slivers: [
//       SliverAppBar(
//         pinned: true,
//         backgroundColor: Colors.red,
//         expandedHeight: 128 + padding.top + 70,
//         flexibleSpace: FlexibleSpaceBar(
//           title: Container(
//             height: 25,
//             child: FittedBox(child: Text(userData.fullName)),
//           ),
//           background: Container(
//             width: double.infinity,
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [
//                   Colors.red,
//                   Colors.orange,
//                 ],
//                 begin: Alignment.centerLeft,
//                 end: Alignment.centerRight,
//               ),
//             ),
//             child: Column(
//               children: [
//                 Container(
//                   margin: EdgeInsets.only(top: padding.top + 24),
//                   width: 128,
//                   height: 128,
//                   decoration: const BoxDecoration(
//                     shape: BoxShape.circle,
//                   ),
// child: ClipOval(
//   child: CachedNetworkImage(
//     imageUrl: userData.imageUrl,
//     placeholder: (context, url) =>
//         Image.asset('assets/images/profile.png'),
//     errorWidget: (context, url, error) => const Icon(Icons.error),
//     fit: BoxFit.cover,
//   ),
// ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//       SliverToBoxAdapter(
//         child: ListView.builder(
//           padding: EdgeInsets.only(bottom: padding.bottom),
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemBuilder: (ctx, index) {
//             return PostListTile(post: posts[index], isFiltered: true);
//           },
//           itemCount: posts.length,
//         ),
//       ),
//     ],
//   );

//   //   SafeArea(
//   //   top: false,
//   //   child: SingleChildScrollView(
//   //     child: Column(
//   //       children: [
//   //         Container(
//   //           // height: height * 0.4,
//   //           width: double.infinity,
//   //           decoration: const BoxDecoration(
//   //             gradient: LinearGradient(
//   //               colors: [
//   //                 Colors.red,
//   //                 Colors.orange,
//   //               ],
//   //               begin: Alignment.centerLeft,
//   //               end: Alignment.centerRight,
//   //             ),
//   //           ),
//   //           child: Column(
//   //             children: [
//   //               Container(
//   //                 margin:  EdgeInsets.only(top: topPadding+18),
//   //                 width: 128,
//   //                 height: 128,
//   //                 decoration: const BoxDecoration(
//   //                   shape: BoxShape.circle,
//   //                 ),
//   //                 child: ClipOval(
//   //                   child: CachedNetworkImage(
//   //                     imageUrl: userData.imageUrl,
//   //                     placeholder: (context, url) => Image.asset('assets/images/profile.png'),
//   //                     errorWidget: (context, url, error) => const Icon(Icons.error),
//   //                     fit: BoxFit.cover,
//   //                   ),
//   //                 ),
//   //               ),
//   //               SizedBox(
//   //                 height: 24,
//   //               ),
//   //               Text(
//   //                 userData.fullName,
//   //                 style: const TextStyle(
//   //                   fontSize: 24,
//   //                   fontWeight: FontWeight.bold,
//   //                   color: Colors.white
//   //                 ),
//   //               ),
//   //               SizedBox(
//   //                 height: 28,
//   //               ),
//   //             ],
//   //           ),
//   //         ),
//   //         ListView.builder(
//   //           padding: EdgeInsets.zero,
//   //           shrinkWrap: true,
//   //           physics: const NeverScrollableScrollPhysics(),
//   //           itemBuilder: (ctx, index) {
//   //             return PostListTile(post: posts[index]);
//   //           },
//   //           itemCount: posts.length,
//   //         ),
//   //       ],
//   //     ),
//   //   ),
//   // );
// }

}
