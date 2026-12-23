import 'package:material_ui/material_ui.dart';

void main() => runApp(const TBookApp());

class P {
  static const ink = Color(0xFF11182D);
  static const muted = Color(0xFF7C8795);
  static const bg = Color(0xFFF3F5FA);
  static const paper = Colors.white;
  static const line = Color(0xFFE6EAF1);
  static const violet = Color(0xFF6658F5);
  static const cyan = Color(0xFF43C7D7);
  static const mint = Color(0xFF62D8BC);
  static const pink = Color(0xFFFF82A7);
}

class TBookApp extends StatelessWidget {
  const TBookApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'T.BOOK', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: P.bg,
      colorScheme: ColorScheme.fromSeed(seedColor: P.violet),
      textTheme: Theme.of(context).textTheme.apply(bodyColor: P.ink, displayColor: P.ink, fontFamily: 'Arial')),
    home: const Shell(),
  );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  final Set<int> liked = {};
  final List<String> notes = ['building something new ✨', 'coffee + ideas ☕'];

  void toast(String message) {
    ScaffoldMessenger.of(context)..hideCurrentSnackBar()..showSnackBar(SnackBar(
      content: Text(message), behavior: SnackBarBehavior.floating, backgroundColor: P.ink));
  }

  void go(int value) {
    if (value == 2) { createPost(); return; }
    setState(() => tab = value);
  }

  Future<void> createPost() async {
    final c = TextEditingController();
    await showModalBottomSheet<void>(context: context, isScrollControlled: true,
      backgroundColor: P.paper, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 24, 20, 24 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Create a moment', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6), const Text('Share something worth remembering.', style: TextStyle(color: P.muted)),
          const SizedBox(height: 16),
          TextField(controller: c, minLines: 3, maxLines: 6, decoration: InputDecoration(
            hintText: 'What is unfolding in your world?', filled: true, fillColor: P.bg,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none))),
          const SizedBox(height: 14),
          Row(children: [const Icon(Icons.image_outlined, color: P.violet), const SizedBox(width: 8),
            const Text('Photo / video'), const Spacer(),
            FilledButton(onPressed: () { Navigator.pop(ctx); toast('Draft saved locally. Publishing will be connected later.'); }, child: const Text('Save draft'))]),
        ]),
      ));
    c.dispose();
  }

  Future<void> createNote() async {
    final c = TextEditingController();
    await showDialog<void>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Drop a Note'),
      content: TextField(controller: c, maxLength: 70, autofocus: true, decoration: const InputDecoration(hintText: 'A thought, a mood, a little update...')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(onPressed: () { final value = c.text.trim(); if (value.isNotEmpty) setState(() => notes.insert(0, value)); Navigator.pop(ctx); }, child: const Text('Share Note')),
      ],
    ));
    c.dispose();
  }

  void liveDp() => showModalBottomSheet<void>(context: context, isScrollControlled: true,
    backgroundColor: P.paper, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
    builder: (ctx) => Padding(padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const Expanded(child: Text('Create your Live DP', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900))),
          IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close))]),
        const Text('Turn a photo into a 5–10 second cinematic video portrait.', style: TextStyle(color: P.muted)),
        const SizedBox(height: 17),
        Container(height: 160, width: double.infinity, decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(colors: [Color(0xFF11182D), Color(0xFF5148B8), Color(0xFF148A9A)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
          child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.auto_awesome, color: Colors.white, size: 38), SizedBox(height: 8),
            Text('LIVE DP STUDIO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 2)),
            SizedBox(height: 5), Text('Hair  •  Light  •  Motion  •  Atmosphere', style: TextStyle(color: Colors.white70, fontSize: 10)),
          ])),
        const SizedBox(height: 14),
        const Wrap(spacing: 7, runSpacing: 7, children: [
          _StyleTag('Cinematic'), _StyleTag('Collector Aura'), _StyleTag('Dreamlight'), _StyleTag('Neon Energy'),
        ]),
        const SizedBox(height: 17),
        SizedBox(width: double.infinity, child: FilledButton.icon(
          onPressed: () { Navigator.pop(ctx); toast('Live DP is a planned AI feature. The generator will be connected later.'); },
          icon: const Icon(Icons.auto_awesome), label: const Text('Choose photo & generate'),
          style: FilledButton.styleFrom(backgroundColor: P.violet, padding: const EdgeInsets.symmetric(vertical: 15)))),
        const SizedBox(height: 8),
        const Center(child: Text('Concept preview • AI service not connected yet', style: TextStyle(color: P.muted, fontSize: 10))),
      ])));

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, size) {
    final desktop = size.maxWidth >= 900;
    return Scaffold(body: SafeArea(child: Row(children: [
      if (desktop) SideNav(selected: tab, onSelect: go),
      Expanded(child: Column(children: [
        TopBar(compact: !desktop, onInbox: () => go(3), onNotes: createNote, onCreate: createPost),
        Expanded(child: page(size.maxWidth, desktop)),
        if (!desktop) BottomNav(selected: tab, onSelect: go),
      ])),
    ])));
  });

  Widget page(double width, bool desktop) {
    switch (tab) {
      case 1: return DiscoverPage(onToast: toast);
      case 3: return InboxPage(onToast: toast);
      case 4: return ProfilePage(onLiveDp: liveDp, onToast: toast);
      default: return HomePage(desktop: desktop, width: width, notes: notes, liked: liked,
        onLike: (id) => setState(() => liked.contains(id) ? liked.remove(id) : liked.add(id)),
        onCreateNote: createNote, onLiveDp: liveDp, onToast: toast);
    }
  }
}

