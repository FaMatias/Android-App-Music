# Android App Music

Esta app nació en 2021 como práctica de Android en Java y quedó muerta unos años. La rehíce entera en **Flutter y Dart** para aprender el stack como corresponde: una sola base de código que corre en Android y también en la web.

Demo web: https://famatias.github.io/Android-App-Music/

## Qué hace

- Reproductor completo: play/pausa, siguiente/anterior, barra de progreso, volumen, velocidad (0.75x a 2x), aleatorio y repetir (todo / uno / nada).
- Biblioteca de 45 temas reales y variados (Kevin MacLeod/Incompetech CC BY 4.0 y SoundHelix): jazz, clásica, folk, funk, disco, samba, noir, videojuegos y más con búsqueda por título, artista, álbum o género, filtro por género y orden por popularidad, título o artista.
- Playlists propias: crear, borrar y sumar o quitar canciones desde el menú de cada tema.
- Favoritos con corazón y sección propia.
- Miniplayer fijo abajo y reproductor completo al tocarlo, con la cola "A continuación".
- Ecualizador visual con barras animadas y deslizadores de graves, medios y agudos.
- Escuchado hace poco, temporizador de apagado (5 a 60 minutos).
- Tema claro/oscuro y cinco colores de acento.
- Todo lo tuyo (favoritos, playlists, tema, EQ, volumen) se guarda en el dispositivo con `shared_preferences`. Sin registro, sin claves, sin cuentas.

Las portadas se generan con gradientes de color, así no dependo de imágenes externas que mañana desaparecen.

## Cómo está armada

- `lib/models.dart` — modelo `Track`, `Playlist` y el catálogo.
- `lib/app_state.dart` — todo el estado en un `ChangeNotifier`: reproductor (`just_audio`), filtros, colecciones, EQ, tema y persistencia en JSON.
- `lib/main.dart` — la interfaz Material 3: biblioteca, playlists, favoritos, ajustes, miniplayer y reproductor completo.
- `test/widget_test.dart` — tests del catálogo, búsqueda, filtros, favoritos, playlists, persistencia y arranque de la app.

## Correrla

```bash
flutter pub get
flutter run            # en un emulador o teléfono Android
flutter run -d chrome  # en la web
flutter test           # tests
flutter build web --release --base-href /Android-App-Music/
```

El workflow de CI (`.github/workflows/flutter.yml`) corre `analyze`, `test` y el build web en cada push a `main`, y publica la demo en la rama `gh-pages` para GitHub Pages.

## Para aprenderla

En `GUIA-APRENDIZAJE.md` dejé el mapa de conceptos que usa la app y en qué orden conviene estudiarlos con cursos de Flutter/Dart, para poder leer el código y tocarlo sin miedo.
