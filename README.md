# ReChord iOS

An independent iOS implementation inspired by the open-source ReChord Android music player.

## Current starter features

- SwiftUI dark interface
- Import supported audio files from the iOS Files app
- Local file library and search
- Basic album grouping
- Favourites
- Audio playback using AVPlayer
- Mini-player, seek bar and skip controls
- Background audio session declaration

## Build

Open `ReChord/ReChord.xcodeproj` in Xcode on a Mac, or connect this repository to Codemagic and use the root `codemagic.yaml`.

The initial Codemagic workflow performs an unsigned iOS Simulator compile check. It does not produce an installable IPA. A signed IPA requires Apple signing credentials and a separate distribution workflow.

## Important scope

This is the first functional foundation, not full Android feature parity. Features such as 12-band EQ, ReplayGain, synchronized lyrics, AutoMix, Jellyfin, DSD/DoP and bit-perfect USB DAC output need separate iOS implementations and testing.

## License and attribution

The Android ReChord project identifies itself as GPL-3.0 and credits BitChord and other upstream contributors. Before distributing this derivative, review the original `LICENSE` and `NOTICE`, preserve required notices, identify your changes, and provide corresponding source under GPL-3.0 where required.
