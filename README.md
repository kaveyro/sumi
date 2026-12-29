# Sumi

*[Deutsch](README.de.md)*

**[Play in your browser](https://sumi-b2h.pages.dev)** · **[Download for Windows](https://github.com/kaveyro/sumi/releases/latest)**

![A ninja in ink and jade before a red sun](docs/title.jpg)

A ninja, a brush of blood, eight gates. Sumi is a top-down action roguelite about deflecting blades: few enemies, each of them dangerous, and every parry gives you the ink you blow them apart with.

| | |
|---|---|
| ![The Heron enters the moonlit garden](docs/heron.jpg) | ![Duel with the Gatekeeper](docs/gatekeeper.jpg) |
| ![A seal bursts in the bamboo grove](docs/seal.jpg) | ![Three seal arts to choose from](docs/cards.jpg) |

- **Blue means deflect, gold means get away.** Attackers light up themselves, there are no cones on the ground.
- **Seals.** Dash through an enemy, leave a talisman on their back, watch it burst. After the first room you choose how yours works: bursting, binding or linked.
- **Two duels.** The Heron halfway through the run, the Gatekeeper at the end. Both can be practised from the title screen.
- **Six kinds of enemies**, five schools of gifts, eight finishers that cut exactly where the blade passes.

Eight rooms make a run, and death starts a new one. Everything you see and hear is generated: models, textures, faces, music and sound come from the scripts in `werkzeug/`.

## Controls
| | Keyboard and mouse | Xbox | PlayStation |
|---|---|---|---|
| Move | WASD | left stick | left stick |
| Strike, three in a row, finish | left mouse, J | X, RB | ▢, R1 |
| Guard: tap to deflect, hold to block | right mouse, Ctrl, I | LB | L1 |
| Dash | Space, Shift, K | A, B | ✕, ◯ |
| Seal: dash through, uses all ink | E, L, middle mouse | Y | △ |
| Drink | R, Q | D-pad up | D-pad up |
| Menu | Esc | Start | Options |

In the browser, F11 or the start button switches to fullscreen. A PS5 controller connected over Bluetooth sometimes stays silent while Steam is running; the start page has a link that fixes this in Chrome and Edge.

## Requirements
- **Windows version:** a graphics card with Vulkan. Unpack and start `Sumi.exe`, nothing is installed. The program is not signed, so Windows may warn before the first start.
- **Browser version:** 38 MB, a current Chrome, Edge or Firefox with WebGL 2. Needs a keyboard or a controller, there are no touch controls.

## Building it yourself
Godot 4.8 opens the folder directly. After cloning, let it import once: `godot --headless --path . --import`.

| | |
|---|---|
| `bash web/windows.sh` | Windows build and zip |
| `bash web/bauen.sh` | browser build in `web/seite`, view it with `node web/dienen.mjs` |
| `bash tests/alle.sh` | input tests and complete runs played by a bot |
| `blender -b --factory-startup -P werkzeug/arena.py` | rebuilds the rooms; the other scripts there make figures, textures and sound |

The builds need Godot's export templates in `web/vorlagen`. Code, comments and the detailed notes are in German: [README.de.md](README.de.md) explains the structure, [PLAN.md](PLAN.md) where the game is heading.

## Credits and licence
Code and generated art: [MIT](LICENSE). Some movements are based on the Universal Animation Library by [Quaternius](https://quaternius.com) (CC0). Typefaces: Archivo Black and Inter (SIL OFL). Made with [Godot](https://godotengine.org) and [Blender](https://www.blender.org).
