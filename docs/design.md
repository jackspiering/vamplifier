# Vamplifier design

Agreed on 28 December 2026, and extended since. On 29 December 2026 the web app and Windows were dropped, and the order below changed. The player is in [`src/`](../src/). The experiments that came before it are gone, but the results below refer to them. Their code is in the history, at commit `5c86d5a`.

## Purpose

A hi-fi internet radio player. It plays lossless FLAC only. The main source is the M3U playlists on [BitDial.nl](https://bitdial.nl/).

## Order

Vamplifier is three things: commands (CLI), a player in the terminal (TUI) and a desktop app. The first two are one program, `vamp`.

1. **Commands and terminal player** for macOS and Linux, up to [version 1.0](#what-10-means)
2. **[Desktop app](#desktop-app)** for macOS and Linux, working towards a 1.0 of its own

There won't be a web app, a Docker image or a version for Windows.

The commands, the terminal player and the desktop app share one playback core. The core fetches playlists, connects to stations, unpacks and decodes FLAC and reads track info. It knows nothing about the interface or where the sound goes.

## Terminal player

### What 1.0 means

It adds no features, and comes out as soon as the checks on real devices pass. It means that what is there has been proven, and that you can count on it:

- **It works on real devices,** and not only on the virtual outputs of the tests. [Still to prove](#still-to-prove) lists what is missing, and [these checks](checks.md) are how to do it.
- **It has no known fault** that stops the music, changes the sound or loses what you saved.
- **Commands, their options and their exit codes** keep working until 2.0. What they print is for people, and may change. So may the keys and the look of the player.
- **Your settings, favourites, history, stations and playlists** can be read by every later version.
- **It doesn't wait for Blood.** Stations that need encryption that Vamplifier lacks still get a red `x` when you try them, and the warning about its encryption stays until Blood takes back its own.

### Included

- Browse BitDial's stations, search by name, genre, country, quality or source, or in one of these, sort by each column, and filter by quality and by country
- Several M3U playlists as sources, each of which can be turned off
- Add your own FLAC M3U or stream address. Anything that isn't FLAC gets a friendly refusal.
- Choose the sound output
- Nerd stats: numbers and graphs about the download, FLAC, the connection, the sound and Vamplifier itself
- A log of what goes wrong, a live view of it, and an issue template that asks for it
- Copying text, by dragging over it or with one key for a whole panel
- A light look, next to the dark one
- Play, pause, volume, track info and automatic reconnect
- Favourites and track history
- A sleep timer that fades out
- `vamplifier` as the command, with `vamp` as a shortcut

### Left out

- Media keys and the system's "now playing" controls
- A background service. Closing the program stops the music, so `vamp play <station>` keeps its terminal busy and there is no `vamp stop`.

### Sound

- Switch the audio device to the station's sample rate where possible, while other apps keep their sound.
- Show it when audio is being resampled. PipeWire allows only 48 kHz by default, so on Linux also explain the setting that fixes this. Never change it for the user.
- Vamplifier has its own volume. At 100% it leaves the samples untouched.
- Write the sound output in Blood, calling the system's audio directly. If that turns out not to work, bundle [miniaudio](https://miniaud.io/).

### Look

- Station list on top, and what's playing in a bar along the bottom, as in Spotify. Long names of stations and outputs then fit.
- The bar has three rows of three blocks. On the left are the station with its genre, and the track. A long track goes on in the third row, if possible after the artist. The button is in the middle. On the right is a small table: volume, quality and output. The bar never changes height, so the list doesn't jump.
- The line above the keys is for messages, which go away after 3 to 8 seconds. Without a message it has what you should know: the sleep timer, why the selected station can't play, and why the sound is resampled.
- The list has a title above each column. A mark before the name says what plays, what is a favourite and what can't play. The reason only shows for the selected station.
- A click on a title sorts by that column, a second one turns it around, and a third one brings back the order of the playlists, with your own stations first. The list then starts at the top, because that is what you sort for. What is unknown comes last both ways. Vamplifier doesn't remember the order after you quit, just like the filters.
- A search looks at every column. `c:`, `g:`, `q:` and `s:` in front of a word keep it in one. Two letters are the code of a country, and more are the start of a word in its name, so `c:us` doesn't find Russia. `s:` is the station's name, because people look for that more often than for a source, which is `source:`.
- Tabs for stations, favourites, history, settings and about, with the number of their key in front. Escape goes back to the stations. The nerd stats take the right side, or the list's place on a narrow terminal. They hide while you type a search, because the key that closes them is a letter then.
- <kbd>q</kbd> asks whether you are sure, and a second <kbd>q</kbd> quits. Ctrl-C quits at once.
- A country is its two-letter code. Some terminals show flags as two letters anyway, or give them the wrong width.
- The nerd stats use whole words and give every number its unit. One bar in a graph stands for two seconds, and its colour for the value: purple is low, red is in between and yellow is high.
- The live log takes the lower half of the list's place, so you can choose a station and see what happens.
- The mouse selects text inside one panel, because a terminal's own selection goes straight through all of them. What you copy is what you saw when you started, even when the numbers change meanwhile. A click counts when the button goes up, so that you can drag over a station too.
- Copying uses the system's own tool. Over SSH, or without one, it asks the terminal, but not every terminal wants to.
- 120 frames per second while something moves, and one per second when nothing does. The wave gets new levels 20 times per second and glides between them. On the Linux test machine, that took about 5% of one core with the stats open.
- The volume in drops of blood
- Plain labels, with the blood theme in status messages, empty screens and errors:

| Moment | Text |
|---|---|
| Connecting | Finding a vein... |
| Buffering | Clotting... |
| Connection lost | Flatlined. Reviving... |
| Sleep timer | Bleeding out in 30 min |
| No favourites | Your blood bank is empty |

- A sound wave above the bar that follows the music: thin red bars with their reflection, and the low tones in the middle. It is a flat line when nothing plays. One key turns it off.
- Two surprises: one behind a search, and one in the About tab. The coffin is below the facts, or beside them when the terminal is too low. It opens a little further with each of three knocks, without a wait.

### Defaults

- Stations that didn't play when you tried them stay in the list and say why when selected, until you quit. Vamplifier doesn't ask stations anything beforehand. Until 0.13 it did so once a week, to see their genre and whether they need encryption that Blood lacks.
- Plain HTTP stations are allowed.
- Stations may be on the local network if you add them yourself, or if their playlist is there too. A playlist from the internet can't name any, because its author isn't you.
- Genres and countries come from the playlist only, and not from the stations. When no station has one, the column isn't there. [Below](#genre-and-country-in-a-playlist) is how a playlist says them.
- Some stations leave out the artist, mostly when the title already has a dash in it, such as "Heart - 2023 Remaster". Vamplifier shows what they send. Looking the artist up elsewhere would tell others what you listen to.
- On macOS, an output that doesn't support the station's rate goes to the closest one that costs the least, such as 96 kHz for 192 kHz. On Linux, PipeWire decides.
- The log never has track titles, passwords in addresses, or what follows a "?" in them.
- If a source can't be reached, use its last downloaded playlist.
- If the chosen output isn't there, play on the system's output.
- On start, the last station is selected but doesn't start playing.
- Favourites, history and settings stay on the computer, in the standard folders for each system. Other people who use the computer can't open those folders. History keeps the last 1,000 tracks.
- The playlists you add have a file of their own, and every change starts from what is in it at that moment. Two Vamplifiers that are open then don't undo each other's changes, and later that goes for the desktop app too. Until 0.13 they were among the settings, which the player overwrites when it quits. They move before that happens for the first time.

### Genre and country in a playlist

BitDial puts them after the name, [since 29 December 2026](https://github.com/crypt0rr/BitDial.nl/pull/297). Other players only show that part of a playlist:

```
#EXTINF:-1,Crypt FM [Romania | Rock/Pop | FLAC 24-bit / 48 kHz]
```

- An unknown country or genre is left out. With only one of them, it is the country if it is the name of one.
- The country is its full English name. `src/radio/countries.blood` has the code for each. A name that isn't in there counts as unknown, and then the genre still shows.
- Version 0.13 and older show the right name and quality, but no country.

For your own playlists, details in front of the name work too, as in playlists for television. These go first when both are there:

```
#EXTINF:-1 tvg-country="RO" group-title="Rock;Pop",Crypt FM [FLAC 24-bit / 48 kHz]
```

- `country` and `genre` work as well.
- Here the country is its two-letter code. Anything else counts as unknown.
- Several genres have a semicolon between them. Vamplifier can read commas there too, but version 0.13 and other players, such as VLC, start the name at the first comma.

## Desktop app

The same stations and the same sound, in a window, for macOS and Linux at the same time. Nothing of it is built before the terminal player's 1.0 is out.

### Program

- **A program of its own,** next to `vamp` in this repository. A window needs graphics libraries, and `vamp` has to stay small and keep working on an old laptop, on a Raspberry Pi and over SSH.
- **A version number of its own,** which starts at 0.1. One number starts a release now, so the release workflow [has to learn about the second one](#from-code-to-homebrew).
- **Shared with `vamp`:** the playback core, the sound outputs, and the files with favourites, history, your own stations and playlists. The code for those files is now in `src/app/`, together with the terminal's screen, and has to move out of there first.
- **Not shared:** the settings. Each has its own volume, look and output.
- **Both can be open,** and then both can play, just like two terminals.
- **Made with `ui`,** Blood's own package for windows. If that isn't good enough, the [usual rule](#project) counts: report it and wait.

It starts with an experiment, as the sound did: a window that lists the stations and plays one, on a real Mac and on a real Linux desktop. That has to show how large the download is, how much memory and processor it takes, which libraries have to come along, and on which Linux systems it runs. We aim for current desktops on x86-64 and ARM. A Raspberry Pi 4 isn't promised.

### What it does

- **Its 1.0 does everything that the terminal player does.** The 0.x versions get there step by step.
- **The layout is the terminal's:** tabs on top, the list below them, and the bar with what's playing along the bottom.
- **Media keys and the system's "now playing" controls** come before its 1.0. Blood has nothing for them, so Vamplifier calls macOS and Linux directly, as it does for the sound.
- **Keys:** the same as in the terminal, and the system's own, such as Cmd-Q and Cmd-F on macOS and Ctrl-Q and Ctrl-F on Linux.
- **It starts dark,** with the light look one key away. Once Blood can see which look the system has, following that becomes the default.
- **Closing the window stops the music,** as in the terminal.

### Installing it

- **The package is `vamplifier-desktop`,** in the same Homebrew tap. It doesn't need `vamp`. The app itself is called Vamplifier, and the [icons](logos.md#desktop-app) are ready.
- **Everyone can try the 0.x versions.** The README and the app say that they are early.
- **On macOS, only with Homebrew.** macOS refuses to open an app from a browser unless Apple has checked it, and that takes a paid membership of the [Apple Developer Program](https://developer.apple.com/developer-id/). We don't do that. It has to be a formula, like `vamp`, because Homebrew's casks for apps get the same refusal. A formula can't put an app in Applications, so Homebrew shows one line to paste that does.
- **On Linux,** also as a download, like `vamp`.

### From code to Homebrew

Agreed on 1 January 2027. The desktop app joins what is there: the same repository, the same checks, the same release workflow and the same tap. In a repository of its own, it would need a copy of the playback core. What is dashed here is new:

```mermaid
flowchart TB
    subgraph repo["Repository"]
        core["Shared core"]
        vamp["vamp"]
        app["Desktop app"]
        core --> vamp
        core --> app
    end
    subgraph checks["Checks"]
        vampchecks["Jobs for vamp"]
        appchecks["Jobs for the desktop app"]
    end
    subgraph release["Releases"]
        vamprelease["v1.0.0<br>GitHub's latest"]
        apprelease["desktop-v0.1.0<br>never the latest"]
    end
    subgraph tap["Homebrew tap"]
        vampformula["vamplifier"]
        appformula["vamplifier-desktop"]
    end
    vamp --> vampchecks --> vamprelease --> vampformula
    app --> appchecks --> apprelease --> appformula
    classDef new stroke-dasharray: 5 4
    class app,appchecks,apprelease,appformula new
```

- **Repository:** a Blood workspace with three packages: the shared core, `vamp` and the desktop app. Only the desktop app depends on `ui`.
- **Checks:** the desktop app's jobs go in `checks.yml`, under "All checks". Only that one is required to merge, so jobs in another workflow couldn't stop a bad merge. A change to the core tests both programs.
- **Releases:** the desktop app has its own changelog, pre-release and approval. Its tags look like `desktop-v0.1.0`.
- **Homebrew:** a second formula in the tap, written with the same key.

The release scripts expect one program. Before the first desktop release:

- **It must never become GitHub's "latest".** The README's commands and the Release and Weekly workflows download `vamp` from there.
- **`state.sh` and `promote.sh` have to compare versions of the same program only.** Now they would refuse `desktop-v0.1.0`, as older than `v0.17.1`.
- **`publish.sh` has to know which files belong to which program.** It takes every `vamplifier-*.tar.gz`, and expects three.
- **`version.sh`, `notes.sh` and `formula.sh` have to know which program they are for.**

### Steps

1. **Version 1.0 of the terminal player.** What is missing is under [Still to prove](#still-to-prove).
2. **The experiment** with [one window](#program), before anything else changes. If `ui` isn't good enough, the next steps wait for Blood.
3. **Splitting off the core,** with `vamp` working as before. The version of Blood then moves to `workspace.blood`, and the scripts and workflows that read it from `package.blood` have to follow.
4. **Version 0.1 of the desktop app,** with its checks, its releases and its formula.

### What we know about `ui`

Checked on 29 December 2026, with Blood 0.0.26:

- **On Linux** it needs a Vulkan driver and the library `wgpu-native`. Its example builds on this Linux server, from a project of its own. No window opened, because the server doesn't have the libraries for one.
- **On macOS** nobody has tried it for Vamplifier yet.
- **It can't yet** follow the system's light or dark look ([#2553](https://github.com/anomalyco/blood/issues/2553), [#4315](https://github.com/anomalyco/blood/issues/4315)) or put an icon in the menu bar or tray ([#169](https://github.com/anomalyco/blood/issues/169)).
- **On Linux it also can't** send notifications ([#171](https://github.com/anomalyco/blood/issues/171)), work with a screen reader, or type languages such as Chinese and Japanese under Wayland.

## Project

- **Licence:** MIT.
- **Platforms:** macOS 15 or newer on Apple Silicon, and Linux with glibc 2.34 or newer on x86-64 and ARM. Nothing else. Blood by default makes Linux programs for recent processors and glibc 2.36, so `release/build.sh` turns that off. A Raspberry Pi 4 and an old laptop then work too.
- **Encryption:** Amazon's AWS-LC, through Blood's package `tls.awslc`. That is [temporary](#encryption). The package is unaudited, and the README and every release say so.
- **Blood version:** pinned, and updated only on purpose.
- **When Blood can't do something:** report it to the Blood project and wait. The exceptions are the sound output, the [encryption](#encryption) for now, and later the media keys.

### Encryption

**AWS-LC is a temporary solution, to make more stations work.** As soon as Blood can do this by itself, Vamplifier goes back to Blood's own TLS, in the first version after that.

- **Why:** some stations only accept P-384 for their key exchange. Blood's own TLS, `tls.Unaudited`, only offers X25519 and P-256. `tls.awslc` offers all three.
- **What it costs:** C code in a program that has none otherwise, a download that is larger, and one more licence. It also doesn't renew the keys of a very long connection by itself.
- **What Blood still lacks:** in 0.0.28 its own TLS knows P-384 already, but `tls.Tls.open_client` has no way to ask for it. [#245](https://github.com/anomalyco/blood/issues/245) is about that.
- **What stays impossible:** servers without TLS 1.3, see [#177](https://github.com/anomalyco/blood/issues/177). `tls.awslc` doesn't do those either.

Every day, the Daily workflow builds Vamplifier with the newest Blood's own TLS and tries a server that only takes P-384. It opens an issue as soon as that works. Blood leaves P-384 out on purpose unless a program asks for it, so the workflow also opens one when Blood seems to allow asking, or when it can't try that version. To go back:

1. Provide `tls.Unaudited`, or what Blood has by then, instead of `tls.awslc.Sys` and `tls.awslc.Live` in `src/main.blood`.
2. Build it, and run `test/encryption.sh` on it. If that passes, Blood can do it.
3. Remove `tls.awslc` from `package.blood`, `release/licences/aws-lc` and its line in `release/build.sh`.
4. Remove `.github/workflows/daily.yml` and `test/own-encryption.sh`.
5. Change the warnings in the README and in `release/notes.sh`, and this section.

## Releases

Raising the version number on `main` starts a release. The number is in `package.blood` and `src/app/words.blood`, and `CHANGELOG.md` needs a section for it.

1. **Checks:** every pull request, and every commit on `main`, is built and tested on macOS and on both kinds of Linux. A test station plays noise, and the samples that come out of the system have to be the same. Every build has to agree on P-384 with a server that takes nothing else. The Linux build also plays on an emulated old processor and starts on old systems, and Homebrew installs all of them. The full player may use at most 25% of one processor core and 25 MB of memory on Linux, and 40% and 50 MB on macOS. That is well above what it needs, because GitHub's computers vary. A change to only `assets/`, `docs/` or `README.md` skips all this, except when there is a version to release.
2. **Pre-release:** GitHub publishes exactly those files, with checksums. From then on nobody can change them, and the version number can't be used again.
3. **Install from the internet,** with and without Homebrew, on every system.
4. **Approval:** the run waits until the author has tried it and presses *Approve*. The run's page has the command to try it.
5. **Release:** the pre-release becomes the latest version, and the [tap](https://github.com/jackspiering/homebrew-tap) gets the new formula. Nothing is built again. A Linux computer then installs it like everyone else. On a Mac, the weekly run does that.

When something goes wrong:

- **Nothing starts after a merge:** GitHub skips a commit if its message says "skip ci" between square brackets, and a merge can contain the messages of all its commits. Choose *Run workflow* on the Release workflow's page. It continues where the version is, and does nothing if that version is already out.
- **GitHub has no Mac:** it gives up after about 15 minutes, and the release stops. The Retry workflow then goes on from there, up to ten tries in total. After that, choose *Re-run failed jobs*. To stop it earlier, cancel the run.
- **Before the pre-release exists:** fix it on `main`, or choose *Re-run failed jobs* if it was only GitHub or the network.
- **After that:** reject it, and fix it in a new version. A pre-release that nobody approves does no harm.
- **After the release:** raise the version number for a fix. If that takes long, put the previous formula back in the tap, for people who don't have Vamplifier yet. That doesn't help those who upgraded already. They need the new version.

Only the last step can write to the tap, with a key that works for nothing else and that GitHub only gives out after the approval.

Once a week, a workflow plays some real stations with the latest version, plays a test station for an hour to see whether the memory grows, and tries the newest Blood. It opens an issue when that fails, but only one for each version of Blood.

## What we know about the stations

Checked on 28 December 2026, when BitDial's playlist had 70 stations. A day later it had 131.

- 67 send FLAC in an Ogg container and 2 (Rondo Classic) send plain FLAC. Munich Vinyl Radio doesn't list a container.
- 59 run at 44.1 or 48 kHz, 4 at 96 kHz and 7 at 192 kHz. Half are 16-bit and half are 24-bit.
- 21 use plain HTTP, and 6 redirect to another address.
- At least 22 sent an artist or title in the first seconds. 17 did so inside the FLAC stream and 5 through ICY metadata, an older method where the player has to ask for titles. For the others, track history may stay empty.

### Streaming experiment

`spike/` streams a station with Blood 0.0.25, unpacks it and decodes it. Run from this Linux server:

| Result | Stations |
|---|---|
| Streamed and decoded without a bad frame | 61 |
| Blocked by the test network's DNS filter, but fine through their real address (City Radio, GGRN, Maxxima) | 3 |
| Refused by Blood: the server requires P-384 or P-521 for its TLS key exchange, and Blood only offers X25519 and P-256, see [#245](https://github.com/anomalyco/blood/issues/245) (three ISEKOI stations, Munich Vinyl Radio, Rlocale) | 5 |
| Refused by Blood: the server doesn't support TLS 1.3, see [#177](https://github.com/anomalyco/blood/issues/177) (Radio X) | 1 |

Maxxima was only checked with `curl` and `openssl`, which showed that it accepts a key exchange Blood supports. Munich Vinyl Radio also returns 401 here, probably because it is limited to Germany.

- **Longer run:** 6 of 8 stations played for the full four minutes without a bad frame, through five track changes. SECTOR 90s and Radio Club 80 Retro were cut off within a minute.
- **Speed:** decoding ran at least 560 times faster than real time, including 24-bit / 192 kHz.
- **Start:** the first audio was ready about 0.3 seconds after connecting, and always within 0.9 seconds.
- **Dropped connections:** several SECTOR streams and one Radio Club 80 stream were cut off after audio arrived slower than real time, while many stations were being tested at once. Tested again with only those two running, SECTOR 90s and Radio Club 80 Retro both kept up for 90 seconds. The player now keeps up to 20 seconds of sound in reserve, and reconnects by itself.
- **Blocked names:** Blood refuses to connect if any of a name's addresses is private, even when another one works. That is what stopped GGRN.

### Linux sound experiment

`spike/sound.blood` plays a station through PipeWire with sound output written entirely in Blood. It uses the PulseAudio protocol, which PipeWire also speaks. `spike/test-linux-sound.sh` plays a station into a virtual output, records what comes out and compares it with the decoded samples. Run with PipeWire 1.4 on this Linux server, which has no speakers:

| Station's audio | PipeWire's allowed rates | Samples that came out unchanged |
|---|---|---|
| 24-bit / 48 kHz | default (48 kHz only) | 100% |
| 16-bit / 44.1 kHz | default (48 kHz only) | 0%, because it was resampled |
| 16-bit / 44.1 kHz | all common rates | 100% |
| 24-bit / 96 kHz | all common rates | 100% |
| 24-bit / 192 kHz | all common rates | 100% |

- **Test length:** each run compared 12 to 15 seconds at 100% volume.
- **The setting users need:** put this in `~/.config/pipewire/pipewire.conf.d/rates.conf` and restart PipeWire. Whether a sound card then really runs at these rates also depends on the card.

  ```
  context.properties = { default.clock.allowed-rates = [ 44100 48000 88200 96000 176400 192000 ] }
  ```

- **Other apps:** with that setting, Vamplifier switched PipeWire to 44.1 kHz by itself. When another app was already playing at 48 kHz, PipeWire stayed at 48 kHz and resampled Vamplifier.
- **Start buffer:** without one, playback had gaps. Collecting 2 seconds of audio before playing removed them in these runs. Playback then started 1 to 2.6 seconds after connecting.
- **Slow stations:** EBSsystems sent about 80 KB per second during this test, against 270 KB in the four-minute run earlier that day, which is what its audio needs. No start buffer can hide that, so the player now says that the station is too slow.
- **Showing resampling:** through the PulseAudio protocol, PipeWire always reported 48 kHz for the virtual output, even while it ran at another rate. PipeWire's own `pw-top` did show the real rate. Whether a real sound card is reported correctly still has to be checked.

### macOS sound experiment

`spike/mac_sound.blood` plays a station on a Mac's default output, also written entirely in Blood. It calls Apple's Audio Queue Services and links no C code of its own. A GitHub workflow built it, played stations into a virtual output ([BlackHole](https://github.com/ExistentialAudio/BlackHole)), recorded what came out and compared it with the decoded samples. Run on GitHub's macOS 15 machine:

| Station's audio | Output's rate before | Samples that came out unchanged |
|---|---|---|
| 16-bit / 44.1 kHz | 48 kHz | 100% in both runs |
| 24-bit / 48 kHz | 44.1 kHz | 100% in both runs |
| 24-bit / 96 kHz | 48 kHz | 99.6%, then 100% |
| 24-bit / 192 kHz | 48 kHz | 98.9%, then 100% |
| 16-bit / 44.1 kHz | 48 kHz, switching turned off | 0%, because it was resampled |

- **Test length:** each run compared 8 to 10 seconds at 100% volume.
- **Glitches:** the first run had five gaps of 11 to 30 ms at the two high rates. The second run, with the same player, had none. Later runs explained this. A busy Mac sometimes skips a program's turn to play or record about 10 ms of sound. macOS writes "skipping cycle due to overload" in its log then, and it also happened to Apple's own `afplay`. In the recording, that shows as a short silence, or as old sound that was still in a buffer, from exactly 1, 2 or 4 times 16,384 samples earlier. BlackHole's own buffer holds 65,536 samples, and none of Vamplifier's buffers has such a length. The sound after it is still in its place. So the test on macOS allows a little of that, but no sound that is changed, too late or too early, because that would be Vamplifier's fault. On Linux nothing may be missing.
- **Sample rate:** Vamplifier switched the output to the station's rate each time and put the old rate back afterwards. macOS reports the real rate, so showing resampling works.
- **Since then:** the player also puts the old rate back after Ctrl-C, which the test on macOS checks. It is also written to move along when the output changes while a station plays, for example when headphones are plugged in, but that [still has to be tried](#still-to-prove) on a real Mac.
- **Requirements:** macOS 15 or newer on Apple Silicon.
- **On a real Mac:** version 0.9.0 played stations at 44.1 and 96 kHz on the speakers of a MacBook Air with macOS 27.2.1. The speakers don't support 192 kHz, so macOS played that station at 48 kHz. With 0.11.0 they said that they support 44.1, 48, 88.2 and 96 kHz at 32 bits, and played a 96 kHz station without resampling.

## Still to prove

### For 1.0 of the terminal player

- [ ] Choosing another output on a real Mac, and plugging in headphones while a station plays. With virtual outputs, choosing one works.
- [ ] Playing for three minutes and through nine changes of format, on macOS
- [ ] Linux sound output on a real sound card, including whether PipeWire reports its sample rate correctly
- [ ] What a real Linux sound card says that it supports

### For the desktop app

- [ ] A window from Blood on a real Mac
- [ ] The same on a real Linux desktop, with Wayland and with X11
- [ ] Playing without gaps while the window moves, changes size or is hidden
- [ ] An app from a Homebrew formula that opens from Applications without a warning
- [ ] The app menu on Linux, after installing with Homebrew
- [ ] Media keys from Blood, on macOS and on Linux

### Proven

- [x] Sound output from Blood on macOS
- [x] macOS sound output on a real Mac's speakers
- [x] What a Mac's output says that it supports
- [x] Playing for three minutes and through nine changes of format, on Linux
- [x] Sound output from Blood on Linux, through PipeWire's PulseAudio socket
- [x] Unpacking a live Ogg stream, including track changes
- [x] Redirects and servers that reply with HTTP/1.0
- [x] Plain FLAC streams
- [x] Decoding 24-bit / 192 kHz in real time
- [x] Playlists in a file of their own, also for people who added some in 0.13
