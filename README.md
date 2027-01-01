# Sumi

*[Deutsch](README.de.md)*

**[Play in your browser](https://sumi-b2h.pages.dev)** · **[Download for Windows](https://github.com/kaveyro/sumi/releases/latest)**

![A ninja in ink and jade before a red sun](docs/title.jpg)

A ninja, a brush of blood, fourteen gates. Sumi is a top-down action roguelite about deflecting blades: few enemies, each of them dangerous, and every parry gives you the ink you blow them apart with.

| | |
|---|---|
| ![The Heron enters the moonlit garden](docs/heron.jpg) | ![Duel with the Gatekeeper](docs/gatekeeper.jpg) |
| ![Fighting the drowned on the pier](docs/village.jpg) | ![The Drowned Bell tolls](docs/bell.jpg) |
| ![The Pale Twin on the blank summit](docs/twin.jpg) | ![The Kusarigama on The White Pass](docs/pass.jpg) |
| ![A seal bursts in the bamboo grove](docs/seal.jpg) | ![The Studio between runs](docs/studio.jpg) |

- **Blue means deflect, gold means get away.** Attackers light up themselves, there are no cones on the ground.
- **Seals.** Dash through an enemy, leave a talisman on their back, watch it burst. After the first room you choose how yours works: bursting, binding or linked.
- **Four weapons.** The balanced katana, the huge Nodachi, the Twin Kodachi for five fast cuts up close, and the Kusarigama, a sickle on a chain that drags foes to you. Throwing needles break a bowman's draw.
- **Three regions, four masters.** The Heron in the moonlit garden, the Gatekeeper in his keep. Behind his gate the road forks: down into a flooded village to The Drowned Bell, or up over The White Pass to The Pale Twin, who wears the gifts of your last run. On the way: The Shade, who fights like you do, and The Landslide.
- **Eleven kinds of enemies, 97 gifts and 20 reforgings**. Strike, deflect, dash, seal and needle each hold one gift from one of six masters, every master leaves their own mark on your foes, and each pair of masters shares an art of its own. Twice per run the Inkstone reforges your weapon: twenty ways, five for each. Fifteen finishers, two of them for a single weapon, that cut exactly where the blade passes.
- **The place fights along.** Lanterns burn, bells stun, jars spill, pines fall, and nearly everything breaks.
- **Netsuke.** Twelve small charms, one on your belt per run, each growing stronger the longer you carry it.
- **The Ink Seller, duels and black shrines** wait behind the gates. A shrine gives power and takes something for it.
- **People with opinions.** Six masters bring the gifts, a rival waits by the road, and after every death the Inkstone draws you again and has something to say about it. Win, and you paint the first strokes of your own face.
- **The Studio** between runs, where everyone lives: unlock weapons and gift schools, swear vows that make the road harder, dye your scarf.
- **Trials.** A daily scroll that is the same for everyone, three masters in a row, and a road without end.

Fourteen rooms make a run, and death brings you back to the Studio. The first start begins with a short, skippable lesson. What you unlocked in the Studio stays. Everything you see and hear is generated: models, textures, faces, music and sound come from the scripts in `werkzeug/`.

## Controls
| | Keyboard and mouse | Xbox | PlayStation |
|---|---|---|---|
| Move | WASD | left stick | left stick |
| Strike, three in a row, finish | left mouse, J | X, RB | ▢, R1 |
| Guard: tap to deflect, hold to block | right mouse, Ctrl, I | LB | L1 |
| Dash | Space, Shift, K | A, B | ✕, ◯ |
| Seal: dash through, uses all ink | E, L, middle mouse | Y | △ |
| Throw a needle | F | RT | R2 |
| Buy, kneel, choose at a place | E | Y | △ |
| Drink | R, Q | D-pad up | D-pad up |
| Map and gifts of this run | Tab, M | View | Create |
| Menu | Esc | Start | Options |

Every key and button can be changed in the settings. There are also larger text, slower fights, a wider deflect window and other assists.

In the browser, F11 or the start button switches to fullscreen. A PS5 controller connected over Bluetooth sometimes stays silent while Steam is running; the start page has a link that fixes this in Chrome and Edge.

## Requirements
- **Windows version:** a graphics card with Vulkan. Unpack and start `Sumi.exe`, nothing is installed. The program is not signed, so Windows may warn before the first start.
- **Browser version:** 73 MB, a current Chrome, Edge or Firefox with WebGL 2. Needs a keyboard or a controller, there are no touch controls.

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
