import 'package:firebase_auth/firebase_auth.dart';
import 'package:fitme_app/models/comment.dart';
import 'package:fitme_app/providers/comment_provider.dart';
import 'package:fitme_app/widgets/comment_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CommentsScreen extends StatefulWidget {
  const CommentsScreen({Key? key, required this.postId}) : super(key: key);

  final String postId;

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _opacityAnimation;
  final _textController = TextEditingController();
  String _text = '';

  @override
  void initState() {
    super.initState();
    Provider.of<CommentProvider>(context, listen: false).getComments(widget.postId);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      reverseDuration: const Duration(milliseconds: 300),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: const Offset(0, 0),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
  }

  @override
  void dispose() {
    super.dispose();
    _controller.dispose();
    _textController.dispose();
  }

  bool isReplying = false;
  bool isSending = false;
  String replyingTo = '';
  String commentId = '';
  String postId = '';
  final currentUser = FirebaseAuth.instance.currentUser!.uid;

  addReply({
    required String postId,
    required String commentId,
    required String replyingTo,
  }) async {
    setState(() {
      isReplying = true;
      this.replyingTo = replyingTo;
      this.commentId = commentId;
    });
    _controller.forward();
  }

  cancelReplying() async {
    setState(() {
      isReplying = false;
      commentId = '';
      postId = '';
      isReplying = false;
    });
    replyingTo = '';
    await _controller.reverse();
  }

  sendComment() async {
    if (_text.isNotEmpty) {
      setState(() {
        isSending = true;
      });
      if (!isReplying) {
        await Provider.of<CommentProvider>(context, listen: false).addComment(
          widget.postId,
          currentUser,
          _text,
        );
      } else {
        await Provider.of<CommentProvider>(context, listen: false).addReply(
          widget.postId,
          commentId,
          currentUser,
          _text,
        );
        cancelReplying();
      }
      setState(() {
        isSending = false;
      });
      _textController.text = '';
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Comment>? comments = Provider.of<CommentProvider>(context).comments;
    bool isLoading = Provider.of<CommentProvider>(context).isLoading;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Comments'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async =>
              Provider.of<CommentProvider>(context, listen: false).getComments(widget.postId),
          child: Column(
            children: [
              Expanded(
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator.adaptive(),
                      )
                    : comments == null
                        ? const Center(child: Text('we can\'t get the comments '))
                        : comments.isEmpty
                            ? const Center(child: Text('There are no comments'))
                            : ListView.separated(
                                padding: const EdgeInsets.all(20),
                                itemBuilder: (ctx, index) {
                                  return CommentWidget(
                                    index: index,
                                    addReply: addReply,
                                    postId: widget.postId,
                                  );
                                },
                                itemCount: comments.length,
                                separatorBuilder: (BuildContext context, int index) => Container(
                                  margin: const EdgeInsets.only(top: 10, bottom: 16,right: 10,left: 10),
                                  height: 1,
                                  color: Colors.grey[200],
                                ),
                              ),
              ),
              if (!isLoading && comments != null) ...[
                FadeTransition(
                  opacity: _opacityAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: double.infinity,
                      height: isReplying ? 45 : 0,
                      decoration: BoxDecoration(color: Colors.grey.withOpacity(0.15)),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Replying to $replyingTo',
                                style: Theme.of(context)
                                    .textTheme
                                    .caption!
                                    .copyWith(color: Colors.grey[700]),
                              ),
                            ),
                            IconButton(
                              onPressed: cancelReplying,
                              icon: const Icon(
                                Icons.close,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  height: 60,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8, right: 8, bottom: 8, top: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: const InputDecoration(hintText: 'Add a comment'),
                            enabled: !isSending,
                            controller: _textController,
                            onChanged: (val) {
                              setState(() {
                                _text = val;
                              });
                            },
                          ),
                        ),
                        IconButton(
                          splashColor: Colors.transparent,
                          onPressed:
                              _textController.text.isNotEmpty && !isSending ? sendComment : null,
                          icon: isSending
                              ? const CircularProgressIndicator.adaptive()
                              : const Icon(Icons.send),
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ],
          ),
        ),
      ),
    );
  }
}
