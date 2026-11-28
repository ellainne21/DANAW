import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;
import 'data.dart';

void go(BuildContext c, Widget w) => Navigator.push(c, MaterialPageRoute(builder: (_) => w));
Future<void> playAudio(BuildContext c, String asset) async {
  if (!await Repo.play(asset) && c.mounted) ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('Audio not available yet')));
}

// Banner colors per tribe: [base, pattern accent]
const art = <String, List<Color>>{
  'meranaw': [Color(0xFFD4A017), Color(0xFF1F4E79)],
  'iranun': [Color(0xFF7B1E3A), Color(0xFFE0A526)],
  'maguindanaon': [Color(0xFF2E7D4F), Color(0xFF111111)],
};
Color dark(Color c) => Color.lerp(c, Colors.black, .35)!;

class Pat extends CustomPainter {
  final Color c; Pat(this.c);
  @override
  void paint(Canvas cv, Size s) {
    final p = Paint()..color = c..style = PaintingStyle.stroke..strokeWidth = 1.6;
    const w = 28.0;
    for (double x = 0; x < s.width + w; x += w) {
      for (double y = 0; y < s.height + w; y += w) {
        cv.drawPath(Path()..moveTo(x + w / 2, y)..lineTo(x + w, y + w / 2)..lineTo(x + w / 2, y + w)..lineTo(x, y + w / 2)..close(), p);
        cv.drawCircle(Offset(x + w / 2, y + w / 2), 2.5, Paint()..color = c);
      }
    }
  }
  @override
  bool shouldRepaint(_) => false;
}

AppBar tribeBar(Tribe t, String title, {List<Widget>? actions}) => AppBar(
    backgroundColor: t.color, centerTitle: true, actions: actions,
    flexibleSpace: CustomPaint(painter: Pat(Colors.white24)),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2, color: Colors.white, fontSize: 22)));

Widget whiteCard(Widget child, {EdgeInsets? pad}) => Card(color: Colors.white, elevation: 2, margin: const EdgeInsets.symmetric(vertical: 6),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), child: Padding(padding: pad ?? const EdgeInsets.all(16), child: child));

class Logo extends StatelessWidget {
  final double size; const Logo({super.key, this.size = 28});
  @override
  Widget build(BuildContext c) {
    const cols = [maroon, Color(0xFFC9892B), Color(0xFFD4A017), Color(0xFF8A9A2B), green];
    return Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < 5; i++)
      Text('DANAW'[i], style: TextStyle(fontSize: size, fontWeight: FontWeight.w900, letterSpacing: 1, color: cols[i]))]);
  }
}

class TribeBanner extends StatelessWidget {
  final Tribe t; final bool tappable; const TribeBanner(this.t, {super.key, this.tappable = true});
  @override
  Widget build(BuildContext c) => GestureDetector(onTap: tappable ? () => go(c, TribePage(t)) : null, child: Container(
      height: 88, margin: const EdgeInsets.only(top: 12), clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: art[t.id]![0], borderRadius: BorderRadius.circular(24)),
      child: Stack(fit: StackFit.expand, children: [
        CustomPaint(painter: Pat(art[t.id]![1].withOpacity(.75))),
        Center(child: Text(t.name.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 1,
            shadows: [Shadow(color: Colors.black87, blurRadius: 6)]))),
      ])));
}

class Shell extends StatefulWidget { const Shell({super.key}); @override State<Shell> createState() => _ShellState(); }
class _ShellState extends State<Shell> {
  int i = 0;
  @override
  Widget build(BuildContext c) => Scaffold(
        appBar: AppBar(backgroundColor: Colors.white, foregroundColor: Colors.black87, centerTitle: true,
            title: i == 0 ? const Logo() : Text(i == 1 ? 'Compare' : 'Cultural Map', style: const TextStyle(fontWeight: FontWeight.bold))),
        drawer: Drawer(child: ListView(children: [
          DrawerHeader(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Logo(size: 36), if (Repo.username != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text('Hello, ${Repo.username}'))])),
          ListTile(leading: const Icon(Icons.bookmark), title: const Text('Saved'), onTap: () => go(c, const SavedPage())),
          ListTile(leading: const Icon(Icons.settings), title: const Text('Settings'), onTap: () => go(c, const SettingsPage())),
          ListTile(leading: const Icon(Icons.info), title: const Text('About'), onTap: () => showAboutDialog(context: c,
              applicationName: 'DANAW', children: const [Text('Content is source-checked and validated by the BCPCH before being labeled Validated.')])),
        ])),
        body: IndexedStack(index: i, children: const [HomePage(), ComparePage(embedded: true), MapPage(embedded: true)]),
        bottomNavigationBar: NavigationBar(selectedIndex: i, onDestinationSelected: (v) => setState(() => i = v), destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.compare_arrows), label: 'Compare'),
          NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: 'Map'),
        ]),
      );
}

