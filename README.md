# MusicPlayerApp

Reproductor de música para Android que guardé como práctica de desarrollo móvil. Reproduce las canciones que ya tenés en el teléfono, sin cuentas y sin conexión: lee la biblioteca local del dispositivo y listo.

## Qué hace

- Lista todas las canciones del almacenamiento del teléfono (vía `MediaStore`), pidiendo el permiso de lectura al arrancar.
- Dos pestañas: todas las canciones y favoritos.
- Favoritos guardados en una base SQLite propia (`favorites.db`), con opción de quitarlos manteniendo apretado.
- Buscador en la barra superior para filtrar por título.
- Controles de reproducción: play/pausa, anterior, siguiente, repetir y barra de progreso con tiempos.

## Cómo probarlo

Abrí el proyecto con Android Studio, conectá un teléfono o emulador y corré la app (`app`). Al primer inicio te va a pedir permiso para leer el almacenamiento; sin ese permiso no puede listar tus canciones.

## Tecnologías

Java con `MediaPlayer`, fragmentos con `ViewPager` y `TabLayout`, y SQLite a mano con `SQLiteOpenHelper`. El paquete conserva el nombre del proyecto del que partí (`com.infowithvijay.musicplayerapp`), porque lo usé como base de aprendizaje.

## Estado, sin vueltas

Es código de práctica y se nota la edad: apunta a SDK 29, mezcla librerías de soporte viejas con AndroidX y el `build.gradle` todavía referencia JCenter, que ya no existe. Con un Android Studio actual probablemente tengas que ajustar dependencias y permisos antes de que compile y corra en un teléfono nuevo. Lo dejo como registro de esa etapa; no es una app publicada ni mantenida.
