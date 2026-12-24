import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

enum RepeatMode { off, all, one }

/// Estado global de la app: reproductor, biblioteca, playlists, favoritos,
/// ecualizador visual, tema y persistencia local.
class AppState extends ChangeNotifier {
  AppState({AudioPlayer? player}) : _player = player ?? AudioPlayer() {
    _listen();
  }

  final AudioPlayer _player;
  bool _disposed = false;
  final List<StreamSubscription<dynamic>> _subs = [];
  final List<Track> tracks = buildCatalog();
  final Random _random = Random();

  // Biblioteca / filtros
  String query = '';
  String? genreFilter;
  String sortBy = 'popularidad';

  // Colecciones del usuario
  final Set<String> favorites = {};
  final List<Playlist> playlists = [];
  final List<String> recent = [];

  // Reproducción
  Track? current;
  List<Track> queue = [];
  bool playing = false;
  bool loading = false;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  double volume = 0.8;
  double speed = 1.0;
  bool shuffle = false;
  RepeatMode repeat = RepeatMode.off;
  Timer? _sleepTimer;
  int? sleepMinutes;

  // Ecualizador visual (graves / medios / agudos, -12..+12 dB de adorno
  // honesto: mueven las barras y un pelín el volumen general).
  double eqBass = 0;
  double eqMid = 0;
  double eqTreble = 0;

  // Tema
  bool dark = true;
  int accentIndex = 0;
  static const List<Color> accents = [
    Color(0xFF7C4DFF),
    Color(0xFF00BFA5),
    Color(0xFFFF6E40),
    Color(0xFF40C4FF),
    Color(0xFFFF4081),
  ];
  Color get accent => accents[accentIndex % accents.length];

  Track byId(String id) => tracks.firstWhere((t) => t.id == id);

  List<Track> get visible {
    var list = tracks
        .where((t) =>
            t.matches(query) &&
            (genreFilter == null || t.genre == genreFilter))
        .toList();
    switch (sortBy) {
      case 'titulo':
        list.sort((a, b) => a.title.compareTo(b.title));
      case 'artista':
        list.sort((a, b) => a.artist.compareTo(b.artist));
      default:
        list.sort((a, b) => b.plays.compareTo(a.plays));
    }
    return list;
  }

  List<Track> get favoriteTracks =>
      tracks.where((t) => favorites.contains(t.id)).toList();

  List<Track> get recentTracks =>
      recent.map((id) => tracks.where((t) => t.id == id)).expand((e) => e).toList();

  bool isFavorite(Track t) => favorites.contains(t.id);

  void _listen() {
    _subs.add(_player.playerStateStream.listen((state) {
      playing = state.playing;
      loading = state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;
      if (state.processingState == ProcessingState.completed) {
        _onCompleted();
      }
      if (!_disposed) notifyListeners();
    }));
    _subs.add(_player.positionStream.listen((p) {
      position = p;
      if (!_disposed) notifyListeners();
    }));
    _subs.add(_player.durationStream.listen((d) {
      duration = d ?? Duration.zero;
      if (!_disposed) notifyListeners();
    }));
  }

  Future<void> playTrack(Track track, {List<Track>? from}) async {
    queue = from ?? visible;
    if (!queue.contains(track)) queue = [track, ...queue];
    current = track;
    recent.remove(track.id);
    recent.insert(0, track.id);
    if (recent.length > 12) recent.removeLast();
    loading = true;
    notifyListeners();
    try {
      await _player.setUrl(track.url);
      await _player.setVolume(_effectiveVolume);
      await _player.setSpeed(speed);
      await _player.play();
    } catch (_) {
      loading = false;
    }
    await save();
    notifyListeners();
  }

  double get _effectiveVolume =>
      (volume * (1 + (eqBass + eqMid + eqTreble) / 120)).clamp(0.0, 1.0);

