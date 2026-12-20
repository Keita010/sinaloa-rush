# Sinaloa Rush

<p align="center">
  <img src="docs/banner.png" alt="Sinaloa Rush: endless runner 3D para Android y Windows" width="100%">
</p>

<p align="center">
  <a href="https://github.com/Keita010/sinaloa-rush/releases/latest"><img src="https://img.shields.io/badge/Descargar-EXE%20Windows-0078d4?style=for-the-badge&logo=windows&logoColor=white" alt="Descargar ejecutable para Windows"></a>
  <a href="https://github.com/Keita010/sinaloa-rush/releases/latest"><img src="https://img.shields.io/badge/Descargar-APK%20Android-e63946?style=for-the-badge&logo=android&logoColor=white" alt="Descargar APK para Android"></a>
  <a href="https://github.com/Keita010/sinaloa-rush/actions/workflows/tests.yml"><img src="https://img.shields.io/github/actions/workflow/status/Keita010/sinaloa-rush/tests.yml?branch=main&style=flat-square" alt="Estado de las pruebas"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/licencia-MIT-ffb703?style=flat-square" alt="Licencia MIT"></a>
  <a href="https://godotengine.org/"><img src="https://img.shields.io/badge/Godot-4.7-478cbf?style=flat-square&logo=godotengine&logoColor=white" alt="Godot 4.7"></a>
</p>

Sinaloa Rush es un endless runner 3D para Android y Windows hecho con Godot 4.7 por Equipo Rosados. El pirata recorre una carretera inspirada en Sinaloa: cambia de carril, junta sushi y esquiva conos, señales, cajas y camiones. Si un obstáculo lo golpea, el chef se acerca; si lo alcanza otra vez, la partida termina.

## Descargar

La versión 1.1.0 está en [GitHub Releases](https://github.com/Keita010/sinaloa-rush/releases/latest):

- `SinaloaRush-v1.1.0.exe`: ejecutable portátil para Windows 10 u 11 de 64 bits.
- `SinaloaRush-v1.1.0.apk`: APK firmado para Android 7.0 o posterior en ARM64.
- Archivos `.sha256` con la suma de verificación de cada binario.

El detalle de cada versión está en [CHANGELOG.md](CHANGELOG.md).

## Capturas

| Menú | Partida | Poderes | Fin de la partida |
|:---:|:---:|:---:|:---:|
| <img src="screenshots/menu.png" width="200" alt="Menú principal de Sinaloa Rush"> | <img src="screenshots/gameplay.png" width="200" alt="El pirata corriendo por la carretera"> | <img src="screenshots/powerups.png" width="200" alt="Camioneta y tenedor activos durante una partida"> | <img src="screenshots/game-over.png" width="200" alt="Pantalla de fin de partida"> |

## Cómo se juega

En el celular, desliza el dedo a la izquierda o a la derecha para cambiar de carril, hacia arriba para saltar y hacia abajo para deslizarte. Toca la pantalla para saltar la introducción y la cinemática.

Con teclado:

- `A` / `D` o flechas izquierda y derecha: cambiar de carril.
- `Espacio`, `W` o flecha arriba: saltar.
- `S` o flecha abajo: deslizarse.
- `Esc` o `P`: pausar.

Cada sushi suma 10 puntos y la distancia recorrida también cuenta. El mejor puntaje se guarda en el dispositivo.

Hay tres poderes. El tenedor atrae el sushi durante 8 segundos, el chile aumenta el salto durante 8 segundos y la camioneta deja volar al pirata y atravesar obstáculos durante 6 segundos. Desde la pausa puedes ajustar el volumen de la música y de los efectos.

## Desarrollo

El repositorio contiene el proyecto completo de Godot: escenas, scripts, recursos, pruebas y los presets de exportación a Android y Windows. Las instrucciones para abrirlo, ejecutar las pruebas y generar el APK o el ejecutable están en [docs/desarrollo.md](docs/desarrollo.md); la organización de escenas, sistemas y conceptos del juego está en [docs/arquitectura.md](docs/arquitectura.md).

## Créditos y licencia

Sinaloa Rush fue desarrollado en Godot 4.7 por Equipo Rosados para la materia de Videojuegos Móviles. El código del juego está bajo licencia MIT; consulta [`LICENSE`](LICENSE). Los recursos de terceros mantienen sus propias condiciones y no están cubiertos por esa licencia.

El personaje Pirata, sus animaciones de correr, saltar, deslizarse, golpe, derrota y manejo, y el rig del chef vienen de Mixamo (Adobe). Sus términos permiten usar personajes y animaciones en videojuegos y no reclamamos su titularidad. Más información en la [FAQ de Mixamo](https://helpx.adobe.com/creative-cloud/faq/mixamo-faq.html) y en los [términos adicionales de Mixamo](https://wwwimages2.adobe.com/content/dam/cc/en/legal/servicetou/Mixamo-Addl-Terms-en_US-20210623.pdf).

La música, el motor y los efectos de sonido fueron creados por el equipo, salvo `power_up.wav`, que es «Video game - power up» de FascinatedSound y se obtuvo en Uppbeat. La licencia gratuita de Uppbeat pide dar crédito al autor. [Ficha del sonido](https://uppbeat.io/sfx/video-game-power-up-1/1903/12777) · [Uppbeat Basic License](https://uppbeat.io/uppbeat-basic-license).

La interfaz usa Glitching Demo (`Fuente.ttf`), de NihStudio, bajo licencia personal no comercial, para el título de fin de partida; y Barlow / Barlow Condensed, de The Barlow Project Authors, bajo SIL Open Font License 1.1 (`assets/fonts/OFL-Barlow.txt`), para el resto de la tipografía. Los iconos SVG de `assets/ui/icons/` son propios del proyecto. Los archivos de fuente no se pueden revender ni redistribuir por separado; `Robot Crush`, de Darrell Flood (Hawtpixel), permanece en `assets/fonts/` como material histórico y ya no se usa en la interfaz (su licencia es gratuita para uso personal y el uso comercial requiere una licencia de pago). [Licencias de NihStudio](https://nihstudio.com/license/) · [Robot Crush en DaFont](https://www.dafont.com/robot-crush.font) · [Barlow en Google Fonts](https://fonts.google.com/specimen/Barlow).

La caja con el logotipo de Bimbo aparece como obstáculo en tono de parodia. Bimbo y su logotipo pertenecen a Grupo Bimbo. Sinaloa Rush es un proyecto académico sin fines comerciales y no tiene afiliación, patrocinio ni autorización de Grupo Bimbo; la marca no está cubierta por la licencia MIT. Si su titular pide retirarla, se quitará del juego.
