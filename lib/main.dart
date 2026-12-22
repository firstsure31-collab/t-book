import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const TBookApp());
}

class AppPalette {
  static const ink = Color(0xFF17212B);
  static const muted = Color(0xFF7C8792);
  static const canvas = Color(0xFFF5F4F0);
  static const paper = Color(0xFFFFFEFC);
  static const line = Color(0xFFE9E7E1);
  static const violet = Color(0xFF635BDB);
  static const coral = Color(0xFFFF8066);
  static const mint = Color(0xFF65CDB6);
  static const yellow = Color(0xFFFFD36E);
}

class TBookApp extends StatelessWidget {
  const TBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'T.BOOK',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppPalette.canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppPalette.violet,
          brightness: Brightness.light,
          surface: AppPalette.paper,
        ),
        textTheme: Theme.of(context).textTheme.apply(
              bodyColor: AppPalette.ink,
              displayColor: AppPalette.ink,
              fontFamily: 'Arial',
            ),
      ),
      home: const TBookShell(),
    );
  }
}

class TBookShell extends StatefulWidget {
  const TBookShell({super.key});

  @override
  State<TBookShell> createState() => _TBookShellState();
}

class _TBookShellState extends State<TBookShell> {
  int _selectedTab = 0;
  final Set<int> _likedPosts = <int>{};

  void _selectTab(int index) {
    if (index == 2) {
      _showCreatePost();
      return;
    }
    setState(() => _selectedTab = index);
  }

