import 'dart:math';

import 'package:flutter/material.dart';

import 'app_state.dart';
import 'models.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MusicApp());
}

class MusicApp extends StatefulWidget {
  const MusicApp({super.key});

  @override
  State<MusicApp> createState() => _MusicAppState();
}

class _MusicAppState extends State<MusicApp> {
  final AppState state = AppState();

  @override
  void initState() {
    super.initState();
    state.load();
  }

  @override
  void dispose() {
    state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final scheme = ColorScheme.fromSeed(
          seedColor: state.accent,
          brightness: state.dark ? Brightness.dark : Brightness.light,
        );
        return MaterialApp(
          title: 'Android App Music',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: scheme,
            useMaterial3: true,
            scaffoldBackgroundColor: scheme.surface,
          ),
          home: HomePage(state: state),
        );
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.state});
  final AppState state;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  AppState get s => widget.state;

  @override
  Widget build(BuildContext context) {
    final pages = [
      LibraryPage(state: s),
      PlaylistsPage(state: s),
      FavoritesPage(state: s),
      SettingsPage(state: s),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Android App Music'),
        actions: [
          IconButton(
            tooltip: s.dark ? 'Tema claro' : 'Tema oscuro',
            icon: Icon(s.dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => s.setDark(!s.dark),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: pages[tab]),
          if (s.current != null) MiniPlayer(state: s),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.library_music), label: 'Biblioteca'),
          NavigationDestination(icon: Icon(Icons.queue_music), label: 'Playlists'),
          NavigationDestination(icon: Icon(Icons.favorite), label: 'Favoritos'),
          NavigationDestination(icon: Icon(Icons.tune), label: 'Ajustes'),
        ],
      ),
    );
  }
}

// ---------- Piezas compartidas ----------

class Cover extends StatelessWidget {
  const Cover({super.key, required this.track, this.size = 52});
  final Track track;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c1 = HSLColor.fromAHSL(1, track.hue, 0.65, 0.45).toColor();
    final c2 = HSLColor.fromAHSL(1, (track.hue + 60) % 360, 0.7, 0.3).toColor();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.18),
        gradient: LinearGradient(colors: [c1, c2]),
      ),
      child: Icon(Icons.music_note, color: Colors.white, size: size * 0.5),
    );
  }
}

class TrackTile extends StatelessWidget {
  const TrackTile({super.key, required this.state, required this.track, this.from});
  final AppState state;
  final Track track;
  final List<Track>? from;

  @override
  Widget build(BuildContext context) {
    final isCurrent = state.current?.id == track.id;
    return ListTile(
      leading: Cover(track: track),
      title: Text(track.title,
          style: TextStyle(
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
              color: isCurrent ? state.accent : null)),
      subtitle: Text('${track.artist} · ${track.album} · ${track.genre}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isCurrent && state.playing) const EqBars(mini: true),
          IconButton(
            tooltip: 'Favorito',
            icon: Icon(
              state.isFavorite(track) ? Icons.favorite : Icons.favorite_border,
              color: state.isFavorite(track) ? Colors.redAccent : null,
            ),
            onPressed: () => state.toggleFavorite(track),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'play') state.playTrack(track, from: from);
              if (v.startsWith('pl:')) {
                final p = state.playlists[int.parse(v.substring(3))];
                state.toggleInPlaylist(p, track);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'play', child: Text('Reproducir')),
              for (var i = 0; i < state.playlists.length; i++)
                PopupMenuItem(
                  value: 'pl:$i',
                  child: Text(state.playlists[i].trackIds.contains(track.id)
                      ? 'Quitar de ${state.playlists[i].name}'
                      : 'Añadir a ${state.playlists[i].name}'),
                ),
            ],
          ),
        ],
      ),
      onTap: () => state.playTrack(track, from: from),
    );
  }
}

