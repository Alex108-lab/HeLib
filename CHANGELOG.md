# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-12-02

### Added

- Initial library packaging as `helib` with `haxelib.json` metadata.
- `utest` suite covering math helpers, RNG, colors, easing, scheduling, data
  containers, geometry, and tweening (`test.hxml`).
- GitHub Actions and GitLab CI jobs that typecheck the library and run tests.
- Editor/tooling configuration (`.editorconfig`, `.hxformat`).
- Class documentation for `FixedArray`, `Grid`, `Geom`, and `GridPoint`.
- `M` helpers for number validation, gcd/exp/pow, snapping, ratios, distances,
  angle normalization/wrapping, and seeded/random ranges.
- Bezier curve and coordinate rotation helpers in `M` (`bezier3`, `bezier4`,
  `bezierFull4`, `rotateX`, `rotateY`).

### Changed

- Renamed the source namespace from `lib.*` to `helib.*`.
- `Bresenham.getThinLine` and `getThickLine` now honor the `respectOrder`
  argument.
- `Palette.getClosest` now uses CIE Lab (D65) distance when `useLab` is `true`.
- `Cooldown.DEFAULT_COUNT_LIMIT` is now enforced; `<= 0` disables the limit.

### Fixed

- `M.wrap` only wrapped once and mishandled reversed bounds.
- `M.fwrap` truncated negative values instead of flooring them.
- `M.nearestPow2` returned `NaN` for inputs `<= 0`.
- `Rand.rand()` could return `1.0`.
