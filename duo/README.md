# Playport for iPhone Duo (DuoHinge)

A layout for the iPhone Duo's three screens, added to the **official Playport IPA** as an
injected dylib. Playport itself is not rebuilt (it builds only on x86-64 Linux), so this works
with an unchanged release.

![DuoHinge layouts: inner screen upright, inner screen sideways, cover screen upright and sideways](layouts.svg)

## What it does

| Posture | Game | Touch controls |
| --- | --- | --- |
| Inner screen upright, folded like a laptop or flat | aspect-fitted to the upper half | all of them below the hinge |
| Inner screen sideways | full width at the top | over the whole screen, the sticks and face buttons mostly on the band below the picture |
| Cover screen upright, during a game | below the camera, within the upper half | all of them below the picture |
| Cover screen sideways | centred between symmetric camera margins | over the picture, with the same margin on both sides (the camera takes one) |

- In laptop posture the game and controls each leave 12 points clear of the hinge. The library and settings also stop 12 points above the fold.
- The layout follows the screen live during a game: fold, unfold, close or turn the phone and it
  changes. On the inner screen iOS turns the app with the phone; apps can't rotate it themselves.
  During a game the cover screen turns with the phone too; Playport's pages stay sideways there,
  as they are designed for a landscape phone.
- The app runs at the Duo's native resolution, not in the letterboxed 667×375 compatibility
  window. Without this, an app built against an older SDK always gets that window.
- Library, Home and the other pages:
  - keep at least a 16-point margin on both sides on every screen;
  - are drawn 1.2× larger sideways on the inner screen, where they would otherwise leave much
    of the height empty;
  - go on the upper screen only while folded like a laptop.
- The touch controls keep the same margin on both sides; on the cover screen sideways, the
  camera takes one side.

## Use it

You need a Mac with Xcode, with an iOS 27.1 or later SDK (for `UIHingeInteraction`), and the
official Playport IPA from the
[releases](https://github.com/playportdev/playport/releases) (made for v0.5.0).

```sh
git clone https://github.com/JasChiang/playport.git
cd playport
duo/package.sh ~/Downloads/Playport-0.5.0.ipa      # writes Playport-0.5.0-duo.ipa
```

Install `Playport-0.5.0-duo.ipa` the way you install Playport now: Xcode, AltStore, SideStore,
Sideloadly or similar. These re-sign the app with your account.

- Use the **same bundle ID** as your current Playport install, so it upgrades in place. A new
  bundle ID makes a second app, and deleting the old one deletes its games, saves and Steam
  sign-in.
- Playport's JIT setup, pairing and Increased Memory Limit work as before: see Playport's own
  documentation.

If Xcode is not in `/Applications/Xcode.app`, set `DEVELOPER_DIR`, for example
`DEVELOPER_DIR=/Applications/Xcode-beta.app/Contents/Developer duo/package.sh ...`.

## Files

| File | What |
| --- | --- |
| `DuoHinge.m` | the dylib: method swizzling of Playport's `GameSurfaceView`, `TouchControlsView`, `AppDelegate` and its hosting controller |
| `build.sh` | builds `build/DuoHinge.dylib` |
| `insert_dylib.py` | adds an `LC_LOAD_DYLIB` to a Mach-O executable |
| `package.sh` | official IPA → Duo IPA |

## Limits

- Made against **Playport v0.5.0**. A later Playport can rename or rework the classes this
  patches. If it can't find them, DuoHinge does nothing and logs it.
- Library's column count and the pages' arrangement are in Playport's SwiftUI code and can't
  be changed from a dylib.
- Debug log: `idevicesyslog | grep "\[duo\]"`.

## License

GPL-3.0-or-later, like Playport. If you share a Duo IPA, share this source with it.

## Steam options in a source build

These controls require a Playport release built from this branch. Packaging the upstream
IPA alone adds the Duo layout and leaves its original menus in place. On the configured
x86-64 Linux builder, run `./pp build --variant release --unsigned` as described in
[BUILDING.md](../docs/BUILDING.md). Use that IPA as the input to `duo/package.sh` on the Mac.

- Under **Game options → Game language**, choose a Steam language per game. It applies
  at the next launch. Games may use their own menu instead. If Steam lists a separate
  Windows depot, **Update language files** offers a game update on the current branch.
- Sign in to Steam in Playport. No Web API key is needed. For manual control, turn off
  **Settings → Downloads → Sync saves with Steam Cloud** before signing in or opening a
  game page. Otherwise the existing automatic sync can run before a comparison.
- Open **Game options → Compare saves**. Each direction shows the latest file time
  on its source and the number of files that differ or are missing at the destination.
  Choose **Download from Steam** or **Upload to Steam** and confirm. This copies all
  differences in that direction, even older versions. It leaves destination-only
  files in place. A changed comparison requires another review.
- Replaced files are kept for 30 days in the app’s `Documents/Cloud Backups` directory,
  grouped by game and time. A failed backup stops that file from being replaced.
  A batch can partially succeed. Compare again to see what remains.

## Madeira reports in a source build

Select **Madeira** in a game's details card to read earlier test outcomes,
device category, version and any recorded frame rate and duration. The
snapshot is offline. A short capture may only show the menu. The results
describe Madeira on the listed device and do not predict performance here.
A missing row means there was no unambiguous match. Steam IDs take priority.
See [Credits and sources](CREDITS.md) for the dataset and the display defaults.

## Steam language preferences

**Settings → Downloads → Steam game language** sets a preference for games
that Steam lists as supporting it. Refresh the Steam library after upgrading
to populate language metadata. **Game options → Game language** overrides
the global preference. Older records without support data still allow a
manual choice. The launch language is a request to the game, which may use
its own settings instead.

**Installed language packs** shows separate Windows language depots listed
in the local install receipt. Games with all languages in one depot may have
no such row. Changing a language alone does not start a download. Review
**Update language files** when the desired pack is missing. This feature
does not change Wine's system locale or install fonts.
