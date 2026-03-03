import 'package:flutter/material.dart';

void main() => runApp(const TwitterCloneOneFile());

class TwitterCloneOneFile extends StatelessWidget {
  const TwitterCloneOneFile({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Twitter Clone (1 file)',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const FeedPage(),
        '/compose': (_) => const ComposePage(),
        '/profile': (_) => const ProfilePage(),
      },
    );
  }
}

/* =========================
   DATA MODEL + STORE
   ========================= */

class Tweet {
  final String id;
  final String authorName;
  final String authorHandle;
  final String text;
  final DateTime createdAt;

  int likeCount;
  bool likedByMe;

  int retweetCount;
  bool retweetedByMe;

  int replyCount;

  bool bookmarkedByMe;

  Tweet({
    required this.id,
    required this.authorName,
    required this.authorHandle,
    required this.text,
    required this.createdAt,
    this.likeCount = 0,
    this.likedByMe = false,
    this.retweetCount = 0,
    this.retweetedByMe = false,
    this.replyCount = 0,
    this.bookmarkedByMe = false,
  });
}

class Reply {
  final String id;
  final String tweetId;
  final String authorName;
  final String authorHandle;
  final String text;
  final DateTime createdAt;

  Reply({
    required this.id,
    required this.tweetId,
    required this.authorName,
    required this.authorHandle,
    required this.text,
    required this.createdAt,
  });
}

class TweetStore extends ChangeNotifier {
  static final TweetStore I = TweetStore._internal();

  TweetStore._internal() {
    _seed();
  }

  final List<Tweet> _tweets = [];
  final List<Reply> _replies = [];

  List<Tweet> get tweets => List.unmodifiable(_tweets);

  String meName = 'You';
  String meHandle = '@you';

  Tweet? byId(String tweetId) {
    final i = _tweets.indexWhere((t) => t.id == tweetId);
    if (i == -1) return null;
    return _tweets[i];
  }

  List<Tweet> myTweets() => _tweets.where((t) => t.authorHandle == meHandle).toList();

  List<Reply> repliesFor(String tweetId) =>
      _replies.where((r) => r.tweetId == tweetId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  void post(String text) {
    final t = text.trim();
    if (t.isEmpty) return;

    _tweets.insert(
      0,
      Tweet(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        authorName: meName,
        authorHandle: meHandle,
        text: t,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void toggleLike(String tweetId) {
    final t = byId(tweetId);
    if (t == null) return;
    t.likedByMe = !t.likedByMe;
    if (t.likedByMe) {
      t.likeCount += 1;
    } else {
      t.likeCount = (t.likeCount - 1).clamp(0, 1 << 30);
    }
    notifyListeners();
  }

  void toggleRetweet(String tweetId) {
    final t = byId(tweetId);
    if (t == null) return;
    t.retweetedByMe = !t.retweetedByMe;
    if (t.retweetedByMe) {
      t.retweetCount += 1;
    } else {
      t.retweetCount = (t.retweetCount - 1).clamp(0, 1 << 30);
    }
    notifyListeners();
  }

  void toggleBookmark(String tweetId) {
    final t = byId(tweetId);
    if (t == null) return;
    t.bookmarkedByMe = !t.bookmarkedByMe;
    notifyListeners();
  }

  void addReply(String tweetId, String text) {
    final t = byId(tweetId);
    if (t == null) return;
    final s = text.trim();
    if (s.isEmpty) return;

    _replies.insert(
      0,
      Reply(
        id: 'r-${DateTime.now().microsecondsSinceEpoch}',
        tweetId: tweetId,
        authorName: meName,
        authorHandle: meHandle,
        text: s,
        createdAt: DateTime.now(),
      ),
    );
    t.replyCount += 1;
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    _tweets.addAll([
      Tweet(
        id: 'seed-1',
        authorName: 'Ada Lovelace',
        authorHandle: '@ada',
        text: 'Welcome to this single-file Flutter Twitter clone 🐦\nTap a tweet to open details + replies.',
        createdAt: now.subtract(const Duration(minutes: 8)),
        likeCount: 4,
        retweetCount: 2,
      ),
      Tweet(
        id: 'seed-2',
        authorName: 'Alan Turing',
        authorHandle: '@turing',
        text: 'Next: add notifications, search, and a real backend.',
        createdAt: now.subtract(const Duration(hours: 1, minutes: 12)),
        likeCount: 9,
        retweetCount: 1,
      ),
    ]);

    _replies.addAll([
      Reply(
        id: 'seed-r1',
        tweetId: 'seed-1',
        authorName: 'Grace Hopper',
        authorHandle: '@hopper',
        text: 'This is clean. One-file apps are great for learning.',
        createdAt: now.subtract(const Duration(minutes: 6)),
      ),
      Reply(
        id: 'seed-r2',
        tweetId: 'seed-1',
        authorName: 'Edsger Dijkstra',
        authorHandle: '@dijkstra',
        text: 'Now enforce state boundaries and you’re cooking.',
        createdAt: now.subtract(const Duration(minutes: 5)),
      ),
    ]);

    // update replyCount for seeded tweets
    for (final t in _tweets) {
      t.replyCount = _replies.where((r) => r.tweetId == t.id).length;
    }
  }
}

/* =========================
   TIME FORMAT (no intl)
   ========================= */

String formatRelativeTime(DateTime dt) {
  final now = DateTime.now();
  final diff = now.difference(dt);

  if (diff.inSeconds < 10) return 'now';
  if (diff.inMinutes < 1) return '${diff.inSeconds}s';
  if (diff.inHours < 1) return '${diff.inMinutes}m';
  if (diff.inDays < 1) return '${diff.inHours}h';
  if (diff.inDays < 7) return '${diff.inDays}d';

  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/* =========================
   FEED PAGE
   ========================= */

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  final store = TweetStore.I;

  @override
  void initState() {
    super.initState();
    store.addListener(_onChange);
  }

  @override
  void dispose() {
    store.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tweets = store.tweets;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed: () => Navigator.pushNamed(context, '/profile'),
            icon: const Icon(Icons.person),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Compose',
        onPressed: () => Navigator.pushNamed(context, '/compose'),
        child: const Icon(Icons.edit),
      ),
      body: tweets.isEmpty
          ? const Center(child: Text('No tweets yet. Write one!'))
          : ListView.builder(
        itemCount: tweets.length,
        itemBuilder: (context, i) {
          final t = tweets[i];
          return TweetCard(
            tweet: t,
            onOpen: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => TweetDetailsPage(tweetId: t.id)),
            ),
            onLike: () => store.toggleLike(t.id),
            onRetweet: () => store.toggleRetweet(t.id),
            onBookmark: () => store.toggleBookmark(t.id),
          );
        },
      ),
    );
  }
}

