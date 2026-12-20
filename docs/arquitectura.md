# Arquitectura

Sinaloa Rush es un juego corto en 3D para Android. Las escenas y recursos están en `scenes/` y `assets/`, la lógica de juego en `scripts/` (con el núcleo puro en `scripts/core/` y `scripts/track/`), los servicios globales en `autoload/` y las pruebas en `tests/`. Los términos en inglés de los identificadores siguen la convención de Godot; los textos visibles están en español.

## Flujo de escenas

1. `scenes/ui/intro.tscn`: presenta al equipo y continúa con un toque o tecla.
2. `scenes/ui/cinematic.tscn`: reproduce la cinemática en video y permite saltarla; en táctil muestra "Toca para omitir" y en escritorio "Clic para omitir".
3. `scenes/ui/main_menu.tscn`: botones Jugar, Ajustes y Salir, además del mejor puntaje.
4. `scenes/ui/loading_screen.tscn`: carga `scenes/main.tscn` en hilo y muestra el progreso; si la escena destino falla, muestra el error y vuelve al menú tras 1.5 s.
5. `scenes/main.tscn`: pista, jugador, cámara, HUD, chef, decorado, zonas, fondo y el nodo `Pools`. Su raíz usa `scripts/game_root.gd`, que llama a `GameManager.start_run()` para arrancar con estado limpio y activar el reloj de partida.
6. El HUD muestra pausa, ajustes, fin de partida, reintento y regreso al menú; las intenciones de pausa/navegación las ejecuta `GameFlow`.

## Autoloads y servicios

| Autoload / clase | Responsabilidad |
| --- | --- |
| `GameManager` (`autoload/game_manager.gd`) | Fachada de la partida: conserva señales (`sushi_changed`, `game_over`, `player_hit`, `zone_changed`, `powerup_started`), constantes, métodos y campos públicos; añade `powerup_ended`, `sushi_collected`, `run_started`, `run_reset`, `start_run()` y `run_active`. Delega reglas en `RunState` y persistencia en `SaveStore`. |
| `RunState` (`scripts/core/run_state.gd`) | Clase `RefCounted` pura: velocidad, `speed_boost`, distancia, sushis, combo, poderes, chef, invulnerabilidad, puntaje, dificultad y deduplicación de zonas. `tick(delta)` devuelve los poderes que terminaron; `hit()` devuelve `ignored`, `chef_close` o `game_over`. |
| `PowerUps` (`scripts/core/power_ups.gd`) | Catálogo único de poderes: ids (`magnet`, `chili`, `fly`), duraciones (8/8/6 s), índice de pool, sonido y pesos de aparición. |
| `SaveStore` (`scripts/core/save_store.gd`) | Envoltorio de `ConfigFile` con ruta inyectable, valores por defecto, validación de tipos y reporte de errores. |
| `SettingsManager` (`autoload/settings_manager.gd`) | Volúmenes Master/Music/SFX con `SaveStore`, límites `[0, 1]`, señal `volume_changed`; guarda al cerrar ajustes y al pasar la app a segundo plano o cerrarse. |
| `AudioManager` (`autoload/audio_manager.gd`) | Pool de ocho reproductores; se suscribe a `sushi_collected`, `player_hit` y `powerup_started` para reproducir sushi (con tono por combo), golpe y poderes. |
| `MusicManager` (`autoload/music_manager.gd`) | Música en bucle, fundidos, pausa y reanudación. |
| `GameFlow` (`autoload/game_flow.gd`) | Servicio de flujo con `PROCESS_MODE_ALWAYS`: dueño de `get_tree().paused`, pausa al perder foco solo en partida activa, música de partida (`run_started`/`game_over`), `pause()`, `resume()`, `toggle_pause()`, `restart_run()`, `go_to_menu()` y señal `paused_changed`. |

