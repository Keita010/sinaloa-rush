# Historial de cambios

## [1.1.0] - 2026-12-20

### Interfaz Ruta 15

- Rediseño completo de menú principal, HUD, pausa, ajustes, fin de partida, carga y etiqueta de cinemática con el sistema de señalética de carretera sinaloense: placas de señal, marcadores de récord, pórtico de zona, rombo de advertencia del chef y tipografía Barlow Condensed/Barlow (SIL OFL).
- `UITheme` centraliza tokens, botones (secundaria, primaria, advertencia, pausa), paneles, etiquetas, barra de progreso y sliders; se retiraron los `theme_override_*` y texturas de botones antiguas.
- Iconos SVG propios en `assets/ui/icons/`; `PowerUpIcon` se recoloreó a la paleta Ruta 15.
- Objetivos táctiles de 144 px lógicos en pausa y acciones primarias; sliders con área táctil de 120 px y porcentaje visible; se corrigió el icono de sushi suelto y la pegatina de sándwich en fin de partida; se actualizó "Clic para omitir" a "Toca para omitir" en táctil.
- Capturas nuevas en `screenshots/` y créditos de fuentes actualizados en el README.
- Presets de exportación para Android (`Sinaloa Rush`, versión 1.1.0) y Windows (`Windows Desktop`, x64 con PCK incrustado); publicación de `SinaloaRush-v1.1.0.exe` y `SinaloaRush-v1.1.0.apk` con sus sumas SHA-256.

### Refuerzo interno

- Núcleo puro: `RunState`, `PowerUps`, `SaveStore`, `ZoneCatalog`, `ZoneSchedule`, `TrackDirector` y `PoolSet`.
- `GameManager` queda como fachada de `RunState`/`SaveStore`, con `start_run()` y reloj activo solo durante la partida; la primera partida ya no arranca con distancia y velocidad acumuladas.
- `GameFlow` (nuevo autoload) centraliza pausa/reanudar, pausa al perder foco, reinicio, regreso al menú y música de partida; el HUD solo muestra estado y llama intenciones.
- `AudioManager` reproduce sushi, golpe y poderes suscrito a las señales de `GameManager`; `PowerUp` usa el catálogo único y desactiva tipos inválidos; `TrackSegment` valida pools.
- `TrackManager` delega la selección en `TrackDirector` y los pools en `PoolSet`; `Player`, `DecorManager` y `TrackSegment` usan los pools centralizados; `ZoneManager` delega en `ZoneSchedule`/`ZoneCatalog` y recibe `world_environment` por export.
- `SettingsManager` usa `SaveStore`, limita volúmenes y guarda también al pasar la app a segundo plano o cerrarse.
- `LoadingScreen` recupera al menú si la escena destino falla; `AnimationLoader` crea la librería si falta y aplica bucles a animaciones existentes; el tutorial del jugador usa un `Timer` hijo pausable y se limpia `is_swiping` al pausar o terminar.
- Pruebas: `verify_project` con 74 comprobaciones y `verify_backend` con 97 comprobaciones; CI ejecuta ambas suites.

## [1.0.0] - 2026-12-17

Primera versión pública de Sinaloa Rush para Android.

### Incluye

- Modo endless runner 3D con tres carriles, salto y deslizamiento.
- Zonas Campo y Mazatlán con transición de cielo, terreno y decorado.
- Tres poderes: tenedor, chile y camioneta.
- Obstáculos, sushis, chef perseguidor, tutorial táctil y cinemática.
- Menú principal, pausa, ajustes de volumen y récord local.
- APK firmado para Android 7.0 o posterior en ARM64.
- Pruebas automáticas en Godot 4.7.2 con 56 comprobaciones.

### Correcciones

- `GameManager.reset()` limpia el estado de combo y de anuncios de zona entre partidas.
- El jugador ignora gestos táctiles después de `game over` y durante la pausa.
- La pantalla de carga informa un error si un recurso no se puede cargar.
- Se eliminó código muerto y se limpiaron comentarios, líneas largas y nombres inconsistentes.
