# Arquitectura

Sinaloa Rush es un juego corto en 3D para Android. Las escenas y recursos están en `scenes/` y `assets/`, la lógica en `scripts/` y los servicios globales en `autoload/`. Los términos en inglés de los identificadores siguen la convención de Godot; los textos visibles están en español.

## Flujo de escenas

1. `scenes/ui/intro.tscn`: presenta al equipo y continúa con un toque o tecla.
2. `scenes/ui/cinematic.tscn`: reproduce la cinemática en video y permite saltarla.
3. `scenes/ui/main_menu.tscn`: botones Jugar, Ajustes y Salir, además del mejor puntaje.
4. `scenes/ui/loading_screen.tscn`: carga `scenes/main.tscn` en hilo y muestra el progreso.
5. `scenes/main.tscn`: pista, jugador, cámara, HUD, chef, decorado, zonas y fondo.
6. El HUD maneja pausa, ajustes, fin de partida, reintento y regreso al menú.

## Autoloads

| Autoload | Responsabilidad |
| --- | --- |
| `GameManager` | Puntaje, sushi, velocidad base y efectiva, dificultad, recorrido, zona anunciada, poderes, golpes del chef, mejor puntaje y estado de fin de partida. |
| `SettingsManager` | Volúmenes de Master, Music y SFX; guarda y carga `user://settings.cfg`. |
| `AudioManager` | Pool de ocho reproductores para efectos de sonido y sus niveles en decibelios. |
| `MusicManager` | Música en bucle, fundidos, pausa y reanudación. |

`GameManager.reset()` deja limpio el estado de una partida nueva: puntaje, velocidad, distancia, poderes, combo, última zona anunciada y temporizadores. Los gestos del jugador se ignoran cuando la partida terminó o está pausada.

## Pista y mundo

- `TrackManager.gd`: crea los tramos por delante del jugador, recicla los que quedan atrás y elige patrones según dificultad, tramos recientes y bloqueo temporal de la camioneta.
- `TrackPatterns.gd`: datos y validación de patrones. Cada patrón tiene 10 filas de 3 carriles; los símbolos son `.` vacío, `o` sushi, `L` salto, `J` salto con sushi, `H` agacharse y `B` bloque de dos filas. `validate()` comprueba que haya ruta posible, que los bloques vayan en pares y que las filas iniciales de los patrones con camioneta estén libres.
- `TrackSegment.gd`: instancia el camino y el césped con `MultiMesh`, la escenografía de fondo y los obstáculos, sushis y poderes que pide cada patrón.
- `ObjectPool.gd`: reutiliza nodos para evitar instanciaciones durante la partida. Los obstáculos y poderes que pertenecen al tramo se guardan en `_items` y vuelven al pool en `recycle()`. Los sushis se devuelven solos al pool cuando se recogen o quedan detrás del jugador, por eso no se guardan en `_items`.
- `ZoneManager.gd`: alterna las zonas Campo y Mazatlán con tramos de longitud aleatoria y hace la transición de colores, cielo y textura del césped mediante materiales y shaders.
- `DecorManager.gd`, `SceneryChunk.gd` y `Backdrop.gd`: elementos decorativos, edificios, montañas, nubes y mar; usan `MultiMesh` para mantener el costo bajo en móvil.

## Jugador, obstáculos y coleccionables

- `Player.gd` (`CharacterBody3D`): tres carriles, salto, deslizamiento, entrada táctil y teclado, gravedad, animaciones y vuelo con la camioneta. La altura de la cápsula cambia al deslizarse.
- `Obstacle.gd` (`Area3D`): conos, señales, cajas, camión y plataformas superiores; ajusta el modelo y la colisión a partir del AABB de la malla.
- `Sushi.gd`: coleccionable que suma puntos, rota y puede ser atraído por el tenedor.
- `PowerUp.gd` (`power_up.gd`): tenedor (imán), chile (salto potenciado) y camioneta (vuelo). Los tres se activan al tocar al jugador.
- `Chef.gd`: sigue al jugador; se acerca tras el primer golpe y se aleja cuando el jugador vuela.
- `TutorialHint.gd`: capa con flechas animadas que indican los gestos táctiles.

## Interfaz y cámara

- `hud.gd`: marcadores de sushi, puntos, aviso del chef, zona, iconos de poderes activos, pausa, ajustes, fin de partida y botones de reintento o menú.
- `power_up_icon.gd` (`class_name PowerUpIcon`): dibuja con `_draw()` los iconos de tenedor, chile y camioneta sin depender de texturas externas.
- `UITheme.gd`: tema común para botones, etiquetas y barras de progreso.
- `SettingsMenu.gd`: sliders de volumen y guardado al cerrar.
- `Camera3D`: sigue al jugador en Z y Y y amplía ligeramente el campo de visión con la velocidad.

## Pruebas

`tests/verify_project.gd` se ejecuta en `tests/verify_project.tscn` y comprueba patrones, tema, estado de la partida, reinicio, gestos tras `game over`, audio y escenas. El flujo de pruebas se ejecuta con Godot 4.7.2 en local y en GitHub Actions.
