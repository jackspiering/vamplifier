# Which logo goes where

Everything is in [`assets/`](../assets/). Look up what you need it for, and take that file. [assets/README.md](../assets/README.md) lists every file with its size, and the [contact sheet](../assets/contact-sheet.png) shows them all.

## In short

| What&nbsp;it&nbsp;looks&nbsp;like | You have | Use |
|---|---|---|
| <img src="../assets/logo/lockup-horizontal.svg" width="200" alt="The V and the name, next to each other"> | A wide space, such as a header or a slide | [`logo/lockup-horizontal.svg`](../assets/logo/lockup-horizontal.svg) |
| <img src="../assets/logo/lockup-stacked.svg" width="110" alt="The V above the name"> | A square or tall space, with room for the name | [`logo/lockup-stacked.svg`](../assets/logo/lockup-stacked.svg) |
| <img src="../assets/logo/wordmark.svg" width="200" alt="Only the name"> | The V is already somewhere near it | [`logo/wordmark.svg`](../assets/logo/wordmark.svg) |
| <img src="../assets/logo/mark.svg" width="56" alt="Only the V"> | A small space, or the name is already next to it | [`logo/mark.svg`](../assets/logo/mark.svg) |
| <img src="../assets/logo/mark-small.svg" width="24" alt="The simpler V for small sizes"> | 32 pixels or less | [`logo/mark-small.svg`](../assets/logo/mark-small.svg) |
| <img src="../assets/github/avatar.png" width="56" alt="The V on a dark square"> | A profile picture, square or round | [`github/avatar.png`](../assets/github/avatar.png) |

