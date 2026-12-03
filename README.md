# HeLib

A small collection of utility helpers for Haxe built on top of the [Heaps](https://heaps.io) engine. It bundles math helpers, a deterministic RNG, data containers, grid geometry, and lightweight Heaps integrations for rendering, scaling, audio, and tweening.

This is a clean-room reimplementation inspired by the ideas and API surface of deepnightLibs. No code from that library was copied. HeLib is not affiliated with deepnightLibs.

## Status

In development. The library is usable, but the API may still change. A typecheck harness (`test/Check.hx`) verifies that every module compiles, and a `utest` suite covers the engine-agnostic modules and the tween helper.

## Requirements

- Haxe 4.3.x (developed against 4.3.7)
- [heaps](https://github.com/HeapsIO/heaps) for the `helib.heaps` modules
- [utest](https://github.com/haxe-utest/utest) to run the test suite

HashLink, `hlsdl`, and any other backend are only needed by the application that embeds the library.

## Installation

Once published on haxelib:

```sh
haxelib install helib
```

To use a local checkout while developing, point haxelib at the repository root:

```sh
haxelib dev helib /path/to/HeLib
```

## Repository layout

```
src/
  helib/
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
  TestMain.hx        # utest runner
  tests/             # test cases
build.hxml
test.hxml
haxelib.json
```

## Using in your project

Add the library to your class path and include Heaps if you use the `helib.heaps` modules:

```hxml
-cp path/to/HeLib/src
-lib heaps
```

Then import the modules you need, for example `import helib.Rand;` or `import helib.data.FixedArray;`. The modules under `helib.heaps` require Heaps; everything else is engine-agnostic.

If you installed the library with haxelib, use `-lib helib` instead of `-cp`.

## Typechecking and tests

`build.hxml` compiles the `test/Check.hx` harness without producing output:

```sh
haxe build.hxml
```

The harness imports and exercises every module, so it fails if any module stops compiling.

`test.hxml` runs the `utest` suite on the eval target:

```sh
haxelib install utest
haxe test.hxml
```

## Modules

| Module | Package | Summary |
| --- | --- | --- |
| `M` | `helib` | Math constants and numeric helpers (clamp, wrap, lerp, slerp, distances, angles, random ranges, Bezier, rotation, rounding). |
| `Rand` | `helib` | Deterministic xorshift32 RNG with ranged, weighted, and array helpers. |
| `Col` | `helib` | Packed ARGB color abstract with RGB/HSL/hex construction, mixing, and shading. |
| `Ease` | `helib` | Named easing curves (quad, cubic, back, elastic, bounce) for `t` in `0..1`. |
| `Delayer` | `helib` | Frame-based delayed callbacks with ids, cancellation, and flushing. |
| `Cooldown` | `helib` | Frame-based named cooldown timers with progress, completion callbacks, and an optional entry limit. |
| `FixedArray` | `helib.data` | Fixed-capacity array with optional order preservation, random picks, shuffle, and sorting. |
| `Grid` | `helib.data` | 2D grid container with bounds checks and a row-major iterator. |
| `RandDeck` | `helib.data` | Shuffle-bag deck that draws every element once before reshuffling. |
| `RandList` | `helib.data` | Weighted random list with draw/remove and probability inspection. |
| `GridPoint` | `helib.geom` | Integer 2D point with equality and string formatting. |
| `Geom` | `helib.geom` | Collision and overlap tests for rectangles, circles, and lines, plus centered iteration. |
| `Bresenham` | `helib.geom` | Integer line, circle, and disc iteration, including raycasts. |
| `Palette` | `helib.heaps` | Color list with nearest-color lookup (RGB or CIE Lab), pixel import, and `h2d` rendering. |
| `Scaler` | `helib.heaps` | Viewport best-fit and fill scaling helpers. |
| `Sfx` | `helib.heaps` | Sound wrapper with master/group volume, pause, fade, and end callbacks. |
| `TinyTween` | `helib.heaps` | Single-value frame-based tween with easing and a completion callback. |

The modules under `helib`, `helib.data`, and `helib.geom` are engine-agnostic. The `helib.heaps` modules integrate with Heaps.

## Usage

### Deterministic randomness

```haxe
import helib.Rand;

var rng = new Rand(1234);

var roll = rng.irange(1, 6);                       // 1..6 inclusive
var label = rng.arrayPick(["a", "b", "c"]);        // Null<T>
var deck = rng.arrayShuffle([1, 2, 3, 4]);         // shuffled in place and returned
var chance = rng.pctf(0.25);                       // 25% test
```

### Frame-based scheduling

`Delayer`, `Cooldown`, and `TinyTween` are frame-based. Construct them with the frame rate and drive them with Heaps' `tmod` (where `1.0` is one frame at that rate).

```haxe
import helib.Delayer;
import helib.Cooldown;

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
import helib.heaps.TinyTween;
import helib.heaps.TinyTween.TinyTweenInterpolation;

var tween = new TinyTween(60);
tween.applyValue = function(v) obj.alpha = v;
tween.then(function() trace("done"));
tween.start(0, 1, 1.0, EaseOut);

// Each frame:
tween.update(tmod);
```

### Nearest palette color

```haxe
import helib.Col;
import helib.heaps.Palette;

var palette = new Palette();
palette.addColor(Col.red());
palette.addColor(Col.blue());

var nearest = palette.getClosest(Col.parseHex("#c02020"));          // RGB distance
var perceptual = palette.getClosest(Col.parseHex("#c02020"), true); // CIE Lab distance
```

### Sound

```haxe
import helib.heaps.Sfx;

var sfx = new Sfx(Res.sound.my_sound); // hxd.res.Sound
sfx.groupId = 1;
sfx.onEnd = function() trace("finished");
sfx.play();
sfx.fadeTo(0, 0.5);

Sfx.setGroupVolume(1, 0.7);
```

## Relationship to deepnightLibs

HeLib follows the same general approach as deepnightLibs: small, mostly static or self-contained helpers that are easy to drop into a project. It is an independent implementation written from scratch, organized under the `helib.*` packages and extended with Heaps-specific modules (`Palette`, `Scaler`, `Sfx`, `TinyTween`).

## License

MIT. See [LICENSE](LICENSE).

Copyright (c) 2026 Alexander Monterrosa
