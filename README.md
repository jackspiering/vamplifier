# Vamplifier

**Maximize your *bite*rate.**

A hi-fi internet radio player for the terminal, on macOS and Linux. It plays lossless FLAC only, and passes the samples on untouched.

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/images/player-light.svg">
  <img src="docs/images/player-dark.svg" alt="Vamplifier in a terminal: a list of stations with their quality and genre, a red sound wave, and a bar with the station, the track and the volume in drops of blood" width="100%">
</picture>

- **More than a hundred lossless stations** from [BitDial.nl](https://bitdial.nl/), up to 24-bit / 192 kHz. You can add your own playlists and streams.
- **Bit-perfect:** at 100% volume, not a single bit changes on its way to your system's sound output. Every release has to prove that on both systems.
- **Your sound output follows the station's sample rate,** and Vamplifier tells you when your system resamples instead.
- **Favourites, search, a history of tracks and a sleep timer,** with the keyboard or the mouse.
- **Nerd stats** for those who want to know everything about the stream.
- **No account and no tracking.** See [what goes over the network](#your-data).

It is written in [Blood](https://github.com/anomalyco/blood), a new programming language that is still in early alpha. That's also where the vampire comes from.

## Install

| | You need |
|---|---|
| **macOS** | A Mac with Apple Silicon, and macOS 15 or newer |
| **Linux** | x86-64 or ARM (64-bit), PipeWire with `pipewire-pulse`, and glibc 2.34 or newer. Debian 12, Ubuntu 22.04, Fedora 35 and everything after them have that glibc. |

### With Homebrew

This is the easiest way, on macOS and Linux. If you don't have Homebrew yet, get it from [brew.sh](https://brew.sh/).

```sh
brew install jackspiering/tap/vamplifier
```

Then open the player:

```sh
vamp
```

That's all. Because you typed the full name, Homebrew adds the [tap](https://github.com/jackspiering/homebrew-tap) and trusts Vamplifier for you.

### Trust the tap

A tap is a list of software that isn't Homebrew's own. Installing from one runs code from that tap on your computer, so Homebrew 6 and newer ignore a tap until you say that you trust it.

You only have to do this yourself if you add the tap first, or if you see this error:

```
Error: Refusing to load formula jackspiering/tap/vamplifier from untrusted tap jackspiering/tap.
```

1. Add the tap:

   ```sh
   brew tap jackspiering/tap
   ```

2. Trust Vamplifier, and nothing else in the tap:

   ```sh
   brew trust --formula jackspiering/tap/vamplifier
   ```

3. Install it:

   ```sh
   brew install vamplifier
   ```

You can also trust the whole tap with `brew trust jackspiering/tap`. That includes everything that is ever added to it, so step 2 is the safer choice.

`brew trust` shows what you trust now, and `brew untrust --formula jackspiering/tap/vamplifier` takes it back. Homebrew explains more in [Tap Trust](https://docs.brew.sh/Tap-Trust).

### Update or remove

```sh
brew update
brew upgrade vamplifier
```

A plain `brew upgrade` updates everything at once, but skips Vamplifier without telling you if you don't trust it. If `brew trust` lists neither Vamplifier nor `jackspiering/tap`, do step 2 of [Trust the tap](#trust-the-tap).

To remove Vamplifier and the tap:

```sh
brew uninstall vamplifier
brew untap jackspiering/tap
```

That also takes back your trust in Vamplifier. If you trusted the whole tap, run `brew untrust jackspiering/tap` too. Your favourites and settings stay, in [these folders](#your-data).

### Without Homebrew

1. Download it. This makes a folder called `vamplifier` in the folder you are in.

   On macOS:

   ```sh
   curl -fL https://github.com/jackspiering/vamplifier/releases/latest/download/vamplifier-macos-arm64.tar.gz | tar -xz
   ```

   On Linux:

   ```sh
   curl -fL https://github.com/jackspiering/vamplifier/releases/latest/download/vamplifier-linux-$(uname -m).tar.gz | tar -xz
   ```

2. Open the player:

   ```sh
   ./vamplifier/vamp
   ```

3. To open it with just `vamp` from any folder, make a link to it. First put the `vamplifier` folder where you want to keep it, because the link stops working when you move it. Then run this in the folder that contains it:

   ```sh
   sudo mkdir -p /usr/local/bin
   sudo ln -sf "$PWD/vamplifier/vamp" /usr/local/bin/vamp
   ```

To update, run the download again in the same place. To remove it, delete the folder and the link.

On macOS, use the command and not your browser. Vamplifier isn't signed by Apple, so macOS refuses to open it when it comes from a browser.

## Use

Type `vamp` to open the player, choose a station with the arrow keys and press `Enter`. Press `?` for all keys.

| Key | What it does |
|---|---|
| `Enter`, or a click | Play a station |
| `Space`, or a click on the button | Pause, and play again |
| `+`, `-` | Volume |
| `f` | Add a station to your favourites, or remove it |
| `/` | Search by name, genre, quality or source |
| `h` | Show only 24-bit, only above 48 kHz, or all |
| `a` | Add a stream or a playlist |
| `d` | Remove a station you added |
| `t` | Sleep timer: 15, 30 or 60 minutes, or off |
| `o` | Choose the sound output |
| `r` | Fetch the stations again |
| `n` | Nerd stats |
| `g` | Live log, below the stations |
| `c`, or drag with the mouse | Copy text |
| `l` | Light or dark |
| `b` | Sound wave on or off |
| `Tab`, or `1` to `5` | Stations, favourites, history, settings and about |
| `Esc` | Back to the stations |
| `q` | Quit |

A red `x` marks a station that can't play. Either it didn't work when you tried it, or its server asks for a kind of encryption that Vamplifier doesn't support yet. That waits for Blood. Select a station to see why, above the keys.

### Commands

You can also use Vamplifier without opening the player:

```sh
vamp list                        # list all stations
vamp list paradise               # only those with this word in their name
vamp list 24-bit 192             # or in their quality or source
vamp play "sector 90s"           # play one station until you press Ctrl-C
vamp play "naim jazz" --volume 60 --sleep 30
vamp add https://example.org/my-stream.flac
vamp add my-stations.m3u
vamp remove "my station"         # remove a station you added
vamp history                     # the tracks you heard
vamp help
```

`vamp` is short for `vamplifier`. With Homebrew, both work.

### Copy text

Hold the left mouse button and drag over what you want. When you let go, it's on your clipboard. A selection stays inside one panel, such as the nerd stats. `c` copies all of About, the nerd stats and the live log, whichever are open.

Over SSH, or on Linux without `wl-copy` or `xclip`, Vamplifier asks your terminal to do it. Most can, but some want you to allow it first. In tmux, that is `set -g set-clipboard on`.

### Nerd stats

Press `n` to see the download, what FLAC saves, the connection and its encryption, what your output supports, and how much memory and processor Vamplifier uses.

![The nerd stats next to the list of stations, with graphs for the download speed, what FLAC saves, memory and processor](docs/images/nerd-stats.svg)

## Sound

- **Volume:** at 100%, Vamplifier doesn't change a single bit. Below that, it does its own calculation at 24 bits.
- **Output:** Vamplifier plays on the system's output, or on the one you choose with `o`. If that one is unplugged, it goes back to the system's.
- **Sample rate:** Vamplifier asks your sound output to run at the station's own rate. When the system resamples instead, it tells you, and why.

### Allow more sample rates on Linux

PipeWire uses 48 kHz for everything unless you allow more. Put this in `~/.config/pipewire/pipewire.conf.d/rates.conf` and log in again:

```
context.properties = {
    default.clock.allowed-rates = [ 44100 48000 88200 96000 176400 192000 ]
}
```

PipeWire only switches while no other program plays sound, and your sound card must support the rate.

## Your data

Nothing leaves your computer except these requests:

- to BitDial, and to the playlists you add
- to the stations you play
- once a week, or when you refresh, to all listed stations, but without asking for sound: to see their genre, and whether Vamplifier can reach them. Servers that don't answer are asked again at the next start. You can turn this off in Settings.

Vamplifier keeps its files here:

| | Linux | macOS |
|---|---|---|
| Settings | `~/.config/vamplifier` | `~/Library/Application Support/Vamplifier` |
| Favourites, history, your stations | `~/.local/share/vamplifier` | `~/Library/Application Support/Vamplifier` |
| The last playlists, genres, and which servers can be reached | `~/.cache/vamplifier` | `~/Library/Caches/Vamplifier` |
| The log | `~/.local/state/vamplifier` | `~/Library/Logs/Vamplifier` |

## Security

> [!WARNING]
> Vamplifier uses Blood's own encryption for `https` addresses. Its makers call it [early pre-alpha and unaudited](https://github.com/anomalyco/blood/blob/v0.0.26/pkg/http/tls/README.md), and say not to use it in production.

So don't count on it to hide what you listen to, and don't add addresses with a password that matters to you. Vamplifier itself never asks for one.

If you find a security problem, please [report it privately](https://github.com/jackspiering/vamplifier/security/advisories/new).

## When something goes wrong

- **Homebrew refuses to load the formula:** [trust the tap](#trust-the-tap).
- **macOS refuses to open Vamplifier:** you downloaded it with a browser. Delete it, and [use the command](#without-homebrew) instead.
- **The sound is resampled on Linux:** [allow more sample rates](#allow-more-sample-rates-on-linux).
- **A station won't play:** select it to see why, above the keys.

For anything else, look in the log. Vamplifier writes problems with stations, sound outputs and files to `vamplifier.log`, in [this folder](#your-data). It has at most 2 MB of them, and no track titles. To see what happens as it happens, press `g`, and `c` to copy that. Then [open an issue](https://github.com/jackspiering/vamplifier/issues/new/choose) and paste the last part.

## What's next

1. The terminal player on Windows
2. A web app in a Docker image, to listen in your browser at home
3. A desktop app, planned for macOS first, and Windows and Linux later

The [design](docs/design.md) explains the choices behind Vamplifier.

## Build it yourself

Install [Blood](https://github.com/anomalyco/blood) 0.0.26, then run this in a copy of this repository:

```sh
blood pkg fetch
blood test
blood build vamplifier.main --release -o vamplifier
ln -s vamplifier vamp
```

On Linux, `test/linux-sound.sh ./vamp 96000 24 10` checks that every sample survives the trip through PipeWire. It needs PipeWire and WirePlumber, but leaves your own sound alone.

## Licence

[MIT](LICENSE). The downloads also contain parts of Blood and its libraries, whose licences are in the folder `licences`.
