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

String _song(int n) =>
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-$n.mp3';

/// Catálogo de demostración: temas libres de SoundHelix, sin claves ni registro.
const List<Track> catalog = [
  Track(id: 't1', title: 'Neón sobre el río', artist: 'Los Turnos', album: 'Madrugada', genre: 'Rock', url: '', hue: 265, plays: 9820),
  Track(id: 't2', title: 'Mate amargo', artist: 'Córdoba Sur', album: 'Ruta 9', genre: 'Folk', url: '', hue: 35, plays: 7410),
  Track(id: 't3', title: 'Planta en automático', artist: 'SCADA Club', album: 'Señales', genre: 'Electrónica', url: '', hue: 190, plays: 12040),
  Track(id: 't4', title: 'Válvula abierta', artist: 'Presión Cero', album: 'Caudal', genre: 'Rock', url: '', hue: 350, plays: 5210),
  Track(id: 't5', title: 'Noche de guardia', artist: 'Equipo Cuatro', album: 'Quinto turno', genre: 'Indie', url: '', hue: 220, plays: 8640),
  Track(id: 't6', title: 'Cloro y luna', artist: 'Aqua Dúo', album: 'Potable', genre: 'Pop', url: '', hue: 160, plays: 6890),
  Track(id: 't7', title: 'Fernet con coca', artist: 'La Previa', album: '70/30', genre: 'Cuarteto', url: '', hue: 15, plays: 15300),
  Track(id: 't8', title: 'Turbinas', artist: 'Megavatio', album: 'Alta tensión', genre: 'Electrónica', url: '', hue: 280, plays: 4320),
  Track(id: 't9', title: 'Cuaderno de planta', artist: 'Los Turnos', album: 'Madrugada', genre: 'Rock', url: '', hue: 250, plays: 3980),
  Track(id: 't10', title: 'Amanecer en Malpica', artist: 'Córdoba Sur', album: 'Ruta 9', genre: 'Folk', url: '', hue: 45, plays: 6120),
  Track(id: 't11', title: 'Alarma suave', artist: 'SCADA Club', album: 'Señales', genre: 'Electrónica', url: '', hue: 205, plays: 7770),
  Track(id: 't12', title: 'Relevo', artist: 'Equipo Cuatro', album: 'Quinto turno', genre: 'Indie', url: '', hue: 130, plays: 5540),
  Track(id: 't13', title: 'Verano en la costa', artist: 'Aqua Dúo', album: 'Potable', genre: 'Pop', url: '', hue: 55, plays: 9100),
  Track(id: 't14', title: 'Baile del depósito', artist: 'La Previa', album: '70/30', genre: 'Cuarteto', url: '', hue: 320, plays: 10880),
  Track(id: 't15', title: 'Gravedad específica', artist: 'Presión Cero', album: 'Caudal', genre: 'Rock', url: '', hue: 0, plays: 2870),
  Track(id: 't16', title: 'Último turno', artist: 'Megavatio', album: 'Alta tensión', genre: 'Electrónica', url: '', hue: 300, plays: 4650),
];

/// Catálogo con las URLs reales resueltas (el const de arriba deja url vacía
/// a propósito para que este sea el único sitio que conoce la fuente).
List<Track> buildCatalog() => [
      for (var i = 0; i < catalog.length; i++)
        Track(
          id: catalog[i].id,
          title: catalog[i].title,
          artist: catalog[i].artist,
          album: catalog[i].album,
          genre: catalog[i].genre,
          url: _song(i + 1),
          hue: catalog[i].hue,
          plays: catalog[i].plays,
        ),
    ];

List<String> get genres =>
    (catalog.map((t) => t.genre).toSet().toList()..sort());

String formatDuration(Duration d) {
  final m = d.inMinutes.remainder(60).toString();
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (d.inHours > 0) return '${d.inHours}:${m.padLeft(2, '0')}:$s';
  return '$m:$s';
}
