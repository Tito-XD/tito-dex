# TitoDex Roadmap

> **Latest stable release:** [v0.9.27](https://github.com/Tito-XD/tito-dex/releases/tag/v0.9.27) · Lite `0.9.27+226` · Offline `0.9.27-offline+227`.
>
> **Current `main`:** v0.9.27 with the Allo font, a mechanical odometer, an in-app feedback form and the DeepSeek-only Journey Worker, plus reworked battle result cards, destructive-action confirmations, adaptive Team/reference layouts, one design system across three themes, dismissible animated toasts, compact Search, Exa/Ask sessions, visible handheld focus, shared battle tools and verified Offline v20 data. Canonical status: [`docs/AI_CONTEXT.md`](docs/AI_CONTEXT.md).

## Current capability status

| Area | Status |
| --- | --- |
| Android journey companion, routing, persistence and emulator launch | Shipped |
| Configurable Android app-icon shortcuts | Shipped in v0.8.8; defaults to Dex + Search and can expose up to three selected dex, reference or battle-tool destinations |
| Save import | HGSS fixture-verified rich party/trainer/map/dex sync; Gen I–VII metadata experimental; DeSmuME `.dsv` recognized |
| Pokédex 1–1025, 803 form records and exact-version obtain planning | Shipped |
| Location dex + save assistant | Shipped in v0.8.8; version → area → encounter tree, Journey counterpart completion grids and Team evolution details |
| “Ask TitoDex” blocker Q&A | Built into the host; reviewed local hints and deterministic existing-resource queries, move/ability reverse filters, bounded retrieval and the DeepSeek text model with final fact protection |
| Offline data | Live bundle v20; v0.9.27 Offline embeds the verified v20 archive |
| Items | 2130/2130 descriptions/icons; 1465 version-scoped items, 18 exact paired-version exclusives and 1114 scoped prices |
| Battle tools | Lightweight matchup/stat/damage estimates; assumptions are explicit, simulator parity remains out of scope |
| Pokémon Sleep | Sleep score and basic cooking-strength estimates ported from a pinned Neroli’s Lab commit; full team/production simulation remains external |
| Controller/accessibility | D-pad A/B routing and semantics coverage; real-device matrix remains ongoing |

## Development tracks and follow-ups (reviewed 2026-11-04)

This is a repository/release-record review. Historical test and RG installation
evidence below was not rerun, and current device or production state was not
re-tested. Stable App and theme preview remain in this repository; Launcher
continues in the independent [TitoDex Launcher repository](https://github.com/Tito-XD/tito-dex-launcher).

| Track | Verified repository / release record | Remaining work |
| --- | --- | --- |
| Stable App | v0.9.27 published from `0f97441`, with successful release-source CI | Physical RG/controller, browser-owned citation experience and signed upgrade acceptance; see the maintenance checklist below |
| Independent Launcher | [Tito-XD/tito-dex-launcher](https://github.com/Tito-XD/tito-dex-launcher), `main` at `acdb92f`; README/build source records `0.3.2-adaptive.8` / code 14, with the Compose project at repository root | Continue layout assessment and device acceptance in that project. Its README states this version has not been validated on RG |
| Historical Launcher snapshot | This repository's `codex/titodex-launcher` / `b2566d0` (its `launcher/` directory is not on `main`) preserve [0.3.1-motion.1](https://github.com/Tito-XD/tito-dex/releases/tag/launcher-v0.3.1-motion.1), published from `db779e5`; its record includes 50 checks and RG touch/simulated-key acceptance | Historical evidence only; it neither validates the independent project's latest version nor represents work to merge into App main |
| App themes | `codex/theme-refresh` at `fce207e`; local `0.9.6-motion.2` / code 194 records analysis, 660 passing tests / 6 conditional skips and RG checks | Transfer the desired changes onto v0.9.24 while preserving current features. Public [theme prerelease](https://github.com/Tito-XD/tito-dex/releases/tag/app-theme-v0.9.6-motion.1) remains motion.1; motion.2 has no new online release |
| Historical workspace | `codex/workspace-sync-20261016` at `14f9169` retains the old workspace | Compare useful unpublished changes individually. Main already contains Exa/Ask and type-picker improvements; neither the whole snapshot nor every divergent commit is an outstanding feature |

The theme preview uses `com.tito.titodex.themepreview` and a 0.9.6 feature
baseline. It is not an upgrade to the stable App. The theme APK and independent
Launcher's current preview use development signing. App integration must preserve
current history and must not merge pre-cleanup history back into main; follow
[CONTRIBUTING.md](docs/CONTRIBUTING.md). Launcher already has independent square,
landscape and portrait layouts, system safe insets, and a replaceable/hideable
primary app entry. Its current source, prototypes and follow-ups belong in its
[own development context](https://github.com/Tito-XD/tito-dex-launcher/blob/main/docs/AI_CONTEXT.md).

The review found no open GitHub PRs or issues in `Tito-XD/tito-dex`. Its three registered worktrees
were clean and no stash was present before this documentation update. These
are dated observations, not ongoing guarantees. The outdated v0.9.18 roadmap
header is corrected in this update.

The approved adaptive App layout is implemented locally on
`code/app-adaptive-layout`: Team split panes, responsive reference cards, bounded
Home entrance, same-metric stat transitions and exact-value multiplier rolling.
Local analysis is clean and the
full Flutter suite passed 992 tests with 2 conditional skips. It is not a published release.
Implementation and validation scope are recorded in
[DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md#layout-and-motion-assessment-2026-11-04).
Remaining theme-preview differences still need selective review; physical-device
acceptance and useful historical snapshot changes remain separate follow-ups.

## Completed in v0.9.27

- Allo is the bundled Latin UI font (OFL 1.1), with tabular figures and a slashed zero for calculated values.
- Numbers roll through every intermediate value with carries and keep rolling while a stepper is held; the collapsed battle result summary rolls too.
- The experimental retro number styles introduced in v0.9.26 are removed together with their setting.
- The Journey Worker uses DeepSeek text as its only model; Qwen and the Workers AI binding are gone from source and production.
- Settings → 关于与高级 has an in-app feedback form that needs no account and is mirrored into public GitHub issues by the website's feedback worker.

## Completed in v0.9.26

- Odometer numbers flip only changed digits, one step each, and continue from the last reading per slot.
- Experimental retro number styles (segment, dot matrix, pixel, split-flap) for battle hero numbers, themed per visual style.
- Damage, party and matchup result cards reorganized; confirmations, undo and retryable error panels replace silent actions and endless spinners.
- Fixes for manual dex marks, encounter methods, chip counts, scope progress, default dex edition and D-pad shiny toggle.

## Completed in v0.9.25

- Adaptive Team panes, 2–4 column reference cards, one bounded Home entrance and exact-value battle transitions.
- Battle-tool loading and errors stay in the fixed result slot; Search results follow the field while hub exits collapse.
- In-app toasts share one component with a close button, swipe-down dismissal and animated entrance/exit (instant under reduced motion).
- One design system across the three themes: page roles and shared header/scroll-to-top buttons replace per-theme branches (ratchet at 0).

## Completed in v0.9.24

- Search assistant copy, equal entry heights and on-demand single-row query shortcuts.
- Browser-owned citations, 20 local sessions, global/question game scope and Exa bilingual retrieval.
- Source-supported basic overview with strict capture-location projection.

## Completed in v0.9.23

- Visible-control D-pad navigation with atomic actions and a persistent foreground focus cue.
- Actual Home actions verified across three themes, RG square, landscape and portrait layouts.

## Completed in v0.9.22

- Compact selected type colours and equal dual-type icons across all three themes.
- Responsive three/four-column type options with square proportions, localized names and selection marks.

## Completed in v0.9.18

- Add variant-aware GitHub stable-release checks, user-initiated verified downloads and Android installation.
- Introduce first-run name/avatar and feature guidance, replayable from Settings, with existing-install migration.
- Add a trainer-named pinned Home shortcut that follows renames; retain the TitoDex application label and independent long-press shortcuts.
- Unify Settings companion icons and preserve explicit trainer names through save import. See [release evidence](docs/RELEASES.md).

## Completed in v0.9.17

- Query existing structured resources, including move/ability reverse lookup and intersections; preserve deterministic answers and stable evidence/entity IDs through final model processing.
- Align answer progress left, rotate small subject-aware falling props, hold the final subject, and retain the beginning of long answers.
- Reuse Dex prop art, packaging only 24 starter images instead of 1,030.
- Restore exact game/DLC selection through themed form/context sheets.
- Move Ask below Journey location, remove duplicate party/evolution and unavailable pack-download sections, and use responsive trainer/completion grids. Merge Team summary grids and add member collapse; compact the reference cards.

## Completed in v0.9.16

- Separate reference browsing from query-first Search; consolidate four battle tools with lazy first mounting and retained input.
- Use a six-slot Team board with separate details/editor, refine portrait Home placement and location tiles.
- Decode large Dex data off the native UI thread, share move-index reads, and lazily build location grids.
- Use delayed pale rotating balls for slow reads, static small-image placeholders, stable reveal state and bounded header painting.

## Completed in v0.9.15

- Combine Dex search, regional scope, generation, journey-only browsing and species/reference filters in one sheet; preserve drafts and form identity while intersecting constraints.
- Share one visible form and merged reference-game selection across detail tabs; support General and explicit DLC descriptions, deduplicate general moves and hide unsupported categories.
- Make shared controls, sheets, dialogs, loading placeholders, typography, outlines and shadows consistent within each of the three themes; retain type-colour detail tabs and reduced-motion behavior.
- Let long flavor descriptions size to content and remove redundant move-section gaps and version accordions.
- Add Chinese/English UI following system / Android per-app language, localized entity labels and shortcuts, with source-language fallback for missing reference translations.
- Retain v0.9.7 anniversary artwork and its explicit form matching, opt-in network loading and Web links. Versions between v0.9.7 and v0.9.15 were not public releases.

## Completed in v0.9.6

- Make Team and Search predictive back follow the Android gesture, retain a readable destination underneath, spring back naturally on cancel, and continue from the release point on commit.
- Let Home-to-Dex return use the standard predictive preview and collapse the shared Pokédex artwork only after commit; Pokémon detail routes retain the stable Material predictive-back behavior from v0.9.5.
- Extend Journey card ink feedback across the full card without changing its compact layout.
- Clear covered editable focus at route boundaries so returning from Dex details or other secondary pages does not unexpectedly reopen the keyboard; intentional editors still autofocus normally.

## Completed in v0.9.1

- Keep the Home Pokédex quick-action artwork at its natural proportion while the route surface expands.
- Transition only the Pokémon sprite from each Dex card into the detail header, and hide the stale base sprite once a selected form or edition artwork has resolved.
- Return rotating Ask TitoDex waiting copy to a non-overlapping fade, keep the save-aware status surface permanently pill-shaped, and animate newly available badge context without a shape snap.
- Shorten and soften secondary-list entry with a smaller rise, bounded stagger, and restrained scale settle while preserving reduced-motion behavior.

## Completed in v0.9.0

- Ship Trainer's Journal, Solid Plastic, and Flat UI as persistent built-in themes while retaining Trainer's Journal as the production first-install default.
- Refine theme-aware Dex/navigation motion, predictive back behavior, reduced-motion fallbacks, and the restrained Solid Plastic optical surface.
- Replace legacy answer deltas with verified semantic answer blocks, staged progress, clarification choices, stable in-place reveal, and stale-request/game-context protection.
- Tighten multi-source answer quality, current-game version isolation, fuzzy entity matching, move/advice validation, citation aggregation, and deterministic fallback.
- Embed the complete verified v20 reference/gameplay archive in the Offline APK; Lite continues to install the same current bundle on demand.

## Completed in v0.8.20

- Add optional per-game Journey data packs that can be installed, updated, or removed from Journey only after the assistant has been enabled; failed validation or interrupted replacement retains the previously installed pack.
- Resolve answer entities from the installed runtime data and stable IDs, then open Pokémon, move, ability, and item details directly; ambiguous translated names no longer manufacture a misleading chip.
- Keep V20-ready structured Dex evidence bounded and provenance-aware so local facts remain useful for offline fallback while eligible questions can continue through allowlisted online verification.

## Completed in v0.8.19

- Render streamed and completed Ask TitoDex answers as safe rich text, including headings, emphasis, lists and horizontally scrollable tables.
- Keep citation URLs exclusively inside the existing expandable evidence sheet; clean legacy inline source footers from display and bounded follow-up context.
- Return clean Worker answer bodies alongside structured sources while retaining local deterministic fallback and existing Pokémon/item/move/ability deep links.

## Completed in v0.8.18

- Remove the stray right-angle corner decorations from answer, loading and composer surfaces; present the selected companion as an unboxed sprite with subtle four-point sparkles.
- Refine the light conversation paper, shimmer loading state and compact Pokémon/item/move/ability ActionChips while retaining their Poké Ball, backpack, sparkle and bolt semantics.
- Stream bounded answer deltas only after the Worker has completed its existing evidence and fact verification; keep one-line JSON compatibility and deterministic local fallback.

## Completed in v0.8.17

- Give Ask TitoDex a lighter conversation surface with companion motion, shimmer generation state, natural answer/evidence reveal, and reliable bottom-following scroll.
- Merge online capability, local Q&A count, and selected game into one three-segment control; each segment independently opens connection details, history management, or the existing 23-edition picker.
- Add confirmed local-history compression to the newest 10 entries and full clearing, while preserving the six-entry same-game request-context bound.
- Collapse verification and citations into one expandable source row; keep Pokémon, item, move, and ability deep links as lightweight semantic ActionChips.

## Completed in v0.8.16

- Make the entire assistant an explicit first-use opt-in. Settings discloses network, AI/search and recent-context use before activation; upgraded installs do not inherit the old default-on entry state, and disabled Journey/Search pages reserve no assistant space.
- Stop verified HGSS location from selecting a local blocker unless the question itself contains matching blocker/location language; unresolved and clarification results now continue online.
- Keep the newest 50 Q&A pairs on-device, delete the oldest pair on overflow, show the count in connection status, and send only the latest six same-game pairs as bounded follow-up context.
- Add answer cards that deep-link recognized Pokémon, items, moves, and abilities into their existing TitoDex pages and prefilled reference searches.
- Expand transient Tavily/DeepSeek sources to official, encyclopedia, walkthrough, strategy, and player-guide sites while retaining a server-owned domain list and Pokémon-only scope.
- Run Tavily/fixed-source research and DeepSeek V4 Flash native search concurrently. When both succeed, Qwen separately checks whether the second route corroborates the primary answer without a version/fact conflict and labels the dual-source path only after that check. Trial mode accepts a sourced answer at low confidence when the second verifier lacks citation snippets; it never writes transient text to R2 or AI Search.
- Replace the fixed 4/4 indicator with a complete dynamic list for Worker, Qwen, AI Search, Dex bundle, fixed sources, Tavily, and DeepSeek.

## Completed in v0.8.15

- Compress Ask TitoDex connectivity into a 4/4 indicator and details popup; keep the answer area independently scrollable above a fixed chat composer.
- Keep the selected home companion visible, then animate it with rotating playful lookup messages and shimmer only while a request is running, with reduced-motion support.
- Clear incompatible save location, badge and milestone fields whenever the selected edition changes; SV and BDSP no longer inherit HGSS progress labels.
- Add one bounded Tavily allowlist search after audited/fixed-source misses, then require Qwen composition and a second evidence check before returning an answer.
- Add audited deterministic Violet newcomer and Paradox-Pokémon overviews, while long-tail questions such as encounter locations continue through the allowlisted web route.
- Configure the explicit Cloudflare BYOK alias `TitoDex` without a `default` fallback; keep DeepSeek native search disabled after live evidence-shape validation failed.

## Completed in v0.8.14

- Add a sanitized connection card for Worker, Qwen, AI Search and bounded sources; explicitly show that Brave Search is not connected.
- Label every answer with the actual route, model use, AI Search hit and source providers instead of silently collapsing online failures into a normal no-match.
- Animate the selected home companion with reduced-motion support and stage-accurate waiting messages.
- Expand the reviewed online blocker corpus across supported Gen IV–IX editions while retaining exact game/reliability gates.
- Resolve move values against the selected version, reject unsupported source composition, and run a second Qwen fact-support verification pass.

## Completed in v0.8.13

- Ship the independently installable Journey Assistant 1.0.0, then build its reviewed seed and Ask flow directly into the host so a second APK is no longer required.
- Rotate the Android signing key after legacy signing material was found in public history; v0.8.13 requires a one-time uninstall/reinstall from older releases.

## Completed in v0.8.12

- Rebalance the immersive RG home dashboard: a larger Trainer Card, clearer two-line Journey metadata on normal handheld panels, safe compact fallback, and small top/bottom optical insets.
- Consolidate overlapping product, architecture, design, phase, handoff and CDN documents into current canonical references; remove obsolete one-shot workflows while retaining history in Git.
- Refresh both READMEs, release/build instructions, iOS status, data-source notes and agent context against the v0.8.12 / bundle v19 baseline.

## Completed in v0.8.11

- Add a dedicated Pokémon Sleep secondary page under Search with overnight sleep duration and score estimates.
- Add transparent basic cooking-strength estimates using all 19 current ingredients, recipe levels 1–70, recipe bonus, and weekday/Sunday critical references.
- Pin the ported formulas and values to Neroli’s Lab commit `cb533f2`, bundle its Apache-2.0 license and NOTICE, and correct the in-app/root third-party attribution boundaries.
- Correct 52Poké, PokeAPI/sprites, PokéSprite, Nunito, game-icon and media provenance throughout source metadata, generated audits, Settings, and public documentation.

## Completed in v0.8.10

- Expand HGSS party sync with nicknames, held items, move PP/PP Ups, friendship, nature, shiny/gender/status, IV/EV and battle stats.
- Add reliable trainer money, Secret ID, gender/language, starter, map coordinates and save milestones to Journey persistence and existing UI.
- Correct the Gen IV party block's current/max HP offsets and bump the parser revision for one-time re-import.
- Preserve Dex scope, filter, loaded depth and scroll offset when returning from a detail route.
- Add bilingual data/media Credits and a visible non-affiliation, rights and learning-use notice to Settings and both READMEs.

## Completed in v0.8.9

- Repair the Settings media resource route, make failed catalogs retryable, and keep load failures recoverable.
- Replace the reduced companion-position preview with a full-screen delta-based drag surface that commits once at drag end.
- Scope item availability/prices, moves, abilities and reference mechanics to the selected game/generation, while leaving unsupported future data honestly unknown.
- Turn Location Dex into a compact responsive grid with a draggable missing-first encounter sheet.
- Parse HGSS party EXP, ability and four move IDs; expose team evolution/move/ability assistance and quick-damage handoff.
- Display Johto and Kanto badge progress separately and record Journey activity at actual TitoDex import time.
- Remove the Team page's SoulSilver fallback from visible/current-version state; exact HeartGold and SoulSilver selections now own their label and journey key.

## Completed in v0.8.8

- Repair l10n publication against the exact live bundle version and stop masking fetch failures.
- Verify release package id, version name/code and signer equality before drafting a release.
- Add Android emulator integration smoke to CI.
- Add configurable long-press app shortcuts.
- Add the structured location dex and `MechanicsProfile` evolution-route gates.
- Add a two-level save assistant to the Journey card/page, including nearby uncaught species, party evolution routes, and exact-version completion gaps.
- Count HGSS Johto + Kanto badges, detect HeartGold/SoulSilver and unwrap DeSmuME saves.
- Add a manifest-driven reviewed-save fixture matrix for future maintainer saves.
- Add direct team-editor and handheld D-pad/A-button regression tests.
- Give all v19 item descriptions/icons explicit or derived pipeline provenance.
- Make `data/l10n/zh/dex_axes.json` the canonical shape/colour/growth/habitat label source and generate the Dart fallback.
- Ensure every Flutter route owns a `Scaffold`, including web preview routes.

## Remaining validation / maintenance

- Expand English runtime coverage across all three themes and phone/handheld layouts. Known leftovers for a later pass: companion stored `nameZh`, Journey Assistant Worker answers (remain zh), Dex flavor / location / move-ability prose fallbacks. Search aliases and parser matching stay Chinese on purpose. Reference prose and assistant answers are not claimed to be fully translated.

1. Add reviewed real-save fixtures as the maintainer completes more versions. Do not promote an experimental adapter to fixture-verified before that.
2. Close v0.9.24 device acceptance on a physical RG and Android 15 phone: actual controller navigation, browser-owned citation opening/return, signed App upgrade, Offline first unpack, background notification, cancellation, task removal and service timeout. Include the updater/onboarding cases introduced in v0.9.18: installer permission denial/return, first-run migration/replay and trainer shortcut pin/rename on each launcher. Launcher preview checks do not establish these stable-App release checks.
3. Refresh upstream form media periodically. Six Koraidon/Miraidon ride-mode static gaps remain intentionally honest until a verified distinct source exists.
4. Keep encounter overlays, item/form audits and Chinese catalogs current through versioned bundle releases.
5. Promote useful trial answers into AI Search only through revision-locked, independently reviewed original facts; keep transient web text out of R2 and APK data.

## Product boundaries

- No interactive map, full wiki mirror, search DSL, usage rankings or competitive simulator.
- No cloud journey sync; JSON import/export is the portability path.
- No invented media for upstream gaps.
- iOS signing/distribution requires a separate product decision.

Full release archive: [docs/RELEASES.md](docs/RELEASES.md). Completed implementation plans were folded into this roadmap and the canonical [AI context](docs/AI_CONTEXT.md); new work should be added here only after a fresh product decision.