  void _toggleLike(int id) {
    setState(() {
      if (!_likedPosts.add(id)) _likedPosts.remove(id);
    });
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppPalette.ink,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      );
  }

  Future<void> _showCreatePost() async {
    final controller = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppPalette.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            22,
            18,
            22,
            22 + MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppPalette.line,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Share a moment',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                const Text(
                  'A thought, a photo, or something worth remembering.',
                  style: TextStyle(color: AppPalette.muted, fontSize: 13),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: controller,
                  minLines: 4,
                  maxLines: 7,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'What is happening in your world?',
                    filled: true,
                    fillColor: AppPalette.canvas,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(Icons.image_outlined, color: AppPalette.violet),
                    const SizedBox(width: 8),
                    const Text('Photo or video', style: TextStyle(fontWeight: FontWeight.w700)),
                    const Spacer(),
                    FilledButton(
                      onPressed: () {
                        final text = controller.text.trim();
                        Navigator.pop(sheetContext);
                        _toast(text.isEmpty
                            ? 'Post composer is ready. Connect uploads and database next.'
                            : 'Draft created locally. Connect the backend to publish it.');
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppPalette.violet,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
                      ),
                      child: const Text('Continue'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final desktop = constraints.maxWidth >= 940;
            return Row(
              children: [
                if (desktop)
                  _DesktopNavigation(
                    selectedIndex: _selectedTab,
                    onSelect: _selectTab,
                  ),
                Expanded(
                  child: Column(
                    children: [
                      _TopBar(
                        compact: !desktop,
                        onSearch: () => _toast('Search UI is ready for backend connection.'),
                        onNotifications: () => _toast('Notifications will appear here.'),
                        onCreate: _showCreatePost,
                      ),
                      Expanded(
                        child: _buildPage(constraints.maxWidth, desktop),
                      ),
                      if (!desktop)
                        _MobileNavigation(
                          selectedIndex: _selectedTab,
                          onSelect: _selectTab,
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPage(double screenWidth, bool desktop) {
    switch (_selectedTab) {
      case 1:
        return _DiscoverPage(onToast: _toast);
      case 3:
        return _ReelsPage(onToast: _toast);
      case 4:
        return _ProfilePage(onToast: _toast);
      default:
        return _HomePage(
          desktop: desktop,
          screenWidth: screenWidth,
          likedPosts: _likedPosts,
          onLike: _toggleLike,
          onCreate: _showCreatePost,
          onToast: _toast,
        );
    }
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.compact,
    required this.onSearch,
    required this.onNotifications,
    required this.onCreate,
  });

  final bool compact;
  final VoidCallback onSearch;
  final VoidCallback onNotifications;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 30),
      decoration: const BoxDecoration(
        color: AppPalette.paper,
        border: Border(bottom: BorderSide(color: AppPalette.line)),
      ),
      child: Row(
        children: [
          const _BrandMark(),
          const SizedBox(width: 24),
          if (!compact)
            Expanded(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 430),
                height: 42,
                decoration: BoxDecoration(
                  color: AppPalette.canvas,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TextField(
                  onSubmitted: (_) => onSearch(),
                  decoration: const InputDecoration(
                    hintText: 'Search people, stories, topics...',
                    prefixIcon: Icon(Icons.search_rounded, size: 20),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.only(top: 11),
                    hintStyle: TextStyle(color: AppPalette.muted, fontSize: 13),
                  ),
                ),
              ),
            )
          else
            const Spacer(),
          if (compact)
            IconButton(
              onPressed: onSearch,
              icon: const Icon(Icons.search_rounded),
              tooltip: 'Search',
            ),
          IconButton(
            onPressed: onNotifications,
            icon: const Badge(
              smallSize: 8,
              backgroundColor: AppPalette.coral,
              child: Icon(Icons.notifications_none_rounded),
            ),
            tooltip: 'Notifications',
          ),
          const SizedBox(width: 5),
          InkWell(
            onTap: onCreate,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
              decoration: BoxDecoration(
                color: AppPalette.ink,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                  if (!compact) ...[
                    const SizedBox(width: 5),
                    const Text(
                      'Create',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppPalette.violet, AppPalette.coral],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.bubble_chart_rounded, color: Colors.white, size: 21),
        ),
        const SizedBox(width: 9),
        const Text(
          't.book',
          style: TextStyle(
            color: AppPalette.ink,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.2,
          ),
        ),
      ],
    );
  }
}

class _DesktopNavigation extends StatelessWidget {
  const _DesktopNavigation({
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const _items = [
    (Icons.home_rounded, 'Home', 0),
    (Icons.explore_rounded, 'Explore', 1),
    (Icons.video_library_rounded, 'Reels', 3),
    (Icons.person_rounded, 'Profile', 4),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 214,
      padding: const EdgeInsets.fromLTRB(18, 26, 14, 18),
      decoration: const BoxDecoration(
        color: AppPalette.paper,
        border: Border(right: BorderSide(color: AppPalette.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 8, bottom: 30),
            child: _BrandMark(),
          ),
          for (final item in _items)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: _NavigationItem(
                icon: item.$1,
                label: item.$2,
                selected: selectedIndex == item.$3,
                onTap: () => onSelect(item.$3),
              ),
            ),
          const SizedBox(height: 14),
          _NavigationItem(
            icon: Icons.add_circle_outline_rounded,
            label: 'Create post',
            selected: false,
            onTap: () => onSelect(2),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF0EEFF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_awesome_rounded, color: AppPalette.violet),
                SizedBox(height: 10),
                Text('Your space, your story.', style: TextStyle(fontWeight: FontWeight.w900)),
                SizedBox(height: 4),
                Text(
                  'Make room for the moments that matter.',
                  style: TextStyle(color: AppPalette.muted, fontSize: 11, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.only(left: 8),
            child: Text('T.BOOK  •  PREVIEW', style: TextStyle(color: AppPalette.muted, fontSize: 10, letterSpacing: 1)),
          ),
        ],
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFF0EEFF) : Colors.transparent,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 20, color: selected ? AppPalette.violet : AppPalette.muted),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  color: selected ? AppPalette.violet : AppPalette.ink,
                  fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileNavigation extends StatelessWidget {
  const _MobileNavigation({required this.selectedIndex, required this.onSelect});

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_rounded, 0),
      (Icons.explore_outlined, 1),
      (Icons.add_rounded, 2),
      (Icons.play_circle_outline_rounded, 3),
      (Icons.person_outline_rounded, 4),
    ];
    return Container(
      height: 67,
      decoration: const BoxDecoration(
        color: AppPalette.paper,
        border: Border(top: BorderSide(color: AppPalette.line)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: items.map((item) {
          final isCreate = item.$2 == 2;
          final selected = selectedIndex == item.$2;
          return IconButton(
            onPressed: () => onSelect(item.$2),
            tooltip: isCreate ? 'Create' : null,
            icon: Container(
              width: isCreate ? 43 : 40,
              height: isCreate ? 43 : 40,
              decoration: BoxDecoration(
                color: isCreate
                    ? AppPalette.ink
                    : selected
                        ? const Color(0xFFF0EEFF)
                        : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                item.$1,
                color: isCreate
                    ? Colors.white
                    : selected
                        ? AppPalette.violet
                        : AppPalette.muted,
                size: 22,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage({
    required this.desktop,
    required this.screenWidth,
    required this.likedPosts,
    required this.onLike,
    required this.onCreate,
    required this.onToast,
  });

  final bool desktop;
  final double screenWidth;
  final Set<int> likedPosts;
  final ValueChanged<int> onLike;
  final VoidCallback onCreate;
  final ValueChanged<String> onToast;

  @override
  Widget build(BuildContext context) {
    final showSidebar = screenWidth >= 1120;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(desktop ? 28 : 14, 22, desktop ? 28 : 14, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _WelcomeHeader(onCreate: onCreate),
                    const SizedBox(height: 20),
                    const _StoriesStrip(),
                    const SizedBox(height: 14),
                    _ComposerCard(onTap: onCreate),
                    const SizedBox(height: 18),
                    const _FeedSectionHeader(),
                    const SizedBox(height: 12),
                    for (final post in demoPosts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _PostCard(
                          post: post,
                          liked: likedPosts.contains(post.id),
                          onLike: () => onLike(post.id),
                          onComment: () => onToast('Comments will be connected to the database next.'),
                          onShare: () => onToast('Share action is ready for integration.'),
                        ),
                      ),
                  ],
                ),
              ),
              if (showSidebar) ...[
                const SizedBox(width: 22),
                const SizedBox(width: 286, child: _RightSidebar()),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('MONDAY, YOUR WAY', style: TextStyle(color: AppPalette.violet, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.7)),
              SizedBox(height: 5),
              Text(
                'A little more\nconnected.',
                style: TextStyle(fontSize: 29, height: 1.06, fontWeight: FontWeight.w900, letterSpacing: -1.1),
              ),
              SizedBox(height: 6),
              Text('Catch up with your people.', style: TextStyle(color: AppPalette.muted, fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(width: 10),
        InkWell(
          onTap: onCreate,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppPalette.yellow,
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Row(
              children: [
                Icon(Icons.edit_rounded, size: 16, color: AppPalette.ink),
                SizedBox(width: 6),
                Text('Share', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StoriesStrip extends StatelessWidget {
  const _StoriesStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 13),
      decoration: BoxDecoration(
        color: AppPalette.paper,
        border: Border.all(color: AppPalette.line),
        borderRadius: BorderRadius.circular(21),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('Your circles', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
              Spacer(),
              Text('See all', style: TextStyle(color: AppPalette.violet, fontWeight: FontWeight.w800, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 88,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: const [
                _StoryBubble(name: 'Your story', initials: '+', color: AppPalette.canvas, isAdd: true),
                _StoryBubble(name: 'Maya', initials: 'M', color: Color(0xFFFFC7A9)),
                _StoryBubble(name: 'Rafi', initials: 'R', color: Color(0xFFB9D6FF)),
                _StoryBubble(name: 'Nora', initials: 'N', color: Color(0xFFBDE8D9)),
                _StoryBubble(name: 'Zayn', initials: 'Z', color: Color(0xFFE1C8FF)),
                _StoryBubble(name: 'Ari', initials: 'A', color: Color(0xFFFFDDA0)),
                _StoryBubble(name: 'Lina', initials: 'L', color: Color(0xFFFFC8D8)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StoryBubble extends StatelessWidget {
  const _StoryBubble({
    required this.name,
    required this.initials,
    required this.color,
    this.isAdd = false,
  });

  final String name;
  final String initials;
  final Color color;
  final bool isAdd;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 66,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isAdd
                  ? null
                  : const LinearGradient(colors: [AppPalette.violet, AppPalette.coral, AppPalette.yellow]),
              border: isAdd ? Border.all(color: AppPalette.line, width: 1.5) : null,
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                border: Border.all(color: AppPalette.paper, width: 2),
              ),
              child: Center(
                child: Text(
                  initials,
                  style: TextStyle(
                    color: isAdd ? AppPalette.violet : AppPalette.ink,
                    fontSize: isAdd ? 26 : 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: AppPalette.muted, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _ComposerCard extends StatelessWidget {
  const _ComposerCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppPalette.paper,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            border: Border.all(color: AppPalette.line),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const _Avatar(initials: 'T', color: Color(0xFFD6D2FF), size: 42),
              const SizedBox(width: 11),
              const Expanded(
                child: Text('What is on your mind today?', style: TextStyle(color: AppPalette.muted, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
              Container(
                width: 37,
                height: 37,
                decoration: BoxDecoration(color: const Color(0xFFF0EEFF), borderRadius: BorderRadius.circular(13)),
                child: const Icon(Icons.add_rounded, color: AppPalette.violet),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedSectionHeader extends StatelessWidget {
  const _FeedSectionHeader();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Text('The good stuff', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, letterSpacing: -.3)),
        SizedBox(width: 8),
        Icon(Icons.auto_awesome_rounded, color: AppPalette.coral, size: 17),
        Spacer(),
        Text('For you  ▾', style: TextStyle(color: AppPalette.violet, fontWeight: FontWeight.w800, fontSize: 11)),
      ],
    );
  }
}

class FeedPost {
  const FeedPost({
    required this.id,
    required this.name,
    required this.handle,
    required this.initials,
    required this.avatarColor,
    required this.time,
    required this.message,
    required this.artTitle,
    required this.artCaption,
    required this.artColors,
    required this.likes,
    required this.comments,
    this.tag,
  });

  final int id;
  final String name;
  final String handle;
  final String initials;
  final Color avatarColor;
  final String time;
  final String message;
  final String artTitle;
  final String artCaption;
  final List<Color> artColors;
  final String likes;
  final String comments;
  final String? tag;
}

const demoPosts = [
  FeedPost(
    id: 1,
    name: 'Maya Rahman',
    handle: '@mayainmotion',
    initials: 'M',
    avatarColor: Color(0xFFFFC7A9),
    time: '12 min ago',
    message: 'A slow morning, a good playlist, and nowhere I need to be. More days like this, please. ✨',
    artTitle: 'SLOW\nMORNINGS',
    artCaption: 'A little pause is still progress.',
    artColors: [Color(0xFFFFD5C2), Color(0xFFE89D8B), Color(0xFFB87E9A)],
    likes: '2.4k',
    comments: '128',
    tag: '#littlemoments',
  ),
  FeedPost(
    id: 2,
    name: 'Rafi Hasan',
    handle: '@rafi.frames',
    initials: 'R',
    avatarColor: Color(0xFFB9D6FF),
    time: '38 min ago',
    message: 'Found a new corner of the city today. Keeping this one as my little secret. 🌿',
    artTitle: 'OUTSIDE\nTHE USUAL',
    artCaption: 'Take the scenic route.',
    artColors: [Color(0xFFB8E4D6), Color(0xFF70B9A7), Color(0xFF497F86)],
    likes: '986',
    comments: '54',
    tag: '#weekendwanders',
  ),
  FeedPost(
    id: 3,
    name: 'Nora Ahmed',
    handle: '@nora.notes',
    initials: 'N',
    avatarColor: Color(0xFFBDE8D9),
    time: '1 hr ago',
    message: 'Reminder: you do not have to turn every moment into a milestone. Some moments can just be yours. 💜',
    artTitle: 'BE HERE\nRIGHT NOW',
    artCaption: 'Your pace is a good pace.',
    artColors: [Color(0xFFE2D4FF), Color(0xFFB7A1EA), Color(0xFF7F79C9)],
    likes: '1.1k',
    comments: '76',
  ),
];

class _PostCard extends StatelessWidget {
  const _PostCard({
    required this.post,
    required this.liked,
    required this.onLike,
    required this.onComment,
    required this.onShare,
  });

  final FeedPost post;
  final bool liked;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppPalette.paper,
        border: Border.all(color: AppPalette.line),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Avatar(initials: post.initials, color: post.avatarColor, size: 42),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(child: Text(post.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12))),
                        const SizedBox(width: 4),
                        const Icon(Icons.verified_rounded, color: AppPalette.violet, size: 13),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('${post.handle}  ·  ${post.time}', style: const TextStyle(color: AppPalette.muted, fontSize: 10)),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {},
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.more_horiz_rounded, color: AppPalette.muted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(post.message, style: const TextStyle(fontSize: 12, height: 1.55, color: AppPalette.ink)),
          if (post.tag != null) ...[
            const SizedBox(height: 6),
            Text(post.tag!, style: const TextStyle(color: AppPalette.violet, fontSize: 11, fontWeight: FontWeight.w800)),
          ],
          const SizedBox(height: 12),
          _EditorialArtwork(
            title: post.artTitle,
            caption: post.artCaption,
            colors: post.artColors,
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              const Icon(Icons.favorite_rounded, color: AppPalette.coral, size: 14),
              const SizedBox(width: 5),
              Text(liked ? '${post.likes} + 1' : post.likes, style: const TextStyle(color: AppPalette.muted, fontSize: 10, fontWeight: FontWeight.w700)),
              const SizedBox(width: 14),
              const Icon(Icons.chat_bubble_outline_rounded, color: AppPalette.muted, size: 13),
              const SizedBox(width: 5),
              Text(post.comments, style: const TextStyle(color: AppPalette.muted, fontSize: 10)),
              const Spacer(),
              const Icon(Icons.public_rounded, color: AppPalette.muted, size: 13),
              const SizedBox(width: 4),
              const Text('Public', style: TextStyle(color: AppPalette.muted, fontSize: 10)),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: AppPalette.line),
          ),
          Row(
            children: [
              Expanded(
                child: _PostAction(
                  icon: liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  label: liked ? 'Liked' : 'Like',
                  color: liked ? AppPalette.coral : AppPalette.muted,
                  onTap: onLike,
                ),
              ),
              Expanded(
                child: _PostAction(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: 'Comment',
                  onTap: onComment,
                ),
              ),
              Expanded(
                child: _PostAction(
                  icon: Icons.send_outlined,
                  label: 'Share',
                  onTap: onShare,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditorialArtwork extends StatelessWidget {
  const _EditorialArtwork({
    required this.title,
    required this.caption,
    required this.colors,
  });

  final String title;
  final String caption;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(17),
      child: AspectRatio(
        aspectRatio: 1.62,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            Positioned(
              right: -34,
              top: -53,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: .25), width: 24),
                ),
              ),
            ),
            Positioned(
              right: 35,
              bottom: -72,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .13),
                ),
              ),
            ),
            Positioned(
              left: 18,
              top: 17,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .22),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white.withValues(alpha: .35)),
                ),
                child: const Text('A MOMENT FROM T.BOOK', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
              ),
            ),
            Positioned(
              left: 20,
              bottom: 19,
              right: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontSize: 31, height: .98, fontWeight: FontWeight.w900, letterSpacing: -1.4),
                  ),
                  const SizedBox(height: 8),
                  Text(caption, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            Positioned(
              right: 18,
              bottom: 18,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .2), shape: BoxShape.circle),
                child: const Icon(Icons.north_east_rounded, color: Colors.white, size: 17),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostAction extends StatelessWidget {
  const _PostAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppPalette.muted,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials, required this.color, this.size = 40});

  final String initials;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppPalette.paper, width: 2),
      ),
      child: Center(
        child: Text(initials, style: const TextStyle(color: AppPalette.ink, fontWeight: FontWeight.w900, fontSize: 16)),
      ),
    );
  }
}

class _RightSidebar extends StatelessWidget {
  const _RightSidebar();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: AppPalette.ink,
            borderRadius: BorderRadius.circular(21),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.bolt_rounded, color: AppPalette.yellow, size: 18),
                  SizedBox(width: 6),
                  Text('THIS WEEK', style: TextStyle(color: AppPalette.yellow, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1.4)),
                ],
              ),
              SizedBox(height: 12),
              Text('Good things\nare happening.', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, height: 1.08, letterSpacing: -.6)),
              SizedBox(height: 8),
              Text('Explore what your circles are talking about.', style: TextStyle(color: Color(0xFFB9C1CB), fontSize: 11, height: 1.5)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SidebarCard(
          title: 'Around the community',
          trailing: 'Explore',
          child: Column(
            children: const [
              _TrendRow(number: '01', title: 'Small joys', caption: '2.8k posts', color: AppPalette.coral),
              _TrendRow(number: '02', title: 'Photo walks', caption: '1.6k posts', color: AppPalette.violet),
              _TrendRow(number: '03', title: 'Now playing', caption: '980 posts', color: AppPalette.mint),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SidebarCard(
          title: 'People to know',
          trailing: 'See all',
          child: Column(
            children: const [
              _SuggestedPerson(initials: 'A', name: 'Ari Sen', detail: 'Design & everyday life', color: Color(0xFFFFDDA0)),
              _SuggestedPerson(initials: 'L', name: 'Lina Noor', detail: 'Travel storyteller', color: Color(0xFFFFC8D8)),
              _SuggestedPerson(initials: 'K', name: 'Kai Ahmed', detail: 'Music, art, and more', color: Color(0xFFB9D6FF)),
            ],
          ),
        ),
      ],
    );
  }
}

class _SidebarCard extends StatelessWidget {
  const _SidebarCard({required this.title, required this.trailing, required this.child});

  final String title;
  final String trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppPalette.paper, border: Border.all(color: AppPalette.line), borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12))),
              Text(trailing, style: const TextStyle(color: AppPalette.violet, fontSize: 10, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _TrendRow extends StatelessWidget {
  const _TrendRow({required this.number, required this.title, required this.caption, required this.color});

  final String number;
  final String title;
  final String caption;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Text(number, style: const TextStyle(color: AppPalette.muted, fontSize: 10, fontWeight: FontWeight.w800)),
          const SizedBox(width: 10),
          Container(width: 4, height: 29, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(5))),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
            Text(caption, style: const TextStyle(color: AppPalette.muted, fontSize: 9)),
          ])),
          const Icon(Icons.north_east_rounded, size: 13, color: AppPalette.muted),
        ],
      ),
    );
  }
}

class _SuggestedPerson extends StatelessWidget {
  const _SuggestedPerson({required this.initials, required this.name, required this.detail, required this.color});

  final String initials;
  final String name;
  final String detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          _Avatar(initials: initials, color: color, size: 35),
          const SizedBox(width: 9),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11)),
            Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppPalette.muted, fontSize: 9)),
          ])),
          const Icon(Icons.person_add_alt_1_rounded, size: 16, color: AppPalette.violet),
        ],
      ),
    );
  }
}