class Brand extends StatelessWidget {
  const Brand({super.key});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 35, height: 35, decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [P.violet, P.cyan]), borderRadius: BorderRadius.circular(12)),
      child: const Icon(Icons.bubble_chart_rounded, color: Colors.white, size: 22)),
    const SizedBox(width: 9),
    const Text('t.book', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: -1.3)),
  ]);
}

class TopBar extends StatelessWidget {
  const TopBar({required this.compact, required this.onInbox, required this.onNotes, required this.onCreate, super.key});
  final bool compact; final VoidCallback onInbox, onNotes, onCreate;
  @override
  Widget build(BuildContext context) => Container(height: 69, padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 27),
    decoration: const BoxDecoration(color: P.paper, border: Border(bottom: BorderSide(color: P.line))),
    child: Row(children: [
      const Brand(), const SizedBox(width: 24),
      if (!compact) Expanded(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 430),
        child: TextField(decoration: InputDecoration(hintText: 'Search people, ideas, circles...', prefixIcon: const Icon(Icons.search, size: 20),
          filled: true, fillColor: P.bg, contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)))))
      else const Spacer(),
      IconButton(onPressed: onNotes, tooltip: 'Create a Note', icon: const Icon(Icons.sticky_note_2_outlined)),
      IconButton(onPressed: onInbox, tooltip: 'Inbox', icon: const Badge(smallSize: 8, child: Icon(Icons.forum_outlined))),
      const SizedBox(width: 4),
      FilledButton.tonalIcon(onPressed: onCreate, icon: const Icon(Icons.add, size: 18), label: Text(compact ? 'Post' : 'Create')),
    ]));
}

class SideNav extends StatelessWidget {
  const SideNav({required this.selected, required this.onSelect, super.key});
  final int selected; final ValueChanged<int> onSelect;
  @override
  Widget build(BuildContext context) {
    const items = [(Icons.home_rounded, 'Home', 0), (Icons.explore_rounded, 'Discover', 1), (Icons.add_circle_outline, 'Create', 2), (Icons.forum_rounded, 'Inbox', 3), (Icons.person_rounded, 'Profile', 4)];
    return Container(width: 218, padding: const EdgeInsets.fromLTRB(17, 25, 14, 18),
      decoration: const BoxDecoration(color: P.paper, border: Border(right: BorderSide(color: P.line))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(padding: EdgeInsets.only(left: 8, bottom: 30), child: Brand()),
        for (final item in items) Padding(padding: const EdgeInsets.only(bottom: 7), child: NavItem(
          icon: item.$1, label: item.$2, selected: selected == item.$3, onTap: () => onSelect(item.$3))),
        const Spacer(),
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF171D38), Color(0xFF5148B8)]), borderRadius: BorderRadius.circular(18)),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.auto_awesome, color: Color(0xFFFFC76A)), SizedBox(height: 11),
            Text('Make it move.', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
            SizedBox(height: 5), Text('Meet Live DP — your profile, in motion.', style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.4)),
          ])),
        const SizedBox(height: 18),
        const Padding(padding: EdgeInsets.only(left: 8), child: Text('T.BOOK  •  CONCEPT PREVIEW', style: TextStyle(color: P.muted, fontSize: 9, letterSpacing: 1))),
      ]));
  }
}

