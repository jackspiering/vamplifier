# Vamplifier

**Maximize your *bite*rate.**

A hi-fi internet radio player for the terminal, on macOS and Linux. It plays lossless FLAC only, and passes the samples on untouched. The stations come from [BitDial.nl](https://bitdial.nl/), a directory of lossless radio streams, and you can add your own.

Written in [Blood](https://github.com/anomalyco/blood), which is still in early alpha.

> [!NOTE]
> There are no downloads yet. Build it yourself, as described below.

## Use

```sh
vamp                             # open the player
vamp list paradise               # list stations with this word in their name
vamp play "sector 90s"           # play one station until you press Ctrl-C
vamp play "naim jazz" --volume 60 --sleep 30
vamp add https://example.org/my-stream.flac
vamp add my-stations.m3u
vamp history
```

`vamp` is short for `vamplifier`. In the player, press `?` to see all keys.

## Sound

- **Sample rate:** Vamplifier asks your sound output to run at the station's own rate, and tells you when the system resamples instead.
- **PipeWire:** it uses 48 kHz for everything unless you allow more. Put this in `~/.config/pipewire/pipewire.conf.d/rates.conf` and log in again:

  ```
  context.properties = {
      default.clock.allowed-rates = [ 44100 48000 88200 96000 176400 192000 ]
  }
  ```

- **Volume:** at 100%, Vamplifier doesn't change a single bit. Below that, it does its own calculation at 24 bits.

## Your data

Nothing leaves your computer except the requests to BitDial and the stations you play.

| | Linux | macOS |
|---|---|---|
| Settings | `~/.config/vamplifier` | `~/Library/Application Support/Vamplifier` |
| Favourites, history, your stations | `~/.local/share/vamplifier` | `~/Library/Application Support/Vamplifier` |
| BitDial's last playlist | `~/.cache/vamplifier` | `~/Library/Caches/Vamplifier` |

## Build

Install [Blood](https://github.com/anomalyco/blood) 0.0.25, then:

```sh
blood pkg fetch
blood test
blood build vamplifier.main --release -o vamplifier
ln -s vamplifier vamp
```

On Linux, `test/linux-sound.sh ./vamp 96000 24 10` checks that every sample survives the trip through PipeWire.

The [design](docs/design.md) explains the choices and what's next.

## Licence

[MIT](LICENSE)
