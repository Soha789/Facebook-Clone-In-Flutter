import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

/// Root app with light/dark mode support and a simple login screen.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // ✅ Use a GlobalKey instead of Navigator.of(context)
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  ThemeMode _themeMode = ThemeMode.light;

  void _setDarkMode(bool isDark) {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Facebook Clone',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey, // ✅ attach key
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.blue,
      ),
      darkTheme: ThemeData.dark(),
      themeMode: _themeMode,
      home: LoginScreen(
        onLogin: (String userName) {
          // ✅ Use navigatorKey instead of Navigator.of(context)
          _navigatorKey.currentState!.pushReplacement(
            MaterialPageRoute(
              builder: (_) => HomeScreen(
                currentUserName: userName,
                onToggleDarkMode: _setDarkMode,
                isDarkMode: _themeMode == ThemeMode.dark,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Very simple login – no real auth, just a name field.
class LoginScreen extends StatefulWidget {
  final void Function(String userName) onLogin;

  const LoginScreen({super.key, required this.onLogin});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  void _handleLogin() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    widget.onLogin(name); // ✅ this is fine now
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Facebook Clone',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Your Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email (demo only)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _handleLogin,
                      child: const Text('Login'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Simple data models

class Post {
  final String id;
  final String userName;
  final String avatarUrl;
  final String text;
  final String? imageUrl;
  final bool isVideo;
  int likes;
  int comments;

  Post({
    required this.id,
    required this.userName,
    required this.avatarUrl,
    required this.text,
    this.imageUrl,
    this.isVideo = false,
    this.likes = 0,
    this.comments = 0,
  });
}

class Story {
  final String userName;
  final String avatarUrl;
  final String backgroundUrl;

  Story({
    required this.userName,
    required this.avatarUrl,
    required this.backgroundUrl,
  });
}

class FriendUser {
  final String name;
  final String avatarUrl;
  bool isFriend;
  bool requestSent;

  FriendUser({
    required this.name,
    required this.avatarUrl,
    this.isFriend = false,
    this.requestSent = false,
  });
}

class Conversation {
  final String userName;
  final String avatarUrl;
  final List<String> messages;

  Conversation({
    required this.userName,
    required this.avatarUrl,
    required this.messages,
  });
}

class AppNotification {
  final String title;
  final String body;
  final DateTime time;

  AppNotification({
    required this.title,
    required this.body,
    required this.time,
  });
}

/// Home screen with bottom navigation: Feed, Friends, Messages, Notifications, Profile.
class HomeScreen extends StatefulWidget {
  final String currentUserName;
  final void Function(bool isDark) onToggleDarkMode;
  final bool isDarkMode;

  const HomeScreen({
    super.key,
    required this.currentUserName,
    required this.onToggleDarkMode,
    required this.isDarkMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  late List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = [
      FeedTab(currentUserName: widget.currentUserName),
      FriendsTab(currentUserName: widget.currentUserName),
      MessagesTab(currentUserName: widget.currentUserName),
      NotificationsTab(),
      ProfileTab(
        currentUserName: widget.currentUserName,
        isDarkMode: widget.isDarkMode,
        onToggleDarkMode: widget.onToggleDarkMode,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Facebook Clone'),
        centerTitle: false,
      ),
      body: _tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Feed',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.group),
            label: 'Friends',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.message),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

/// FEED TAB: stories + posts + create post box.
class FeedTab extends StatefulWidget {
  final String currentUserName;

  const FeedTab({super.key, required this.currentUserName});

  @override
  State<FeedTab> createState() => _FeedTabState();
}

class _FeedTabState extends State<FeedTab> {
  final TextEditingController _postController = TextEditingController();

  late List<Story> _stories;
  late List<Post> _posts;

  @override
  void initState() {
    super.initState();
    _stories = [
      Story(
        userName: 'Ayesha',
        avatarUrl: 'https://i.pravatar.cc/150?img=1',
        backgroundUrl:
            'https://images.pexels.com/photos/414612/pexels-photo-414612.jpeg',
      ),
      Story(
        userName: 'Ali',
        avatarUrl: 'https://i.pravatar.cc/150?img=2',
        backgroundUrl:
            'https://images.pexels.com/photos/414171/pexels-photo-414171.jpeg',
      ),
      Story(
        userName: 'Sara',
        avatarUrl: 'https://i.pravatar.cc/150?img=3',
        backgroundUrl:
            'https://images.pexels.com/photos/248797/pexels-photo-248797.jpeg',
      ),
    ];

    _posts = [
      Post(
        id: '1',
        userName: 'Ayesha',
        avatarUrl: 'https://i.pravatar.cc/150?img=1',
        text: 'Enjoying a sunny day with friends! ☀️',
        imageUrl:
            'https://images.pexels.com/photos/207962/pexels-photo-207962.jpeg',
        likes: 12,
        comments: 3,
      ),
      Post(
        id: '2',
        userName: 'Ali',
        avatarUrl: 'https://i.pravatar.cc/150?img=2',
        text: 'New travel vlog is out now!',
        isVideo: true,
        likes: 20,
        comments: 5,
      ),
      Post(
        id: '3',
        userName: 'Sara',
        avatarUrl: 'https://i.pravatar.cc/150?img=3',
        text: 'Working on a Flutter project. 🚀',
        likes: 8,
        comments: 1,
      ),
    ];
  }

  void _addStory() {
    setState(() {
      _stories.insert(
        0,
        Story(
          userName: widget.currentUserName,
          avatarUrl: 'https://i.pravatar.cc/150?u=${widget.currentUserName}',
          backgroundUrl:
              'https://images.pexels.com/photos/1761279/pexels-photo-1761279.jpeg',
        ),
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Story added (demo only).'),
      ),
    );
  }

  void _createPost() {
    final text = _postController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _posts.insert(
        0,
        Post(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          userName: widget.currentUserName,
          avatarUrl: 'https://i.pravatar.cc/150?u=${widget.currentUserName}',
          text: text,
        ),
      );
      _postController.clear();
    });
  }

  void _openStory(Story story) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StoryViewerScreen(story: story),
      ),
    );
  }

  void _openComments(Post post) async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Comments (demo)'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Comments are not persisted, this is a demo.'),
              const SizedBox(height: 8),
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'Add a comment',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
              },
              child: const Text('Close'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  setState(() {
                    post.comments++;
                  });
                }
                Navigator.of(ctx).pop();
              },
              child: const Text('Post'),
            ),
          ],
        );
      },
    );
  }

  void _sharePost(Post post) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Shared "${post.text}" (demo only).'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        // Stories row
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(8),
            itemCount: _stories.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return GestureDetector(
                  onTap: _addStory,
                  child: Container(
                    width: 80,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.blue, width: 2),
                          ),
                          child: const Icon(Icons.add),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Add Story',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                );
              }
              final story = _stories[index - 1];
              return GestureDetector(
                onTap: () => _openStory(story),
                child: Container(
                  width: 80,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundImage: NetworkImage(story.avatarUrl),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        story.userName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const Divider(height: 0),
        // Create post box
        Padding(
          padding: const EdgeInsets.all(8),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundImage: NetworkImage(
                          'https://i.pravatar.cc/150?u=${widget.currentUserName}',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _postController,
                          decoration: InputDecoration(
                            hintText:
                                "What's on your mind, ${widget.currentUserName}?",
                            border: InputBorder.none,
                          ),
                          maxLines: null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        onPressed: _createPost,
                        icon: const Icon(Icons.send),
                        label: const Text('Post'),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Image/Video upload not implemented (demo).'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.photo),
                        label: const Text('Photo/Video'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const Divider(height: 0),
        // Posts list
        ..._posts.map((post) {
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  leading: CircleAvatar(
                    backgroundImage: NetworkImage(post.avatarUrl),
                  ),
                  title: Text(post.userName),
                  subtitle: const Text('Just now • Demo'),
                  trailing: const Icon(Icons.more_horiz),
                ),
                if (post.text.isNotEmpty)
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Text(post.text),
                  ),
                if (post.imageUrl != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Image.network(
                      post.imageUrl!,
                      fit: BoxFit.cover,
                    ),
                  ),
                if (post.isVideo)
                  Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    height: 180,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.play_circle_outline,
                        size: 48,
                      ),
                    ),
                  ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${post.likes} likes'),
                      Text('${post.comments} comments'),
                    ],
                  ),
                ),
                const Divider(height: 0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          post.likes++;
                        });
                      },
                      icon: const Icon(Icons.thumb_up_alt_outlined),
                      label: const Text('Like'),
                    ),
                    TextButton.icon(
                      onPressed: () => _openComments(post),
                      icon: const Icon(Icons.comment_outlined),
                      label: const Text('Comment'),
                    ),
                    TextButton.icon(
                      onPressed: () => _sharePost(post),
                      icon: const Icon(Icons.share_outlined),
                      label: const Text('Share'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }
}