/// Barras del ecualizador visual: se mueven al ritmo simulado y responden
/// a los deslizadores de graves/medios/agudos.
class EqBars extends StatefulWidget {
  const EqBars({super.key, this.mini = false, this.state});
  final bool mini;
  final AppState? state;

  @override
  State<EqBars> createState() => _EqBarsState();
}

class _EqBarsState extends State<EqBars> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
        ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bars = widget.mini ? 4 : 24;
    final height = widget.mini ? 18.0 : 72.0;
    final s = widget.state;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        return SizedBox(
          height: height,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < bars; i++)
                Builder(builder: (context) {
                  final phase = _c.value * 2 * pi + i * 0.55;
                  var level = 0.35 + 0.3 * sin(phase) + 0.2 * sin(phase * 2.7);
                  if (s != null) {
                    final third = bars / 3;
                    final boost = i < third
                        ? s.eqBass
                        : (i < third * 2 ? s.eqMid : s.eqTreble);
                    level += boost / 24;
                  }
                  final h = (level.clamp(0.06, 1.0)) * height;
                  return Container(
                    width: widget.mini ? 3 : 6,
                    height: h,
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

// ---------- Biblioteca ----------

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final list = state.visible;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: SearchBar(
            hintText: 'Buscá por título, artista, álbum o género',
            leading: const Icon(Icons.search),
            onChanged: state.setQuery,
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              Padding(
                padding: const EdgeInsets.all(4),
                child: ChoiceChip(
                  label: const Text('Todo'),
                  selected: state.genreFilter == null,
                  onSelected: (_) => state.setGenre(null),
                ),
              ),
              for (final g in genres)
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: ChoiceChip(
                    label: Text(g),
                    selected: state.genreFilter == g,
                    onSelected: (_) => state.setGenre(g),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(4),
                child: DropdownButton<String>(
                  value: state.sortBy,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: 'popularidad', child: Text('Popularidad')),
                    DropdownMenuItem(value: 'titulo', child: Text('Título')),
                    DropdownMenuItem(value: 'artista', child: Text('Artista')),
                  ],
                  onChanged: (v) => state.setSort(v ?? 'popularidad'),
                ),
              ),
            ],
          ),
        ),
        if (state.recentTracks.isNotEmpty && state.query.isEmpty) ...[
          const Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text('Escuchado hace poco',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          SizedBox(
            height: 92,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final t in state.recentTracks)
                  InkWell(
                    onTap: () => state.playTrack(t, from: state.recentTracks),
                    child: Container(
                      width: 76,
                      padding: const EdgeInsets.all(6),
                      child: Column(
                        children: [
                          Cover(track: t, size: 48),
                          const SizedBox(height: 4),
                          Text(t.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        Expanded(
          child: list.isEmpty
              ? const Center(child: Text('Nada con ese filtro. Probá otra búsqueda.'))
              : ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, i) =>
                      TrackTile(state: state, track: list[i], from: list),
                ),
        ),
      ],
    );
  }
}

// ---------- Playlists ----------

class PlaylistsPage extends StatelessWidget {
  const PlaylistsPage({super.key, required this.state});
  final AppState state;

  Future<void> _newPlaylist(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nueva playlist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nombre, ej. Para el turno noche'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Crear')),
        ],
      ),
    );
    if (name != null) state.createPlaylist(name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: state.playlists.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                    'Todavía no tenés playlists. Creá la primera con el botón + y sumá canciones desde el menú de cada tema.'),
              ),
            )
          : ListView(
              children: [
                for (final p in state.playlists)
                  ExpansionTile(
                    leading: const Icon(Icons.queue_music),
                    title: Text(p.name),
                    subtitle: Text('${p.trackIds.length} canciones'),
                    trailing: IconButton(
                      tooltip: 'Borrar playlist',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => state.deletePlaylist(p),
                    ),
                    children: [
                      if (p.trackIds.isEmpty)
                        const ListTile(title: Text('Vacía por ahora.')),
                      for (final id in p.trackIds)
                        TrackTile(
                          state: state,
                          track: state.byId(id),
                          from: p.trackIds.map(state.byId).toList(),
                        ),
                    ],
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nueva playlist',
        onPressed: () => _newPlaylist(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ---------- Favoritos ----------

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final favs = state.favoriteTracks;
    if (favs.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Marcá el corazón en cualquier canción y queda guardada acá.'),
        ),
      );
    }
    return ListView.builder(
      itemCount: favs.length,
      itemBuilder: (context, i) =>
          TrackTile(state: state, track: favs[i], from: favs),
    );
  }
}

