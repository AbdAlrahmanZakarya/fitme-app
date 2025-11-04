import 'package:fitme_app/models/post.dart';
import 'package:fitme_app/models/user.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitme_app/providers/post_provider.dart';
import 'package:fitme_app/screens/comments_screen.dart';
import 'package:fitme_app/screens/profile_screen.dart';
import 'package:fitme_app/services/time_ago.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PostListTile extends StatelessWidget {
  const PostListTile({Key? key, required this.post, this.isFiltered=false}) : super(key: key);
  final Post post;
  final bool isFiltered ;

  @override
  Widget build(BuildContext context) {
    final Publisher publisher =
        Provider.of<PostProvider>(context).publishersData[post.userId]!;
    final size = MediaQuery.of(context).size.height;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, right: 0, bottom: 4, left: 8),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap:isFiltered? null :() => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (ctx) => ProfileScreen(userId: post.userId)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 35,
                        height: 35,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                        ),
                        child: ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: publisher.imageUrl,
                            placeholder: (context, url) => Image.asset(
                                'assets/images/profile.png' /*,fit: BoxFit.cover,*/),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        publisher.fullName,
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.more_vert,
                ),
                splashColor: Colors.transparent,
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          height: (size / 5) * 2,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
          ),
          child: CachedNetworkImage(
            fit: BoxFit.cover,
            imageUrl: post.imageUrl,
            placeholder: (context, url) =>
                Image.asset('assets/images/placeholder_image.png'),
            errorWidget: (context, url, error) => const Icon(Icons.error),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4, right: 8, bottom: 8, left: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  TextButton(
                    style: ButtonStyle(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      minimumSize: MaterialStateProperty.all(Size.zero),
                      padding: MaterialStateProperty.all(EdgeInsets.zero),
                      overlayColor: MaterialStateColor.resolveWith(
                          (states) => Colors.transparent),
                    ),
                    onPressed: () async {
                      await Provider.of<PostProvider>(context, listen: false)
                          .toggleFavoriteStatue(post.postId);
                    },
                    child: post.isFavorite
                        ? const Icon(
                            Icons.favorite,
                            color: Colors.red,
                            size: 30,
                          )
                        : const Icon(
                            Icons.favorite_border,
                            color: Colors.grey,
                            size: 30,
                          ),
                  ),
                  IconButton(
                    splashColor: Colors.transparent,
                    onPressed: () {},
                    icon: const Icon(
                      Icons.messenger_outline_rounded,
                      size: 30,
                    ),
                  ),
                  IconButton(
                    splashColor: Colors.transparent,
                    onPressed: () {},
                    icon: const Icon(
                      Icons.send_rounded,
                      size: 30,
                    ),
                  ),
                ],
              ),
              Text(
                '${post.fans.length} likes',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: publisher.fullName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text: ' ${post.text}',
                      style: const TextStyle(fontWeight: FontWeight.normal),
                    ),
                  ],
                ),
              ),
              //if (widget.post.comments.isNotEmpty)
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (ctx) => CommentsScreen(postId: post.postId),
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.only(top: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'View comments',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              Text(TimeAgo.timeAgo(post.createAt)),
            ],
          ),
        )
      ],
    );
  }
}
