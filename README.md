# HeLib

A small collection of utility helpers for Haxe built on top of the [Heaps](https://heaps.io) engine and HashLink. It bundles math helpers, a deterministic RNG, data containers, grid geometry, and lightweight Heaps integrations for rendering, scaling, audio, and tweening.

This is a clean-room reimplementation inspired by the ideas and API surface of deepnightLibs. No code from that library was copied. HeLib is not affiliated with deepnightLibs.

## Status

Work in progress. The library is usable, but the API may still change and there is no test suite yet. A small typecheck harness in `test/Check.hx` verifies that every module compiles.

## Requirements

- Haxe 4.3.x (developed against 4.3.7)
- HashLink 1.16.x
- [heaps](https://github.com/HeapsIO/heaps)
- [hlsdl](https://github.com/HeapsIO/hlsdl) for the HashLink SDL backend

The current setup was built against development versions of `heaps` and `hlsdl`. Released versions from haxelib should also work:

```sh
haxelib install heaps hlsdl
```

## Repository layout

```
src/
  lib/
    Col.hx           # ARGB color abstract
    Cooldown.hx      # frame-based cooldown timers
    Delayer.hx       # frame-based delayed callbacks
    Ease.hx          # easing curves
    M.hx             # math constants and helpers
    Rand.hx          # deterministic xorshift32 RNG
    data/
      FixedArray.hx  # fixed-capacity array
      Grid.hx        # 2D grid container
      RandDeck.hx    # shuffle-bag deck
      RandList.hx    # weighted random list
    geom/
      Bresenham.hx   # line/circle/disc iteration and raycasts
      Geom.hx        # collision and overlap tests
      GridPoint.hx   # integer 2D point
    heaps/
      Palette.hx     # color list + h2d rendering
      Scaler.hx      # viewport scaling helpers
      Sfx.hx         # sound wrapper
      TinyTween.hx   # single-value tween
test/
  Check.hx           # typecheck harness
build.hxml
```

## Using in your project

Add the library sources to your class path and include the Heaps dependencies:

```hxml
-cp path/to/HeLib/src
-lib heaps
-lib hlsdl
```

Then import the modules you need, for example `import lib.Rand;` or `import lib.data.FixedArray;`. The modules under `lib.heaps` require Heaps.

## Typechecking

`build.hxml` compiles the `test/Check.hx` harness without producing output:

```sh
haxe build.hxml
```

The harness imports and exercises every module, so it fails if any module stops compiling.

## Modules

| Module | Package | Summary |
| --- | --- | --- |
| `M` | `lib` | Math constants and numeric helpers (clamp, wrap, lerp, slerp, powers of two, rounding). |
| `Rand` | `lib` | Deterministic xorshift32 RNG with ranged, weighted, and array helpers. |
| `Col` | `lib` | Packed ARGB color abstract with RGB/HSL/hex construction, mixing, and shading. |
| `Ease` | `lib` | Named easing curves (quad, cubic, back, elastic, bounce) for `t` in `0..1`. |
| `Delayer` | `lib` | Frame-based delayed callbacks with ids, cancellation, and flushing. |
| `Cooldown` | `lib` | Frame-based named cooldown timers with progress and completion callbacks. |
| `FixedArray` | `lib.data` | Fixed-capacity array with optional order preservation, random picks, shuffle, and sorting. |
| `Grid` | `lib.data` | 2D grid container with bounds checks and a row-major iterator. |
| `RandDeck` | `lib.data` | Shuffle-bag deck that draws every element once before reshuffling. |
| `RandList` | `lib.data` | Weighted random list with draw/remove and probability inspection. |
| `GridPoint` | `lib.geom` | Integer 2D point with equality and string formatting. |
| `Geom` | `lib.geom` | Collision and overlap tests for rectangles, circles, and lines, plus centered iteration. |
| `Bresenham` | `lib.geom` | Integer line, circle, and disc iteration, including raycasts. |
| `Palette` | `lib.heaps` | Color list with nearest-color lookup, pixel import, and `h2d` rendering. |
| `Scaler` | `lib.heaps` | Viewport best-fit and fill scaling helpers. |
| `Sfx` | `lib.heaps` | Sound wrapper with master/group volume, pause, fade, and end callbacks. |
| `TinyTween` | `lib.heaps` | Single-value frame-based tween with easing and a completion callback. |

The modules under `lib`, `lib.data`, and `lib.geom` are engine-agnostic. The `lib.heaps` modules integrate with Heaps.

## Usage

### Deterministic randomness

```haxe
import lib.Rand;

var rng = new Rand(1234);

var roll = rng.irange(1, 6);                       // 1..6 inclusive
var label = rng.arrayPick(["a", "b", "c"]);        // Null<T>
var deck = rng.arrayShuffle([1, 2, 3, 4]);         // shuffled copy
var chance = rng.pctf(0.25);                       // 25% test
```

### Frame-based scheduling

`Delayer`, `Cooldown`, and `TinyTween` are frame-based. Construct them with the frame rate and drive them with Heaps' `tmod` (where `1.0` is one frame at that rate).

```haxe
import lib.Delayer;
import lib.Cooldown;

var fps = 60;
var delayer = new Delayer(fps);
var cooldown = new Cooldown(fps);

delayer.addS("spawn", function() trace("spawned"), 0.5);
cooldown.setS("dash", 1.5, true, function() trace("dash ready"));

// Each frame:
delayer.update(tmod);
cooldown.update(tmod);
```

### Tweening a value

```haxe
import lib.heaps.TinyTween;
import lib.heaps.TinyTween.TinyTweenInterpolation;

var tween = new TinyTween(60);
tween.applyValue = function(v) obj.alpha = v;
tween.then(function() trace("done"));
tween.start(0, 1, 1.0, EaseOut);

// Each frame:
tween.update(tmod);
```

### Sound

```haxe
import lib.heaps.Sfx;

var sfx = new Sfx(Res.sound.my_sound); // hxd.res.Sound
sfx.groupId = 1;
sfx.onEnd = function() trace("finished");
sfx.play();
sfx.fadeTo(0, 0.5);

Sfx.setGroupVolume(1, 0.7);
```

## Relationship to deepnightLibs

HeLib follows the same general approach as deepnightLibs: small, mostly static or self-contained helpers that are easy to drop into a project. It is an independent implementation written from scratch, organized under the `lib.*` packages and extended with Heaps-specific modules (`Palette`, `Scaler`, `Sfx`, `TinyTween`).

## License

MIT. See [LICENSE](LICENSE).

Copyright (c) 2026 Alexander Monterrosa