const avatarIcons = [Icons.account_balance, Icons.celebration, Icons.music_note, Icons.restaurant, Icons.menu_book, Icons.palette, Icons.checkroom,
  Icons.groups, Icons.history_edu, Icons.texture, Icons.translate, Icons.map, Icons.sailing, Icons.home_work, Icons.star];

class WelcomePage extends StatefulWidget { const WelcomePage({super.key}); @override State<WelcomePage> createState() => _WelcomeState(); }
class _WelcomeState extends State<WelcomePage> {
  final n = TextEditingController(); int a = 0; bool err = false;
  @override
  Widget build(BuildContext c) => Scaffold(body: SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
        const SizedBox(height: 12),
        Center(child: Container(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: BoxDecoration(color: Colors.white, border: Border.all(color: gold, width: 3), borderRadius: BorderRadius.circular(8)), child: const Logo(size: 34))),
        const SizedBox(height: 24),
        const Text('Welcome to DANAW', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Discover the living heritage of the Meranaw, Maguindanaon, and Iranun peoples through interactive cultural learning.', textAlign: TextAlign.center),
        const SizedBox(height: 20),
        whiteCard(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Center(child: Text('Create your profile', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
          const SizedBox(height: 16),
          const Text('Username', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 6),
          TextField(controller: n, decoration: InputDecoration(hintText: 'Enter your username', errorText: err ? 'Please enter a username' : null, filled: true, fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)))),
          const SizedBox(height: 16),
          const Text('Avatar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 8),
          Wrap(spacing: 10, runSpacing: 10, children: [for (var k = 0; k < avatarIcons.length; k++) GestureDetector(onTap: () => setState(() => a = k),
              child: Container(width: 52, height: 52, decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: k == a ? maroon : Colors.transparent, width: 2)), child: Icon(avatarIcons[k], color: maroon)))]),
          const SizedBox(height: 20),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: maroon, padding: const EdgeInsets.symmetric(vertical: 14)), onPressed: () async {
            if (n.text.trim().isEmpty) { setState(() => err = true); return; }
            await Repo.setProfile(n.text.trim(), a);
            if (c.mounted) Navigator.pushReplacement(c, MaterialPageRoute(builder: (_) => const Shell()));
          }, child: const Text('Start exploring')),
        ])),
      ])));
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  Widget quick(BuildContext c, String cat, String tid) {
    final t = Repo.tribe(tid);
    return InkWell(borderRadius: BorderRadius.circular(16), onTap: () => go(c, CategoryPage(t, cat)), child: whiteCard(
        Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(categories[cat], color: t.color, size: 28), const SizedBox(height: 6),
          Text(cat, style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 6),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(color: t.color.withOpacity(.2), borderRadius: BorderRadius.circular(12)),
              child: Text(t.name.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: dark(t.color)))),
        ]), pad: const EdgeInsets.all(8)));
  }
  @override
  Widget build(BuildContext c) => ListView(padding: const EdgeInsets.all(16), children: [
        TextField(readOnly: true, onTap: () => go(c, const SearchPage()),
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'Search tribes, entries, and keywords', filled: true, fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)))),
        const SizedBox(height: 20),
        const Text('Explore by Ethnic Group', style: TextStyle(fontWeight: FontWeight.bold)),
        for (final t in Repo.tribes) TribeBanner(t),
        const SizedBox(height: 20),
        const Text('Quick Access', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        GridView(gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisExtent: 140 * MediaQuery.textScalerOf(c).scale(1), crossAxisSpacing: 8), shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            children: [quick(c, 'Music', 'meranaw'), quick(c, 'Cuisine', 'maguindanaon'), quick(c, 'Dance', 'iranun'), quick(c, 'Language', 'meranaw')]),
        const SizedBox(height: 12),
        const Text('Recently Visited', style: TextStyle(fontWeight: FontWeight.bold)),
        ValueListenableBuilder<List<String>>(valueListenable: Repo.recent, builder: (_, r, __) => r.isEmpty
            ? whiteCard(const Row(children: [Icon(Icons.history), SizedBox(width: 16), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('No recent visit', style: TextStyle(fontWeight: FontWeight.bold)), Text('Explore a tribe to get started', style: TextStyle(fontSize: 12))])]))
            : Column(children: [for (final id in r) if (Repo.entry(id) != null) EntryTile(Repo.entry(id)!)])),
      ]);
}