class NavItem extends StatelessWidget {
  const NavItem({required this.icon, required this.label, required this.selected, required this.onTap, super.key});
  final IconData icon; final String label; final bool selected; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(color: selected ? const Color(0xFFEFEDFF) : Colors.transparent,
    borderRadius: BorderRadius.circular(14), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14),
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13), child: Row(children: [
        Icon(icon, size: 20, color: selected ? P.violet : P.muted), const SizedBox(width: 13),
        Text(label, style: TextStyle(fontSize: 13, fontWeight: selected ? FontWeight.w900 : FontWeight.w600, color: selected ? P.violet : P.ink)),
      ]))));
}

class BottomNav extends StatelessWidget {
  const BottomNav({required this.selected, required this.onSelect, super.key});
  final int selected; final ValueChanged<int> onSelect;
  @override
  Widget build(BuildContext context) {
    const items = [(Icons.home_rounded, 0), (Icons.explore_outlined, 1), (Icons.add_rounded, 2), (Icons.forum_outlined, 3), (Icons.person_outline, 4)];
    return Container(height: 65, decoration: const BoxDecoration(color: P.paper, border: Border(top: BorderSide(color: P.line))),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [for (final item in items)
        IconButton(onPressed: () => onSelect(item.$2), icon: Container(width: 39, height: 39,
          decoration: BoxDecoration(color: item.$2 == 2 ? P.ink : selected == item.$2 ? const Color(0xFFEFEDFF) : Colors.transparent, borderRadius: BorderRadius.circular(13)),
          child: Icon(item.$1, color: item.$2 == 2 ? Colors.white : selected == item.$2 ? P.violet : P.muted))),
      ]));
  }
}

class HomePage extends StatelessWidget {
  const HomePage({required this.desktop, required this.width, required this.notes, required this.liked, required this.onLike, required this.onCreateNote, required this.onLiveDp, required this.onToast, super.key});
  final bool desktop; final double width; final List<String> notes; final Set<int> liked;
  final ValueChanged<int> onLike; final VoidCallback onCreateNote, onLiveDp; final ValueChanged<String> onToast;
  @override
  Widget build(BuildContext context) {
    final wide = width >= 1160;
    return ListView(padding: EdgeInsets.fromLTRB(desktop ? 27 : 13, 22, desktop ? 27 : 13, 28), children: [
      Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1110), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Your world, in motion.', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: -1.2)),
          const SizedBox(height: 5), const Text('A little space for everything that makes you, you.', style: TextStyle(color: P.muted, fontSize: 12)),
          const SizedBox(height: 19), NotesStrip(notes: notes, onAdd: onCreateNote),
          const SizedBox(height: 17), LiveDpBanner(onTap: onLiveDp),
          const SizedBox(height: 18), Composer(onTap: () => onToast('Use Create to start a post.')),
          const SizedBox(height: 19),
          const Row(children: [Text('Your circle', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)), Spacer(), Text('For you  ·  Following', style: TextStyle(color: P.violet, fontSize: 11, fontWeight: FontWeight.w800))]),
          const SizedBox(height: 12),
          PostCard(index: 1, name: 'Mira Hasan', handle: '@miramakes', time: '12 min ago',
            text: 'Collecting little moments that feel like a whole universe. What are you creating this week?',
            tag: 'CREATIVE LIFE', colors: const [Color(0xFF18213D), Color(0xFF6B5CF6), Color(0xFF43B8B0)],
            liked: liked.contains(1), onLike: () => onLike(1), onToast: onToast),
          const SizedBox(height: 14),
          PostCard(index: 2, name: 'Rafi Noor', handle: '@rafinorth', time: '38 min ago',
            text: 'A quiet reminder: your next chapter does not need to look like anyone else’s.',
            tag: 'THOUGHTS', colors: const [Color(0xFF1D3340), Color(0xFF399C91), Color(0xFFB6D9BD)],
            liked: liked.contains(2), onLike: () => onLike(2), onToast: onToast),
        ])),
        if (wide) ...[const SizedBox(width: 19), const SizedBox(width: 265, child: RightRail())],
      ]))),
    ]);
  }
}

