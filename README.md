# Seat Map Viewer - InteractiveViewer Demo

A venue seat map viewer built with Flutter that demonstrates the **InteractiveViewer** widget -- a pan-and-zoom container often overlooked by beginners but useful for maps, image galleries, and document viewers.

## One-line Widget Description

**InteractiveViewer** wraps any child widget and lets the user pan (drag) and scale (pinch-to-zoom) to explore content that is larger than the screen.

## Quick Run

```bash
# Clone the repo
git clone <this-repo-url>
cd seat_map_viewer

# Get dependencies
flutter pub get

# Run on a connected device or emulator
flutter run
```

Requires Flutter 3.44+ and Dart 3.12+.

## Three Properties Demonstrated

This demo highlights three key constructor properties of `InteractiveViewer`. Each has a live slider in the app so you can see the effect immediately.

### 1. `minScale` (default: 0.8)

Controls the **minimum zoom level** the user is allowed to reach by pinching.

- Set it to **0.3**: the user can zoom way out and see the entire seat map at a glance.
- Set it to **1.2**: the user cannot zoom out at all -- the map stays at its natural size or larger.
- A developer adjusts `minScale` to control how much context the user can pull back to. A low value is useful when the content is large and the user needs an overview; a higher value makes sense when you want to keep details from getting too small to read.

### 2. `maxScale` (default: 2.5)

Controls the **maximum zoom level** the user is allowed to reach by pinching.

- Set it to **1.5**: the user gets only a slight zoom, keeping the full layout mostly visible.
- Set it to **5.0**: the user can zoom in deep enough to inspect individual seats up close.
- A developer adjusts `maxScale` based on the level of detail in the content. A seating chart benefits from a high `maxScale` so users can read small labels; a simple diagram might only need a low value.

### 3. `boundaryMargin` (default: EdgeInsets.zero)

Controls **how much extra space** beyond the child's edges the user can pan into.

- Set it to **0**: the seat map sticks right to the edges of the viewer -- panning stops exactly at the content boundary.
- Set it to **80**: the user can pan well past the edges, giving a comfortable breathing room around the content.
- A developer adjusts `boundaryMargin` to prevent content from feeling cramped against the viewer edges. It is especially helpful on small screens where every pixel of pan room matters for usability.

## Screenshot

![Seat Map Viewer Screenshot](screenshot.png)

## Project Structure

```
lib/
  main.dart          -- The entire demo app (InteractiveViewer + seat map + controls)
test/
  widget_test.dart   -- Basic smoke test
.githooks/
  pre-commit         -- Hook that strips AI/agent config files from commits
```

## Attributions

- Built with [Flutter](https://flutter.dev)
- InteractiveViewer API reference: [flutter.dev/docs](https://api.flutter.dev/flutter/widgets/InteractiveViewer-class.html)