class EntryTile extends StatelessWidget {
  final Entry e; const EntryTile(this.e, {super.key});
  @override
  Widget build(BuildContext c) => Card(color: Colors.white, elevation: 2, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), child: ListTile(
      title: Text(e.title), subtitle: Text('${Repo.tribe(e.tribe).name} · ${e.category}'),
      trailing: Icon(e.validated ? Icons.verified : Icons.pending, color: e.validated ? green : Colors.orange),
      onTap: () => go(c, EntryPage(e))));
}

class CatTile extends StatelessWidget {
  final String label; final Color color; final bool wide; final VoidCallback onTap;
  const CatTile(this.label, this.color, this.onTap, {super.key, this.wide = false});
  @override
  Widget build(BuildContext c) => InkWell(borderRadius: BorderRadius.circular(16), onTap: onTap, child: Card(color: Colors.white, elevation: 2, margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(padding: EdgeInsets.all(wide ? 20 : 4), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(categories[label], color: color, size: wide ? 32 : 22), const SizedBox(height: 4),
        Text(label, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: wide ? 14 : 9, fontWeight: FontWeight.bold))]))));
}

class TribePage extends StatelessWidget {
  final Tribe t; const TribePage(this.t, {super.key});
  Widget field(String l, String v) => Padding(padding: const EdgeInsets.only(top: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l, style: const TextStyle(fontWeight: FontWeight.bold)), Text(v)]));
  @override
  Widget build(BuildContext c) {
    final others = categories.keys.where((k) => k != 'Language').toList();
    return Scaffold(appBar: tribeBar(t, t.name.toUpperCase()), body: ListView(padding: const EdgeInsets.all(16), children: [
      whiteCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Expanded(child: Text(t.name.toUpperCase(), style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: t.color))),
          IconButton(icon: const Icon(Icons.compare_arrows), tooltip: 'Compare', onPressed: () => go(c, const ComparePage()))]),
        Text(t.name), const Text('Native term', style: TextStyle(fontSize: 11, color: Colors.black54)),
        if (t.aka != null) ...[const SizedBox(height: 10), const Text('Also known as', style: TextStyle(fontSize: 11, color: Colors.black54)), Text(t.aka!, style: const TextStyle(fontSize: 12))],
        field('Geographic Distribution', t.region),
        if (t.population != null) field('Population', t.population!),
        field('Description', t.desc),
      ])),
      if (t.image != null) ...[const SizedBox(height: 12), ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset(t.image!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink())),
        if (t.credit != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text('Photo: ${t.credit}', style: const TextStyle(fontSize: 11)))],
      const SizedBox(height: 12),
      const Text('Explore by Categories', style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      SizedBox(height: 110 * MediaQuery.textScalerOf(c).scale(1), child: CatTile('Language', t.color, () => go(c, CategoryPage(t, 'Language')), wide: true)),
      const SizedBox(height: 8),
      GridView(gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5, mainAxisExtent: 92 * MediaQuery.textScalerOf(c).scale(1), mainAxisSpacing: 8, crossAxisSpacing: 8), shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          children: [for (final k in others) CatTile(k, t.color, () => go(c, CategoryPage(t, k)))]),
    ]));
  }
}

class CategoryPage extends StatelessWidget {
  final Tribe t; final String cat; const CategoryPage(this.t, this.cat, {super.key});
  @override
  Widget build(BuildContext c) {
    final list = Repo.by(t.id, cat);
    return Scaffold(appBar: tribeBar(t, t.name.toUpperCase()), body: ListView(padding: const EdgeInsets.all(16), children: [
      Text(cat.toUpperCase(), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: t.color)),
      if (list.isEmpty) whiteCard(const Text('No entries yet')),
      for (final e in list) EntryTile(e)]));
  }
}