- **SVG or PNG?** Take the SVG if you can, because it stays sharp at any size. The PNG with the same name is for programs that don't take SVG, such as most chat and social apps.
- **Which colour?** Red, on light and on dark. See [One colour](#one-colour) for the black and white ones.

## Now

### GitHub

| Where | File | State |
|---|---|---|
| Top of the README | [`github/readme-banner-dark.png`](../assets/github/readme-banner-dark.png) and [`readme-banner-light.png`](../assets/github/readme-banner-light.png) | Done. The README uses them from `assets/`, so there is no copy to keep up to date. |
| The picture when someone shares a link to the repository | [`github/social-preview.png`](../assets/github/social-preview.png) | **To do by hand,** see below |
| Top of the README of the [Homebrew tap](https://github.com/jackspiering/homebrew-tap) | The same two banners | Optional, see below |
| Profile picture of an organisation, if Vamplifier ever gets its own | [`github/avatar.png`](../assets/github/avatar.png) | Later. A repository doesn't have a picture of its own. |

**The social preview** can only be set on the website:

1. Open the [settings of the repository](https://github.com/jackspiering/vamplifier/settings).
2. Under **General**, go to **Social preview** and choose **Edit**, then **Upload an image**.
3. Pick `assets/github/social-preview.png`. It already has the size that GitHub asks for.

**In another repository,** such as the tap, use the full addresses:

```html
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/jackspiering/vamplifier/main/assets/github/readme-banner-dark.png">
  <img src="https://raw.githubusercontent.com/jackspiering/vamplifier/main/assets/github/readme-banner-light.png" width="800" alt="Vamplifier. Maximize your biterate.">
</picture>
```

Always use the two banners together. The words in the dark one are almost invisible on white, and those in the light one on black.

### Posts, slides and articles

| Where | File |
|---|---|
| Profile picture on a forum or social network | [`github/avatar.png`](../assets/github/avatar.png) |
| Picture with a post | [`github/social-preview.png`](../assets/github/social-preview.png), or a [screenshot](images/) |
| Slide or document | [`logo/lockup-horizontal.svg`](../assets/logo/lockup-horizontal.svg), or [the PNG](../assets/logo/lockup-horizontal.png) |
| Somebody writes about Vamplifier and asks for a logo | Send them the folder [`logo/`](../assets/logo/) |

### In the terminal

Nothing. The player draws its own name and colours, and Homebrew doesn't show icons for a program like this.

## Later

These wait for the [next versions](../README.md#whats-next). The files are ready.

### Web app

Everything is in [`web/`](../assets/web/). Put the files in the root of the site.

| Where | File |
|---|---|
| Browser tab | [`favicon.svg`](../assets/web/favicon.svg), and [`favicon.ico`](../assets/web/favicon.ico) for old browsers |
| Home screen of an iPhone or iPad | [`apple-touch-icon.png`](../assets/web/apple-touch-icon.png) |
| Installed as an app | [`icon-192.png`](../assets/web/icon-192.png) and [`icon-512.png`](../assets/web/icon-512.png) |
| Installed on Android, which cuts its own shape | [`icon-maskable-512.png`](../assets/web/icon-maskable-512.png) |
| Sharing a link to the site | [`og-image.png`](../assets/web/og-image.png) |
| Top of the page itself | [`logo/lockup-horizontal.svg`](../assets/logo/lockup-horizontal.svg) |

In the `<head>`:

```html
<link rel="icon" href="/favicon.ico" sizes="32x32">
<link rel="icon" href="/favicon.svg" type="image/svg+xml">
<link rel="apple-touch-icon" href="/apple-touch-icon.png">
<link rel="manifest" href="/manifest.webmanifest">
<!-- This one needs the full address of the site. -->
<meta property="og:image" content="https://example.org/og-image.png">
```

In `manifest.webmanifest`:

```json
{
  "name": "Vamplifier",
  "icons": [
    { "src": "/icon-192.png", "sizes": "192x192", "type": "image/png" },
    { "src": "/icon-512.png", "sizes": "512x512", "type": "image/png" },
    { "src": "/icon-maskable-512.png", "sizes": "512x512", "type": "image/png", "purpose": "maskable" }
  ],
  "background_color": "#140B10",
  "theme_color": "#140B10"
}
```

### Desktop app

| System | File | Where it goes |
|---|---|---|
| **macOS** | [`macos/Vamplifier.icns`](../assets/macos/Vamplifier.icns) | `Contents/Resources` in the app, with `CFBundleIconFile` in `Info.plist` |
| **macOS,** with Apple's Icon Composer | [`macos/layers/`](../assets/macos/layers/) | The background and the V as two layers |
| **Windows** | [`windows/vamplifier.ico`](../assets/windows/vamplifier.ico) | The icon in the `.exe` and of the shortcut |
| **Linux** | [`linux/hicolor/`](../assets/linux/hicolor/) | Copy the whole folder to `/usr/share/icons/`, and write `Icon=vamplifier` in the `.desktop` file |

- For the website or an app store, macOS has a big one: [`macos/icon-1024.png`](../assets/macos/icon-1024.png).
- `Vamplifier.iconset` is what the `.icns` is made of. You don't need to ship it.
- On Linux, `vamplifier-symbolic.svg` is for places where the desktop picks the colour, such as a panel. It comes with the folder.

## One colour

Only use black or white when red isn't possible, such as in print, on a sticker, or on a background that isn't light or dark but has a colour of its own.

| Background | Files |
|---|---|
| Light, or a light colour | `logo/`[`mark-black.svg`](../assets/logo/mark-black.svg), [`wordmark-black.svg`](../assets/logo/wordmark-black.svg), [`lockup-horizontal-black.svg`](../assets/logo/lockup-horizontal-black.svg) |
| Dark, or a strong colour such as red | `logo/`[`mark-white.svg`](../assets/logo/mark-white.svg), [`wordmark-white.svg`](../assets/logo/wordmark-white.svg), [`lockup-horizontal-white.svg`](../assets/logo/lockup-horizontal-white.svg) |

The stacked logo only exists in red.

## Please don't

- use the normal V at 32 pixels or less. Its gaps close up, and `mark-small.svg` is made for that.
- stretch it, tilt it, or add a shadow or an outline.
- give it another colour than red, black or white. Purple and yellow are only for the peaks of the sound wave. See [the palette](../assets/README.md#palette).
- type the name in a font. The P, F and R have their own shapes, so use the wordmark.
- change a file in `assets/` by hand. [`source/build.py`](../assets/source/build.py) makes them from the four drawings in [`source/masters/`](../assets/source/masters/), and [assets/README.md](../assets/README.md#rebuild-and-verification) explains how.
