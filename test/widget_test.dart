import 'package:android_app_music/app_state.dart';
import 'package:android_app_music/main.dart';
import 'package:android_app_music/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('catálogo', () {
    test('tiene temas con URL real y géneros variados', () {
      final tracks = buildCatalog();
      expect(tracks.length, greaterThanOrEqualTo(12));
      expect(tracks.every((t) => t.url.startsWith('https://')), isTrue);
      expect(genres.length, greaterThanOrEqualTo(4));
    });

    test('la búsqueda matchea título, artista y género', () {
      final t = buildCatalog().first;
      expect(t.matches(t.title.substring(0, 3)), isTrue);
      expect(t.matches(t.genre), isTrue);
      expect(t.matches('zzz-no-existe'), isFalse);
      expect(t.matches(''), isTrue);
    });

    test('formatDuration', () {
      expect(formatDuration(const Duration(seconds: 65)), '1:05');
      expect(formatDuration(const Duration(hours: 1, minutes: 2, seconds: 3)),
          '1:02:03');
    });
  });

  group('estado', () {
    test('favoritos y playlists se alternan', () {
      final s = AppState();
      final t = s.tracks.first;
      s.toggleFavorite(t);
      expect(s.isFavorite(t), isTrue);
      s.toggleFavorite(t);
      expect(s.isFavorite(t), isFalse);

      s.createPlaylist('Turno noche');
      expect(s.playlists, hasLength(1));
      s.toggleInPlaylist(s.playlists.first, t);
      expect(s.playlists.first.trackIds, contains(t.id));
      s.toggleInPlaylist(s.playlists.first, t);
      expect(s.playlists.first.trackIds, isEmpty);
      s.dispose();
    });

    test('filtros y orden', () {
      final s = AppState();
      s.setGenre('Rock');
      expect(s.visible.every((t) => t.genre == 'Rock'), isTrue);
      s.setGenre(null);
      s.setQuery('sneaky');
      expect(s.visible.map((t) => t.title), contains('Sneaky Snitch'));
      s.setQuery('');
      s.setSort('titulo');
      final titles = s.visible.map((t) => t.title).toList();
      expect(titles, orderedEquals([...titles]..sort()));
      s.dispose();
    });

    test('persistencia: guardar y cargar', () async {
      SharedPreferences.setMockInitialValues({});
      final s = AppState();
      s.toggleFavorite(s.tracks[2]);
      s.createPlaylist('Guardada');
      s.setDark(false);
      await s.save();

      final s2 = AppState();
      await s2.load();
      expect(s2.favorites, contains(s.tracks[2].id));
      expect(s2.playlists.map((p) => p.name), contains('Guardada'));
      expect(s2.dark, isFalse);
      s.dispose();
      s2.dispose();
    });
  });

  testWidgets('la app arranca y muestra la biblioteca', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MusicApp());
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Android App Music'), findsOneWidget);
    expect(find.text('Biblioteca'), findsOneWidget);
    expect(find.text('Playlists'), findsOneWidget);
  });
}