class NotesStrip extends StatelessWidget {
  const NotesStrip({required this.notes, required this.onAdd, super.key});
  final List<String> notes; final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: P.paper, border: Border.all(color: P.line), borderRadius: BorderRadius.circular(19)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const Text('T.NOTES', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.2)), const Spacer(), TextButton(onPressed: onAdd, child: const Text('+ Add note'))]),
      SizedBox(height: 70, child: ListView(scrollDirection: Axis.horizontal, children: [
        NoteBubble(label: 'Your note', text: 'Share a thought', color: const Color(0xFFECEAFF), onTap: onAdd, add: true),
        for (var i = 0; i < notes.length; i++) NoteBubble(label: 'You', text: notes[i], color: i.isEven ? const Color(0xFFE1F7F2) : const Color(0xFFFFEAF0), onTap: onAdd),
        const NoteBubble(label: 'Ari Sen', text: 'late night ideas ✍️', color: Color(0xFFFFF0D8)),
        const NoteBubble(label: 'Lina Noor', text: 'somewhere by the sea 🌊', color: Color(0xFFE4F0FF)),
      ])),
    ]));
}

class NoteBubble extends StatelessWidget {
  const NoteBubble({required this.label, required this.text, required this.color, this.onTap, this.add = false, super.key});
  final String label, text; final Color color; final VoidCallback? onTap; final bool add;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14),
    child: Container(width: 142, margin: const EdgeInsets.only(right: 8), padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Icon(add ? Icons.add_circle_outline : Icons.circle, size: 12, color: P.violet), const SizedBox(width: 5),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 10))]),
        const Spacer(), Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
      ])));
}

class LiveDpBanner extends StatelessWidget {
  const LiveDpBanner({required this.onTap, super.key}); final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(21),
    child: Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF141B36), Color(0xFF403A93), Color(0xFF147E91)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.circular(21)),
      child: Row(children: [
        Container(width: 53, height: 53, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white70, width: 2),
          gradient: const LinearGradient(colors: [P.violet, P.mint])), child: const Icon(Icons.motion_photos_on_outlined, color: Colors.white, size: 26)),
        const SizedBox(width: 12),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('INTRODUCING  ·  LIVE DP', style: TextStyle(color: P.mint, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
          SizedBox(height: 5), Text('Your profile has a pulse.', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
          SizedBox(height: 3), Text('Create a cinematic 5–10 sec video portrait.', style: TextStyle(color: Colors.white70, fontSize: 10)),
        ])),
        const Icon(Icons.arrow_forward_rounded, color: Colors.white),
      ])));
}

class Composer extends StatelessWidget {
  const Composer({required this.onTap, super.key}); final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(17),
    child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: P.paper, border: Border.all(color: P.line), borderRadius: BorderRadius.circular(17)),
      child: const Row(children: [
        CircleAvatar(backgroundColor: Color(0xFFECEAFF), child: Icon(Icons.person, color: P.violet)),
        SizedBox(width: 10), Expanded(child: Text('What is unfolding in your world?', style: TextStyle(color: P.muted, fontSize: 12))),
        Icon(Icons.add_photo_alternate_outlined, color: P.violet),
      ])));
}

class PostCard extends StatelessWidget {
  const PostCard({required this.index, required this.name, required this.handle, required this.time, required this.text, required this.tag, required this.colors, required this.liked, required this.onLike, required this.onToast, super.key});
  final int index; final String name, handle, time, text, tag; final List<Color> colors; final bool liked; final VoidCallback onLike; final ValueChanged<String> onToast;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: P.paper, border: Border.all(color: P.line), borderRadius: BorderRadius.circular(20)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        CircleAvatar(backgroundColor: colors.first, child: Text(name.substring(0, 1), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
        const SizedBox(width: 9), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
          Text(handle + '  ·  ' + time, style: const TextStyle(fontSize: 9, color: P.muted)),
        ])), const Icon(Icons.more_horiz, color: P.muted),
      ]),
      const SizedBox(height: 12), Text(text, style: const TextStyle(fontSize: 12, height: 1.5)),
      const SizedBox(height: 12),
      Container(height: 176, width: double.infinity, decoration: BoxDecoration(borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight)),
        child: Stack(children: [
          Positioned(right: -20, top: -48, child: Container(width: 170, height: 170, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white24, width: 25)))),
          Positioned(left: 15, top: 13, child: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(30)),
            child: Text(tag, style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1.1)))),
          const Positioned(left: 16, bottom: 16, child: Text('A MOMENT\nTO KEEP.', style: TextStyle(color: Colors.white, fontSize: 25, height: 1, fontWeight: FontWeight.w900, letterSpacing: -1))),
          const Positioned(right: 16, bottom: 16, child: Icon(Icons.north_east, color: Colors.white, size: 20)),
        ])),
      const SizedBox(height: 12),
      Row(children: [
        ActionItem(icon: liked ? Icons.favorite : Icons.favorite_border, label: liked ? 'Liked' : 'Like', color: liked ? P.pink : P.muted, onTap: onLike),
        const SizedBox(width: 20), ActionItem(icon: Icons.mode_comment_outlined, label: 'Reply', onTap: () => onToast('Replies will be connected later.')),
        const Spacer(), ActionItem(icon: Icons.bookmark_border, label: 'Save', onTap: () => onToast('Saved items will be available in your library.')),
      ]),
    ]));
}

