# Checks on real devices

For [version 1.0](design.md#what-10-means). GitHub's computers have no speakers, so these checks need a real Mac and a Linux computer with a real sound card. Do them with the pre-release, before you approve it.

## Before you start

The first check needs the version that you have now.

1. Open `vamp`, press <kbd>4</kbd> for the settings and <kbd>a</kbd> to add this playlist:

   ```
   https://bitdial.nl/playlists/24-bit-96-192-kHz.m3u
   ```

2. Choose BitDial, press <kbd>Enter</kbd> to turn it off, and quit with <kbd>q</kbd>.
3. Get the pre-release with the command on the page of its [release run](https://github.com/jackspiering/vamplifier/actions/workflows/release.yml). It ends up in a temporary folder, and leaves the version that you have alone.
4. Quit it, and type this in the same window:

   ```sh
   echo "alias vamp=$dir/vamplifier/vamp"
   ```

   It shows a line that starts with `alias`. Type that line too, so that `vamp` is the new one in this window, and keep it for later. `vamp version` shows whether it worked.

The pre-release uses your own favourites and settings. If you go back to 0.13 afterwards, you only see BitDial there. Your playlists are still in `sources.json`, and come back with the next version.

## On both

On Linux, do [check 6](#only-on-linux) first. Otherwise everything here may play at 48 kHz.

| | Do this | This should happen |
|---|---|---|
| 1 | Open `vamp` and press <kbd>4</kbd> | The playlist that you added is on, and BitDial is off. Turn BitDial on again. |
| 2 | Play [ten formats](#ten-formats) | Every 18 seconds there is a new `Playing FLAC` line, with the format of the line above it. You hear a soft hiss. A short silence when the format changes is normal, but not in between. |
| 3 | Play a station, press <kbd>o</kbd> and choose another output | The music moves there within a few seconds, and the bar at the bottom has the new name |
| 4 | Choose "The system's choice", then plug in headphones and take them out again | The music follows both times |
| 5 | Choose the headphones with <kbd>o</kbd>, take them out and plug them in again. On Linux, use USB or Bluetooth ones, because the socket often isn't an output of its own. | The music goes to the system's output, and then back to the headphones. The name in the bar follows within a few seconds. |

## Only on the Mac

Open Apple's app *Audio MIDI Setup*, which shows the rate of every output.

| | Do this | This should happen |
|---|---|---|
| 6 | Look at the rate of your output, play a station with another rate, and quit by pressing <kbd>q</kbd> twice | The rate changes to the station's, and back when you quit |
| 7 | The same with `vamp play` and a part of the station's name, and stop with <kbd>Ctrl</kbd>-<kbd>C</kbd> | The same |

## Only on Linux

| | Do this | This should happen |
|---|---|---|
| 6 | If you never [allowed more sample rates](../README.md#allow-more-sample-rates-on-linux): play a station at 44.1 kHz | Above the keys, it says that the sound is resampled to 48 kHz, and <kbd>?</kbd> explains it. Now allow them, log in again and type the line with `alias` again. |
| 7 | Play stations at 44.1, 96 and 192 kHz, with the volume at 100% and <kbd>n</kbd> for the nerd stats. Run `pw-top` in another window. | "Plays at" has the same rate as the line of your output in `pw-top`, under `RATE`. If your DAC shows a rate, that is the same too. For a rate that the output supports, it says "bit-perfect". |
| 8 | Compare "Output's maximum" and "Output supports" in the nerd stats with the specifications of your sound card or DAC | They are the same |

## Ten formats

This is a test station on your own computer. It plays noise, so turn your speakers down first. It needs Python 3.

Open another window and start the station there. It takes a few seconds until it says `on the air`:

```sh
curl -fsSL https://raw.githubusercontent.com/jackspiering/vamplifier/main/test/station.py | python3 - 8123 /dev/null \
  44100 16 18  48000 24 18  96000 24 18  44100 24 18  192000 24 18 \
  48000 16 18  88200 24 18  44100 16 18  96000 24 18  48000 24 18
```

In the window where `vamp` is the new version, play it for three minutes:

```sh
vamp play http://127.0.0.1:8123/
```

It says "Clotting..." at the start. After the last format it says that again, and then "Flatlined", because the station is done. In between, it should say neither. If your output doesn't support a rate, it says that the sound is resampled, and why. It says so only once, for the first format that this happens to. Stop it with <kbd>Ctrl</kbd>-<kbd>C</kbd>. To do it again, start the station again too.

## When something is different

In the player, press <kbd>n</kbd> and <kbd>g</kbd> right after it happened, and then <kbd>c</kbd>. That copies the nerd stats and the log. With `vamp play`, copy what the window says. Then open `vamp`, and press <kbd>g</kbd> and <kbd>c</kbd> for the log.

Write down the number of the check, what you did and what happened, and paste the copy below it in a [new issue](https://github.com/jackspiering/vamplifier/issues/new/choose).

When all is well, approve the release, and tick the points in [Still to prove](design.md#still-to-prove).