class EntryPage extends StatefulWidget { final Entry e; const EntryPage(this.e, {super.key}); @override State<EntryPage> createState() => _EntryState(); }
class _EntryState extends State<EntryPage> {
  @override
  void initState() { super.initState(); Future.microtask(() => Repo.visit(widget.e.id)); }
  @override
  Widget build(BuildContext c) {
    final e = widget.e, t = Repo.tribe(e.tribe);
    final vocab = e.category == 'Language' ? Repo.vocab.where((v) => v.tribe == e.tribe).toList() : <Vocab>[];
    return Scaffold(
      appBar: tribeBar(t, t.name.toUpperCase(), actions: [
        ValueListenableBuilder<Set<String>>(valueListenable: Repo.saved, builder: (_, s, __) =>
            IconButton(icon: Icon(s.contains(e.id) ? Icons.favorite : Icons.favorite_border, color: Colors.white), onPressed: () => Repo.toggleSave(e.id)))]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        whiteCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(e.title.toUpperCase(), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: t.color)),
          const SizedBox(height: 8),
          Chip(avatar: Icon(e.validated ? Icons.verified : Icons.pending, color: e.validated ? green : Colors.orange), label: Text(e.status)),
          if (e.image != null) ...[const SizedBox(height: 8), ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset(e.image!, errorBuilder: (_, __, ___) => const SizedBox.shrink())),
            if (e.credit != null) Text('Photo: ${e.credit}', style: const TextStyle(fontSize: 11))],
          const SizedBox(height: 8), Text(e.body, style: const TextStyle(fontSize: 15, height: 1.4)),
          if (e.audio != null) TextButton.icon(onPressed: () => playAudio(c, e.audio!), icon: const Icon(Icons.play_arrow), label: const Text('Play audio')),
          const SizedBox(height: 12), Text('SOURCES', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: t.color)),
          for (final s in e.sources) Text('• $s', style: const TextStyle(fontSize: 12)),
        ])),
        if (vocab.isNotEmpty) WordsCard(vocab, t.color),
      ]),
    );
  }
}

class WordsCard extends StatefulWidget { final List<Vocab> v; final Color color; const WordsCard(this.v, this.color, {super.key}); @override State<WordsCard> createState() => _WordsState(); }
class _WordsState extends State<WordsCard> {
  String? g;
  @override
  Widget build(BuildContext c) {
    final groups = widget.v.map((x) => x.grp ?? 'General').toSet().toList();
    g ??= groups.first;
    final rows = widget.v.where((x) => (x.grp ?? 'General') == g).toList();
    return Card(color: Colors.white, elevation: 2, clipBehavior: Clip.antiAlias, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(color: widget.color, padding: const EdgeInsets.all(14), child: const Text('WORDS & PHRASES', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1))),
          SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.all(12), child: Row(children: [for (final x in groups)
            Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(x), selected: x == g, onSelected: (_) => setState(() => g = x)))])),
          Container(color: cream, padding: const EdgeInsets.all(12), child: const Row(children: [
            Expanded(flex: 2, child: Padding(padding: EdgeInsets.only(right: 20), child: Text('English', style: TextStyle(fontWeight: FontWeight.bold)))), Expanded(flex: 3, child: Text('Native', style: TextStyle(fontWeight: FontWeight.bold))), SizedBox(width: 40)])),
          for (final r in rows) Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), decoration: const BoxDecoration(border: Border(top: BorderSide(color: Colors.black12))),
              child: Row(children: [Expanded(flex: 2, child: Padding(padding: const EdgeInsets.only(right: 20), child: Text(r.english))), Expanded(flex: 3, child: Text(r.native, style: const TextStyle(fontWeight: FontWeight.bold))),
                SizedBox(width: 40, child: r.audio == null ? null : IconButton(icon: const Icon(Icons.volume_up, size: 20), tooltip: 'Play pronunciation', onPressed: () => playAudio(c, r.audio!)))])),
        ]));
  }
}

class ComparePage extends StatefulWidget { final bool embedded; const ComparePage({super.key, this.embedded = false}); @override State<ComparePage> createState() => _CmpState(); }
class _CmpState extends State<ComparePage> {
  String cat = 'History';
  @override
  Widget build(BuildContext c) => Scaffold(
        appBar: widget.embedded ? null : AppBar(title: const Text('Compare')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const Text('Compare by category', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Container(padding: const EdgeInsets.symmetric(horizontal: 12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.black26)),
              child: DropdownButton<String>(value: cat, isExpanded: true, underline: const SizedBox(),
                  items: [for (final k in categories.keys) DropdownMenuItem(value: k, child: Text(k))], onChanged: (v) => setState(() => cat = v!))),
          const SizedBox(height: 8),
          for (final t in Repo.tribes) whiteCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.name.toUpperCase(), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: t.color)),
            const SizedBox(height: 8),
            if (Repo.by(t.id, cat).isEmpty) const Text('No entry yet'),
            for (final e in Repo.by(t.id, cat)) InkWell(onTap: () => go(c, EntryPage(e)), child: Padding(padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(e.title, style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 4),
                  Text(e.body, style: const TextStyle(fontSize: 13, height: 1.35)), const SizedBox(height: 4),
                  Text(e.status, style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic))]))),
          ])),
        ]),
      );
}

