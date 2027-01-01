<h1 align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/github/readme-banner-dark.png">
    <source media="(prefers-color-scheme: light)" srcset="assets/github/readme-banner-light.png">
    <img src="assets/github/readme-banner-light.png" width="800" alt="Vamplifier. Maximize your biterate.">
  </picture>
</h1>

<p align="center">
  <b>Hi-fi internet radio for your terminal. It only drinks FLAC.</b><br>
  More than a hundred lossless stations, and not a single bit changed on the way to your ears.
</p>

<p align="center">
  <a href="https://github.com/jackspiering/vamplifier/releases/latest"><img src="https://img.shields.io/github/v/release/jackspiering/vamplifier?label=release&color=DC1F3A&labelColor=140B10" alt="The latest release"></a>
  <a href="#install"><img src="https://img.shields.io/badge/for-macOS%20%7C%20Linux-DC1F3A?labelColor=140B10" alt="For macOS and Linux"></a>
  <a href="https://github.com/anomalyco/blood"><img src="https://img.shields.io/badge/written%20in-Blood-DC1F3A?labelColor=140B10" alt="Written in Blood"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-MIT-DC1F3A?labelColor=140B10" alt="MIT licence"></a>
</p>

<!-- GitHub can only download docs/video/vamplifier.mp4. From this address, a browser plays it. A new video needs the commit it is in here, because the CDN is hours behind on main. -->
<p align="center">
  <a href="https://cdn.jsdelivr.net/gh/jackspiering/vamplifier@a690eb1c46c44aaac4c4aa7a04d32b8a052e21d9/docs/video/vamplifier.mp4"><img src="docs/video/preview.webp" width="800" alt="A preview of the video: bats fly up around the Vamplifier logo, a bat presses Enter in the player and drinks from a blood bag with FLAC on it, and Dracula stands on the water without a reflection"></a><br>
  <a href="https://cdn.jsdelivr.net/gh/jackspiering/vamplifier@a690eb1c46c44aaac4c4aa7a04d32b8a052e21d9/docs/video/vamplifier.mp4"><b>▶ Watch the video</b></a>, 58 seconds, best with the sound on
</p>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="#use">Use</a> ·
  <a href="#sound">Sound</a> ·
  <a href="#your-data">Your data</a> ·
  <a href="#when-something-goes-wrong">Help</a> ·
  <a href="CHANGELOG.md">What changed</a>
</p>

## Try it

A vampire can't come in until you invite it:

```sh
brew install jackspiering/tap/vamplifier
vamp
```

