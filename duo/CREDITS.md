# Duo personal build

This private fork retains the original copyright notices, contributor history and
component licences. Its changes include Duo layout, touch coordinates, Steam
language selection, save comparison and the compatibility display. The original
authors do not maintain this build.

- [Playport authors and contributors](https://github.com/playportdev/playport) — application, store clients, launcher and iOS runtime integration.
- [Will Faust and Madeira contributors](https://github.com/willfaust/Madeira) — original iOS port, game recommendations and test reports. Thanks to camhoc and the players who supplied logs.
- [WineHQ](https://www.winehq.org/), [FEX-Emu](https://github.com/FEX-Emu/FEX), [DXMT by 3Shain and contributors](https://github.com/3Shain/dxmt), [Mesa](https://www.mesa3d.org/), [DXVK](https://github.com/doitsujin/dxvk) and [vkd3d-proton](https://github.com/HansKristian-Work/vkd3d-proton) provide the runtime and graphics layers.
- [FAudio by Ethan Lee and contributors](https://github.com/FNA-XNA/FAudio), [camhoc's Madeira 0.3.31 changes](https://github.com/camhoc/wine/commit/4ec486a8f78b8f86c10a611867a9d7b7bd704731), and [allen's original change](https://github.com/wenze-allen/wine/commit/50026a0f) — ended audio events and video-stop ordering. The Duo port adds validation for missing events, bank indices and sample rates.
- [thebcd69 (BCD)](https://github.com/thebcd69/bcd-games) and [PGSCOM](https://github.com/willfaust/Madeira/pull/757) — research on invalid swap-chain formats. Duo applies a separate narrow fix for LEGO City Undercover on DXMT.

The app lists these credits under Settings → About. Open Licences there for
the bundled component terms. See also [Playport notices](../docs/NOTICES.md).

[Madeira's recommendation table](https://github.com/willfaust/Madeira/blob/bbe835dea74c158cd93e5fa5f418316b9aedee0a/app/Madeira/GameRecommendations.swift)
informs eight Steam defaults. Red Dead Redemption 2 takes 720 rows, Ghost of
Tsushima and Call of Duty Black Ops take 720p, God of War takes 1080p, GTA V
Legacy takes 40 FPS, and GTA V Enhanced, Horizon Forbidden West and Ratchet &
Clank Rift Apart take 30 FPS. Per-game edits take priority. These are selected
display settings, not a claim of playability. The fork does not import arbitrary
environment settings or change the address space layout from a ratings file.

The offline ratings snapshot derives from the
[Madeira run-status data](https://github.com/willfaust/Madeira/blob/bbe835dea74c158cd93e5fa5f418316b9aedee0a/app/Madeira/run-status.json)
generated on 2026-12-28. Thanks to the Madeira test team and reporting players.
Run `python3 duo/import_ratings.py` to regenerate the bundled observations from
that revision. The importer keeps one result per device category, with numeric
FPS and elapsed time where reported. It omits logs and free-form report text.

The Steam preference and pack UI draws on [Madeira's Steam game language
picker](https://github.com/willfaust/Madeira/blob/v0.3.31/app/Madeira/SteamGames.swift#L1204-L1244)
and [Steam metadata handling](https://github.com/willfaust/Madeira/blob/v0.3.31/app/Madeira/SwiftSteam/Library/SteamAppInfo.swift).
The Duo implementation uses Playport's settings store, receipts and download queue.
