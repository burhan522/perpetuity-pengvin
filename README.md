<p align="center"><img src="docs/logo.png" alt="Perpetuity" width="420"></p>

# Perpetuity for PengVIn (Linux)

Perpetuity turns Story Mode into a running gang war: survivors remember you, rivals rise through the ranks, 38 bases change hands, and John Dog has 50 contracts for you.

**Perpetuity is made by [wShimp](https://github.com/wShimp/Perpetuity).** This is a port of version 0.5.16 Alpha to PengVIn. The campaign scripts are the original ones with the few changes listed below; the Windows plugin and installer are replaced by a small native Linux library.

Logo, story, scripts and design are wShimp's. Playing on Windows? Get the original from [wShimp/Perpetuity](https://github.com/wShimp/Perpetuity).

> **This mod is designed to work on a NON-OFFICIAL port of GTA VI on PC.**
> It is an alpha and may be unstable or not work properly. Back up your saves.
>
> This mod contains:
>
> - No files belonging to Rockstar Games
> - No port or files required for a port
> - No bypassing of anti-piracy protections

## Install

1. Download `Perpetuity-0.5.16.zip` from the [releases](https://github.com/burhan522/perpetuity-pengvin/releases).
2. Extract the `perpetuity` folder into PengVIn's `mods` folder (`~/.local/share/PengVIn/mods`).
3. Enable **VISE** and **Perpetuity** in the launcher.

## Requirements

- PengVIn with mod ABI 1.6 or later
- The **VISE** mod, enabled
- More script storage for VISE. Create `mods/.pengvin/data/vise/vise.ini` in PengVIn's data folder with:

      [luau]
      max_storage_bytes = 1048576

  If the file exists, add the line to its `[luau]` section. Without it a long campaign can outgrow VISE's 64 KiB and stop saving. The mod warns you in the game when less than 8 KiB are left.

## How to use

- Load a Story Mode save and walk around for a few seconds.
- Press **F1**, or hold **R3** and tap **D-pad Down**. (The Windows version uses F3, which is PengVIn's FPS display.) Another key can be picked in the mod under Options.
- Each save has its own campaign, and it follows your playthrough: when the game writes another save file (autosave, a save made by hand), the campaign is kept there too. Back up your saves first; this is an alpha.
- The original player guide is [here](upstream/GUIDE.md).

## Settings

**Language** switches menus, messages, news and letters to English, Deutsch, Français, Español or Português (Brasil). It is also in Perpetuity's own menu under **Options > Language**. It applies at once and leaves your campaign alone. Map labels stay English.

**Pay earnings into BuckMe** pays what you earn into the character's bank account. Turn it off to keep the money inside the campaign.

**Hide the base panel after 8 seconds** keeps the panel at a hostile base from staying on screen. It comes back when something changes.

In the menu itself, **Options > Gameplay** has the original's switches for this campaign: **Contracts only**, or gang wars, raids on your crew, takeovers, street encounters and more one by one.

**Options > Operation icons** has a third choice: **Nearby or tracked** keeps every icon more than about 150 m away off the minimap, unless you track it or set a waypoint on it. Attacks on your own bases always stay. The pause map keeps them all. The circles around a search area and a war zone are then only drawn on the pause map, and only when you are within 150 m of their edge: the game also shows them as a pink dot in the world, however far away they are.

## Changes from the original

- The loaded save slot comes from PengVIn's saves API instead of VISE's log file.
- Payments use VISE's own bank functions; the separate Windows payment plugin is not needed.
- Controllers are read by PengVIn; the Windows DualSense fallback is not needed.
- F1 instead of F3 as the default key.
- **Options > Language** takes the place of the original's update check, which belongs to the Windows plugin. Updates come through PengVIn's mod list.
- The number of defenders left also includes fighters who hold no named place in the campaign. The takeover odds are unchanged.
- If only the game's own workers are found at a base for 45 seconds, one of them leads it. Otherwise such a base has no leader and cannot be taken.
- A fight for a base that is past its deadline and sees no casualty for 60 seconds is settled: the attackers take the base if none of its defenders is left standing, otherwise it is held.

## What has been tested

Version 0.5.14 was played on PengVIn with an RX 9070 XT and a DualSense: the campaign starts and resumes, the menu opens with the controller, and a base was taken over. Version 0.5.16 has been started in the title: it resumed an existing campaign, opened its menu with the controller and saved. The new Gameplay switches have only been tested offline. With F1 as the menu key, 58 of the original's 63 pass. `campaign.luau` also fails with the unchanged original, `startup-mock.luau` expects the population filter to be registered later, and three expect the Windows update check; they pass without that part. Not every contract and event has been played on Linux. Please report problems with this port [here](https://github.com/burhan522/perpetuity-pengvin/issues), not to wShimp.

## Build

    ./build.sh

The finished mod is in `dist/perpetuity`. `scripts/` and `licenses/` are written by `build.sh` too: with them in place, `cargo build --release --locked` is enough. `upstream/` holds the original scripts unchanged; `build.sh` lists every change made to them.

## License

- Translations (German, French, Spanish, Brazilian Portuguese): burhan522, written with Claude (Anthropic). They are part of this port, not of the original
- Campaign scripts, sounds and logo: Copyright (c) 2026 wShimp and Perpetuity contributors, [MIT](upstream/LICENSE)
- Linux library (`src`, `port`, `crates`): [GPL-3.0-or-later](LICENSE), because it links PengVIn's mod SDK and the VISE bridge
- Fonts, VISE and others: [notices](upstream/NOTICES.txt)

Not affiliated with Rockstar Games or Take-Two Interactive.