`GameManager.reset()` deja la partida inactiva y limpia el estado; `start_run()` la reinicia y la activa. Mientras no hay partida activa, `GameManager._process()` no avanza velocidad ni distancia. Los gestos del jugador se ignoran cuando la partida terminó o el árbol está pausado, y `is_swiping` se limpia en ese caso.

## Pista y mundo

- `TrackManager.gd`: crea los tramos por delante del jugador, recicla los que quedan atrás y delega la política de selección en `TrackDirector` y los pools en `PoolSet`. Conserva `segments`, `next_z`, `spawned` y el alias `sushi_pool`.
- `TrackDirector` (`scripts/track/track_director.gd`): estado de introducción, racha dura, patrones recientes, bloqueo temporal de la camioneta y RNG inyectable; elige patrón, si es vuelo y si se refleja.
- `TrackPatterns.gd`: datos y validación de patrones. Cada patrón tiene 10 filas de 3 carriles; los símbolos son `.` vacío, `o` sushi, `L` salto, `J` salto con sushi, `H` agacharse y `B` bloque de dos filas. `pick()` acepta un `RandomNumberGenerator` opcional; `validate()` comprueba ruta posible, bloques en pares, separación de conos/cajas y filas iniciales libres en patrones de vuelo.
- `PoolSet` (`scripts/core/pool_set.gd`): nodo `Pools` de `main.tscn`; registra pools por clave (`sushi`, `obstacle:<tipo>`, `powerup:<id>`, `prop:palm`, `prop:rocks`), hace el prewarm una vez y expone `register`, `get_pool`, `acquire`, `release`. `ObjectPool` solo acepta devoluciones de nodos que le pertenecen.
- `TrackSegment.gd`: instancia camino y césped con `MultiMesh`, la escenografía y los obstáculos, sushis y poderes del patrón usando el catálogo `PowerUps` y los pools recibidos. Los obstáculos y poderes del tramo se guardan en `_items` y vuelven al pool en `recycle()`; los sushis se devuelven solos al recogerse o quedar atrás.
- `ZoneCatalog` y `ZoneSchedule` (`scripts/core/`): definiciones de Campo y Mazatlán con `id`, y calendario determinista con RNG inyectable. `ZoneManager.gd` conserva la API estática (`zone_at`, `get_entry`, `reset_schedule`, materiales) y aplica cielo, niebla y mezcla de shaders; recibe `world_environment` por export desde `main.tscn`.
- `DecorManager.gd`, `SceneryChunk.gd` y `Backdrop.gd`: decorado, edificios, montañas, nubes y mar con `MultiMesh`. `DecorManager` usa `id` de zona y pools centralizados para palmeras y rocas.

## Jugador, obstáculos y coleccionables

- `Player.gd` (`CharacterBody3D`): tres carriles, salto, deslizamiento, entrada táctil y teclado, gravedad, animaciones y vuelo con la camioneta. La altura de la cápsula cambia al deslizarse. Usa el `PoolSet` inyectado para los sushis aéreos (con respaldo por grupo `track_manager` para pruebas aisladas) y agenda el tutorial con un `Timer` hijo pausable.
- `AnimationLoader` (`scripts/animation_loader.gd`): helper estático compartido por `Player.gd` y `Chef.gd`; extrae animaciones de `.anim`, `AnimationLibrary` o escenas, crea la librería principal si falta, aplica bucles a animaciones nuevas o existentes y, para el chef, reasigna pistas al `Skeleton3D` y retira las de las caderas.
- `Chef.gd`: resuelve su `AnimationPlayer` aunque no tenga `player` asignado; sigue al jugador, se acerca tras el primer golpe y se aleja cuando el jugador vuela.
- `Obstacle.gd` (`Area3D`): conos, señales, cajas, camión y plataformas superiores; ajusta modelo y colisión a partir del AABB de la malla.
- `Sushi.gd`: coleccionable que suma puntos, rota y puede ser atraído por el tenedor.
- `PowerUp.gd` (`power_up.gd`): tenedor (imán), chile (salto potenciado) y camioneta (vuelo). Usa `PowerUps.id_for_index()`; si el tipo exportado es inválido se desactiva sin tocar modelos ni sonidos.
- `TutorialHint.gd`: capa con flechas animadas que indican los gestos táctiles.