/* =========================
   COMPOSE PAGE
   ========================= */

class ComposePage extends StatefulWidget {
  const ComposePage({super.key});

  @override
  State<ComposePage> createState() => _ComposePageState();
}

class _ComposePageState extends State<ComposePage> {
  final store = TweetStore.I;
  final controller = TextEditingController();
  bool posting = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    setState(() => posting = true);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    store.post(text);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final len = controller.text.length;
    final canPost = !posting && controller.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Post'),
        actions: [
          TextButton(
            onPressed: canPost ? submit : null,
            child: Text(posting ? '...' : 'Post'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                const CircleAvatar(child: Icon(Icons.person)),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: controller,
                    maxLength: 280,
                    maxLines: 6,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: "What's happening?",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('Posting as ${store.meHandle}', style: Theme.of(context).textTheme.bodySmall),
                const Spacer(),
                Text('$len/280', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/* =========================
   PROFILE PAGE
   ========================= */

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final store = TweetStore.I;

  @override
  void initState() {
    super.initState();
    store.addListener(_onChange);
  }

  @override
  void dispose() {
    store.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final myTweets = store.myTweets();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const CircleAvatar(radius: 28, child: Icon(Icons.person)),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(store.meName, style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text(store.meHandle),
                    const SizedBox(height: 8),
                    const Text('Bio: add editable bio later.'),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 0),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Posts (${myTweets.length})',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          if (myTweets.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No posts yet.')),
            )
          else
            for (final t in myTweets)
              TweetCard(
                tweet: t,
                onOpen: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => TweetDetailsPage(tweetId: t.id)),
                ),
                onLike: () => store.toggleLike(t.id),
                onRetweet: () => store.toggleRetweet(t.id),
                onBookmark: () => store.toggleBookmark(t.id),
              ),
        ],
      ),
    );
  }
}

/* =========================
   TWEET DETAILS + REPLIES
   ========================= */

class TweetDetailsPage extends StatefulWidget {
  final String tweetId;
  const TweetDetailsPage({super.key, required this.tweetId});

  @override
  State<TweetDetailsPage> createState() => _TweetDetailsPageState();
}