/// Full-screen story viewer (simple)
class StoryViewerScreen extends StatelessWidget {
  final Story story;

  const StoryViewerScreen({super.key, required this.story});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${story.userName}\'s Story'),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            story.backgroundUrl,
            fit: BoxFit.cover,
          ),
          Container(color: Colors.black45),
          Positioned(
            top: 40,
            left: 16,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundImage: NetworkImage(story.avatarUrl),
                ),
                const SizedBox(width: 8),
                Text(
                  story.userName,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const Center(
            child: Text(
              'Story (demo only)',
              style: TextStyle(
                fontSize: 22,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// FRIENDS TAB: friend requests & follow system (demo)
class FriendsTab extends StatefulWidget {
  final String currentUserName;

  const FriendsTab({super.key, required this.currentUserName});

  @override
  State<FriendsTab> createState() => _FriendsTabState();
}

class _FriendsTabState extends State<FriendsTab> {
  late List<FriendUser> _users;

  @override
  void initState() {
    super.initState();
    _users = [
      FriendUser(
        name: 'Ayesha',
        avatarUrl: 'https://i.pravatar.cc/150?img=1',
      ),
      FriendUser(
        name: 'Ali',
        avatarUrl: 'https://i.pravatar.cc/150?img=2',
      ),
      FriendUser(
        name: 'Sara',
        avatarUrl: 'https://i.pravatar.cc/150?img=3',
      ),
      FriendUser(
        name: 'Omar',
        avatarUrl: 'https://i.pravatar.cc/150?img=4',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: _users.length,
      itemBuilder: (context, index) {
        final user = _users[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundImage: NetworkImage(user.avatarUrl),
          ),
          title: Text(user.name),
          subtitle: Text(
            user.isFriend
                ? 'Friend'
                : user.requestSent
                    ? 'Request sent'
                    : 'Suggested friend',
          ),
          trailing: _buildActionButton(user),
        );
      },
    );
  }

  Widget _buildActionButton(FriendUser user) {
    if (user.isFriend) {
      return TextButton(
        onPressed: () {
          setState(() {
            user.isFriend = false;
          });
        },
        child: const Text('Unfriend'),
      );
    } else if (user.requestSent) {
      return OutlinedButton(
        onPressed: () {
          setState(() {
            user.isFriend = true;
            user.requestSent = false;
          });
        },
        child: const Text('Accept'),
      );
    } else {
      return ElevatedButton(
        onPressed: () {
          setState(() {
            user.requestSent = true;
          });
        },
        child: const Text('Add Friend'),
      );
    }
  }
}

/// MESSAGES TAB: list of conversations + simple chat screen.
class MessagesTab extends StatefulWidget {
  final String currentUserName;

  const MessagesTab({super.key, required this.currentUserName});

  @override
  State<MessagesTab> createState() => _MessagesTabState();
}

class _MessagesTabState extends State<MessagesTab> {
  late List<Conversation> _conversations;

  @override
  void initState() {
    super.initState();
    _conversations = [
      Conversation(
        userName: 'Ayesha',
        avatarUrl: 'https://i.pravatar.cc/150?img=1',
        messages: [
          'Hey, how are you?',
          'Did you finish your Flutter project?',
        ],
      ),
      Conversation(
        userName: 'Ali',
        avatarUrl: 'https://i.pravatar.cc/150?img=2',
        messages: [
          'Let\'s play cricket this weekend!',
        ],
      ),
      Conversation(
        userName: 'Sara',
        avatarUrl: 'https://i.pravatar.cc/150?img=3',
        messages: [
          'Can you send me the notes?',
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: _conversations.length,
      itemBuilder: (context, index) {
        final conv = _conversations[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundImage: NetworkImage(conv.avatarUrl),
          ),
          title: Text(conv.userName),
          subtitle: Text(
            conv.messages.isNotEmpty ? conv.messages.last : 'No messages yet',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ChatScreen(
                  currentUserName: widget.currentUserName,
                  conversation: conv,
                ),
              ),
            );
            setState(() {});
          },
        );
      },
    );
  }
}

class ChatScreen extends StatefulWidget {
  final String currentUserName;
  final Conversation conversation;

  const ChatScreen({
    super.key,
    required this.currentUserName,
    required this.conversation,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      widget.conversation.messages.add(text);
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.conversation.messages;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.conversation.userName),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                final isMine =
                    index % 2 == 1; // simple demo pattern (alternate sides)
                return Align(
                  alignment:
                      isMine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: isMine ? Colors.blueAccent : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      message,
                      style: TextStyle(
                        color: isMine ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 0),
          SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Type a message',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _sendMessage,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// NOTIFICATIONS TAB
class NotificationsTab extends StatelessWidget {
  NotificationsTab({super.key});

  final List<AppNotification> _notifications = [
    AppNotification(
      title: 'New like',
      body: 'Ali liked your post.',
      time: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    AppNotification(
      title: 'Friend request',
      body: 'Ayesha sent you a friend request.',
      time: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    AppNotification(
      title: 'Comment',
      body: 'Sara commented on your photo.',
      time: DateTime.now().subtract(const Duration(hours: 3)),
    ),
  ];

  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    }
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: _notifications.length,
      itemBuilder: (context, index) {
        final n = _notifications[index];
        return ListTile(
          leading: const Icon(Icons.notifications),
          title: Text(n.title),
          subtitle: Text(n.body),
          trailing: Text(
            _timeAgo(n.time),
            style: const TextStyle(fontSize: 12),
          ),
        );
      },
    );
  }
}

/// PROFILE TAB: basic profile info + dark mode toggle + logout.
class ProfileTab extends StatelessWidget {
  final String currentUserName;
  final bool isDarkMode;
  final void Function(bool isDark) onToggleDarkMode;

  const ProfileTab({
    super.key,
    required this.currentUserName,
    required this.isDarkMode,
    required this.onToggleDarkMode,
  });

  void _logout(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => LoginScreen(
          onLogin: (name) {
            // This will be replaced from MyApp via navigatorKey, so here we
            // just pop back to login; actual navigation to Home happens again.
          },
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundImage: NetworkImage(
                'https://i.pravatar.cc/150?u=$currentUserName',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                currentUserName,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text(
          'Account',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('About'),
          subtitle:
              const Text('This is a demo Facebook-style Flutter application.'),
        ),
        SwitchListTile(
          secondary: const Icon(Icons.dark_mode),
          title: const Text('Dark mode'),
          value: isDarkMode,
          onChanged: onToggleDarkMode,
        ),
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Logout'),
          onTap: () => _logout(context),
        ),
      ],
    );
  }
}
