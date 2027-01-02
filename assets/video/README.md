# The video

[`vamplifier.mp4`](vamplifier.mp4) introduces Vamplifier in 58 seconds. It is made with [Bloodshot](https://github.com/anomalyco/bloodshot), a film studio in the Blood programming language. So the video about a player that is written in Blood, is written in Blood too.

| Path | What it is |
|---|---|
| [`vamplifier.mp4`](vamplifier.mp4) | The video: 1920 × 1080, 60 frames a second, with sound |
| [`soundtrack.flac`](soundtrack.flac) | The sound of the video, lossless: “Toccata in Red” with the voice |
| [`characters/`](characters/) | The bat, Dracula and his things, as drawings you can use |
| [`film/`](film/) | The film itself, in Blood |
| [`make.sh`](make.sh) | Makes the video from the film |

## Characters

They only use [the palette](../README.md#palette), have no background and stay sharp at every size. They look best on Night, `#140B10`.

| | | | |
|:-:|:-:|:-:|:-:|
| <img src="characters/bat-flying.svg" height="90" alt="A purple bat, wings out"> | <img src="characters/bat-calling.svg" height="90" alt="The bat calls out"> | <img src="characters/bat-sitting.svg" height="110" alt="The bat sits with its wings folded"> | <img src="characters/bat-full.svg" height="110" alt="The bat, happy, with a belly full of blood"> |
| [`bat-flying`](characters/bat-flying.svg) | [`bat-calling`](characters/bat-calling.svg) | [`bat-sitting`](characters/bat-sitting.svg) | [`bat-full`](characters/bat-full.svg) |
| <img src="characters/bat-nerd.svg" height="110" alt="The bat with glasses"> | <img src="characters/bat-hanging.svg" height="110" alt="The bat hangs upside down, asleep"> | <img src="characters/bat-small.svg" height="70" alt="A bat in the distance"> | <img src="characters/moon.svg" height="130" alt="A purple full moon"> |
| [`bat-nerd`](characters/bat-nerd.svg) | [`bat-hanging`](characters/bat-hanging.svg) | [`bat-small`](characters/bat-small.svg) | [`moon`](characters/moon.svg) |
| <img src="characters/dracula.svg" height="180" alt="Dracula holds his cape open"> | <img src="characters/dracula-hiding.svg" height="180" alt="Dracula hides behind his cape"> | <img src="characters/coffin.svg" height="180" alt="A closed coffin"> | <img src="characters/coffin-open.svg" height="180" alt="Dracula looks out of his coffin"> |
| [`dracula`](characters/dracula.svg) | [`dracula-hiding`](characters/dracula-hiding.svg) | [`coffin`](characters/coffin.svg) | [`coffin-open`](characters/coffin-open.svg) |
| <img src="characters/blood-bag.svg" height="160" alt="A blood bag with the label FLAC"> | | | |
| [`blood-bag`](characters/blood-bag.svg) | | | |

The bat and Dracula are company for the logo. They don't replace it, and [the rules for the logo](../../docs/logos.md#please-dont) stay the same.

## The film

| File | What is in it |
|---|---|
| [`main.blood`](film/main.blood) | The order of the scenes, the light and the lens |
| [`opening.blood`](film/opening.blood), [`night.blood`](film/night.blood) | The scenes, one function for each |
| [`pool.blood`](film/pool.blood) | The pool of blood, traced ray by ray, with everything it reflects |
| [`terminal.blood`](film/terminal.blood), [`data.blood`](film/data.blood) | The player and the nerd stats, drawn from a recording of Vamplifier 0.17.2 |
| [`figures.blood`](film/figures.blood) | The characters |
| [`type.blood`](film/type.blood), [`pen.blood`](film/pen.blood) | The letters, and the pen that draws everything |
| [`data/`](film/data/) | The recordings, the loudness of the sound in every frame, names of stations, and a bit of Vamplifier's own code |

## Make it again

You need [Bloodshot](https://github.com/anomalyco/bloodshot) 0.1.0 with what it needs itself, FFmpeg, and a folder with four fonts.

| Font | From |
|---|---|
| `JetBrainsMono-Regular.ttf`, `-Medium.ttf`, `-Bold.ttf` | [JetBrains Mono 2.304](https://github.com/JetBrains/JetBrainsMono/releases/tag/v2.304), or the package `fonts-jetbrains-mono` on Debian and Ubuntu |
| `serif.ttf` | Source Serif 4 at weight 590 and optical size 32. The code below makes it. |

```sh
npm pack @fontsource-variable/source-serif-4
tar xzf fontsource-variable-source-serif-4-*.tgz
python3 -m pip install fonttools brotli
python3 - <<'PY'
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
font = TTFont('package/files/source-serif-4-latin-opsz-normal.woff2')
font = instantiateVariableFont(font, {'opsz': 32, 'wght': 590})
font.flavor = None
font.save('serif.ttf')
PY
```

Both fonts have the SIL Open Font License 1.1. Then:

```sh
./make.sh ~/bloodshot ~/fonts vamplifier.mp4
```

On a server with 4 processor cores and no graphics card, the two shots with the pool of blood took 29 minutes, and the rest of the 3,510 frames 37 minutes. The video in this folder is smaller than what the script makes by default: `CRF=25 AUDIO=160k ./make.sh …` makes the small one. `JOBS` is the number of parts that are rendered at the same time.
