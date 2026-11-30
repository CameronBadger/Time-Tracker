---
title: Time Tracker Datapack
date: 2026-11-29
author: Cameron Badger
tags: [minecraft, datapack, scoreboard, playtime, documentation]
---

# Time Tracker Datapack

A Minecraft datapack that converts each player's raw playtime statistic into
readable seconds, minutes, hours and days on scoreboard objectives.

- **Namespace**: `time_tracker`
- **Version**: v1.0
- **Target game versions**: Minecraft 1.21.11 through 26.3
- **Pack format**: `min_format` `[94, 1]` (1.21.11) to `max_format` `[121, 0]` (26.3)
- **Requires**: the Vanilla Tweaks **Track Statistics** datapack (Informative category)

## 1. Purpose

Minecraft records playtime internally as a tick counter, which is not useful to read
directly. This pack divides that counter down into conventional time units and mirrors
each one onto a separate objective so it can be shown in a sidebar, read by other packs,
or queried by command.

## 2. Directory Structure

```
Time-Tracker/
  README.md
  pack.mcmeta
  pack.png
  data/
    minecraft/tags/function/
      load.json
      tick.json
    time_tracker/function/
      load.mcfunction
      tick.mcfunction
```

- `data/minecraft/tags/function/load.json` — registers `time_tracker:load` on the vanilla load tag
- `data/minecraft/tags/function/tick.json` — registers `time_tracker:tick` on the vanilla tick tag
- Both use the singular `function/` folder name required from Minecraft 1.21 onward

## 3. How It Works

### Objectives created on load

`load.mcfunction` announces itself with a gold chat message, then creates three groups
of objectives.

