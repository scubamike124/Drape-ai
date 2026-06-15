# Drape (stylemuse)

An AI-powered fashion closet & styling app — Flutter rebuild.

**Status: design-first phase.** The full UI/UX runs entirely on mock, in-memory
data (no auth, no backend, no AI calls yet). Everything is structured so a
Supabase + AI backend can be swapped in later behind repository interfaces with
zero changes to the screens.

## Run it

```bash
flutter pub get
flutter run            # pick a device, or:
flutter run -d chrome  # web
```

The app launches to the **Closet** tab. Bottom-nav tabs: Closet · Outfits ·
Try-On · DNA · Profile. Onboarding can be previewed from
Settings → "Replay Vera's setup".

## Architecture

Feature-first. Cross-cutting code lives in `lib/core/` and `lib/data/`; each
screen co-locates its UI, widgets, and providers under `lib/features/<feature>/`.

- `core/theme/` — the editorial/minimal design system (colors, typography,
  spacing, `buildDrapeTheme`).
- `core/router/` — `go_router` config (`goRouterProvider`) with a
  `StatefulShellRoute` for the 5 tabs.
- `core/widgets/` — shared widgets (`NetworkPhoto`, `ItemCard`, `OutfitCard`,
  `VeraMessage`, `EmptyState`, etc.).
- `data/models/` — immutable domain models.
- `data/repositories/` — abstract repository interfaces (async, id-based).
- `data/mock/` — in-memory mock implementations + seed data.
- `data/providers/repository_providers.dart` — **the single swap point**:
  change the implementations here to connect a real backend.

State: **Riverpod**. Navigation: **go_router**. Fonts: **Fraunces** (serif
display) + **Inter** (sans), via `google_fonts`. Images: deterministic
placeholder URLs through `cached_network_image`.

## Next phase (backend)

Replace the mock implementations in `repository_providers.dart` with
Supabase/AI-backed ones, add auth + onboarding gating in `goRouterProvider`,
and wire real camera/gallery (`image_picker`) into the add-item and try-on
upload stubs.