class _DiscoverPage extends StatelessWidget {
  const _DiscoverPage({required this.onToast});
  final ValueChanged<String> onToast;

  @override
  Widget build(BuildContext context) {
    final topics = [
      ('Creative corners', 'Art, ideas & inspiration', const Color(0xFFE0D8FF), Icons.palette_outlined),
      ('Everyday escapes', 'Places worth remembering', const Color(0xFFFFD9CB), Icons.explore_outlined),
      ('Now playing', 'Music for every mood', const Color(0xFFC8EDE1), Icons.music_note_rounded),
      ('Made by you', 'Projects and personal wins', const Color(0xFFFFE7AA), Icons.auto_awesome_outlined),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 30),
      children: [
        const Text('Find your next thing.', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w900, letterSpacing: -1.1)),
        const SizedBox(height: 7),
        const Text('A few corners of T.BOOK to wander into.', style: TextStyle(color: AppPalette.muted, fontSize: 12)),
        const SizedBox(height: 22),
        for (final topic in topics)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () => onToast('Explore topics will be connected to live content.'),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: topic.$3, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  children: [
                    Icon(topic.$4, size: 30, color: AppPalette.ink),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(topic.$1, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                      const SizedBox(height: 3),
                      Text(topic.$2, style: const TextStyle(color: AppPalette.ink, fontSize: 11)),
                    ])),
                    const Icon(Icons.arrow_forward_rounded),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ReelsPage extends StatelessWidget {
  const _ReelsPage({required this.onToast});
  final ValueChanged<String> onToast;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: InkWell(
            onTap: () => onToast('Short video upload and playback will be added in the next phase.'),
            borderRadius: BorderRadius.circular(28),
            child: Container(
              height: 520,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF232A4A), Color(0xFF635BDB), Color(0xFFEF907E)],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(right: -50, top: 40, child: Container(width: 230, height: 230, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white24, width: 28)))),
                  Positioned(left: 24, top: 28, child: Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7), decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(30)), child: const Text('T.BOOK SHORTS', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.5)))),
                  const Center(child: Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 72)),
                  const Positioned(left: 24, right: 24, bottom: 28, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Little stories.\nBig feelings.', style: TextStyle(color: Colors.white, fontSize: 34, height: 1.02, fontWeight: FontWeight.w900, letterSpacing: -1)),
                    SizedBox(height: 9),
                    Text('A short-video space is coming to T.BOOK.', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ])),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage({required this.onToast});
  final ValueChanged<String> onToast;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppPalette.violet, Color(0xFF9388EC)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(25),
          ),
          child: const Column(
            children: [
              CircleAvatar(radius: 38, backgroundColor: Color(0xFFD6D2FF), child: Text('T', style: TextStyle(color: AppPalette.ink, fontWeight: FontWeight.w900, fontSize: 27))),
              SizedBox(height: 12),
              Text('Your T.BOOK profile', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)),
              SizedBox(height: 5),
              Text('@yourhandle  ·  Make it yours', style: TextStyle(color: Colors.white70, fontSize: 11)),
              SizedBox(height: 18),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                _ProfileStat(value: '—', label: 'Posts'),
                _ProfileStat(value: '—', label: 'Followers'),
                _ProfileStat(value: '—', label: 'Following'),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text('Your space', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        for (final item in [
          (Icons.bookmark_outline_rounded, 'Saved moments'),
          (Icons.settings_outlined, 'Settings'),
          (Icons.shield_outlined, 'Privacy & safety'),
        ])
          ListTile(
            onTap: () => onToast('${item.$2} will be available after account setup.'),
            leading: Icon(item.$1, color: AppPalette.violet),
            title: Text(item.$2, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            trailing: const Icon(Icons.chevron_right_rounded, color: AppPalette.muted),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
      ],
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
      ],
    );
  }
}
