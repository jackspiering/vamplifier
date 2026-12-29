# Vamplifier design

Agreed on 28 December 2026, and extended since. The player is in [`src/`](../src/). The experiments that came before it are gone, but the results below refer to them. Their code is in the history, at commit `5c86d5a`.

## Purpose

A hi-fi internet radio player. It plays lossless FLAC only. The main source is the M3U playlists on [BitDial.nl](https://bitdial.nl/).

## Order

1. **Terminal player** for macOS and Linux: one program with a full-screen player and simple commands
2. **The same for Windows,** if its sound can be tested. Blood calls its support for Windows experimental.
3. **Web app** in a Docker image: listening in a browser
4. **Desktop app:** a native window. For macOS first, and for Windows and Linux later, when Blood is more mature there.

All of them share one playback core. The core fetches playlists, connects to stations, unpacks and decodes FLAC and reads track info. It knows nothing about the interface or where the sound goes.

## Terminal player

### Included

- Browse BitDial's stations, search by name, genre, quality or source, and filter by quality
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

- Browsing by country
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
- Tabs for stations, favourites, history, settings and about. Escape goes back to the stations. The nerd stats take the right side, or the list's place on a narrow terminal.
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
- Two surprises: one behind a search, and one in the About tab. The coffin opens a little further with each of three knocks, without a wait.

### Defaults

- Stations that can't play stay in the list and say why when selected. Vamplifier finds out beforehand which servers need encryption that Blood lacks: it asks each station about itself once a week, but not for sound. A server that doesn't answer isn't marked, and is asked again at the next start.
- Plain HTTP stations are allowed.
- Genres are the stations' own, from `icy-genre`. On 28 December 2026, 87 of 104 stations sent that field, though some only say "Various". 51 already do so when asked without sound, and the rest when they play. When no station has a genre, the column isn't there.
- Some stations leave out the artist, mostly when the title already has a dash in it, such as "Heart - 2023 Remaster". Vamplifier shows what they send. Looking the artist up elsewhere would tell others what you listen to.
- On macOS, an output that doesn't support the station's rate goes to the closest one that costs the least, such as 96 kHz for 192 kHz. On Linux, PipeWire decides.
- The log never has track titles, passwords in addresses, or what follows a "?" in them.
- If a source can't be reached, use its last downloaded playlist.
- If the chosen output isn't there, play on the system's output.
- On start, the last station is selected but doesn't start playing.
- Favourites, history and settings stay on the computer, in the standard folders for each system. History keeps the last 1,000 tracks.

## Docker

- Reachable only through a Tailscale sidecar that runs [Tailscale Serve](https://tailscale.com/kb/1312/serve).
- Serve passes on the visitor's Tailscale login, which is their Vamplifier account. Each account has its own favourites and history, and Vamplifier stores no passwords.
- Vamplifier listens on localhost only, inside the network it shares with the sidecar. Otherwise someone could reach it directly and pretend to be another user.
- Visitors without a Tailscale login, such as tagged devices, share one guest account.
- The container passes the station's audio on, and the browser decodes it.

## Project

- **Licence:** MIT.
- **Platforms:** macOS 15 or newer on Apple Silicon, and Linux with glibc 2.34 or newer on x86-64 and ARM. Blood by default makes Linux programs for recent processors and glibc 2.36, so `release/build.sh` turns that off. A Raspberry Pi 4 and an old laptop then work too.
- **Encryption:** Blood's own TLS is early pre-alpha and unaudited. The README and every release say so.
- **Blood version:** pinned, and updated only on purpose.
- **When Blood can't do something:** report it to the Blood project and wait. Sound output is the exception, as described above.

## Releases

Raising the version number on `main` starts a release. The number is in `package.blood` and `src/app/words.blood`, and `CHANGELOG.md` needs a section for it.

1. **Checks:** every pull request, and every new version on `main`, is built and tested on macOS and on both kinds of Linux. A test station plays noise, and the samples that come out of the system have to be the same. The Linux build also plays on an emulated old processor and starts on old systems, and Homebrew installs all of them. The full player may use at most 25% of one processor core and 25 MB of memory on Linux, and 40% and 50 MB on macOS. That is well above what it needs, because GitHub's computers vary. GitHub's Macs run macOS 26, because those with macOS 15 are harder to get. Blood makes programs for macOS 15 and newer on any Mac, and the checks look at that, but they don't run anything on macOS 15. A pull request that changes only `assets/`, `docs/` or `README.md` skips all this. So does a merge without a new version.
2. **Pre-release:** GitHub publishes exactly those files, with checksums. From then on nobody can change them, and the version number can't be used again.
3. **Install from the internet,** with and without Homebrew, on every system.
4. **Approval:** the run waits until the author has tried it and presses *Approve*. The run's page has the command to try it.
5. **Release:** the pre-release becomes the latest version, and the [tap](https://github.com/jackspiering/homebrew-tap) gets the new formula. Nothing is built again.

When something goes wrong:

- **Nothing starts after a merge:** GitHub skips a commit if its message says "skip ci" between square brackets, and a merge can contain the messages of all its commits. Choose *Run workflow* on the Release workflow's page. It continues where the version is, and does nothing if that version is already out.
- **GitHub has no Mac:** it gives up after about 15 minutes, and the release stops. The Retry workflow then starts it again from there, up to ten tries in total. It does the same for pull requests and the weekly checks, but not when something else failed too. After ten tries, choose *Re-run failed jobs*. To stop it earlier, cancel the run.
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
- **Dropped connections:** several SECTOR streams and one Radio Club 80 stream were cut off after audio arrived slower than real time, while many stations were being tested at once. Tested again with only those two running, SECTOR 90s and Radio Club 80 Retro both kept up for 90 seconds. v1 still needs a generous buffer and a quick reconnect.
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
- **Slow stations:** EBSsystems sent about 80 KB per second during this test, against 270 KB in the four-minute run earlier that day, which is what its audio needs. No start buffer can hide that, so v1 has to show that the station is too slow.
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
- **For v1:** put the old rate back after Ctrl-C too, and handle the output changing while a station plays, for example when headphones are plugged in.
- **Requirements:** macOS 15 or newer on Apple Silicon.
- **On a real Mac:** version 0.9.0 played stations at 44.1 and 96 kHz on the speakers of a MacBook Air with macOS 27.2.1. The speakers don't support 192 kHz, so macOS played that station at 48 kHz. With 0.11.0 they said that they support 44.1, 48, 88.2 and 96 kHz at 32 bits, and played a 96 kHz station without resampling.

## Still to prove

- [x] Sound output from Blood on macOS
- [x] macOS sound output on a real Mac's speakers
- [ ] Choosing another output on macOS
- [x] What a Mac's output says that it supports
- [ ] What a real Linux sound card says that it supports
- [x] Playing for three minutes and through nine changes of format, on Linux
- [ ] The same on macOS
- [x] Sound output from Blood on Linux, through PipeWire's PulseAudio socket
- [ ] Linux sound output on a real sound card, including whether PipeWire reports its sample rate correctly
- [x] Unpacking a live Ogg stream, including track changes
- [x] Redirects and servers that reply with HTTP/1.0
- [x] Plain FLAC streams
- [x] Decoding 24-bit / 192 kHz in real time
- [ ] Browsers playing these live Ogg FLAC streams (Docker only)
