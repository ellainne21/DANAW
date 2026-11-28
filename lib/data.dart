import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:just_audio/just_audio.dart';

const maroon = Color(0xFF7B1E3A), gold = Color(0xFFD4A017), green = Color(0xFF2E7D4F), cream = Color(0xFFF4F1E4);
const categories = <String, IconData>{
  'Language': Icons.translate, 'History': Icons.history_edu, 'Social Traditions': Icons.groups,
  'Literature': Icons.menu_book, 'Cuisine': Icons.restaurant, 'Music': Icons.music_note,
  'Dance': Icons.celebration, 'Textile': Icons.texture, 'Attire': Icons.checkroom,
  'Visual Art': Icons.palette, 'Architecture': Icons.account_balance,
};

class Tribe {
  final String id, name, region, desc; final String? aka, population, image, credit; final Color color;
  Tribe(Map j) : aka = j['aka'], population = j['population'], image = j['image'], credit = j['credit'], id = j['id'], name = j['name'], region = j['region'], desc = j['desc'],
      color = Color(int.parse('FF${j['color']}', radix: 16));
}
class Entry {
  final String id, tribe, category, title, body, status; final String? audio, image, credit; final List<String> sources;
  Entry(Map j) : audio = j['audio'], image = j['image'], credit = j['credit'], id = j['id'], tribe = j['tribe'], category = j['category'], title = j['title'],
      body = j['body'], status = j['status'], sources = List<String>.from(j['sources'] is String ? jsonDecode(j['sources']) : j['sources']);
  bool get validated => status == 'Validated';
}
class Vocab { final String tribe, english, native; final String? audio, grp; Vocab(Map j) : audio = j['audio'], grp = j['grp'], tribe = j['tribe'], english = j['english'], native = j['native']; }
class Place { final String name, tribe, desc; final double lat, lng; final double? radius;
  Place(Map j) : radius = (j['radius'] as num?)?.toDouble(), name = j['name'], tribe = j['tribe'], desc = j['desc'], lat = j['lat'], lng = j['lng']; }
class QuizQ { final String q; final List<String> choices; final int answer;
  QuizQ(Map j) : q = j['q'], choices = List<String>.from(j['choices'] is String ? jsonDecode(j['choices']) : j['choices']), answer = j['answer']; }

class Repo {
  static late List<Tribe> tribes; static late List<Entry> entries; static late List<Vocab> vocab;
  static late List<Place> places; static late List<QuizQ> quiz; static late SharedPreferences prefs;
  static final saved = ValueNotifier<Set<String>>({});
  static final recent = ValueNotifier<List<String>>([]);

  static const seedVersion = 9; // bump when danaw.json changes to re-import
  static final textScale = ValueNotifier<double>(1.0);
  static final highContrast = ValueNotifier<bool>(false);
  static final player = AudioPlayer();

  static Future<void> load() async {
    prefs = await SharedPreferences.getInstance();
    final db = await openDatabase(p.join(await getDatabasesPath(), 'danaw_v4.db'), version: 1, onCreate: (d, _) async {
      await d.execute('CREATE TABLE tribes(id TEXT PRIMARY KEY, name TEXT, color TEXT, region TEXT, desc TEXT, aka TEXT, population TEXT, image TEXT, credit TEXT)');
      await d.execute('CREATE TABLE entries(id TEXT PRIMARY KEY, tribe TEXT, category TEXT, title TEXT, body TEXT, status TEXT, sources TEXT, audio TEXT, image TEXT, credit TEXT)');
      await d.execute('CREATE TABLE vocab(id INTEGER PRIMARY KEY AUTOINCREMENT, tribe TEXT, english TEXT, native TEXT, audio TEXT, grp TEXT)');
      await d.execute('CREATE TABLE places(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, tribe TEXT, lat REAL, lng REAL, desc TEXT, radius REAL)');
      await d.execute('CREATE TABLE quiz(id INTEGER PRIMARY KEY AUTOINCREMENT, q TEXT, choices TEXT, answer INTEGER)');
    });
    if (prefs.getInt('seed') != seedVersion) { await _seed(db); await prefs.setInt('seed', seedVersion); }
    tribes = [for (final r in await db.query('tribes')) Tribe(r)];
    entries = [for (final r in await db.query('entries')) Entry(r)];
    vocab = [for (final r in await db.query('vocab')) Vocab(r)];
    places = [for (final r in await db.query('places')) Place(r)];
    quiz = [for (final r in await db.query('quiz')) QuizQ(r)];
    saved.value = (prefs.getStringList('saved') ?? []).toSet();
    recent.value = prefs.getStringList('recent') ?? [];
    textScale.value = prefs.getDouble('textScale') ?? 1.0;
    highContrast.value = prefs.getBool('highContrast') ?? false;
  }

  static Future<void> _seed(Database db) async {
    final j = jsonDecode(await rootBundle.loadString('assets/data/danaw.json'));
    final b = db.batch();
    for (final t in ['tribes', 'entries', 'vocab', 'places', 'quiz']) { b.delete(t); }
    for (final t in j['tribes']) { b.insert('tribes', {...t}); }
    for (final e in j['entries']) { b.insert('entries', {...e, 'sources': jsonEncode(e['sources'])}); }
    for (final v in j['vocab']) { b.insert('vocab', {...v}); }
    for (final pl in j['places']) { b.insert('places', {...pl}); }
    for (final q in j['quiz']) { b.insert('quiz', {...q, 'choices': jsonEncode(q['choices'])}); }
    await b.commit(noResult: true);
  }

  static Future<bool> play(String asset) async {
    try { await player.setAsset(asset); await player.play(); return true; } catch (_) { return false; }
  }
  static void setTextScale(double v) { textScale.value = v; prefs.setDouble('textScale', v); }
  static void setHighContrast(bool v) { highContrast.value = v; prefs.setBool('highContrast', v); }
  static void clearSaved() { saved.value = {}; prefs.setStringList('saved', []); }

  static Tribe tribe(String id) => tribes.firstWhere((t) => t.id == id);
  static Entry? entry(String id) { for (final e in entries) { if (e.id == id) return e; } return null; }
  static List<Entry> by(String tribe, String cat) => entries.where((e) => e.tribe == tribe && e.category == cat).toList();
  static void toggleSave(String id) {
    final s = {...saved.value}; s.contains(id) ? s.remove(id) : s.add(id);
    saved.value = s; prefs.setStringList('saved', s.toList());
  }
  static void visit(String id) {
    final r = [id, ...recent.value.where((x) => x != id)].take(5).toList();
    recent.value = r; prefs.setStringList('recent', r);
  }
  static String? get username => prefs.getString('username');
  static int get avatar => prefs.getInt('avatar') ?? 0;
  static Future<void> setProfile(String n, int a) async { await prefs.setString('username', n); await prefs.setInt('avatar', a); }
}
