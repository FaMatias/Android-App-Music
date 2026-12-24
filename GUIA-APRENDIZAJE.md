# Guía para aprender esta app (Flutter + Dart)

La idea es simple: primero un curso general de Flutter, después volver a este código y reconocer cada pieza. Todo lo que la app usa es Flutter estándar, sin trucos raros.

## Orden sugerido de estudio

1. **Dart básico** — variables, clases, listas, `async/await`, `Future`, null safety (`?`, `!`). Se usa en todo el proyecto.
2. **Widgets** — `StatelessWidget` vs `StatefulWidget`, `Scaffold`, `AppBar`, `ListView.builder`, `NavigationBar`. Mirá `lib/main.dart`: cada pantalla es un widget.
3. **Estado con ChangeNotifier** — la app entera cuelga de `AppState` (`lib/app_state.dart`) y la UI escucha con `AnimatedBuilder`. Es el patrón que reemplaza a `setState` cuando el estado es de toda la app. Después de esto, Provider/Riverpod se entienden solos.
4. **Streams** — `just_audio` avisa posición, duración y estado por streams (`positionStream`, `playerStateStream`). Es el concepto clave de cualquier reproductor.
5. **Persistencia local** — `shared_preferences` guardando JSON (`jsonEncode`/`jsonDecode`). Favoritos, playlists, tema y EQ sobreviven al cierre.
6. **Material 3 y temas** — `ColorScheme.fromSeed`, modo claro/oscuro y color de acento dinámico.
7. **Animaciones** — `AnimationController` para las barras del ecualizador visual (`EqBars`).
8. **Tests** — `flutter_test`: tests de lógica pura, de estado y un widget test de arranque (`test/widget_test.dart`).
9. **Build y CI** — `flutter build web`, GitHub Actions y GitHub Pages desde la rama `gh-pages`.

## Qué buscar en Udemy

Con cualquiera de tus dos cuentas, buscá en este orden:

- "Flutter y Dart desde cero" (que incluya estado, navegación y publicación).
- "Flutter: manejo de estado" (Provider o Riverpod) cuando termines el primero.
- "Flutter audio / just_audio" o un proyecto de reproductor de música, para profundizar en streams y segundo plano.

No hace falta pagar de entrada: Flutter y Dart tienen documentación oficial muy buena en flutter.dev y dart.dev, y los cursos suelen salir en oferta seguido.

## Ejercicios para practicar sobre esta app

1. Sumar un género nuevo al catálogo en `lib/models.dart` y ver que el filtro aparece solo.
2. Agregar un sexto color de acento en `AppState.accents`.
3. Hacer que el temporizador de apagado baje el volumen de a poco antes de pausar.
4. Ordenar favoritos por artista.
5. Guardar también la velocidad de reproducción en la persistencia.
6. Reemplazar el `ChangeNotifier` pelado por Provider, sin tocar la UI casi nada.

Cada ejercicio toca un concepto distinto y se puede verificar con `flutter test` y `flutter analyze`.