class SearchPage extends StatefulWidget { const SearchPage({super.key}); @override State<SearchPage> createState() => _SearchState(); }
class _SearchState extends State<SearchPage> {
  String q = '';
  @override
  Widget build(BuildContext c) {
    final k = q.toLowerCase();
    final es = k.isEmpty ? <Entry>[] : Repo.entries.where((e) => '${e.title} ${e.body} ${e.category}'.toLowerCase().contains(k)).toList();
    final vs = k.isEmpty ? <Vocab>[] : Repo.vocab.where((v) => '${v.english} ${v.native}'.toLowerCase().contains(k)).toList();
    return Scaffold(appBar: AppBar(title: TextField(autofocus: true, onChanged: (v) => setState(() => q = v), style: const TextStyle(color: Colors.white),
        decoration: const InputDecoration(hintText: 'Type an English or native word', hintStyle: TextStyle(color: Colors.white70), border: InputBorder.none))),
        body: ListView(padding: const EdgeInsets.all(12), children: [for (final e in es) EntryTile(e),
          for (final v in vs) whiteCard(ListTile(leading: const Icon(Icons.translate), title: Text('${v.english} → ${v.native}'), subtitle: Text(Repo.tribe(v.tribe).name)), pad: EdgeInsets.zero)]));
  }
}

class SavedPage extends StatelessWidget {
  const SavedPage({super.key});
  @override
  Widget build(BuildContext c) => Scaffold(appBar: AppBar(title: const Text('Saved')),
      body: ValueListenableBuilder<Set<String>>(valueListenable: Repo.saved, builder: (_, s, __) => s.isEmpty
          ? const Center(child: Text('No saved entries'))
          : ListView(padding: const EdgeInsets.all(12), children: [for (final id in s) if (Repo.entry(id) != null) EntryTile(Repo.entry(id)!)])));
}

class MapPage extends StatefulWidget { final bool embedded; const MapPage({super.key, this.embedded = false}); @override State<MapPage> createState() => _MapState(); }
class _MapState extends State<MapPage> {
  String? tribe;
  @override
  Widget build(BuildContext c) {
    final ps = Repo.places.where((p) => tribe == null || p.tribe == tribe).toList();
    return Scaffold(appBar: widget.embedded ? null : AppBar(title: const Text('Cultural Map')), body: Column(children: [
      Padding(padding: const EdgeInsets.all(8), child: Wrap(spacing: 8, children: [
        ChoiceChip(label: const Text('All'), selected: tribe == null, onSelected: (_) => setState(() => tribe = null)),
        for (final t in Repo.tribes) ChoiceChip(label: Text(t.name), selected: tribe == t.id, onSelected: (_) => setState(() => tribe = t.id))])),
      Expanded(child: FlutterMap(options: const MapOptions(initialCenter: LatLng(7.9, 124.3), initialZoom: 7), children: [
        TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.danaw'),
        CircleLayer(circles: [for (final p in ps) if (p.radius != null) CircleMarker(point: LatLng(p.lat, p.lng), radius: p.radius!, useRadiusInMeter: true,
            color: Repo.tribe(p.tribe).color.withOpacity(0.25), borderColor: Repo.tribe(p.tribe).color, borderStrokeWidth: 2)]),
        MarkerLayer(markers: [for (final p in ps) Marker(point: LatLng(p.lat, p.lng), width: 44, height: 44,
            child: GestureDetector(onTap: () => showModalBottomSheet(context: c, builder: (_) => ListTile(title: Text(p.name), subtitle: Text(p.desc))),
                child: Icon(Icons.location_on, color: Repo.tribe(p.tribe).color, size: 36)))]),
      ])),
    ]));
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext c) => Scaffold(appBar: AppBar(title: const Text('Settings')), body: ListView(children: [
        const ListTile(title: Text('Text size')),
        ValueListenableBuilder<double>(valueListenable: Repo.textScale, builder: (_, v, __) =>
            Slider(value: v, min: 0.85, max: 1.6, divisions: 5, label: '${(v * 100).round()}%', onChanged: Repo.setTextScale)),
        ValueListenableBuilder<bool>(valueListenable: Repo.highContrast, builder: (_, v, __) =>
            SwitchListTile(title: const Text('High contrast'), value: v, onChanged: Repo.setHighContrast)),
        ListTile(leading: const Icon(Icons.delete), title: const Text('Clear saved items'), onTap: () {
          Repo.clearSaved(); ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('Saved items cleared')));
        }),
      ]));
}
