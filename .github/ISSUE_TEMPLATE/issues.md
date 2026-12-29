---
name: Something goes wrong
about: Vamplifier crashes, a station won't play, or the sound isn't right
title: ""
labels: bug
assignees: ""
---

**What happens, and what did you expect?**


**How can someone else make it happen?**

1.

**Which station and which sound output?** Only if it's about playing.


**The log**

Vamplifier writes down what goes wrong:

- macOS: `~/Library/Logs/Vamplifier/vamplifier.log`
- Linux: `~/.local/state/vamplifier/vamplifier.log`

In the player, `g` shows the end of it, and `c` copies that.

Paste the last `start` line, which has your version and system, and everything after it:

```
2026-12-28 22:10:31  INFO   start    Vamplifier 0.12.0 (83f21fc, 2026-12-28), Blood 0.0.25, macOS 27.2.1, terminal ghostty 1.3.1
2026-12-28 22:10:38  WARN   station  Crypt FM: the station doesn't answer [Timeout]
2026-12-28 22:11:02  ERROR  station  Crypt FM: gave up, because the station doesn't answer
```

Each line has the time, how bad it is (`INFO`, `WARN` or `ERROR`), what it is about (`start`, `station`, `output`, `source`, `file` or `stop`) and what happened.

Read it before you post it. It names the stations you played and your sound outputs, and the addresses of your own streams and playlists. Vamplifier already leaves out track titles, passwords in addresses and everything after a `?` in them.

**A screenshot**, if it's about how something looks.

