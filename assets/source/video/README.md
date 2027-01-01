# The film

This is the source of [vamplifier.mp4](../../video/vamplifier.mp4): 36 seconds at 1920 × 1080 and 60 frames a second. It's made with [Bloodshot](https://github.com/anomalyco/bloodshot), a film studio in code, and it's written in Blood, like Vamplifier itself. There is no footage and no stock music. The picture and the sound both come from these files.

| File | What it has |
|---|---|
| [film/clock.blood](film/clock.blood) | When everything happens. The picture and the sound both use it. |
| [film/score.blood](film/score.blood) | The soundtrack |
| [film/scenes.blood](film/scenes.blood) | The scenes, in order |
| [film/player.blood](film/player.blood) | The player |
| [film/ink.blood](film/ink.blood) | Shapes, letters and the wave |
| [film/main.blood](film/main.blood) | The camera, the cuts and the start |
| [player/](player) | The player's screen in the film. These are recordings of Vamplifier 0.17.2 in a terminal of 100 × 26, without the title of the song that was on, and the list of stations of that day. |

The film reads the logo and Rubik from this `assets` folder, so it always has the right ones. IBM Plex Mono, for the terminal, comes with Bloodshot. The waves follow the soundtrack.

To render it again, run `./render.sh`. It needs Docker, and no graphics card. On 6 cores, that takes about 10 minutes, and the first time about 3 more to set up Bloodshot.
