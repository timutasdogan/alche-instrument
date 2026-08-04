# Instrument

### A wellness app stopped whispering in italics and learned to state a number.

Alche is a longevity companion for iOS. It reads the signals a body puts out, sleep, heart rate variability, recovery, bloodwork, and tells you what they add up to today.

This repository is the **Instrument** redesign: a full visual system and five working SwiftUI screens, rebuilt around one idea. A longevity score is not a mood. It is the interference pattern of many overlapping biological rhythms resolving into a single signal. The concept spine is called **Resolution**, and every decision below pays it off.

The shipped app it replaces had a different name and a different problem.

---

## Before and after

The previous system (internal codename *Editorial Longevity*) used italic serif as its resting voice, at every size, on every screen. It looked like a magazine. It read like one too, which is the problem: you cannot glance at a magazine and learn your recovery in three seconds.

### Home

| Before | After |
|---|---|
| <img src="screenshots/editorial-longevity/01-home.png" width="400"> | <img src="screenshots/instrument/01-home.png" width="400"> |

The old Home opens on four lines of italic serif prose and buries its metrics in a single mono strip (`SLEEP 6H 42M · HRV 52MS · LOAD 620 · REC 64%`), where every value carries identical weight and none of them wins. There is no number to look at. The new Home has exactly one: **72**, at 56pt, in the accent, with the label underneath it rather than above. Metrics move into a two-column card grid where the value is always louder than its name. The primary action is pinned to the thumb zone instead of scrolling away.

### Profile

| Before | After |
|---|---|
| <img src="screenshots/editorial-longevity/05-profile.png" width="400"> | <img src="screenshots/instrument/05-profile.png" width="400"> |

The old Profile is a data screen wearing a settings screen's name: a narrative headline, a stat strip, a call to action, a body-tracking prompt, then the actual settings far below the fold. The new one is deliberately the quietest screen in the app. No hero number, no forced action. That absence is the point, and it is what makes hero numbers mean something on the screens that do have them.

### Auth

<img src="screenshots/editorial-longevity/00-auth.png" width="400">

Kept here as evidence of the old voice at full strength: italic Newsreader headline, 9pt mono overlines tracked wide, a hard-edged black button with a zero-radius shadow. Craft was never the issue. Legibility was.

---

## Screens with no old equivalent

These three are new surfaces, so there is nothing to compare them against.

### Lix

<img src="screenshots/instrument/02-lix.png" width="400">

Lix is the app's companion. Five separate onboarding screens collapsed into one conversation. When Lix cites a measurement it appears inline as a 4pt-radius card inside the message stream, never in a separate panel, so the conversation stays the single source of truth. The voice is plain and empirical. It says "half a year younger than your last read", not "the cosmos is realigning your energy".

### Biomarkers

<img src="screenshots/instrument/03-biomarkers.png" width="400">

Ranked worst-deviation-first, not alphabetically and not chronologically. The app decides what matters before you arrive, which is what makes the screen readable in three seconds. Out-of-range markers carry semantic colour. In-range markers get grey, because "OK" does not need to shout.

### Roadmap

<img src="screenshots/instrument/04-roadmap.png" width="400">

One trend line, drawn as a real damped oscillation, not a decorative squiggle. One phase track. One focus card. The multi-metric comparison table that used to live here moved one tap deeper, because a screen with a stated job cannot also be a dashboard.

---

## The system

**Type.** One family, [Archivo](https://fonts.google.com/specimen/Archivo) (SIL Open Font License). Zero italic, zero serif, zero monospace anywhere in the interface. Four sizes, two weights, every jump above 25 percent: 12, 16, 22, 56pt. Line height falls as size rises.

Tabular figures are the load-bearing detail. Archivo's `tnum` feature is wired into the font token itself rather than left to call sites, so digit columns hold their width and the hero number does not jitter as it counts up. This is opt-in in every candidate face, never automatic.

**Colour.** Nine greys, one accent hue at five shades, four semantic triples. Every value is a defined hex, never derived with opacity.

| Role | Value |
|---|---|
| Ground | `#FAFAF9` |
| Card | `#F3F3F1` |
| Ink | `#1C1B18` (never pure black) |
| Accent, Resolve Blue | `#4A6CE0` |

Split roughly 60/30/10: ground and fills, then text and structure, then accent. The accent is spent only on the hero number, the primary action, the active navigation state, and the data line. Semantic colours appear only when they mean something.

**Space.** An 8pt grid: 8, 12, 16, 24, 32, 48, 64, 96. One rule enforced literally throughout: more space around a group than within it. Card padding 16, gap between cards 24, gap to the next section 32. Never the reverse.

**Radius carries meaning.** This is the part worth stealing. Three tiers, each with a stated job:

| Radius | Means |
|---|---|
| 4pt | A reading. Charts, data frames, biomarker rows. Sharp, because a measurement should not be softened. |
| 12pt | A grouped unit. The default surface. |
| Full pill | A control. Anything you tap to act rather than read. |

See a 4pt rectangle and you know you are looking at data. See a pill and you know you can press it. The previous system used a flat 2pt on everything, which meant shape carried no information at all.

**Shadow.** Soft and accent-tinted, 8pt and 16pt blur, sitting directly beneath with no horizontal offset. Replaces hard zero-radius drop shadows that did no work at 8 percent opacity on an almost-white ground.

**Motion.** 220ms ease-out as the default, 120ms for tap feedback. An instrument responds, it does not linger.

## Phase Instruments

The generative layer has its own name and its own logic. A body running well is many periodic systems holding a stable phase relationship: the sleep-wake cycle, the HRV oscillation, the cortisol awakening response, the circadian temperature curve. None is visible alone. What is visible is what happens when you overlay them, constructive interference where rhythms align, beat frequencies where they drift.

So the art is drawn from real optics and mechanics, never softened into a pretty pattern. Moire from two gratings at a slight angular offset. Harmonograph traces decaying under damping. Standing waves and Lissajous figures for the locked, resolved state. The conceptual seed is phase-locking in circadian biology, where healthy entrainment means oscillators locking to a time cue.

**Honest status:** every plate in these screenshots is a procedural SwiftUI `Canvas` stand-in, deterministic and seeded, written from the real equations. They are placeholders. The final generated artwork is not in this repository yet, and the ambient field behind the hero number is the only animated surface in the app by design.

## Running it

The seven files in `Instrument/` are self-contained SwiftUI views with hardcoded mock data. No services, no view models, no networking. Drop them into any iOS 17+ SwiftUI target, register the two fonts in `Fonts/` under `UIAppFonts`, and present `InstrShell()`.

`InstrumentTokens.swift` holds every colour, size, radius, shadow, and duration in the system. Changing the accent there repaints all five screens.

## Scope

This repository is the redesign prototype and its design system, published as reference and portfolio material. The production application, its services, and its data layer are not included.

## License

Code is MIT, see `LICENSE`. Archivo is used under the SIL Open Font License 1.1, see `Fonts/OFL.txt`.