class ActionItem extends StatelessWidget {
  const ActionItem({required this.icon, required this.label, required this.onTap, this.color = P.muted, super.key});
  final IconData icon; final String label; final Color color; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, child: Row(children: [
    Icon(icon, size: 17, color: color), const SizedBox(width: 5),
    Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
  ]));
}

class RightRail extends StatelessWidget {
  const RightRail({super.key});
  @override
  Widget build(BuildContext context) => Column(children: [
    Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: P.ink, borderRadius: BorderRadius.circular(19)),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('YOUR SPACE, YOUR PACE', style: TextStyle(color: P.mint, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        SizedBox(height: 12), Text('A different kind of social.', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900, height: 1.1)),
        SizedBox(height: 7), Text('Find your people. Keep your moments. Make something new.', style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.5)),
      ])),
    const SizedBox(height: 13),
    const RailCard(title: 'Your circles', rows: [
      RailRow(icon: Icons.palette_outlined, title: 'Creative minds', caption: 'Ideas & inspiration', color: P.violet),
      RailRow(icon: Icons.headphones_outlined, title: 'Now playing', caption: 'Music and moods', color: P.pink),
      RailRow(icon: Icons.public_outlined, title: 'Open world', caption: 'Stories everywhere', color: P.cyan),
    ]),
    const SizedBox(height: 13),
    const RailCard(title: 'Quick access', rows: [
      RailRow(icon: Icons.sticky_note_2_outlined, title: 'T.Notes', caption: 'Little updates, your way', color: Color(0xFFE5A93B)),
      RailRow(icon: Icons.auto_awesome, title: 'AI Studio', caption: 'Create beyond ordinary', color: P.violet),
      RailRow(icon: Icons.video_camera_front_outlined, title: 'Live DP', caption: 'A profile in motion', color: P.mint),
    ]),
  ]);
}

class RailCard extends StatelessWidget {
  const RailCard({required this.title, required this.rows, super.key});
  final String title; final List<RailRow> rows;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: P.paper, border: Border.all(color: P.line), borderRadius: BorderRadius.circular(18)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8), for (final row in rows) row,
    ]));
}

class RailRow extends StatelessWidget {
  const RailRow({required this.icon, required this.title, required this.caption, required this.color, super.key});
  final IconData icon; final String title, caption; final Color color;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [
    Container(width: 32, height: 32, decoration: BoxDecoration(color: color.withValues(alpha: .13), borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, size: 17, color: color)),
    const SizedBox(width: 9), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
      Text(caption, style: const TextStyle(fontSize: 9, color: P.muted)),
    ])),
  ]));
}

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({required this.onToast, super.key}); final ValueChanged<String> onToast;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('Explore the unexpected.', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: -1)),
    const SizedBox(height: 6), const Text('Find ideas, people and places to belong.', style: TextStyle(color: P.muted, fontSize: 12)),
    const SizedBox(height: 20),
    for (final item in [
      (Icons.palette_outlined, 'Creative minds', 'Make, share, inspire', Color(0xFFECEAFF)),
      (Icons.public_outlined, 'Open world', 'Stories from everywhere', Color(0xFFE1F5F2)),
      (Icons.headphones_outlined, 'Now playing', 'Music, moods and moments', Color(0xFFFFEAF0)),
      (Icons.auto_awesome, 'AI Studio', 'Turn imagination into something real', Color(0xFFFFF0D8)),
    ]) Padding(padding: const EdgeInsets.only(bottom: 12), child: InkWell(
      onTap: () => onToast(item.$2 + ' will open when connected to live content.'),
      borderRadius: BorderRadius.circular(19), child: Container(padding: const EdgeInsets.all(19),
        decoration: BoxDecoration(color: item.$4, borderRadius: BorderRadius.circular(19)),
        child: Row(children: [Icon(item.$1, size: 29), const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.$2, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
            Text(item.$3, style: const TextStyle(fontSize: 11, color: P.muted)),
          ])), const Icon(Icons.arrow_forward_rounded)])))),
  ]);
}