class _TweetDetailsPageState extends State<TweetDetailsPage> {
  final store = TweetStore.I;
  final replyCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    store.addListener(_onChange);
  }

  @override
  void dispose() {
    store.removeListener(_onChange);
    replyCtrl.dispose();
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  void sendReply() {
    final text = replyCtrl.text.trim();
    if (text.isEmpty) return;
    store.addReply(widget.tweetId, text);
    replyCtrl.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final t = store.byId(widget.tweetId);
    if (t == null) {
      return const Scaffold(body: Center(child: Text('Tweet not found.')));
    }

    final replies = store.repliesFor(widget.tweetId);

    return Scaffold(
      appBar: AppBar(title: const Text('Tweet')),
      body: Column(
        children: [
          TweetCard(
            tweet: t,
            onOpen: null, // already open
            onLike: () => store.toggleLike(t.id),
            onRetweet: () => store.toggleRetweet(t.id),
            onBookmark: () => store.toggleBookmark(t.id),
            showFooterCounts: true,
          ),
          const Divider(height: 0),
          Expanded(
            child: replies.isEmpty
                ? const Center(child: Text('No replies yet. Be first.'))
                : ListView.builder(
              padding: const EdgeInsets.only(top: 6),
              itemCount: replies.length,
              itemBuilder: (context, i) => ReplyCard(reply: replies[i]),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: replyCtrl,
                      minLines: 1,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Write a reply...',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => sendReply(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: replyCtrl.text.trim().isEmpty ? null : () {
                      setState(() {}); // to refresh button state
                      sendReply();
                    },
                    child: const Text('Reply'),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

class ReplyCard extends StatelessWidget {
  final Reply reply;
  const ReplyCard({super.key, required this.reply});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(child: Icon(Icons.person, size: 18)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(reply.authorName, style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(width: 6),
                      Text(reply.authorHandle, style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(width: 6),
                      Text('· ${formatRelativeTime(reply.createdAt)}',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(reply.text),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* =========================
   TWEET CARD
   ========================= */

class TweetCard extends StatelessWidget {
  final Tweet tweet;
  final VoidCallback? onOpen;
  final VoidCallback onLike;
  final VoidCallback onRetweet;
  final VoidCallback onBookmark;
  final bool showFooterCounts;

  const TweetCard({
    super.key,
    required this.tweet,
    required this.onLike,
    required this.onRetweet,
    required this.onBookmark,
    this.onOpen,
    this.showFooterCounts = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(context),
            const SizedBox(height: 10),
            Text(tweet.text, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            if (showFooterCounts) _countsRow(context),
            _actionRow(context),
          ],
        ),
      ),
    );

    if (onOpen == null) return content;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onOpen,
      child: content,
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        const CircleAvatar(child: Icon(Icons.person)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tweet.authorName, style: const TextStyle(fontWeight: FontWeight.w800)),
              Text('${tweet.authorHandle} · ${formatRelativeTime(tweet.createdAt)}',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        IconButton(onPressed: () {}, icon: const Icon(Icons.more_horiz)),
      ],
    );
  }

  Widget _countsRow(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Wrap(
        spacing: 14,
        children: [
          Text('${tweet.replyCount} Replies', style: style),
          Text('${tweet.retweetCount} Retweets', style: style),
          Text('${tweet.likeCount} Likes', style: style),
        ],
      ),
    );
  }

  Widget _actionRow(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Like',
          onPressed: onLike,
          icon: Icon(tweet.likedByMe ? Icons.favorite : Icons.favorite_border),
        ),
        Text('${tweet.likeCount}'),
        const SizedBox(width: 8),
        IconButton(
          tooltip: 'Retweet',
          onPressed: onRetweet,
          icon: Icon(tweet.retweetedByMe ? Icons.repeat : Icons.repeat_outlined),
        ),
        Text('${tweet.retweetCount}'),
        const SizedBox(width: 8),
        IconButton(
          tooltip: 'Reply',
          onPressed: () {},
          icon: const Icon(Icons.chat_bubble_outline),
        ),
        Text('${tweet.replyCount}'),
        const Spacer(),
        IconButton(
          tooltip: 'Bookmark',
          onPressed: onBookmark,
          icon: Icon(tweet.bookmarkedByMe ? Icons.bookmark : Icons.bookmark_border),
        ),
        IconButton(
          tooltip: 'Share',
          onPressed: () {},
          icon: const Icon(Icons.share_outlined),
        ),
      ],
    );
  }
}