  Future<void> togglePlay() async {
    if (current == null) {
      if (visible.isNotEmpty) await playTrack(visible.first);
      return;
    }
    if (playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
    notifyListeners();
  }

  int get _index => current == null ? -1 : queue.indexOf(current!);

  Future<void> next({bool auto = false}) async {
    if (queue.isEmpty) return;
    if (auto && repeat == RepeatMode.one && current != null) {
      await _player.seek(Duration.zero);
      await _player.play();
      return;
    }
    int i;
    if (shuffle && queue.length > 1) {
      do {
        i = _random.nextInt(queue.length);
      } while (i == _index);
    } else {
      i = _index + 1;
      if (i >= queue.length) {
        if (auto && repeat == RepeatMode.off) {
          await _player.pause();
          await _player.seek(Duration.zero);
          return;
        }
        i = 0;
      }
    }
    await playTrack(queue[i], from: queue);
  }

  Future<void> previous() async {
    if (queue.isEmpty) return;
    if (position.inSeconds > 3) {
      await _player.seek(Duration.zero);
      return;
    }
    final i = (_index - 1 + queue.length) % queue.length;
    await playTrack(queue[i], from: queue);
  }

  void _onCompleted() => next(auto: true);

  Future<void> seek(Duration d) => _player.seek(d);

  Future<void> setVolume(double v) async {
    volume = v;
    await _player.setVolume(_effectiveVolume);
    notifyListeners();
    await save();
  }

  Future<void> setSpeed(double s) async {
    speed = s;
    await _player.setSpeed(s);
    notifyListeners();
  }

  void toggleShuffle() {
    shuffle = !shuffle;
    notifyListeners();
  }

  void cycleRepeat() {
    repeat = RepeatMode.values[(repeat.index + 1) % RepeatMode.values.length];
    notifyListeners();
  }

  void setSleepTimer(int? minutes) {
    _sleepTimer?.cancel();
    sleepMinutes = minutes;
    if (minutes != null) {
      _sleepTimer = Timer(Duration(minutes: minutes), () async {
        await _player.pause();
        sleepMinutes = null;
        notifyListeners();
      });
    }
    notifyListeners();
  }

  // ---- Colecciones ----
  void toggleFavorite(Track t) {
    favorites.contains(t.id) ? favorites.remove(t.id) : favorites.add(t.id);
    notifyListeners();
    save();
  }

  void createPlaylist(String name) {
    if (name.trim().isEmpty) return;
    playlists.add(Playlist(name: name.trim()));
    notifyListeners();
    save();
  }

  void deletePlaylist(Playlist p) {
    playlists.remove(p);
    notifyListeners();
    save();
  }

  void toggleInPlaylist(Playlist p, Track t) {
    p.trackIds.contains(t.id)
        ? p.trackIds.remove(t.id)
        : p.trackIds.add(t.id);
    notifyListeners();
    save();
  }

  // ---- Filtros / tema / EQ ----
  void setQuery(String q) {
    query = q;
    notifyListeners();
  }

  void setGenre(String? g) {
    genreFilter = g;
    notifyListeners();
  }

  void setSort(String s) {
    sortBy = s;
    notifyListeners();
  }

  void setDark(bool v) {
    dark = v;
    notifyListeners();
    save();
  }

  void setAccent(int i) {
    accentIndex = i;
    notifyListeners();
    save();
  }

  void setEq({double? bass, double? mid, double? treble}) {
    if (bass != null) eqBass = bass;
    if (mid != null) eqMid = mid;
    if (treble != null) eqTreble = treble;
    _player.setVolume(_effectiveVolume);
    notifyListeners();
    save();
  }

  void resetEq() => setEq(bass: 0, mid: 0, treble: 0);

  // ---- Persistencia ----
  static const _key = 'android_app_music_v2';

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      favorites
        ..clear()
        ..addAll((data['favorites'] as List<dynamic>? ?? [])
            .map((e) => e.toString()));
      playlists
        ..clear()
        ..addAll((data['playlists'] as List<dynamic>? ?? [])
            .map((e) => Playlist.fromJson(e as Map<String, dynamic>)));
      recent
        ..clear()
        ..addAll(
            (data['recent'] as List<dynamic>? ?? []).map((e) => e.toString()));
      dark = data['dark'] as bool? ?? true;
      accentIndex = data['accent'] as int? ?? 0;
      volume = (data['volume'] as num?)?.toDouble() ?? 0.8;
      eqBass = (data['eqBass'] as num?)?.toDouble() ?? 0;
      eqMid = (data['eqMid'] as num?)?.toDouble() ?? 0;
      eqTreble = (data['eqTreble'] as num?)?.toDouble() ?? 0;
      notifyListeners();
    } catch (_) {
      // Primera vez o datos viejos: se arranca limpio.
    }
  }

  Future<void> save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode({
          'favorites': favorites.toList(),
          'playlists': playlists.map((p) => p.toJson()).toList(),
          'recent': recent,
          'dark': dark,
          'accent': accentIndex,
          'volume': volume,
          'eqBass': eqBass,
          'eqMid': eqMid,
          'eqTreble': eqTreble,
        }),
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    _disposed = true;
    for (final sub in _subs) {
      sub.cancel();
    }
    _sleepTimer?.cancel();
    _player.dispose();
    super.dispose();
  }
}