class InboxPage extends StatelessWidget {
  const InboxPage({required this.onToast, super.key}); final ValueChanged<String> onToast;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    Row(children: [const Expanded(child: Text('Your Inbox', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: -1))),
      IconButton(onPressed: () => onToast('New message flow will be connected later.'), icon: const Icon(Icons.edit_square))]),
    const Text('Conversations that matter.', style: TextStyle(color: P.muted, fontSize: 12)),
    const SizedBox(height: 17),
    TextField(decoration: InputDecoration(hintText: 'Search messages', prefixIcon: const Icon(Icons.search), filled: true, fillColor: P.paper,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none))),
    const SizedBox(height: 12),
    for (final person in [
      ('AS', 'Ari Sen', 'That idea sounds amazing! ✨', '2m', P.violet),
      ('LN', 'Lina Noor', 'Sent you a moment', '18m', P.pink),
      ('KN', 'Kai Ahmed', 'Are we still on for today?', '1h', P.cyan),
      ('MR', 'Mira Rahman', 'You: Thanks for sharing!', '3h', P.mint),
    ]) ListTile(contentPadding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
      leading: CircleAvatar(radius: 24, backgroundColor: person.$5, child: Text(person.$1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
      title: Text(person.$2, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
      subtitle: Text(person.$3, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: P.muted)),
      trailing: Text(person.$4, style: const TextStyle(fontSize: 9, color: P.muted)),
      onTap: () => onToast('Chat screen prototype — real-time messaging will be connected later.')),
  ]);
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({required this.onLiveDp, required this.onToast, super.key});
  final VoidCallback onLiveDp; final ValueChanged<String> onToast;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    Container(padding: const EdgeInsets.all(21), decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF171D38), Color(0xFF5148B8), Color(0xFF168A9B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.circular(24)), child: Column(children: [
        Stack(alignment: Alignment.bottomRight, children: [
          Container(padding: const EdgeInsets.all(3), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: P.mint, width: 2)),
            child: const CircleAvatar(radius: 42, backgroundColor: Color(0xFFD9D6FF), child: Text('T', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w900, color: P.ink)))),
          Container(width: 27, height: 27, decoration: const BoxDecoration(color: P.mint, shape: BoxShape.circle), child: const Icon(Icons.motion_photos_on, size: 15, color: P.ink)),
        ]),
        const SizedBox(height: 12), const Text('Your T.BOOK identity', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)),
        const Text('@yourhandle  ·  Make it yours', style: TextStyle(color: Colors.white70, fontSize: 11)),
        const SizedBox(height: 17),
        const Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          ProfileStat(value: '—', label: 'Posts'), ProfileStat(value: '—', label: 'Followers'), ProfileStat(value: '—', label: 'Following'),
        ]),
      ])),
    const SizedBox(height: 14),
    OutlinedButton.icon(onPressed: onLiveDp, icon: const Icon(Icons.auto_awesome), label: const Text('Create a Live DP')),
    const SizedBox(height: 12), const Text('Your space', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
    for (final item in [(Icons.sticky_note_2_outlined, 'My Notes'), (Icons.bookmark_outline, 'Saved moments'), (Icons.groups_outlined, 'My circles'), (Icons.shield_outlined, 'Privacy & safety'), (Icons.settings_outlined, 'Settings')])
      ListTile(leading: Icon(item.$1, color: P.violet), title: Text(item.$2, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        trailing: const Icon(Icons.chevron_right, color: P.muted), onTap: () => onToast(item.$2 + ' will be developed in a later phase.')),
  ]);
}

class ProfileStat extends StatelessWidget {
  const ProfileStat({required this.value, required this.label, super.key}); final String value, label;
  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
    Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
  ]);
}

class StyleTag extends StatelessWidget {
  const StyleTag(this.label, {super.key}); final String label;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(color: const Color(0xFFEFEDFF), borderRadius: BorderRadius.circular(30)),
    child: Text(label, style: const TextStyle(color: P.violet, fontWeight: FontWeight.w800, fontSize: 10)));
}