Choose a station with the arrow keys, press <kbd>Enter</kbd>, and it finds a vein. You need [Homebrew](https://brew.sh/), on macOS or Linux. [More about installing](#install), also without Homebrew.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/player-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="docs/images/player-light.svg">
  <img src="docs/images/player-light.svg" alt="Vamplifier in a terminal: a list of stations with their quality, country and genre, a red sound wave, and a bar with the station, the track and the volume in drops of blood" width="100%">
</picture>

## Why let it in?

Most internet radio sucks the life out of your music: it throws part of the sound away to save data. Vamplifier only plays stations that don't.

<table>
  <tr>
    <td width="50%" valign="top"><b>Lossless, or nothing</b><br>More than a hundred FLAC stations from <a href="https://bitdial.nl/">BitDial.nl</a>, up to 24-bit / 192 kHz. You can add your own playlists and streams.</td>
    <td width="50%" valign="top"><b>Zero bits changed</b><br>At 100% volume, every sample reaches your system's sound output untouched. Every release has to prove that, on macOS and on Linux.</td>
  </tr>
  <tr>
    <td valign="top"><b>The right sample rate</b><br>Your sound output follows the station. When your system resamples instead, Vamplifier tells you, and why.</td>
    <td valign="top"><b>Nerd stats, for nerds</b><br>The download, what FLAC saves, the connection and its encryption, live. And a <a href="#live-log">log</a> of everything that happens.</td>
  </tr>
  <tr>
    <td valign="top"><b>No account, no tracking</b><br>It doesn't even leave a reflection. Here is <a href="#your-data">everything that goes over the network</a>.</td>
    <td valign="top"><b>Everything at hand</b><br>Favourites, search, sorting, a history of tracks and a sleep timer, with the keyboard or the mouse. Dark and light, with a wave that follows the music.</td>
  </tr>
</table>

**It's written in Blood.** Relax: [Blood](https://github.com/anomalyco/blood) is a new programming language, still in early alpha. That's also where the vampire comes from.

## Install

With [Homebrew](https://brew.sh/), on macOS and Linux:

```sh
brew install jackspiering/tap/vamplifier
```

That's all. Because you typed the full name, Homebrew adds the [tap](https://github.com/jackspiering/homebrew-tap) and trusts Vamplifier for you. Then `vamp` opens the player.

| | You need |
|---|---|
| **macOS** | A Mac with Apple Silicon, and macOS 15 or newer |
| **Linux** | x86-64 or ARM (64-bit), PipeWire with `pipewire-pulse`, and glibc 2.34 or newer. Debian 12, Ubuntu 22.04, Fedora 35 and everything after them have that glibc. |

### Trust the tap

You only need this if you add the tap first, or if you see this error:

```
Error: Refusing to load formula jackspiering/tap/vamplifier from untrusted tap jackspiering/tap.
```

<details>
<summary><b>Show the three steps</b></summary>

<br>

A tap is a list of software that isn't Homebrew's own. Installing from one runs code from that tap on your computer, so Homebrew 6 and newer ignore a tap until you say that you trust it.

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

</details>

### Without Homebrew

Download it, check it, and open it from the folder `vamplifier` that this makes.

<details>
<summary><b>Show the steps</b></summary>

<br>

1. Download it and the list of checksums, in the folder where you want to keep it.

   On macOS:

   ```sh
   file=vamplifier-macos-arm64.tar.gz
   ```

   On Linux:

   ```sh
   file=vamplifier-linux-$(uname -m).tar.gz
   ```

   On both:

   ```sh
   curl -fLO "https://github.com/jackspiering/vamplifier/releases/latest/download/$file"
   curl -fLO https://github.com/jackspiering/vamplifier/releases/latest/download/SHA256SUMS
   ```

2. Check the download. It should say `OK`. If it doesn't, stop and delete the file.

   On macOS:

   ```sh
   grep "$file" SHA256SUMS | shasum -a 256 -c -
   ```

   On Linux:

   ```sh
   grep "$file" SHA256SUMS | sha256sum -c -
   ```

3. Unpack it and open the player:

   ```sh
   tar -xzf "$file"
   ./vamplifier/vamp
   ```

4. To open it with just `vamp` from any folder, make a link to it. Run this in the same folder as step 1. The link stops working when you move the `vamplifier` folder.

   ```sh
   sudo mkdir -p /usr/local/bin
   sudo ln -sf "$PWD/vamplifier/vamp" /usr/local/bin/vamp
   ```

To update, do steps 1 to 3 again in the same place. To remove it, delete the folder and the link.

On macOS, use these commands and not your browser. Vamplifier isn't signed by Apple, so macOS refuses to open it when it comes from a browser.

</details>

### Update or remove

```sh
brew update
brew upgrade vamplifier
```

<details>
<summary><b>Show how to remove it, and why an update can be skipped</b></summary>

<br>

A plain `brew upgrade` updates everything at once, but skips Vamplifier without telling you if you don't trust it. If `brew trust` lists neither Vamplifier nor `jackspiering/tap`, do step 2 of [Trust the tap](#trust-the-tap).

To remove Vamplifier and the tap:

```sh
brew uninstall vamplifier
brew untap jackspiering/tap
```

That also takes back your trust in Vamplifier. If you trusted the whole tap, run `brew untrust jackspiering/tap` too. Your favourites and settings stay, in [these folders](#your-data).

</details>

## Use

Type `vamp` to open the player, choose a station with the arrow keys and press <kbd>Enter</kbd>.

| Key | What it does |
|---|---|
| <kbd>Enter</kbd>, or a click | Play a station |
| <kbd>Space</kbd>, or a click on the button | Pause, and play again. In Settings, <kbd>Space</kbd> changes an option. |
| <kbd>+</kbd> <kbd>-</kbd> | Volume |
| <kbd>/</kbd> | [Search](#search-and-sort) by name, genre, country, quality or source |
| <kbd>s</kbd>, or a click on the title of a column | [Sort](#search-and-sort) |
| <kbd>f</kbd> | Add a station to your favourites, or remove it |
| <kbd>n</kbd> | Nerd stats |
| <kbd>?</kbd> | All keys |
| <kbd>q</kbd> | Quit. It asks if you are sure, and a second <kbd>q</kbd> says yes. |

<details>
<summary><b>Show the other keys</b></summary>

<br>

| Key | What it does |
|---|---|
| <kbd>h</kbd> | Show only 24-bit, only above 48 kHz, or all |
| <kbd>w</kbd> | Show only the stations from one country, or all |
| <kbd>a</kbd> | Add a stream or a playlist |
| <kbd>d</kbd> | Remove a station you added, or a source in Settings. In the history, it removes all tracks, after asking if you are sure. |
| <kbd>t</kbd> | Sleep timer: 15, 30 or 60 minutes, or off |
| <kbd>o</kbd> | Choose the sound output |
| <kbd>r</kbd> | Fetch the stations again |
| <kbd>g</kbd> | Live log, below the stations |
| <kbd>c</kbd>, or drag with the mouse | Copy text |
| <kbd>l</kbd> | Light or dark |
| <kbd>b</kbd> | Sound wave on or off |
| <kbd>Tab</kbd>, or <kbd>1</kbd> to <kbd>5</kbd> | Stations, favourites, history, settings and about |
| <kbd>Esc</kbd> | Back to the stations |

</details>

The genre and the country, such as `NL`, come from the playlist. Without them, there is no column for it.

A red `x` marks a station that didn't play when you tried it. Select it to see why, above the keys. Some servers ask for a kind of encryption that Vamplifier doesn't support yet. That waits for Blood.

The wave moves at 120 frames per second, and at 30 while you use another window. In Settings you can choose 60 or 30, which is less work for your computer. Inside tmux, Vamplifier only knows that you use another window with `set -g focus-events on` in `~/.tmux.conf`.

### Search and sort

Press <kbd>/</kbd> and type. Without anything in front, a word can be in any column. With a letter and a colon, it has to be in that one:

| Type | To find |
|---|---|
| `jazz` | Everything with jazz in the name or the genre |
| `russia` or `ru` | Stations from Russia, and those with this in their name or genre |
| `c:ru` or `c:russia` | Only stations from Russia |
| `g:rock` | Only the genre |
| `q:24` or `q:96khz` | Only the quality |
| `s:paradise` | Only the name of the station |
| `c:ru q:24 sector` | All of these together |

`country:`, `genre:`, `quality:` and `station:` work too, and `source:` looks at the playlist that a station comes from. Capitals and accents make no difference. The history only knows `s:`.

Click the title of a column to sort by it. Another click turns the order around, and a third one brings back the order of the playlists. With the keyboard, <kbd>s</kbd> goes to the next column and <kbd>Shift</kbd>-<kbd>S</kbd> turns it around. Stations without a country, genre or quality come last.

### Nerd stats

Press <kbd>n</kbd> to see the download, what FLAC saves, the connection and its encryption, what your output supports, and how much memory and processor Vamplifier uses.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/nerd-stats-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="docs/images/nerd-stats-light.svg">
  <img src="docs/images/nerd-stats-light.svg" alt="The nerd stats next to the list of stations, with graphs for the download speed, what FLAC saves, memory and processor" width="100%">
</picture>

### Live log

Press <kbd>g</kbd> to see what happens as it happens: which server a station uses, what it sends, and why another one won't play.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/live-log-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="docs/images/live-log-light.svg">
  <img src="docs/images/live-log-light.svg" alt="The live log below the list of stations: Radio Calico plays, and Radio X needs a kind of encryption that Vamplifier doesn't support yet" width="100%">
</picture>

### Copy text

Hold the left mouse button and drag over what you want. When you let go, it's on your clipboard. A selection stays inside one panel, such as the nerd stats. <kbd>c</kbd> copies all of About, the nerd stats and the live log, whichever are open.

Over SSH, or on Linux without `wl-copy` or `xclip`, Vamplifier asks your terminal to do it. Most can, but some want you to allow it first. In tmux, that is `set -g set-clipboard on`.

### Commands

You can also use Vamplifier without opening the player:

```sh
vamp list                        # list all stations
vamp list paradise               # only those with this word in their name
vamp list 24-bit 192             # or in their genre, country, quality or source
vamp list c:nl g:pop             # only Dutch stations with pop
vamp play "sector 90s"           # play one station until you press Ctrl-C
vamp play "naim jazz" --volume 60 --sleep 30
vamp add https://example.org/my-stream.flac
vamp add my-stations.m3u
vamp remove "my station"         # remove a station you added
vamp history                     # the tracks you heard
vamp help
```

`vamp` is short for `vamplifier`. With Homebrew, both work.

## Sound

- **Volume:** at 100%, Vamplifier doesn't change a single bit. Below that, it does its own calculation at 24 bits.
- **Output:** Vamplifier plays on the system's output, or on the one you choose with <kbd>o</kbd>. If that one is unplugged, it goes back to the system's.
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

- to BitDial, and to the playlists you add, each time you open the player and with `vamp list` and `vamp play`
- to the stations you play

As with every website, these servers see your IP address. Some stations use plain `http`. Others on your network, and your provider, can then see which station you play and change what it sends. The nerd stats show whether a connection is encrypted.

Vamplifier keeps its files here:

| | Linux | macOS |
|---|---|---|
| Settings | `~/.config/vamplifier` | `~/Library/Application Support/Vamplifier` |
| Favourites, history, your stations and playlists | `~/.local/share/vamplifier` | `~/Library/Application Support/Vamplifier` |
| The last playlists | `~/.cache/vamplifier` | `~/Library/Caches/Vamplifier` |
| The log | `~/.local/state/vamplifier` | `~/Library/Logs/Vamplifier` |

## Security

> [!WARNING]
> For `https` addresses, Vamplifier uses Amazon's encryption library, AWS-LC, through a package of Blood. Blood's makers call that package [unaudited](https://github.com/anomalyco/blood/releases/tag/v0.0.28), and say not to use it in production.

So don't count on it to hide what you listen to, and don't add addresses with a key or password that matters to you. Vamplifier stores them as you typed them. It can't use addresses with a user name in them, such as `https://me:password@example.org`, and never asks for a password itself.

AWS-LC is temporary. Some stations need a kind of encryption that Blood's own library can't offer yet. As soon as it can, Vamplifier goes back to that.

If you find a security problem, please [report it privately](https://github.com/jackspiering/vamplifier/security/advisories/new). Only the latest version gets fixes.

## When something goes wrong

- **Homebrew refuses to load the formula:** [trust the tap](#trust-the-tap).
- **macOS refuses to open Vamplifier:** you downloaded it with a browser. Delete it, and [use the commands](#without-homebrew) instead.
- **The sound is resampled on Linux:** [allow more sample rates](#allow-more-sample-rates-on-linux).
- **A station won't play:** select it to see why, above the keys.

For anything else, look in the log. Vamplifier writes problems with stations, sound outputs and files to `vamplifier.log`, in [this folder](#your-data). It has at most 2 MB of them, and no track titles. In the player, <kbd>g</kbd> shows the end of it, and <kbd>c</kbd> copies that. Then [open an issue](https://github.com/jackspiering/vamplifier/issues/new/choose) and paste the last part.

Issues are public, so read that part first. It names the stations you played, your sound outputs, and the servers of your own streams and playlists.

## What's next

1. Version 1.0 of the terminal player and its commands, on macOS and Linux
2. A desktop app for macOS and Linux

The [design](docs/design.md) explains the choices behind Vamplifier.

Do you like it? A star helps others to find it. And if you miss something, [tell me](https://github.com/jackspiering/vamplifier/issues/new/choose).

## Build it yourself

You need `git` and `curl`. On Linux you also need Clang 16 or newer, with `lld`. On Debian 13 and Ubuntu 24.04, this installs all of them:

```sh
sudo apt install git curl clang lld
```

Then run this. The third line downloads the right version of [Blood](https://github.com/anomalyco/blood) to `~/.blood`, and checks it:

```sh
git clone https://github.com/jackspiering/vamplifier.git
cd vamplifier
PATH="$(release/install-blood.sh):$PATH"
blood pkg fetch
blood test
blood build vamplifier.main --release -o vamplifier
ln -s vamplifier vamp
```

On Linux, `test/linux-sound.sh ./vamp 96000 24 10` checks that every sample survives the trip through PipeWire. It needs `pipewire`, `wireplumber`, `pipewire-pulse`, `pulseaudio-utils` and `python3`, but leaves your own sound alone.

Pull requests are welcome. For anything larger than a small fix, please [open an issue](https://github.com/jackspiering/vamplifier/issues/new/choose) first.

The logos and icons are in [`assets/`](assets/), and the [logo guide](docs/logos.md) says which one goes where. On Linux, `docs/images/screenshots.sh ./vamp` makes the pictures on this page again.

## Licence

[MIT](LICENSE). The downloads also contain parts of Blood and its libraries, whose licences are in the folder `licences`.
