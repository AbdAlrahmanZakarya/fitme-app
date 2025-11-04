import 'package:cached_network_image/cached_network_image.dart';
import 'package:comment_tree/widgets/comment_tree_widget.dart';
import 'package:comment_tree/widgets/tree_theme_data.dart';
import 'package:fitme_app/models/comment.dart';
import 'package:fitme_app/models/user.dart';
import 'package:fitme_app/providers/comment_provider.dart';
import 'package:fitme_app/services/time_ago.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CommentWidget extends StatelessWidget {
  const CommentWidget(
      {Key? key, required this.index, required this.addReply, required this.postId})
      : super(key: key);
  final int index;
  final String postId;

  final void Function({
    required String commentId,
    required String postId,
    required String replyingTo,
  }) addReply;

  @override
  Widget build(BuildContext context) {
    final Comment comment = Provider.of<CommentProvider>(context).comments![index];
    final Publisher commentPublisher =
        Provider.of<CommentProvider>(context).repliersData[comment.userId]!;
    final Map<String, Publisher> repliesPublisher =
        Provider.of<CommentProvider>(context).repliersData;

    return CommentTreeWidget<Comment, Reply>(
      comment,
      comment.replies.values.toList()..sort((a,b)=> a.createAt.compareTo(b.createAt)),
      treeThemeData: TreeThemeData(lineColor:comment.replies.isEmpty? Colors.transparent :Colors.grey[300]!, lineWidth: 1),
      avatarRoot: (context, data) => PreferredSize(
        child: Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
          ),
          child: ClipOval(
            child: CachedNetworkImage(
              imageUrl: commentPublisher.imageUrl,
              placeholder: (context, url) => Image.asset('assets/images/profile.png'),
              errorWidget: (context, url, error) => const Center(child: Icon(Icons.error)),
              fit: BoxFit.cover,
            ),
          ),
        ),
        preferredSize: const Size.fromRadius(22),
      ),
      avatarChild: (context, data) => PreferredSize(
        child: Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
          ),
          child: ClipOval(
            child: CachedNetworkImage(
              imageUrl: repliesPublisher[data.userId]!.imageUrl,
              placeholder: (context, url) => Image.asset('assets/images/profile.png'),
              errorWidget: (context, url, error) => const Icon(Icons.error),
              fit: BoxFit.cover,
            ),
          ),
        ),
        preferredSize: const Size.fromRadius(12),
      ),
      contentRoot: (context, data) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            decoration: BoxDecoration(
                color: Colors.grey[100], borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  commentPublisher.fullName,
                  style: Theme.of(context)
                      .textTheme
                      .caption!
                      .copyWith(fontWeight: FontWeight.w700, color: Colors.black),
                ),
                const SizedBox(
                  height: 4,
                ),
                Text(
                  data.text,
                  style: Theme.of(context)
                      .textTheme
                      .caption!
                      .copyWith(fontWeight: FontWeight.w500, color: Colors.black),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                const SizedBox(
                  width: 8,
                ),
                Text(
                  TimeAgo.timeAgoOneLetter(data.createAt),
                  style: Theme.of(context)
                      .textTheme
                      .caption!
                      .copyWith(color: Colors.grey[700], fontWeight: FontWeight.bold),
                ),
                const SizedBox(
                  width: 24,
                ),
                TextButton(
                  onPressed: () => Provider.of<CommentProvider>(context, listen: false)
                      .toggleCommentFavoriteStatue(postId, data.commentId),
                  child: Text(
                    'Like',
                    style: Theme.of(context).textTheme.caption!.copyWith(
                          color: data.isFavorite ? Colors.blue : Colors.grey[700],
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                const SizedBox(
                  width: 24,
                ),
                if (data.fans.isNotEmpty)
                  Text(
                    '${data.fans.length} Like${data.fans.length > 1 ? 's' : ''}',
                    style: Theme.of(context)
                        .textTheme
                        .caption!
                        .copyWith(color: Colors.grey[700], fontWeight: FontWeight.bold),
                  ),
                if (data.fans.isNotEmpty)
                  const SizedBox(
                    width: 24,
                  ),
                TextButton(
                  onPressed: () {
                    addReply(
                      commentId: comment.commentId,
                      postId: postId,
                      replyingTo: commentPublisher.fullName,
                    );
                  },
                  child: Text(
                    'Reply',
                    style: Theme.of(context)
                        .textTheme
                        .caption!
                        .copyWith(color: Colors.grey[700], fontWeight: FontWeight.bold),
                  ),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
      contentChild: (context, data) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            decoration: BoxDecoration(
                color: Colors.grey[100], borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  repliesPublisher[data.userId]!.fullName,
                  style: Theme.of(context)
                      .textTheme
                      .caption
                      ?.copyWith(fontWeight: FontWeight.w600, color: Colors.black),
                ),
                const SizedBox(
                  height: 4,
                ),
                Text(
                  data.text,
                  style: Theme.of(context)
                      .textTheme
                      .caption
                      ?.copyWith(fontWeight: FontWeight.w400, color: Colors.black),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                const SizedBox(
                  width: 8,
                ),
                Text(
                  TimeAgo.timeAgoOneLetter(data.createAt),
                  style: Theme.of(context)
                      .textTheme
                      .caption!
                      .copyWith(color: Colors.grey[700], fontWeight: FontWeight.bold),
                ),
                const SizedBox(
                  width: 24,
                ),
                TextButton(
                  onPressed: () => Provider.of<CommentProvider>(context, listen: false)
                      .toggleCommentFavoriteStatue(postId, comment.commentId, data.id),
                  child: Text(
                    'Like',
                    style: Theme.of(context).textTheme.caption!.copyWith(
                          color: data.isFavorite ? Colors.blue : Colors.grey[700],
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                const SizedBox(
                  width: 24,
                ),
                if (data.fans.isNotEmpty)
                  Text(
                    '${data.fans.length} Like${data.fans.length > 1 ? 's' : ''}',
                    style: Theme.of(context)
                        .textTheme
                        .caption!
                        .copyWith(color: Colors.grey[700], fontWeight: FontWeight.bold),
                  ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