## Interfaz Ruta 15

- `UITheme.gd`: tokens y tema central. Paleta: Asfalto `#101820`, Blanco carretera `#F5F1E6`, Verde señal `#0B6E4F`, Amarillo precaución `#FFC43D`, Rojo pirata `#E63946`, Azul cielo `#2E86AB`. Tipografías: Barlow Condensed/Barlow (SIL OFL) para toda la UI funcional y Glitching Demo (`Fuente.ttf`) solo en el título de fin de partida. Define variaciones de botón (`PrimaryButton`, `WarningButton`, `PauseButton`), paneles (`ScoreSign`, `SushiSign`, `PowerupRow`, `WarningSign`, `SettingsCard`, `PauseCard`, `GameOverCard`), etiquetas (`RecordLabel`, `ZoneLabel`, `ScreenTitle`, `GameOverTitle`, `ScoreValue`, etc.), barra de progreso y sliders con perilla circular generada en código.
- `main_menu.tscn` + `main_menu.gd`: fondo ilustrado y logo existentes; récord en placa de señal; Jugar en placa verde primaria; Ajustes y Salir como placas de asfalto; Ajustes abre `SettingsMenu` sobre un dim; Atrás en Android cierra ajustes o sale.
- `hud.tscn` + `hud.gd`: `HUDRoot` aplica el tema; barra superior con placa verde de PUNTOS, placa de sushi y botón de pausa de 144 px; segunda banda con aviso amarillo del chef y filas de poderes; pórtico verde de zona; overlay de pausa con tarjeta de asfalto; overlay de fin de partida con tarjeta crema, título, Puntos/Sushi/Mejor y botones Reintentar (amarillo) y Menú Principal (asfalto). El HUD ya no toca `get_tree().paused` ni cambia de escena: llama a `GameFlow`. Atrás en Android cierra ajustes, reanuda o pausa.
- `settings_menu.tscn` + `settings_menu.gd`: tarjeta de asfalto con sliders de 120 px de alto, valor porcentual junto a cada etiqueta, botón Salir y señal `closed`; se usa igual desde menú y pausa.
- `loading_screen.tscn`: fondo asfalto con franjas amarillas, título Barlow y barra de progreso del tema; `LoadingScreen._fail()` vuelve al menú si algo falla.
- `cinematic.tscn`: etiqueta de omisión con variación `OverlayLabel` y texto según dispositivo.
- `assets/ui/icons/`: iconos SVG propios (play, ajustes, salir, pausa, reintentar, inicio, atrás, sushi, advertencia, gorro de chef). `PowerUpIcon.gd` se recoloreó a la paleta Ruta 15 para tenedor, chile y camioneta.
- Objetivos táctiles: pausa y primarios a 144 px lógicos, botones secundarios ≥ 128 px, sliders con 120 px de alto; contraste alto; estados focus/hover/pressed visibles.

## Pruebas

- `tests/verify_project.tscn` (`tests/verify_project.gd`): 74 comprobaciones de patrones, tema, estado de la partida, reinicio, gestos tras `game over`, endurecimiento de datos, `AnimationLoader`, `game_root`, audio, escenas y fuentes.
- `tests/verify_backend.tscn` (`tests/verify_backend.gd`): 97 comprobaciones de `PowerUps`, `RunState`, `SaveStore`, `ZoneSchedule`, `TrackDirector`, `AnimationLoader`, chef sin `player`, power-up inválido, `PoolSet`, fachada de `GameManager` y `GameFlow`.
- CI (`.github/workflows/tests.yml`) descarga Godot 4.7.2, verifica SHA-512, importa recursos y ejecuta ambas suites.
