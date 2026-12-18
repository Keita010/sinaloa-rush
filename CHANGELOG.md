# Historial de cambios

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