- **Source** — `tickPlayed`, bound to the vanilla statistic `minecraft.custom:minecraft.play_time`. Note that the conversion chain does not actually read this; see [External dependency](#external-dependency-on-a-vanilla-tweaks-datapack) below.
- **Working values** — `calcSeconds`, `calcMinutes`, `calcHours`, `calcDays` (all `dummy`)
- **Display values** — `displaySeconds`, `displayMinutes`, `displayHours`, `displayDays`, each with a gray display name such as `Seconds Played`
- **Constants** — a `constants` objective holding the fake players `#60` (60), `#20` (20) and `#24` (24)

### Conversion chain run every tick

`tick.mcfunction` walks the units downward, each step dividing the previous result:

- `hc_playTick` ÷ 20 → `calcSeconds`
- `calcSeconds` ÷ 60 → `calcMinutes`
- `calcMinutes` ÷ 60 → `calcHours`
- `calcHours` ÷ 24 → `calcDays`

The four `calc*` values are then copied onto the matching `display*` objectives. All
arithmetic is integer division, so every unit truncates toward zero — a player at 59
seconds reads `0` minutes, not `1`.

## 4. Review Findings

### External dependency on Vanilla Tweaks Track Statistics

`tick.mcfunction` reads its source value from an objective called `hc_playTick`:

```
execute as @a run scoreboard players operation @s calcSeconds = @s hc_playTick
```

That objective is **not** created by this pack. It comes from the Vanilla Tweaks
[Track Statistics](https://vanillatweaks.net/picker/datapacks/) datapack, which prefixes
its objectives with `hc_` and exposes the raw tick counter as `hc_playTick` ("Play
Ticks"). The dependency is deliberate — this pack consumes a counter another pack already
maintains rather than duplicating it.

The consequence is an install-order requirement: without Track Statistics present and
loaded, `hc_playTick` does not exist, `calcSeconds` never populates, and all four display
objectives read `0`. Nothing errors visibly, so a missing dependency looks identical to a
broken pack. This is the first thing to check if the numbers stay at zero.

### The commented-out line is the other Vanilla Tweaks pack

Directly below the active line sits a commented alternative:

```
#execute as @a run scoreboard players operation @s calcSeconds = @s ts_PlayTime
```

`ts_` is the prefix used by **Track Raw Statistics**, the sibling Vanilla Tweaks pack.
So the two lines are the same value sourced from two different packs, and switching
dependency is a matter of swapping which line is commented. Both expose playtime in
ticks, so the `÷ 20` below stays correct either way.

Two notes on this mapping. The objective names were confirmed against a third-party
thread documenting Track Statistics 1.1.5 and Track Raw Statistics 1.7.0, while the
current releases are 1.1.17 and 1.7.11 — so if the chain ever silently zeroes after a
Vanilla Tweaks update, re-check the objective name first. Track Statistics also offers
`hc_playTime` in minutes; this pack deliberately takes the tick value instead and derives
every unit itself, which keeps the whole chain consistent.

### Unused objectives

Because the source value comes from Vanilla Tweaks, the `tickPlayed` objective that
`load.mcfunction` creates — bound to `minecraft.custom:minecraft.play_time` — is never
read by anything. It is a self-sufficient fallback source that the conversion chain does
not currently use. Either wire the chain to it so the pack can stand alone, or drop it.

`60conversion`, `20conversion` and `24conversion` are also created on load and never read
or written anywhere. The divisions are performed with the `constants` objective instead.
They appear to be an abandoned first approach and can be deleted.

### Nothing is ever displayed

The `display*` objectives carry display names but the pack never calls
`scoreboard objectives setdisplay`. Until an operator runs that manually, the values are
invisible in game. If a sidebar is the intent, add it to `load.mcfunction`.

### Per-tick cost

Every tick the pack runs 20 separate `execute as @a run scoreboard` commands, so cost
scales at 20 × player count × 20 ticks per second. Only `calcSeconds` genuinely changes
often; minutes, hours and days change rarely. Gating the upper units behind a timer, or
running the whole chain on an interval rather than every tick, would cut this
substantially with no visible difference.

### Version window

`min_format` is `[94, 1]` (1.21.11) and `max_format` is `[121, 0]` (26.3), so the pack
loads on either and on the releases between. It was originally pinned to `[94, 1]` at
both ends, which meant it refused to load on anything but 1.21.11.

The trade-off of the wider window is that a breaking change inside the range no longer
stops the pack loading — it would fail quietly at runtime instead. That matters more here
than for most packs, because this pack already fails quietly when its dependency is
missing. See [Verifying on 26.3](#7-verifying-on-263).

## 5. Installation

### Prerequisite

This pack requires the Vanilla Tweaks **Track Statistics** datapack, found under the
Informative category of the [datapack picker](https://vanillatweaks.net/picker/datapacks/).
Install and load it first, or the display values will sit at `0` with no error.

### Steps

- Place the `Time-Tracker` folder, or a zip of its contents, in `<world>/datapacks/`
- The pack root must contain `pack.mcmeta` — zip the *contents*, not the parent folder
- Run `/reload`, or restart the server
- Confirm the gold `[Time Tracker] Loaded` message appears in chat

To show a unit in the sidebar:

```
/scoreboard objectives setdisplay sidebar displayHours
```

## 6. Outstanding Work

- [ ] Decide whether to wire the chain to `tickPlayed` so the pack can run standalone
- [ ] Re-confirm `hc_playTick` against the 26.3 build of Track Statistics
- [ ] Remove the three unused `*conversion` objectives
- [ ] Decide whether `load.mcfunction` should set a default sidebar
- [ ] Consider running the conversion on an interval instead of every tick
- [x] Widen `max_format` so the pack loads on 26.3

## 7. Verifying on 26.3

The pack format was raised to cover 26.3, but the commands themselves have not been run
on 26.3. The dependency adds a wrinkle: Vanilla Tweaks publishes per-version builds, so
Track Statistics must be re-downloaded for 26.3 rather than carried over.

Because a missing or renamed source objective produces no error, work through these in
order — the first two separate a dependency problem from a syntax problem:

- [ ] Download Track Statistics for 26.3 and load it before this pack
- [ ] `/scoreboard objectives list` includes `hc_playTick`
- [ ] The gold `[Time Tracker] Loaded` message appears on `/reload`
- [ ] `/scoreboard players get <player> displayHours` returns a non-zero value after an hour
- [ ] The server console shows no repeating command errors

If `hc_playTick` is absent from the objectives list, the dependency is the problem, not
this pack. If it is present but `displaySeconds` stays at `0`, the failure is in
`tick.mcfunction` and the console is the place to look.

## 8. Related

- [Faster Ghasts Datapack](../Faster-Ghasts/README.md) — companion pack for the same server
