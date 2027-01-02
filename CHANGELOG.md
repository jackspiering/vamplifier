# What changed

## 1.0.0

Vamplifier does what it was meant to do. This version adds nothing new, but you can count on what is there: commands, their options and their exit codes keep working until 2.0, and every later version can read your settings, favourites, history, stations and playlists.

A last search for bugs found these, and they are fixed:

- When the sound of your system starts again, such as after an update, Vamplifier no longer gives up after two seconds. An output that worked gets 15 seconds to come back
- When a station drops the connection and then refuses you for a moment, Vamplifier keeps trying. It used to stop for good
- On a Mac, an output that refuses a new sample rate, or needs more than two seconds for it, plays now. macOS then resamples the sound, and Vamplifier says so
- More playlists work from an address: those that begin with an empty line, a comment or the invisible mark that Windows adds
- `vamp remove ""` no longer removes your station if you have only one of your own
- A second damaged file no longer replaces the first one that Vamplifier kept for you
- Stations with an IPv6 address have their whole address as a name, and not only the start of it

Blood, the language that Vamplifier is written in, has no 1.0 yet. As it releases its way there, Vamplifier moves along with it.

- Built with Blood 0.0.30

## 0.17.2

This version moves to a newer Blood.

- For `https` addresses, Vamplifier uses Blood's own encryption again, and no longer Amazon's AWS-LC. The stations that need P-384 still play, because Blood can do that now. Blood's own encryption is unaudited too
- The download is smaller, because AWS-LC is no longer in it
- Stations and playlists that only have an IPv6 address work now, if your network has IPv6
- Built with Blood 0.0.30

## 0.17.1

This version only fixes problems. A broken or hostile station or playlist could cause most of them, so please update.

- A station can no longer fill the memory of your computer with very short pieces of sound
- A station can no longer keep your processor busy with damaged data, or push everything else out of the log
- A user name or password in an address no longer ends up in the log. Vamplifier can't play such an address, and now says so
- A playlist from the internet can no longer send Vamplifier to a device in your own network. A playlist from a device in your network still can. If yours has a name like one on the internet, such as `music.example.org`, add its stations one by one
- Other people who use the same computer can no longer read your log, history and stations
- Clearer messages about security certificates, such as one that isn't valid yet because the clock of your computer is wrong

## 0.17.0

- Sort the stations: click the title of a column, such as Quality or Country. Another click turns the order around, and a third one brings back the normal order. With the keyboard, press `s` for the next column and `Shift-S` to turn it around
- Search finds countries: `/ru` and `/russia` now find the stations from Russia, and so does `vamp list russia`
- Search in one column, with a letter in front: `c:ru` for the country, `g:rock` for the genre, `q:24` for the quality and `s:paradise` for the name of the station. You can combine them, as in `c:ru q:24`
- When you click on another tab during a search, you no longer go on typing there

## 0.16.0

- 16 more stations play, such as the three from ISEKOI and Radio Prahova. They need a kind of encryption that Vamplifier didn't support before, called P-384
- For `https` addresses, Vamplifier now uses Amazon's encryption library, AWS-LC, through a package of Blood that is unaudited. This is temporary: as soon as Blood's own library can do the same, Vamplifier goes back to it
- The download is larger, because AWS-LC is in it

## 0.15.3

This version only moves to a newer Blood. Everything works as it did in 0.15.2.

- Built with Blood 0.0.28

## 0.15.2

This version only moves to a newer Blood. Everything works as it did in 0.15.1.

- Built with Blood 0.0.27

## 0.15.1

This version only fixes problems. A broken or hostile station or playlist could cause most of them, so please update.

- One wrong line in a playlist, a name that ends in `]` without a `[`, no longer stops Vamplifier. It could do that at every start
- A station can no longer fill the memory of your computer, with a piece of sound or a header that never ends, minutes of silence in a few bytes, or endless titles
- A server on the internet can no longer redirect Vamplifier to a device in your own network. Stations and playlists that are in your own network still work
- Names and titles have a limit. A very long one could freeze the screen, and make the file with your history too large to read again
- Adding a playlist that is too large leaves the file with your stations as it was. A file that is too large already moves aside, so Vamplifier can go on
- Large playlists load much faster
- When a piece of a plain FLAC stream gets lost, you miss that piece only, and not up to half a minute. Such a stream also starts right away when it begins halfway a piece
- A station that sends something for a minute, but no sound, counts as a failed try. Before, it stayed at "Finding a vein..." forever
- Mac: the output goes back to its own sample rate, also when it was slow to change

## 0.15.0

- Clear your history: press `d` in the History tab. It asks first if you are sure. Your favourites, stations and settings stay
- `d` in the History tab no longer removes a station that you added. It still does in the other lists
- About: the place of the file with your favourites

## 0.14.0

This version is for trying everything on real devices, before 1.0.

- Countries: when a playlist says where its stations are from, the list has a column for it, such as `NL`. Press `w` to see only the stations from one country
- Genres now come from the playlist only. Vamplifier no longer asks all stations about themselves once a week, and the setting for that is gone. A red `x` now means that the station didn't play when you tried it
- `q` asks whether you are sure. Press it twice to quit right away
- The tabs have the numbers of their keys in front
- In Settings, the space bar changes the selected option, and no longer pauses the music
- The nerd stats hide while you type a search
- About: the coffin is now below the log
- `vamp list` can find genres too
- The playlists you add in Settings now have a file of their own. When Vamplifier is open twice, closing one no longer undoes what you changed about them in the other
- The ones you already have move along by themselves. If you go back to 0.13, you only see BitDial there, but your list stays safe for later

## 0.13.0

- Copy text from the player: drag over it with the mouse. It stays inside one panel, and `c` copies all of About, the nerd stats or the live log
- The live log is now below the list of stations. Press `g`, or turn it on in Settings
- Nerd stats without the explanation after every line. The connection only shows errors when there are any
- Frames per second moved from the nerd stats to the bottom right. Turn it on in Settings
- About: a long path to the log goes on in the next line, and the coffin stands lower
- A station that can't play yet has a red `x` again, instead of a lock
- The sun and moon are gone. `l` still switches between light and dark
- Built with Blood 0.0.26

## 0.12.0

The first public version.

- Plays the lossless stations of [BitDial.nl](https://bitdial.nl/), and your own playlists and streams, up to 24-bit / 192 kHz
- Leaves every sample untouched at 100% volume, and switches your sound output to the station's sample rate
- Favourites, a history of tracks, search, a sleep timer and a choice of sound output
- Nerd stats about the download, FLAC, the connection and the sound
- A dark and a light look, with a sound wave that follows the music
- A log with a live view, for when something goes wrong
- For macOS 15 or newer on Apple Silicon, and Linux on x86-64 and ARM
