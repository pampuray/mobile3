import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

// ============================================================================
// APP ROOT (ChangeNotifier Provider BY HAND, без пакетов)
// ============================================================================

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CommentProvider(
        child: RootPage(),
      ),
    );
  }
}

// ============================================================================
// SIMPLE PROVIDER (без пакетов)
// ============================================================================

class CommentProvider extends StatefulWidget {
  final Widget child;
  const CommentProvider({required this.child});

  static _CommentProviderState of(BuildContext context) =>
      context.findAncestorStateOfType<_CommentProviderState>()!;

  @override
  State<CommentProvider> createState() => _CommentProviderState();
}

class _CommentProviderState extends State<CommentProvider> {
  List<String> comments = [
    "Interesting!",
    "Nice article",
    "I disagree",
  ];

  void addComment(String text) {
    setState(() {
      comments.add(text);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// ============================================================================
// LOCAL DATA MODELS (instead of API)
// ============================================================================

class NewsItem {
  final String title;
  final String source;
  final String desc;
  final String? image;

  NewsItem(this.title, this.source, this.desc, this.image);
}

class NewsRepository {
  static List<NewsItem> loadNews() {
    return [
      NewsItem(
        "Moskva ship sinks in Black Sea",
        "BBC News",
        "Ukraine says it struck the ship.",
        null,
      ),
      NewsItem(
        "Healthy Living: Exercise Tips",
        "CNN",
        "How to improve your daily habits.",
        null,
      ),
      NewsItem(
        "Wind Power Growing Fast",
        "USA Today",
        "35% growth this year.",
        null,
      ),
    ];
  }
}

// ============================================================================
// ROOT WITH INDEXEDSTACK (другой метод навигации)
// ============================================================================

class RootPage extends StatefulWidget {
  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  int index = 0;

  final pages = [
    ExplorePage(),
    BookmarkPage(),
    CreateNewsPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: index,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: "Explore"),
          BottomNavigationBarItem(
              icon: Icon(Icons.bookmark), label: "Bookmark"),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: "Create"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}

// ============================================================================
// EXPLORE (другие методы загрузки — Repository)
// ============================================================================

class ExplorePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final data = NewsRepository.loadNews();

    return Scaffold(
      appBar: AppBar(
        title: Text("Explore"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView(
        children: data
            .map(
              (item) => ListTile(
            title: Text(item.title),
            subtitle: Text(item.source),
            leading: Container(width: 60, height: 60, color: Colors.grey),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailScreen(article: item),
                ),
              );
            },
          ),
        )
            .toList(),
      ),
    );
  }
}

// ============================================================================
// BOOKMARK (статичный)
// ============================================================================

class BookmarkPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Bookmark"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Center(
        child: Text("No bookmarks yet"),
      ),
    );
  }
}

// ============================================================================
// DETAIL PAGE — данные через модель NewsItem
// ============================================================================

class DetailScreen extends StatelessWidget {
  final NewsItem article;

  const DetailScreen({required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(article.source),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Container(height: 200, color: Colors.grey.shade300),
          SizedBox(height: 16),
          Text(
            article.title,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          Text(article.desc),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CommentPage()),
              );
            },
            child: Text("Comments"),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// COMMENT PAGE USING MANUAL PROVIDER (другой метод состояния)
// ============================================================================

class CommentPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = CommentProvider.of(context);
    final controller = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: Text("Comments"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: provider.comments.length,
              itemBuilder: (context, i) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(provider.comments[i]),
                );
              },
            ),
          ),
          Container(
            padding: EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: "Write a comment",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send),
                  onPressed: () {
                    if (controller.text.trim().isNotEmpty) {
                      provider.addComment(controller.text.trim());
                      controller.clear();
                    }
                  },
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// CREATE NEWS
// ============================================================================

class CreateNewsPage extends StatelessWidget {
  final titleController = TextEditingController();
  final textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Create News"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(labelText: "News title"),
            ),
            SizedBox(height: 16),
            Expanded(
              child: TextField(
                controller: textController,
                maxLines: null,
                expands: true,
                decoration: InputDecoration(
                  labelText: "Write news...",
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {},
              child: Text("Publish"),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// PROFILE PAGE
// ============================================================================

class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Profile"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Row(
            children: [
              CircleAvatar(radius: 35, backgroundColor: Colors.grey),
              SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("User Name",
                      style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text("Simple bio text"),
                ],
              ),
            ],
          ),
          SizedBox(height: 20),
          ElevatedButton(onPressed: () {}, child: Text("Edit Profile")),
          SizedBox(height: 30),
          Text("My Articles", style: TextStyle(fontSize: 18)),
          ListTile(
            title: Text("Example article"),
            subtitle: Text("1 day ago"),
          )
        ],
      ),
    );
  }
}
