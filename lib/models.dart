/// Modelo de una canción del catálogo.
class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.genre,
    required this.url,
    required this.hue,
    required this.plays,
  });

  final String id;
  final String title;
  final String artist;
  final String album;
  final String genre;
  final String url;

  /// Tono base para pintar la portada generada (sin imágenes externas).
  final double hue;

  /// Reproducciones de ejemplo, para ordenar por popularidad.
  final int plays;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return title.toLowerCase().contains(q) ||
        artist.toLowerCase().contains(q) ||
        album.toLowerCase().contains(q) ||
        genre.toLowerCase().contains(q);
  }
}

/// Una playlist creada por el usuario: nombre + ids de canciones.
class Playlist {
  Playlist({required this.name, List<String>? trackIds})
      : trackIds = trackIds ?? <String>[];

  String name;
  final List<String> trackIds;

  Map<String, dynamic> toJson() => {'name': name, 'tracks': trackIds};

  factory Playlist.fromJson(Map<String, dynamic> json) => Playlist(
        name: json['name'] as String? ?? 'Sin nombre',
        trackIds: (json['tracks'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
      );
}

/// Catálogo real y variado: Kevin MacLeod (Incompetech, CC BY 4.0, con
/// atribución en la app) más ejemplos electrónicos de SoundHelix.
/// Cada URL fue verificada con respuesta 200 antes de publicar.
const List<Track> catalog = [
  Track(id: 'k1', title: 'Carefree', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Pop', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Carefree.mp3', hue: 37, plays: 19689),
  Track(id: 'k2', title: 'Sneaky Snitch', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Jazz', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Sneaky%20Snitch.mp3', hue: 74, plays: 19378),
  Track(id: 'k3', title: 'Monkeys Spinning Monkeys', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Comedia', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Monkeys%20Spinning%20Monkeys.mp3', hue: 111, plays: 19067),
  Track(id: 'k4', title: 'Investigations', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Noir', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Investigations.mp3', hue: 148, plays: 18756),
  Track(id: 'k5', title: 'Hitman', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Cine', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Hitman.mp3', hue: 185, plays: 18445),
  Track(id: 'k6', title: 'Danse Macabre', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Clásica', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Danse%20Macabre.mp3', hue: 222, plays: 18134),
  Track(id: 'k7', title: 'Gymnopedie No 1', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Clásica', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Gymnopedie%20No%201.mp3', hue: 259, plays: 17823),
  Track(id: 'k8', title: 'Canon in D Major', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Clásica', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Canon%20in%20D%20Major.mp3', hue: 296, plays: 17512),
  Track(id: 'k9', title: 'Galway', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Folk irlandés', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Galway.mp3', hue: 333, plays: 17201),
  Track(id: 'k10', title: 'Folk Round', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Folk', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Folk%20Round.mp3', hue: 10, plays: 16890),
  Track(id: 'k11', title: 'Meditation Impromptu 01', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Ambient', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Meditation%20Impromptu%2001.mp3', hue: 47, plays: 16579),
  Track(id: 'k12', title: 'Local Forecast - Elevator', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Jazz', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Local%20Forecast%20-%20Elevator.mp3', hue: 84, plays: 16268),
  Track(id: 'k13', title: 'Backed Vibes Clean', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Hip hop', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Backed%20Vibes%20Clean.mp3', hue: 121, plays: 15957),
  Track(id: 'k14', title: 'Bossa Antigua', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Bossa nova', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Bossa%20Antigua.mp3', hue: 158, plays: 15646),
  Track(id: 'k15', title: 'Cool Vibes', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Jazz', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Cool%20Vibes.mp3', hue: 195, plays: 15335),
  Track(id: 'k16', title: 'Dreamer', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Pop', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Dreamer.mp3', hue: 232, plays: 15024),
  Track(id: 'k17', title: 'Life of Riley', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Pop', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Life%20of%20Riley.mp3', hue: 269, plays: 14713),
  Track(id: 'k18', title: 'Merry Go', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Comedia', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Merry%20Go.mp3', hue: 306, plays: 14402),
  Track(id: 'k19', title: 'Quirky Dog', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Comedia', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Quirky%20Dog.mp3', hue: 343, plays: 14091),
  Track(id: 'k20', title: 'Wallpaper', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Indie', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Wallpaper.mp3', hue: 20, plays: 13780),
  Track(id: 'k21', title: 'Cattails', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Folk', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Cattails.mp3', hue: 57, plays: 13469),
  Track(id: 'k22', title: 'Heartwarming', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Ambient', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Heartwarming.mp3', hue: 94, plays: 13158),
  Track(id: 'k23', title: 'Prelude and Action', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Cine', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Prelude%20and%20Action.mp3', hue: 131, plays: 12847),
  Track(id: 'k24', title: 'Volatile Reaction', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Rock', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Volatile%20Reaction.mp3', hue: 168, plays: 12536),
  Track(id: 'k25', title: 'Black Vortex', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Cine', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Black%20Vortex.mp3', hue: 205, plays: 12225),
  Track(id: 'k26', title: 'Rynos Theme', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Rock', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Rynos%20Theme.mp3', hue: 242, plays: 11914),
  Track(id: 'k27', title: 'Exhilarate', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Electrónica', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Exhilarate.mp3', hue: 279, plays: 11603),
  Track(id: 'k28', title: 'Overworld', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Videojuegos', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Overworld.mp3', hue: 316, plays: 11292),
  Track(id: 'k29', title: '8bit Dungeon Boss', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Videojuegos', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/8bit%20Dungeon%20Boss.mp3', hue: 353, plays: 10981),
  Track(id: 'k30', title: 'Enter the Maze', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Electrónica', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Enter%20the%20Maze.mp3', hue: 30, plays: 10670),
  Track(id: 'k31', title: 'RetroFuture Clean', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Electrónica', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/RetroFuture%20Clean.mp3', hue: 67, plays: 10359),
  Track(id: 'k32', title: 'EDM Detection Mode', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'EDM', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/EDM%20Detection%20Mode.mp3', hue: 104, plays: 10048),
  Track(id: 'k33', title: 'Disco con Tutti', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Disco', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Disco%20con%20Tutti.mp3', hue: 141, plays: 9737),
  Track(id: 'k34', title: 'Funkorama', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Funk', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Funkorama.mp3', hue: 178, plays: 9426),
  Track(id: 'k35', title: 'Shaving Mirror', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Funk', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Shaving%20Mirror.mp3', hue: 215, plays: 9115),
  Track(id: 'k36', title: 'Samba Isobel', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Samba', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Samba%20Isobel.mp3', hue: 252, plays: 8804),
  Track(id: 'k37', title: 'Bumbly March', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Marcha', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Bumbly%20March.mp3', hue: 289, plays: 8493),
  Track(id: 'k38', title: 'March of the Spoons', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Comedia', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/March%20of%20the%20Spoons.mp3', hue: 326, plays: 8182),
  Track(id: 'k39', title: 'The Builder', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Jazz', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/The%20Builder.mp3', hue: 3, plays: 7871),
  Track(id: 'k40', title: 'Hustle', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Funk', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Hustle.mp3', hue: 40, plays: 7560),
  Track(id: 'k41', title: 'Spy Glass', artist: 'Kevin MacLeod', album: 'Incompetech · CC BY', genre: 'Noir', url: 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Spy%20Glass.mp3', hue: 77, plays: 7249),
  Track(id: 's1', title: 'SoundHelix Song 1', artist: 'SoundHelix', album: 'Ejemplos libres', genre: 'Electrónica', url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3', hue: 210, plays: 5600),
  Track(id: 's2', title: 'SoundHelix Song 2', artist: 'SoundHelix', album: 'Ejemplos libres', genre: 'Electrónica', url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3', hue: 240, plays: 5200),
  Track(id: 's3', title: 'SoundHelix Song 3', artist: 'SoundHelix', album: 'Ejemplos libres', genre: 'Electrónica', url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3', hue: 270, plays: 4800),
  Track(id: 's4', title: 'SoundHelix Song 4', artist: 'SoundHelix', album: 'Ejemplos libres', genre: 'Electrónica', url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3', hue: 300, plays: 4400),
];

List<Track> buildCatalog() => List.of(catalog);

List<String> get genres =>
    (catalog.map((t) => t.genre).toSet().toList()..sort());

String formatDuration(Duration d) {
  final m = d.inMinutes.remainder(60).toString();
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (d.inHours > 0) return '${d.inHours}:${m.padLeft(2, '0')}:$s';
  return '$m:$s';
}