// ---------- Ajustes: EQ, tema, temporizador ----------

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Ecualizador visual',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (state.playing) EqBars(state: state) else const SizedBox(height: 72, child: Center(child: Text('Reproducí algo y las barras se mueven.'))),
        _eqRow('Graves', state.eqBass, (v) => state.setEq(bass: v)),
        _eqRow('Medios', state.eqMid, (v) => state.setEq(mid: v)),
        _eqRow('Agudos', state.eqTreble, (v) => state.setEq(treble: v)),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
              onPressed: state.resetEq, child: const Text('Restablecer EQ')),
        ),
        const Divider(),
        SwitchListTile(
          title: const Text('Tema oscuro'),
          value: state.dark,
          onChanged: state.setDark,
        ),
        ListTile(
          title: const Text('Color de acento'),
          subtitle: Row(
            children: [
              for (var i = 0; i < AppState.accents.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 8, top: 8),
                  child: InkWell(
                    onTap: () => state.setAccent(i),
                    child: CircleAvatar(
                      backgroundColor: AppState.accents[i],
                      radius: 16,
                      child: state.accentIndex == i
                          ? const Icon(Icons.check, color: Colors.white, size: 18)
                          : null,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const Divider(),
        ListTile(
          title: const Text('Temporizador de apagado'),
          subtitle: Text(state.sleepMinutes == null
              ? 'Sin temporizador'
              : 'Se pausa en ${state.sleepMinutes} minutos'),
          trailing: DropdownButton<int?>(
            value: state.sleepMinutes,
            items: const [
              DropdownMenuItem(value: null, child: Text('No')),
              DropdownMenuItem(value: 5, child: Text('5 min')),
              DropdownMenuItem(value: 15, child: Text('15 min')),
              DropdownMenuItem(value: 30, child: Text('30 min')),
              DropdownMenuItem(value: 60, child: Text('60 min')),
            ],
            onChanged: state.setSleepTimer,
          ),
        ),
        ListTile(
          title: const Text('Velocidad de reproducción'),
          subtitle: Text('${state.speed.toStringAsFixed(2)}x'),
          trailing: DropdownButton<double>(
            value: state.speed,
            items: const [
              DropdownMenuItem(value: 0.75, child: Text('0.75x')),
              DropdownMenuItem(value: 1.0, child: Text('1x')),
              DropdownMenuItem(value: 1.25, child: Text('1.25x')),
              DropdownMenuItem(value: 1.5, child: Text('1.5x')),
              DropdownMenuItem(value: 2.0, child: Text('2x')),
            ],
            onChanged: (v) => state.setSpeed(v ?? 1),
          ),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('Acerca de'),
          subtitle: Text(
              '${state.tracks.length} temas reales y variados, sin registro y sin claves. '
              'Música de Kevin MacLeod (incompetech.com), licencia CC BY 4.0, '
              'y ejemplos de SoundHelix. Favoritos, playlists, tema y EQ se guardan en el dispositivo.'),
        ),
      ],
    );
  }

  Widget _eqRow(String label, double value, ValueChanged<double> onChanged) {
    return Row(
      children: [
        SizedBox(width: 64, child: Text(label)),
        Expanded(
          child: Slider(
            value: value,
            min: -12,
            max: 12,
            divisions: 24,
            label: '${value.round()} dB',
            onChanged: onChanged,
          ),
        ),
        SizedBox(width: 52, child: Text('${value.round()} dB')),
      ],
    );
  }
}

// ---------- Miniplayer + reproductor completo ----------

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final t = state.current!;
    final progress = state.duration.inMilliseconds == 0
        ? 0.0
        : (state.position.inMilliseconds / state.duration.inMilliseconds)
            .clamp(0.0, 1.0);
    return Material(
      elevation: 8,
      child: InkWell(
        onTap: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => NowPlaying(state: state),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(value: progress, minHeight: 2),
            ListTile(
              leading: Cover(track: t, size: 44),
              title: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(t.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                      icon: const Icon(Icons.skip_previous),
                      onPressed: state.previous),
                  IconButton(
                    icon: state.loading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Icon(state.playing ? Icons.pause_circle : Icons.play_circle,
                            size: 36),
                    onPressed: state.togglePlay,
                  ),
                  IconButton(
                      icon: const Icon(Icons.skip_next), onPressed: () => state.next()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NowPlaying extends StatelessWidget {
  const NowPlaying({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final t = state.current;
        if (t == null) return const SizedBox.shrink();
        final maxMs = state.duration.inMilliseconds.toDouble();
        final posMs = state.position.inMilliseconds
            .toDouble()
            .clamp(0.0, maxMs == 0 ? 1.0 : maxMs)
            .toDouble();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Cover(track: t, size: 180),
                const SizedBox(height: 16),
                Text(t.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center),
                Text('${t.artist} · ${t.album}',
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 12),
                if (state.playing) EqBars(state: state),
                Slider(
                  value: maxMs == 0 ? 0 : posMs,
                  max: maxMs == 0 ? 1 : maxMs,
                  onChanged: (v) =>
                      state.seek(Duration(milliseconds: v.round())),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(formatDuration(state.position)),
                    Text(formatDuration(state.duration)),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Aleatorio',
                      icon: Icon(Icons.shuffle,
                          color: state.shuffle ? state.accent : null),
                      onPressed: state.toggleShuffle,
                    ),
                    IconButton(
                        iconSize: 40,
                        icon: const Icon(Icons.skip_previous),
                        onPressed: state.previous),
                    IconButton(
                      iconSize: 64,
                      icon: Icon(state.playing
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_filled),
                      onPressed: state.togglePlay,
                    ),
                    IconButton(
                        iconSize: 40,
                        icon: const Icon(Icons.skip_next),
                        onPressed: () => state.next()),
                    IconButton(
                      tooltip: 'Repetir',
                      icon: Icon(
                        state.repeat == RepeatMode.one
                            ? Icons.repeat_one
                            : Icons.repeat,
                        color: state.repeat == RepeatMode.off
                            ? null
                            : state.accent,
                      ),
                      onPressed: state.cycleRepeat,
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.volume_down),
                    Expanded(
                      child: Slider(
                        value: state.volume,
                        onChanged: state.setVolume,
                      ),
                    ),
                    const Icon(Icons.volume_up),
                    IconButton(
                      tooltip: 'Favorito',
                      icon: Icon(
                        state.isFavorite(t)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: state.isFavorite(t) ? Colors.redAccent : null,
                      ),
                      onPressed: () => state.toggleFavorite(t),
                    ),
                  ],
                ),
                if (state.queue.length > 1) ...[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('A continuación',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  SizedBox(
                    height: 120,
                    child: ListView(
                      children: [
                        for (final q in state.queue)
                          ListTile(
                            dense: true,
                            leading: Cover(track: q, size: 32),
                            title: Text(q.title,
                                style: TextStyle(
                                    fontWeight: q.id == t.id
                                        ? FontWeight.bold
                                        : FontWeight.normal)),
                            subtitle: Text(q.artist),
                            onTap: () => state.playTrack(q, from: state.queue),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
