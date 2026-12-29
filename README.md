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

You need a Mac with Apple Silicon and macOS 15 or newer, or Linux on x86-64 or ARM with PipeWire.

### Homebrew, on macOS and Linux

```sh
brew install jackspiering/tap/vamplifier
```

Then type `vamp` to open it. `brew upgrade vamplifier` gets you the newest version.

### Without Homebrew

```sh
# macOS
curl -fL https://github.com/jackspiering/vamplifier/releases/latest/download/vamplifier-macos-arm64.tar.gz | tar -xz

# Linux
curl -fL https://github.com/jackspiering/vamplifier/releases/latest/download/vamplifier-linux-$(uname -m).tar.gz | tar -xz

# Then, on both
./vamplifier/vamp
```

This makes a folder called `vamplifier`, which you can put anywhere. If you download the file with a browser instead, macOS refuses to open it, because Vamplifier isn't signed by Apple. The command above avoids that.

On Linux you need glibc 2.34 or newer. Debian 12, Ubuntu 22.04, Fedora 35 and everything after them have it.

## Use

```sh
vamp                             # open the player
vamp list paradise               # list stations with this word in their name
vamp list 24-bit 192             # or in their quality or source
vamp play "sector 90s"           # play one station until you press Ctrl-C
vamp play "naim jazz" --volume 60 --sleep 30
vamp add https://example.org/my-stream.flac
vamp add my-stations.m3u
vamp history
```

`vamp` is short for `vamplifier`. In the player, press `?` to see all keys. These do the most:

| Key | |
|---|---|
| `Enter`, or a click | Play a station |
| `Space`, or a click on the button | Pause, and play again |
| `+`, `-` | Volume |
| `f` | Make a station a favourite |
| `/` | Search by name, genre, quality or source |
| `t` | Sleep timer |
| `n` | Nerd stats |
| `g` | Live log, below the stations |
| `c`, or drag with the mouse | Copy text |
| `l` | Light or dark |
| `o` | Choose the sound output |
| `r` | Fetch the stations again |
| `4` | Settings: sources of stations, sound output and options |
| `5` | About: your version and system, and where the log is |
| `Esc` | Back to the stations |

A red `x` marks a station that can't play. Either it didn't work when you tried it, or its server asks for a kind of encryption that Vamplifier doesn't support yet. That waits for Blood. Select a station to see why, above the keys.

### Copy text

Hold the left mouse button and drag over what you want. When you let go, it's on your clipboard. A selection stays inside one panel, such as the nerd stats. `c` copies all of About, the nerd stats and the live log, whichever are open.

Over SSH, or on Linux without `wl-copy` or `xclip`, Vamplifier asks your terminal to do it. Most can, but some want you to allow it first. In tmux, that is `set -g set-clipboard on`.

### Nerd stats

Press `n` to see the download, what FLAC saves, the connection and its encryption, what your output supports, and how much memory and processor Vamplifier uses.

![The nerd stats next to the list of stations, with graphs for the download speed, what FLAC saves, memory and processor](docs/images/nerd-stats.svg)

## Sound

- **Sample rate:** Vamplifier asks your sound output to run at the station's own rate, and tells you when the system resamples instead, and why.
- **Output:** Vamplifier plays on the system's output, or on the one you choose with `o`. If that one is unplugged, it goes back to the system's.
- **PipeWire:** it uses 48 kHz for everything unless you allow more. Put this in `~/.config/pipewire/pipewire.conf.d/rates.conf` and log in again:

  ```
  context.properties = {
      default.clock.allowed-rates = [ 44100 48000 88200 96000 176400 192000 ]
  }
  ```

- **Volume:** at 100%, Vamplifier doesn't change a single bit. Below that, it does its own calculation at 24 bits.

## Your data

Nothing leaves your computer except these requests:

- to BitDial, and to the playlists you add
- to the stations you play
- once a week, or when you refresh, to all listed stations, but without asking for sound: to see their genre, and whether Vamplifier can reach them. Servers that don't answer are asked again at the next start. You can turn this off in Settings.

| | Linux | macOS |
|---|---|---|
| Settings | `~/.config/vamplifier` | `~/Library/Application Support/Vamplifier` |
| Favourites, history, your stations | `~/.local/share/vamplifier` | `~/Library/Application Support/Vamplifier` |
| The last playlists, genres, and which servers can be reached | `~/.cache/vamplifier` | `~/Library/Caches/Vamplifier` |
| The log | `~/.local/state/vamplifier` | `~/Library/Logs/Vamplifier` |

## Security

> [!WARNING]
> Vamplifier uses Blood's own encryption for `https` addresses. Its makers call it [early pre-alpha and unaudited](https://github.com/anomalyco/blood/blob/v0.0.25/pkg/http/tls/README.md), and say not to use it in production.

So don't count on it to hide what you listen to, and don't add addresses with a password that matters to you. Vamplifier itself never asks for one.

If you find a security problem, please [report it privately](https://github.com/jackspiering/vamplifier/security/advisories/new).

## When something goes wrong

Vamplifier writes problems with stations, sound outputs and files to `vamplifier.log`. It has at most 2 MB of them, and no track titles. To see what happens as it happens, press `g`, and `c` to copy that. [Open an issue](https://github.com/jackspiering/vamplifier/issues/new/choose) and paste the last part.

## What's next

1. The terminal player on Windows
2. A web app in a Docker image, to listen in your browser at home
3. A desktop app, planned for macOS first, and Windows and Linux later

The [design](docs/design.md) explains the choices behind Vamplifier.

## Build it yourself

Install [Blood](https://github.com/anomalyco/blood) 0.0.25, then:

```sh
blood pkg fetch
blood test
blood build vamplifier.main --release -o vamplifier
ln -s vamplifier vamp
```

On Linux, `test/linux-sound.sh ./vamp 96000 24 10` checks that every sample survives the trip through PipeWire. It needs PipeWire and WirePlumber, but leaves your own sound alone.

## Licence

[MIT](LICENSE). The downloads also contain parts of Blood and its libraries, whose licences are in the folder `licences`.
