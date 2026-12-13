# TitoDex — AI Context (single source of truth)

**Read this first** before editing code, docs, or releases. Human-facing overview: [README.md](../README.md).

| Field | Value |
| --- | --- |
| **Latest release** | [v0.9.27](https://github.com/Tito-XD/tito-dex/releases/tag/v0.9.27) |
| **`main` / lite source** | `0.9.27+226` (`flutter/pubspec.yaml`) |
| **Offline package** | `0.9.27-offline+227` — APK-bundled verified v20 archive |
| **Journey Assistant** | Built into the host APK with three offline HGSS chains; reviewed online blockers also cover DPPt, BW/BW2, XY, ORAS, SM/USUM, SWSH, BDSP, PLA and SV; legacy 1.0.0 content APK remains read-compatible |
| **Offline dex bundle** | **v20** live on CDN and embedded in the Offline APK — 1025 species, 803 form records, complete item text/icons, audited form media, verified reference/gameplay projections, CDN prefix `/v5/`; `/v4/` rollback |
| **UI language** | Simplified Chinese default; English follows the OS / Android per-app language. No in-app switch (`flutter/lib/l10n/`) |
| **Primary target** | Android RG handheld (arm64-v8a, SDK 36) |

---

## What this project is

**TitoDex** is a warm, offline-first Pokémon journey companion for Android handhelds and phones. It combines save-aware progress, manual team and journey management, structured Pokédex data, and lightweight battle utilities in a distinctive device-like UI.

- **Resume quickly:** home shows current game, location, party, badges, play time, and actions.
- **Local first:** single-file save import, richer HGSS parsing, offline dex bundle, no runtime 52poke/PokeAPI scraping for Chinese catalogs.
- **Game context first:** edition, generation, and regional scope affect data and calculations.
- **Focused reference:** provide practical depth without reproducing a full community wiki or simulator.

Visual identity: blue-gray + cream + deep navy, sticker cards, `DeviceShell`, bundled Allo (Nunito fallback) — see [DESIGN_SYSTEM.md](./DESIGN_SYSTEM.md).

---

## Repository layout

| Path | Role |
| --- | --- |
| **`flutter/`** | **Active app** — Flutter + Dart |
| `tools/` | Python: dex bundle build, zh catalog fetch, HGSS save probe |
| `cloudflare/dex-cdn/` | R2 proxy Worker (deploy branch `deploy/dex-cdn`) |
| `cloudflare/journey-assistant/` | Independent optional Journey blocker-Q&A Worker; AI Search uses an audited exact-version allowlist |
| `data/journey/` | Canonical progression hints and strict request/data schemas |
| `data/extensions/` | Legacy companion APK catalog and pack-manifest schemas kept for 1.0.0 compatibility |
| `flutter/android/journey-assistant-pack/` | Legacy no-launcher Journey Assistant 1.0.0 content APK |
| `launcher/` (branch only) | Exists only on the historical `codex/titodex-launcher` branch, not on `main`; active development moved to [Tito-XD/tito-dex-launcher](https://github.com/Tito-XD/tito-dex-launcher) |
| `data/l10n/zh/` | Master zh catalog (git); copied to bundle + APK assets |
| `releases/` | RG APK binaries (`TitoDex-<ver>-{lite,offline}-rg-arm64.apk`) |
| `fixtures/` | Test saves (e.g. `PKMSS.sav`) |

---

## Independent development tracks (reviewed 2026-11-04)

- Stable App is v0.9.27 (published from `0f97441`). Its release-source CI passed;
  physical RG/controller, browser and signed-upgrade acceptance remain open.
- Launcher is now the independent [Tito-XD/tito-dex-launcher](https://github.com/Tito-XD/tito-dex-launcher)
  project. Its `main` / `acdb92f` README and build source identify
  `0.3.2-adaptive.8` / code 14, with native Compose at repository root, separate
  square/landscape/portrait layouts, system safe insets and a replaceable or
  hideable primary app entry. Its README states this version has not been
  validated on RG. Current layout proposals and acceptance belong in that
  project's [development context](https://github.com/Tito-XD/tito-dex-launcher/blob/main/docs/AI_CONTEXT.md).
- This repository's `codex/titodex-launcher` / `b2566d0` and `launcher/` are a
  historical snapshot, not a pending App-main integration. The old
  `0.3.1-motion.1` / code 6 prerelease has 2026-10-18 records of 50 passing checks
  and RG touch / simulated-key acceptance. Those records do not validate the
  independent project's newer version; that branch's `launcher/HANDOFF.md` predates the move.
- Theme branch `codex/theme-refresh` / `fce207e` records local
  `0.9.6-motion.2` / code 194 on 2026-10-19: matte plastic surfaces and removal
  of trainer dates, with analysis, 660 passing tests / 6 conditional skips and
  RG validation. The public prerelease remains motion.1. Its independent package
  still uses the 0.9.6 feature baseline and needs selective integration onto
  v0.9.24 before becoming a stable-App candidate.
- `codex/workspace-sync-20261016` / `14f9169` is a historical preservation
  snapshot, not an integration or release branch. Main already contains Exa/Ask
  and type-picker work; assess remaining differences individually and never
  merge pre-cleanup history back into main.

These are verified repository/release records, not new test runs or a current
device/production inspection. [ROADMAP.md](../ROADMAP.md#development-tracks-and-follow-ups-reviewed-2026-11-04)
owns the App follow-up checklist. [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md#layout-and-motion-assessment-2026-11-04)
records the App page-pattern assessment and separates current implementation from
proposed layout/motion changes. Launcher follow-ups are maintained in its independent project.

### Approved local App layout candidate (2026-11-04)

`code/app-adaptive-layout` implements the approved adaptive prototype on the
v0.9.24 App baseline. Team uses a bounded roster beside the existing inspector
or editor when both fit; narrow space or larger text wraps the same widget
subtrees vertically so drafts and focus survive rotation. Reference cards choose
two, three or four columns and grow for localized labels. Home keeps its existing
Bento compositions with one bounded entrance. The stat calculator transitions
only changes to the same subject and metric, with immediate final semantics and
no replay after reduced motion or hidden tabs. Fixed type-grid slots and damage
result multipliers roll between exact formatted values, including decimals and
fractions, without inventing intermediate multipliers. Ability-adjusted values
retain their actual magnitude instead of being rounded into type-chart buckets.

The same branch also routes every themed page surface through
`TitoSurfaceTokens` roles and shared widgets (no `appVisualStyle.uses*` branch
remains outside `lib/theme`), and keeps battle-tool loading and errors inside
the fixed result slot. It shipped as stable v0.9.25 (`0.9.25+218` /
`0.9.25-offline+219`) from `de38caa` on 2026-11-05, together with one shared
in-app toast (`showTitoSnackBar`: close button, animated entrance/exit).
Signed artifacts are recorded in `docs/RELEASES.md`; physical-device
acceptance remains open. Exact behavior and validation are
tracked in [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md#approved-app-implementation-2026-11-04).

v0.9.26 (`0.9.26+224` / `0.9.26-offline+225`, from `33ea03e` on 2026-11-05)
adds per-digit odometer numbers with per-slot memory, reorganized
damage/party/matchup result cards, `showTitoConfirmDialog` for destructive
actions, retryable error panels and several dex/team fixes.

v0.9.27 (`0.9.27+226` / `0.9.27-offline+227`, from `0f97441` on 2026-12-13)
makes Allo the bundled Latin UI font, replaces per-digit flips with a
mechanical odometer (`TitoAnimatedNumber`) that passes through every
intermediate value, removes the experimental retro number styles and adds the
in-app feedback form (`AppFeedbackCard`, see below).

## Current feature status (latest release line: v0.9.27)

**Compatible Exa/Ask rollout live (2026-10-10):** Worker `c33bf145-42ee-4a7c-a075-b79bb2ee811c` serves 100% from verified source `75304f9`. Exa is primary, Tavily and DeepSeek native search are off; Qwen uses a bounded DeepSeek text fallback. Four candidate and two ordinary production requests returned answers, including old/new context shapes. Health and the latest deployment were verified; this is API behavior evidence, not an independent audit of every retrieved Pokémon fact. Superseded on 2026-11-23 by the DeepSeek-only Worker below.

**Qwen removed and live (source 2026-11-18, deployed 2026-11-23):** the Journey Worker no longer binds Workers AI or uses `@cf/qwen/qwen3-30b-a3b-fp8`. DeepSeek V4 Flash text through the existing AI Gateway BYOK alias (`DEEPSEEK_TEXT_ENABLED`, renamed from `DEEPSEEK_TEXT_FALLBACK_ENABLED`) is the only routing/compose/verify model; `/health` reports `publicModel: deepseek-text` and repeats it in `publicModelFallback` for App v0.9.26 and earlier. Answer modes are now `curated_sources_model` / `multi_source_model`; the App still reads the old `_qwen` values from saved conversations. Worker version `11ef9ddc-ed26-4f0e-b815-5645bfc6de17` serves 100% of production from `2abf20e`; `c33bf145-42ee-4a7c-a075-b79bb2ee811c` is the rollback version. `/health` was re-checked on 2026-12-13 and reports `publicModel: deepseek-text`.

**In-app feedback (v0.9.27):** Settings → 关于与高级 shows `AppFeedbackCard` (`flutter/lib/widgets/app_feedback_card.dart`; client in `flutter/lib/features/feedback/app_feedback.dart`). It posts to the website's feedback endpoint with the `X-TitoDex-App` header, a UUID id, category `bug|idea|other`, an optional nickname and an `app` object (version, channel, device class, Android release, UI language) — never saves, party or trainer data. The feedback worker, kept in the private `tito-dex-web` repository, stores the message in D1 and mirrors TitoDex site and App rows into public issues in `Tito-XD/tito-dex` with labels `feedback`, `source:app`/`source:web` and `type:<category>`; blog (`cafe:*`) messages stay private and email-only. The card states that messages are published and shows the attached rows before sending; a prefilled GitHub issue page remains for players who prefer GitHub.

### v0.9.24: compact Search and Exa/Ask integration

- Search introduces the Exa/AI experimental assistant copy and equal-height
  reference/battle entry cards. Recent searches and suggestions reveal below
  the focused empty field, default to one horizontally scrollable row, and
  expand on demand. Selecting a shortcut runs a real search and records it;
  clearing results captures the old list safely during the transition.
- The Exa/Ask handoff was integrated from `code/exa-search` worktree changes
  based on `b15f1b4`, preserving the v0.9.23 type/focus/ink and security changes.
  Exa queries Chinese/English in parallel; Tavily and DeepSeek native web
  search remain disabled by default. Qwen organizes sources with a bounded
  DeepSeek text fallback; grounding and contradictory-evidence guards remain.
  Superseded on 2026-11-23: production now composes with DeepSeek text only.
- Ask citations open through browser-owned Custom Tabs (pinned 2.5.0), retain
  public source URLs, and reject local/private URL forms. The two status
  columns show connection/session; new conversations live in the switcher.
  Up to 20 sessions preserve their entries, capacity needs explicit deletion,
  drafts are isolated, and canceled/late replies cannot restore deleted work.
- Ask follows the global game, with explicit question/follow-up scope parsed
  by the Worker. Optional `context.referenceGameTitle` handles nonstandard
  global editions; deploy the compatible Worker before releasing this App.
  Source-supported basic outlines include bounded evolution/weakness cache
  projections and strict version/location projections for capture questions.
- Integrated validation: 914 Flutter tests passed / 2 skipped; analysis clean;
  Worker 566 passed / 10 skipped, structured 27 passed / 10 skipped, schema
  7 passed, type/config check and dry-run passed. Arm64 Android debug build
  validates the browser dependency against the current Android project.
  Three-theme Search rendering and final query-section layout were checked.
- Published 2026-10-10T15:46:50Z from `75304f9c3baa599f0a0e2f7e9ad3eaf9439646d9`.
  Cloud CI 38063574355 passed the same-source Web/Android checks; signed build
  38063575856 and publisher 38064645361 passed. Actual uploaded assets were
  re-downloaded and audited: Lite 29,537,370 bytes, Offline 95,667,482 bytes.
  The historical signer, fonts/type icons and v20 archive are unchanged.
  Both anonymous download URLs returned HTTP 200 with matching byte counts.
  Compatible Worker is live at 100%; physical RG/controller, browser and
  signed-upgrade acceptance remain unverified. Exact hashes are in RELEASES.md.

### v0.9.23: visible handheld focus and bounded navigation ink

- Every decorated action is one traversal stop; disabled actions and their
  inner Material focus nodes cannot steal D-pad selection.
- Directional selection reads the current visible control geometry, excludes
  hidden/blocked/covered controls, keeps row/column edges, and recalculates after
  responsive layout changes. Offscreen list targets are revealed on selection.
- A single top-layer outline follows the real control (including pressed
  sticker transforms and scroll clips), with a bounded 420 ms arrival pulse.
  Reduced motion keeps the static outline. Touch hides the handheld cue.
- Home regressions exercise six actual actions, three themes, square/landscape/
  portrait layouts, activation, modal isolation and return restoration. Holding
  confirmation/back does not repeatedly activate, and key-held state clears on
  focus loss. Input handling now surrounds the Navigator, including popups.
- Dex detail and battle segmented rails clip ink to each inset button, including
  its rounded corners. Focus uses the same visible bounds while the 44px touch
  target and floating shadow remain. Held-press pixel tests cover first/last
  buttons in all three themes and both rail configurations.
- Lite source is `0.9.23+214`; Offline uses `0.9.23-offline+215` with verified v20.
  Published 2026-10-10T14:25:33Z from `5d0c339f3af64b58f023347100742635e5c40e96`.
  Local/cloud analysis and 820 tests passed, 2 skipped; Web build and 4 Android
  integration checks passed in CI 38058838022 with identical App source/assets.
  Signed build 38057915769 and publisher 38058838813 succeeded. Uploaded APKs
  were re-downloaded and independently audited; Lite is 29,441,968 bytes and
  Offline is 95,572,080 bytes. The historical signer, fonts/type icons and v20
  archive are unchanged. Both anonymous APK URLs return HTTP 200 with matching
  byte counts. Physical RG/controller and signed-upgrade acceptance
  have not been repeated. Exact hashes are recorded in RELEASES.md.

### v0.9.22: compact type selection across themes

- The battle type picker fills its compact 48-pixel selected control with the
  selected type colour; dual types split the entire control into equal colour
  halves, with fixed-size icons kept inside the matching half.
- Expanded options use three columns on narrow combatant cards and four on
  wider controls, prefer square tiles, and show localized names plus selected
  marks. The smaller corner chevron preserves the full-width type layout.
- Trainer's Journal, Solid Plastic and Flat UI use the same selection geometry
  while retaining their existing borders, handheld focus and keyboard activation.
- Lite source is `0.9.22+212`; Offline uses `0.9.22-offline+213` and verified v20.
  Published 2026-10-10T11:47:25Z from `8fff74c7e67bc466c20740eaab07fcaeb017e0c8`.
  Signed build 38048712841 and publisher 38049407259 passed. Local/cloud tests:
  795 passed, 2 skipped; static analysis, Web build, 3 Android emulator integration
  tests on the identical App source tree, and 10 release-security checks passed.
  Downloaded Release assets passed manifest/ZIP/arm64/signature/16 KB alignment
  checks. Lite is 29,441,968 bytes; Offline is 95,572,080 bytes. Certificate,
  bundled fonts/type icons and the 66,129,008-byte v20 archive match v0.9.21.
  Public APK links returned HTTP 200. Physical signed-upgrade/data acceptance
  has not been repeated; the website download fallback is maintained separately.

### v0.9.21: battle workspace and shared surfaces

The four battle tools share attacker/defender inputs and allow quick Party imports.
Team analysis covers weaknesses, resistances, coverage gaps, six-stat comparisons,
and each member's configured moves against the current defender. Session edits do
not overwrite the saved Party. Move selection uses the selected Pokemon's exact-game
learnset. Results lead the page, with compact team grids, whole-page scrolling and
animated summaries and segmented navigation. Dex detail uses the shared cream rail,
type-coloured sliding indicator and a fade behind the floating footer.

Shared surfaces use TitoSurfaceTokens and the exported design-tokens.json. Capture
marks, status contrast, Plastic badge borders and touch/semantic targets are fixed.
Damage estimates use generation-aware rules and explicitly block unsupported cases;
see BATTLE_CALCULATION_SCOPE.md for remaining approximations. Signed APKs
are Lite 0.9.21+210 and Offline 0.9.21-offline+211; the v20 data bundle is unchanged.
Published 2026-09-18T14:51:58Z from source `dddd754300b3f0855829348890941322f7acec8b`.
782 tests passed / 2 skipped; CI 35357170878 passed analysis, Web build and all
3 Android integration tests. Signed build 35357104068 and publisher 35358320449
passed; downloaded APK signatures match v0.9.20, and ZIP, package/version, arm64,
fonts and unchanged v20 archive checks passed. Physical-device signed upgrade
remains unverified. See RELEASES.md for exact artifact sizes and hashes.

### v0.9.20: Continuous questions and experience improvements (2026-09-14)

The Ask page keeps request/version ownership, history persistence and scroll
anchoring. `AskTitoDexRevealController` owns semantic queues, reveal pacing,
progress stages and final replacement, using the page's request/edition gate.
Its presentation components now live in
`flutter/lib/widgets/ask/`: connection/history panels, question input and idle
prompt, answer text/blocks/cards, sources/entities and shared paper styles.
`AskTitoDexPage`, `AskTitoDexSourceOpener` and
`buildAskTitoDexClarificationQuestion` retain their original page import path.
Wire-hint validation and rendering share the existing answer text parsers;
canonical-text precedence, all widget keys and theme-specific visuals remain.

The preceding P1/P3 fixes remain: resumable idle typing, restored cursor animation
after reduced motion is disabled, shared 50-pair history trimming, diagnostic
logs, zh/en translation-key checks and download-only settings polling. Settings
also resynchronizes shared download/cache state when returning from a covered
route. New regressions cover idle lifecycle/route interruption, reduced-motion
changes, cursor restart and download completion/cancellation across settings
routes. The controller retains the original 20ms/112-step/96ms/150ms timing.
Ask history/source tiles share their identical shape/border definition; answer
cards reuse `AssistantSurface` defaults. Three-theme differences remain explicit.
These changes ship in v0.9.20 while the Dex bundle remains v20. The Journey
Worker version `018d1740-4433-4b87-8488-d892adeb82a7` serves 100% of production
traffic; health and both new/legacy request checks passed. See
[P2 boundaries and independent follow-up work](P2_REFACTOR_HANDOFF.md).

Follow-up source work adds an explicit `general` / generation `0` request mode:
no save facts or Journey pack references accompany an unspecified game. Local
story keywords no longer intercept animation, PTCG or species-reference questions.
The Worker recognizes Chinese/English franchise topics and elliptical follow-ups,
keeps game and card evidence separate, and excludes revision/history pages from
research evidence. A general question does not require selecting a game first;
version-dependent facts still need an appropriate game context. History remains
bounded and isolated by game/general scope, with localized general labels.

Ask now retries deferred initialization when a covered route becomes current,
including after theme changes; the version control uses the same exact name as
the Dex. The inactive Journey pack download button is removed. Fresh installs
do not fetch a pack catalog while preparing a question; existing installed packs
remain readable. Assistant activation and online-consent controls remain, under
the Ask title. These changes require coordinated App/Worker acceptance; unit
tests and live answer-quality checks are separate from release/deployment status.

The follow-up retrieval path now resolves an unambiguous subject from prior user
turns while keeping the current question as the answer focus. Failed/empty App
turns break request context so a later pronoun cannot revive an older subject.
Offline progression hints also resolve explicit requests for the same next
steps/prerequisites from the latest supported user topic. They do not infer new
facts from previous assistant answers; topic changes and unsupported details
fall through to online research. Structured answers preserve encounter conditions and defer
multi-part questions when their facts do not cover the whole request. Evolution
shortcuts must match the requested edge. Source-scoped relaxed verification also
applies to franchise questions, with unverified-support labeling and the existing
empty-source, topic and generated-fact guards retained. Earlier content checks
used isolated previews; production deployment does not imply every answer passed
content review.
Card-rule verification keeps exact supporting excerpts for each retained claim;
contradictions cannot fall back to relaxed acceptance. Official rule sources
participate before accepting a short search result. Natural-language conjunctions
and example requests remain in research queries, and generic research misses use
reference-oriented clarification instead of a storyline-blocker prompt.
Merged encounter records explicitly disclose missing condition/level associations
and remain incomplete research inputs. Optional PokéAPI machine references are
bounded, version-group checked and establish a TM/HM/TR number only; acquisition
locations still require separate evidence. SV species-footnote cleanup accepts
common simplified/traditional character variants while preserving explicit card names.
Research distinguishes main-series mechanics, anime, manga, physical PTCG and
TCG Pocket. Explicit manga questions retain matching manga evidence and identify
the work/character version in the answer; manga episodes do not establish a
general game mechanic. General, franchise and card claims share one evidence
verification pass, including relevant rule exceptions, before relaxed acceptance.
These are implemented safeguards, not a claim that live answer quality has passed.
Preview checks still found unsupported refusals for English character/manga
questions and incomplete machine acquisition answers. Exact-quote verification
can still misjudge meaning; nested model JSON and dangling example introductions
are rejected at the output boundary. Keep live content review separate from tests.

Published at 2026-09-14T10:21:05Z: [v0.9.20](https://github.com/Tito-XD/tito-dex/releases/tag/v0.9.20), source
[`f560d68`](https://github.com/Tito-XD/tito-dex/commit/f560d68ac5a3690a9ba4908f4f1095ea229f0437).
Signed artifacts use versionCodes 208/209; downloaded APKs passed ZIP, signature,
package/version checks and retain the bundled fonts. Offline retains the same
66,129,008-byte v20 archive. [Release verification 34830148118](https://github.com/Tito-XD/tito-dex/actions/runs/34830148118) passed.
Development validation recorded 732 Flutter tests passed / 2 skipped, no analyzer
issues, and 36 unchanged before/after theme screenshots. Local next-step answers
were demonstrated on a connected emulator. A separate local test package built
from the same f560d68 App source passed all three Android integration tests
(artwork front/back toggle, media resource page and dynamic shortcuts), preserving
existing app data. Both App updater variants accepted the public release assets
and matched their audited byte counts and SHA-256 digests. The first cloud Android
run [34829241382](https://github.com/Tito-XD/tito-dex/actions/runs/34829241382)
timed out at 35 minutes; logs showed insufficient /dev/kvm permission and software
emulation. This does not establish the sole cause or an App deadlock. The separate
CI-only KVM permission fix `8e90062` passed [Flutter CI 34832894885](https://github.com/Tito-XD/tito-dex/actions/runs/34832894885),
including Android emulator tests, analysis, unit tests and Web compilation.
Its App/backend source is unchanged from the release tag; the initial timed-out
cloud run is not counted as passed.
Final signed-APK launch/upgrade remains unverified: installation over the old
0.8.5 debug signature was blocked without deleting its data. Full artifact hashes
and acceptance details are in [the release record](RELEASES.md).

### v0.9.19: Trainer’s Journal and companion animation choices (2026-09-10)

Trainer’s Journal uses thin gray-blue outlines, short paper edges, photo/tape details and ruled journey records. Existing font sizes, layout rules and bundled Nunito cuts remain; Plastic/Flat retain their own styles. Companion bundles 1,550 exact source/form/color mappings across 546 species, with game/source choices, explicit downloads, full-frame validation and independent caches. Missing mappings are not replaced with another form or color. Lite uses versionCode 206 (29.32 MB) and Offline 207 (95.45 MB); v20 stays unchanged. Signed artifacts bind to source `286474e`; local 684 tests, cloud Web build and Android emulator smoke passed. Physical-device playback and upgrade acceptance remain separate. See [COMPANION_ANIMATION_CATALOG.md](COMPANION_ANIMATION_CATALOG.md) and [release records](RELEASES.md).

### v0.9.18: App updater and first-run setup (2026-09-10)

v0.9.18 adds a GitHub stable-release checker with variant-aware verified APK download and Android system installation, a three-step first-run profile/feature guide with upgrade migration, and a user-confirmed trainer-named pinned Home shortcut. Settings companion icons use the standard outlined Poké Ball. Explicit trainer names remain protected from later save imports. Users of v0.9.17 and earlier need to install v0.9.18 manually once to gain in-app updates. See [APP_UPDATE_AND_ONBOARDING.md](./APP_UPDATE_AND_ONBOARDING.md) for behavior, source locations through the test map, and device acceptance boundaries.

### v0.9.17: structured answers and compact native layouts (2026-09-09)

The v0.9.17 source adds deterministic queries across existing Dex/reference resources, reverse move/ability filters, final fact ownership, and explicit evidence scope/identity in the App. The App and Worker release must be verified together; deployment and signed artifact identities belong to the release record. See [ASK_STRUCTURED_DATA.md](./ASK_STRUCTURED_DATA.md) for the resource map, version limitations and artifact-backed regression commands.

Local Ask scrolling now anchors the latest turn at its beginning: older history grows upward lazily, while streamed answer blocks grow downward without moving the reader. Following the end requires an explicit user scroll toward the bottom and stops on upward scrolling. The native answer heading now uses a fixed 26px leading lane for an 18px prop: a 300ms drop and 240ms small bounce, then rest within a 2600ms cycle. Stages retain the cycle; completion returns to the question subject and holds its final frame. Catch/no-match ball outcomes, reduced motion, hidden routes and background lifecycle are explicit. Idle phrases retain compact in-sentence transitions. Browser mockups remain local design artifacts.

v0.9.17 Journey/Team density changes: Journey places the enabled Ask entry directly below current location, removes the duplicate party/evolution section and assistant heading, and uses aligned, content-height grids for trainer facts and paired-game direct-encounter gaps. Paired cells open the counterpart's exact game; other completion gaps pass the complete, uncaught, non-overlapping species set to a national Dex filter. That set survives further filtering and clears with all conditions. Team merges edition, party count, level/BST/type coverage and icon-labelled weaknesses into one header with separate labels and values in grid cells, with an explicit collapse control on selected-member details. The 11 reference cards now use a compact 80 logical-pixel height at default text size. On 2026-09-09 the configured Journey pack catalog returned HTTP 404 (`not_found`), so Journey no longer advertises a download entry; built-in reviewed hints, structured Dex data and existing pack compatibility remain. This does not claim the optional pack publishing pipeline or authored hint content is absent.

v0.9.17 Ask motion asset reuse: animation props resolve canonical `item-sprites/<slug>.png` resources from the installed Dex bundle first, then the small built-in starter set or the same individual CDN image used by the reference pages. Only the chosen props plus shared finish props are decoded before starting motion; text and answer retrieval continue while they load. Late preparation cannot replace a newer question's props; timeouts and missing artwork use a neutral local book. The checked-in v19 item media audit supplies the v20-compatible sprite identities: all 2130 referenced paths were checked against the published Offline v20 archive. APK motion PNGs drop from 1030 files / 3,067,440 bytes to 24 starter files / 106,214 bytes, with generation-time guards against reintroducing the full catalog as packaged images. The existing ball artwork matches the bundle pixel-for-pixel, retaining the calibrated rolling geometry.

> v0.9.18 uses Lite versionCode 204 and Offline versionCode 205; published sizes are 29.13 MB / 95.25 MB. The intervening 0.9.8 local debug package was not a public release. Lite downloads the current live bundle when requested; Offline embeds the verified v20 archive. Anniversary images remain online-only in both variants. It upgrades directly from v0.8.13 onward, including the public Liquid Glass preview. Android signing was rotated in v0.8.13; upgrades from v0.8.12 or earlier still require export, uninstall, and reinstall.

### Current UI and language
- v0.9.21 UI 整改：共享表面迁移到 `TitoSurfaceTokens` ThemeExtension；`docs/design-tokens.json` 从运行时导出并由测试校验。捕获对勾、形态状态对比度、塑料属性徽章、详情/图鉴触摸目标与控件语义已调整；验收命令及真机边界见 `DESIGN_SYSTEM.md`。
- **v0.9.19:** Companion now includes a small built-in animation URL catalog (1,550 exact identity/source/colour mappings), grouped by game/source and downloaded only after confirmation. New choices use independent validated caches and preserve the current companion on failure; see [COMPANION_ANIMATION_CATALOG.md](COMPANION_ANIMATION_CATALOG.md) for coverage, validation boundaries and tests. This does not update the v20 Dex bundle or claim full-form coverage.
- **v0.9.16 layout:** Search keeps query entry separate from the reference catalog; four battle tools share one page and mount on first use. Team uses a six-slot board with separate detail/editor areas. Portrait Home placement and location tiles are refined; secondary scrolling stays below fixed headers.
- **v0.9.15:** each of Trainer's Journal, Solid Plastic and Flat UI now owns its shared controls, outlines, shadows, selection states, sheets and dialogs. Fixed radius tokens also apply on handhelds; see `DESIGN_SYSTEM.md` for intentional differences between themes and the type-colour detail-tab exception.
- **v0.9.16 first-open optimization:** ordinary images use static placeholders; slow detail/media slots and section reads use a delayed pale Poké Ball rotating in place without shimmer. Large Dex JSON and catalog/location model decoding run off the native UI thread; move-index reads are shared and battle tools / location cards mount on demand. Determinate progress remains immediate. See [FIRST_OPEN_LOADING.md](./FIRST_OPEN_LOADING.md) for coverage and device-validation limits. Long Pokédex descriptions grow to fit instead of scrolling inside a fixed-height card.
- Simplified Chinese and English UI follow the OS / Android per-app language, without an in-app switch. Names use available English data; missing translations and reference prose retain their source-language fallback. This does not claim an entirely English reference bundle or English assistant answers.

### Journey & save

Dated navigation entries below record how the current behavior evolved; later fixes supersede earlier transition experiments. Current v0.9.17/0.9.18 layout and answer behavior is described above.
- **v0.9.6 navigation baseline:** makes Team and Search side routes follow real Android predictive-back progress, spring back on cancel, and finish from the release point on commit. Home-to-Dex keeps the standard predictive preview and collapses its shared artwork only after a committed return; detail routes retain the stable Material predictive-back behavior from v0.9.5. Journey card ink now covers the full card. Separate root/shell route-focus observers clear only covered editable focus, preventing Search and other inputs from unexpectedly reopening the keyboard after a detail pop while preserving intentional editor autofocus.
- **v0.9.5 rebuild:** keeps the matte Solid Plastic surface and sprite-only forward Hero, but removes the Dex-only predictive-back observer and full-page edge slide. Every Pokémon detail entry now stays inside Flutter's standard Material predictive-back wrapper; Sprite Heroes do not participate in interactive edge gestures, so Dex, Search and Ask TitoDex share one return behavior and cancel/commit cannot strand the page or artwork halfway.
- **v0.9.4:** keeps the live Dex grid inside the route Hero subtree so the real card Sprite expands into an exactly aligned detail canvas on device, then hands off to the loaded header without a blank skeleton or geometry jump. Dex detail predictive back visibly shrinks, rounds and follows the swipe edge; Team/Search side routes carry their opaque background with the slide instead of flashing it before entry. Ask TitoDex pins changing companion copy to one leading edge and removes duplicate heading sparkles.
- **v0.9.3:** keeps one Pokémon Sprite alive throughout the Dex card-to-detail Hero flight, prefetches detail data before navigation, and preserves the previous artwork until a new form image has decoded. Secondary reference pages paint opaque shells before bounded local reads; Team rows render on the first frame with immediate Sprite fallbacks. Ask TitoDex uses one continuous-corner status family and a finer semantic reveal cadence.
- **v0.9.1:** keeps the three persistent themes and modern Ask TitoDex semantics from v0.9.0, while correcting visible motion edges: the Home Dex icon no longer stretches into the page, card-to-detail transitions move the creature sprite itself, selected form or edition artwork replaces the stable viewer sprite, secondary lists use a shorter bounded settle, rotating assistant copy crossfades without overlap, and the save-aware status surface stays pill-shaped while badge context arrives.
- **v0.9.0 theme/answer baseline:** ships three persistent built-in themes with Trainer's Journal as the first-install default, theme-aware navigation motion, restrained Solid Plastic optics, and a modern Ask TitoDex surface. The latest App and Worker use verified semantic blocks rather than legacy answer deltas: progress is shown while sources are retrieved and checked, then summary, prose, bullets, tables, warnings, or clarification choices reveal in place. Request IDs, exact-game context and semantic reset prevent stale or cross-version answers from reappearing.
- **Current assistant behavior:** the host includes three reviewed HGSS hint chains; the feature defaults off until Settings consent. Supported existing-resource queries use deterministic results, with bounded online retrieval for remaining questions and final fact protection. History keeps 50 local pairs and sends at most six same-game pairs; raw saves and trainer/party data remain private. The answer heading and props stay leading-aligned and long answers retain their beginning. Journey no longer exposes the optional pack downloader; legacy data loading remains compatible. See [JOURNEY_ASSISTANT.md](JOURNEY_ASSISTANT.md) and [ASK_STRUCTURED_DATA.md](ASK_STRUCTURED_DATA.md).
- Experimental pre-Switch Gen 1–7 `.sav` metadata recognition; one explicitly selected save file with persisted read permission; optional startup reload. HGSS is fixture-verified and additionally imports party species/level/HP/EXP/ability/four moves, map, both regional badge banks, and Pokédex progress.
- Home / Team / Journey / Settings; native Android installed-app picker and launcher; journey JSON import/export.
- Manual dex marks when save not linked.
- v0.8.8: Android long-press app shortcuts default to Dex + Search and are configurable in Settings (up to three destinations from dex sub-pages, reference catalogs and battle tools); HGSS counts both badge banks, and DeSmuME `.dsv` wrappers are recognized.
- v0.8.8: save import preserves the numeric trainer ID for Journey/Settings; the Journey card shows a lightweight current-location capture reminder, while current Journey uses location and paired-version completion grids plus a remaining-species Dex filter; party evolution moved to Team in v0.9.17. Unknown locations and merged editions show explicit prompts instead of guessed advice.
- v0.8.9: unknown Android document timestamps no longer become 1970, and the latest Journey event records TitoDex import time. HGSS displays 城都 x/8 + 关都 y/8; parsed ability/moves/EXP flow into Team and can hand a damaging move to quick damage. Manually customized trainer identity remains protected by the existing override rules.
- v0.8.10: HGSS rich sync adds party nicknames, held items, move PP/PP Ups, friendship, nature, shiny/gender/status, IV/EV and battle stats, plus Secret ID, money, trainer gender/language, starter, player coordinates and save milestones. Current/max HP offsets are corrected against the Gen IV party structure. The Team expansion and Journey/Settings read-only summaries expose the imported fields; PC boxes remain deferred until big-block selection is independently fixture-verified.

### Dex (national 1–1025)
- **v0.9.15:** one search/filter sheet combines query, journey-only scope, regional dex, debut generation, types, appearance and reference constraints. Region and generation intersect, as do ability/move/egg-group constraints. Form expansion preserves identity and cancels obsolete reads.
- Detail form and reference-game controls sit below the header. The local detail-selection fix preserves the App exact version and exact-version deep links; form changes keep that scope. Both controls now open theme-aware compact choice sheets, with merged/exact game choices and explicit DLC ranges. The obtain planner can open the same exact-version sheet directly. DLC encounter, held-item and planning scopes include the same-side base game and prior expansions. A General option uses the actual App icon. Obtain and move sections follow this shared selection, hide unsupported categories and avoid duplicate version accordions. General moves deduplicate across versions without assigning a misleading learning level. This selection fix is included in the v0.9.17 source.
- **v0.9.7:** the artwork viewer offers opt-in 30th anniversary logos with all 1324 official catalog entries (1025 base files plus 299 additional files). Exact verified form slugs and official names drive automatic selection; ambiguous or unsupported forms remain explicitly unmatched and manually selectable. Images load only after opting in, with zoom/retry/source links; switching back preserves the original form and shiny state. The App repository and TitoDex 网页版 link to each other.
- Grid + form-name search; 4-tab detail (简介 / 基本信息 / 获取 / 招式) with a form switcher.
- **23 game editions**, **11 regional dexes**, and persisted G1–G9 debut-generation browse scopes. Primary browse scope intersects with body/color/size/reference filters.
- Offline: CDN pre-built bundle (Settings) or legacy PokeAPI batch.
- Offline APK first install/upgrade shows a blocking local preparation dialog with continuous percentage across read → SHA-256 → decompress → extract → index. Lite and already-ready Offline installs never show it. Settings downloads can be minimized on Android: a `dataSync` foreground service keeps the Dart install active and mirrors the weighted percentage into a notification; returning to Settings restores progress and cancellation controls. Cancelling, swiping the app task away, or an Android 15 service timeout stops native foreground work so stale progress cannot remain in the notification drawer.
- Bundle includes: summaries, precomputed filter catalog, details, all form JSON, selective distinct-form sprites, moves, abilities, **l10n/zh**, **maps**, **config**, and game icons. It does not bulk-copy form artwork.
- **Per-form evolution chains** (bundle v13+): regional / cloak splits prune to the real line (洗翠卡蒂狗 → 洗翠风速狗) with form sprites. Older installs fall back to the in-app `kFormEvolutionTargets` table via `EvolutionNode.filteredForForm`. Offline loading absolutizes `sprites/forms/…` paths on `forms[].evolutionChain`.
- **Per-version artwork picker:** exact front/back/animated availability is generated from a pinned PokeAPI/sprites Git tree (`data/dex/sprite_version_existence.json`). The app intersects real file existence with national-debut caps, so regional subsets such as BDSP/SV do not silently fall back to the default image; synthetic legacy `/sprites/by-version/` URLs are ignored. Per-version media remains online-only.
- **Species filter sheet icons:** body-style chips use original vector creature marks that preserve the recognisable HOME poses and white eyes (`DexShapeIcon`); size chips use relative discs (`DexSizeIcon`); colour stays as swatches. Icons ship in the APK only.
- Per-form exact-version locations preserve `speciesId`, `pokemonId`, `formKey`, `teraType`, `formAmbiguous`, alpha/titan/raid/fixed flags; modern overlays cover BDSP, Legends: Arceus, Sword/Shield+DLC, Scarlet/Violet+DLC, Z-A, and Mega Dimension. Champions is explicitly not applicable.
- Chinese location labels prefer game `zh-Hans` resources for modern overlays, then the maintained catalog; HGSS retains map-id lookup.
- Detail flavor icons are APK-local and precached; evolution alternatives and encounter methods/conditions render from structured bundle fields with Chinese fallbacks. Version planning shows wild held items, paired-version gaps, and chain completion routes. Bundle v16 added 52poke SwSh / BDSP / LA / SV / Z-A held-item coverage: 520 species with held items plus 52 previously missing items (`HELD_ITEMS_ATTRIBUTION.txt`). v0.8.8 applies `MechanicsProfile` gates so unavailable alternative evolution routes do not make a version plan look self-contained.
- v0.8.9: `/dex/locations` uses a compact responsive area grid; tapping an area opens a draggable missing-first encounter sheet and preserves direct dex/form navigation. No interactive map is planned.
- v0.8.10 fix rebuild: the Dex content remains mounted in one stable route layer when the home-card Hero extra disappears on a nested detail push. PageStorage no longer competes with the explicit browse session; detached controllers preserve their last real offset, and async list restoration waits for content extent before applying it.
- Form metadata now reaches the UI consistently: event-only, historical, current-version availability/obtainability, introduction version, incomplete data, and inherited fallback states are all labelled instead of remaining bundle-only flags.

### Items (reference hub → 道具)
- **Full item catalog (bundle v19):** 2130 items across 16 `categoryZh` groups with 2130/2130 Chinese descriptions and 2130/2130 local icons. Shared artwork is explicit: 300 Dynamax Crystals, 100 TRs, 230 type-mapped TMs, 25 TM materials, and other intentional template groups are not counted as unique art. Only `bw-grass-tablecloth` remains an explicitly labelled generic-template fallback. The audit now assigns explicit or inherited-pipeline provenance to every record; no item remains unclassified.
- **Form media catalog (bundle v19):** 1025 species and 803 forms (554 alternates) are audited independently by static, shiny static, animated, shiny animated, and cry availability. Alternate coverage is 548 / 497 / 386 / 386 / 554; 143 have form-specific cries. Six Koraidon/Miraidon ride modes have no separate upstream static artwork and remain named gaps rather than borrowing another mode. `data/dex/form_media_audit.json` is the machine-readable source of truth.
- **Bundle v20 live:** a byte-preserving v19 base plus pinned reference/gameplay overlays. It keeps 1025 species and adds complete serving projections for 937 moves, 373 abilities and 2130 items, 1025 bounded per-species gameplay shards, and 256 bounded held-item slug-index buckets. App catalogs remain the aggregate source of truth; the Worker reads only strict per-entity/per-species projections. All 4748 objects passed complete SHA-256 readback before the guarded v19-bound root-manifest cutover and public CDN verification; see [DEX_BUNDLE_V20.md](./DEX_BUNDLE_V20.md).
- PokeAPI media uses one pinned `PokeAPI/sprites` commit and a generated exact-file manifest; 52poke art uses MediaWiki `imageinfo` plus successful original-file requests. The app maps catalog records directly to `formKey`, separates normal/shiny and static/animated candidates, caches selected art, and never gives same-ID cosmetic forms the default animation. Cry matching is explicit rather than suffix substring guessing.
- Data source priority: PokeAPI (lowercase `zh-hans`) for names and in-game descriptions, then 52poke for gaps and newer original-resolution bag icons. 52poke original wiki content is CC BY-NC-SA 3.0; official game media found through its file pages retains its underlying rights and must not be blanket-labelled as CC content. Item icons are bundled rather than hotlinked; cries/animations/HOME art remain online and cached on demand.
- Icons: `item-sprites/*.png` ship both as loose `/v5/` CDN objects (online, CDN-first) **and inside `bundle.tar.zst`** (offline). Offline the app rewrites the CDN `spriteUrl` to the local bundle file (`dex_offline/item-sprites/<slug>.png`).
- Build: `tools/build_items_dataset.py` → `tools/enrich_items_52poke.py` / `enrich_items_52poke_search.py` → `tools/patch_dex_bundle_v11_items.py`. The category-filter option list in `flutter/lib/pages/dex/dex_json_reference_page.dart` must stay in sync with the `categoryZh` groups.
- Attribution ships in the bundle as `ITEMS_ATTRIBUTION.txt`.
- v0.8.9 bundles an APK-local item matrix derived from the attributed v19 catalog, official PokeAPI CSV data, and cached 52poke source pages: 1465 items have version-group availability, 18 retain exact paired-version exclusivity, and 1114 have game-scoped prices. Unknown/new-game coverage stays visible as unknown instead of being hidden or assigned a guessed price. A second 833-move matrix filters removed/reintroduced moves by version group; generation gates cover abilities and the smaller mechanics references.

### Search hub
- Query-first Search: field, recents, results. Two exits, both real child routes whose top-bar / system / RG-B back returns to Search: **常用资料** (`/search/reference`) is an icon-card catalog; **对战资料** (`/search/companion`) is one calculator shell (matchup / stats / damage / blind-spot).
- **常用资料 cards:** moves, abilities, locations, natures, egg groups, items, weather, terrain, status, regional dex, silhouette quiz, plus Sleep tools on the same page.
- Moves filter by all 18 types; abilities, natures, egg groups, weather, and status expose compact category filters that intersect with text search. Items keep their existing categories; terrain stays ungrouped because it has only four entries.
- Reference → **structured detail** + drill-down to dex filter (move / ability / egg group).
- `/search?q=` deep link supported.
- **Multi-word species search** (`dex_search_terms.dart`). Each whitespace-separated word resolves to one constraint through an alias table (神 / 传说 / legendary all reach the legendary tag); words of different kinds AND. Single-valued kinds (body style, colour, generation, size) OR with each other, because a species holds exactly one of each and ANDing two could only return nothing — that is what lets 「棕 红」 stand in for the orange the in-game palette lacks. Types and tags are genuinely multi-valued and still AND, so 「火 飞行」 means the dual type.
- An alias never suppresses a text match: 「鱼」 resolves to the fish body style **and** still finds 鲤鱼王. Genus is searchable because it rides on the summary.
- **Stackable dex axes** (`DexFilter`): body style × colour (multi-select set) × relative size × generation × tag, intersected with type, ability, move and egg-group constraints plus any explicit Journey species set. Size buckets are cut from the real 1025-species height distribution (~19/29/24/16/13 %).
- Body style labels are the canonical 52poke names. The eight species reclassified in Gen VI (绿毛虫 / 独角虫 / 刺尾虫 / 结草儿 / 结草贵妇 / 无壳海兔 / 海兔兽 / 克雷色利亚 — all present in HGSS) match under **both** the current and the pre-Gen VI body style.

### Pokémon Sleep tools
- v0.8.11 replaces the link-only Search section with a reachable `/search/sleep-tools` secondary page while retaining Neroli’s Lab website, guide, and documentation links.
- Offline sleep-score estimation supports same-day and across-midnight sessions and caps at 100 after 8 h 30 min.
- Basic cooking-strength estimation exposes all 19 current ingredient base values, recipe levels 1–70, the recipe-specific bonus input, and weekday/Sunday critical references. It deliberately does not claim to be the full recipe, pot, inventory, team-production, or long-term simulator.
- Formula/value ports are pinned to Neroli’s Lab commit `cb533f240a0551da315151c310b4dbd165091672` under Apache-2.0. The complete license and upstream NOTICE ship in APK assets and are registered in Flutter’s license page. Chinese ingredient names follow the 52Poké Pokémon Sleep ingredient catalog under CC BY-NC-SA 3.0.

### Data → behavior → UI alignment audit (2026-08-08)

| Runtime data | Behavior | Reachable UI |
| --- | --- | --- |
| Parsed save metadata / rich HGSS party records / dex flags | journey merge, progress, edition auto-selection, battle handoff | Home, Team inspector, Journey, Settings, Dex status, battle calc |
| Summaries + `dex_catalog.json` | browse, search, stacked species axes | Dex and Search |
| Per-species details + forms | type/stat/ability/obtain/move/evolution planning | Four detail tabs + form selector |
| `version_availability_index.json` | evolution/breeding/trade missing classification | Dex progress filter + Journey assistant |
| `location_index.json` | selected-version area tree and save-location match | Compact Location Dex grid/sheet + Journey card/page |
| Moves + `move_version_matrix.json`; items + `item_version_matrix.json`; abilities, natures, egg groups, weather, terrain, status | selected-game filtering, scoped prices, reference search/detail and supported species drill-down | Search reference catalog, Team inspector, battle calc + configurable app shortcuts |
| `media_catalog_52poke.json` | form-aware art/animation/cry candidates | companion, picker, media resource page |
| `app_config.json` + pinned Sleep formula/value constants | remotely updateable external links plus deterministic offline calculations | Search → Pokémon Sleep section → dedicated secondary page |

`form_media_audit.json`, `item_media_audit_v19.json`, attribution files,
`games.json`, and `types.json` are bundle verification/build provenance rather
than dormant product features; they intentionally have no raw end-user page.
The audit removed unused `DexFilter.natureSlug` / `itemId` states instead of
advertising filters with no implementation. No confirmed runtime feature is
left without a UI entry after this pass.

Human-visible attribution is maintained in root `CREDITS.md`,
`THIRD_PARTY_NOTICES.md`, and Settings → “关于 TitoDex · 数据来源与许可”.
Settings also exposes Flutter's package notices plus the explicitly registered
Allo and Nunito OFL and PokéSprite MIT licenses. The always-visible Settings notice states
that TitoDex is an unofficial learning/personal-play tool with no affiliation,
authorization, sponsorship, or endorsement by Nintendo, Creatures, GAME FREAK,
The Pokémon Company, or their affiliates.

**Attribution correction (2026-08-10):** source metadata now uses 52poke's
official CC BY-NC-SA 3.0 site license, PokeAPI/PokeAPI api-data BSD-3-Clause,
and treats PokeAPI/sprites/official media as rights-varying instead of applying
an unsupported blanket Creative Commons claim. The preserved v19 object set still carries historical
attribution text; live v20 adds corrected metadata without overwriting v19 objects.

### Earlier release-line history (superseded where noted above)
- v0.9.6: makes Team/Search predictive back follow, cancel and commit from actual Android gesture progress; delays the Home-to-Dex shared-art collapse until commit; expands Journey ink across the full card; and prevents covered text fields from reclaiming focus after route return.
- v0.9.5 rebuild: keeps matte Solid Plastic and sprite-only forward entry, removes the competing Dex-specific edge-slide controller, and routes all Pokémon details through the standard Material predictive-back transition without interactive Hero flights.
- v0.9.4: keeps Dex grid Heroes discoverable on device, expands the exact card Sprite into a geometry-aligned detail header, restores expressive predictive back, removes the side-page background flash, and keeps rotating Ask TitoDex copy pinned without duplicate sparkles.
- v0.9.3: turns the Dex Sprite into one continuous shared element, removes blank detail/artwork replacement frames, keeps reference and Team first paint stable, and unifies the expandable Ask TitoDex status pill with its save-context badges.
- v0.9.2: gives Dex details a dedicated stationary-list shared-element route, preserves the populated grid through real Android predictive-back start/update/commit events, and moves Team detail/index reads behind a lightweight shell and one bounded reveal with shared per-party data.
- v0.9.1: keeps pixel artwork proportional during the Home-to-Dex expansion, moves the actual creature sprite between list and detail, removes stale artwork beneath selected forms, smooths secondary-list settling, crossfades assistant waiting copy without overlap, and keeps the save-aware status bar pill-shaped.
- v0.8.20: adds catalog-pinned per-game Journey data downloads with atomic replacement, resolves answer entities from installed runtime data and stable IDs, opens move/ability/item details directly, and keeps V20 structured facts eligible for allowlisted online verification while retaining deterministic offline fallback.
- v0.8.19: renders streamed and completed assistant Markdown as safe headings, emphasis, lists and horizontally scrollable tables; keeps citation URLs exclusively in the expandable evidence sheet; cleans legacy inline source footers from display and follow-up context; and makes the Worker return clean answer bodies alongside structured sources.
- v0.8.18: removes stray right-angle decorations, frees the companion sprite from its box, refines the paper/shimmer/action-chip styling, and progressively streams bounded verified answer deltas while preserving legacy JSON responses and deterministic local fallback.
- v0.8.17: gives Ask TitoDex a lighter modern conversation surface with companion/shimmer/reveal motion and compact expandable citations; replaces stacked status cards with three independent connection/history/game controls, adds confirmed local history compression/clearing and in-page edition switching, and preserves Poké Ball/backpack/sparkle/bolt entity ActionChips.
- v0.8.16: makes the entire assistant a disclosed opt-in with no disabled-page placeholder; fixes save-location answer hijacking, broadens Dex-bundle and allowlisted Tavily/DeepSeek retrieval, keeps 50 local Q&A pairs with six-pair same-game follow-up context, automatically follows the newest question and answer, exposes grouped active connections with full source Credits, and adds entity deep links.
- v0.8.15: compacts Ask TitoDex into a chat-first layout with a 4/4 status popup and companion search motion; isolates selected-game save context; adds Tavily allowlist retrieval and audited Violet newcomer/Paradox answers while retaining Qwen evidence verification and deterministic fallback.
- v0.8.14: makes Ask TitoDex observable with a connection card, per-answer route/model/source chips and companion waiting motion; expands reviewed multi-game retrieval and hardens bounded-source Qwen answers with exact-version move values, support gating and a second verification pass.
- v0.8.13 rebuild (versionCodes 158/159): embeds Journey Assistant and its reviewed HGSS seed in the host, removes the second-APK feature gate, and retains legacy 1.0.0 read compatibility.
- v0.8.13: ships the optional Journey Assistant 1.0.0, save-first local fuzzy matching, audited BGE-M3 retrieval and Workers AI Qwen fallback for three HGSS blocker chains; rotates the Android signer after legacy material was found in public history.
- v0.8.12: enlarges and rebalances the immersive RG home Trainer Card, gives normal handheld Journey metadata two readable lines with a compact fallback, adds small top/bottom optical insets, and consolidates obsolete handoffs, phase plans, UI fragments and one-shot CDN workflows into current canonical documentation plus Git history.
- v0.8.11: adds offline Pokémon Sleep score and basic cooking-strength tools from a pinned Neroli’s Lab commit, bundles its Apache-2.0 license/NOTICE, and completes the attribution correction across 52Poké, PokeAPI/sprites, PokéSprite, Nunito, game icons, generated media metadata, Settings, and public documentation.
- v0.8.10: expands fixture-verified HGSS sync into rich party and trainer data, corrects current/max HP parsing, keeps the Dex route mounted and its return position stable across nested detail navigation, and makes complete data/media credits plus the unofficial-project notice visible in Settings and both READMEs.
- v0.8.9: repairs media resource management and adds retry; makes companion positioning full-screen and smooth; scopes items, prices, moves and mechanics to the selected game/generation; compacts Location Dex into a missing-first drill-down; and connects parsed party abilities/moves/evolution routes to Team and quick damage. HGSS shows separate Johto/Kanto badge progress, Journey sync time is corrected, and exact HeartGold/SoulSilver selection is no longer represented by a hard-coded SoulSilver team heading.
- v0.8.8: completes the three-phase correctness and UI closure: hardened l10n/release source binding, configurable Android app shortcuts, location dex, mechanics-aware evolution planning, improved save parsing and fixture gates, canonical Chinese dex axes, explicit battle assumptions, and a Journey save assistant that connects location, party evolution and exact-version completion data. Runtime data-to-UI alignment is audited and covered by 373 Flutter tests.

Earlier release history belongs in [RELEASES.md](RELEASES.md), [ROADMAP.md](../ROADMAP.md),
GitHub Releases, and Git history; this agent context keeps only the active release line.

### Not shipped / partial
- Beyond the IV/EV inputs already exposed in stat calc: full competitive damage calculator, dedicated IV workflow, usage rankings, and simulator parity.
- More reviewed real-save fixtures beyond the bundled SoulSilver save. The manifest-driven fixture matrix is ready for maintainer-provided saves.

> Cloud sync was dropped as a direction (2026-07): TitoDex stays local-first. Journey JSON import/export remains the portability path.

---

## Architecture (Flutter)

```
flutter/lib/
  app.dart                    # GoRouter, bootstrap, offline/update prompts
  features/
    app_update/               # GitHub APK update checks/downloads
    onboarding/               # first-run eligibility
    app_shortcuts/            # dynamic and pinned trainer Home shortcuts
    extensions/               # Ask TitoDex and legacy data compatibility
    trainer/                  # trainer identity
    dex/                      # PokeAPI, offline cache, CDN installer, l10n update
    journey/                  # JourneyRepository
    parser/                   # PokemonSaveParser, HgssParser, hgss_map_list
    save/                     # SaveSyncService, SaveFileRepository, document URI source
    companion/                # Battle math, type relations
    game/                     # GameEdition, regional dex
  config/app_config.dart      # Offline-first app configuration
  l10n/                       # app_zh.dart, game_zh.dart, zh_catalog.dart
  pages/                      # home, dex, search, settings, battle calc
  widgets/                    # DeviceShell, dex_reference_detail, …
```

**Routing:** `/`, `/team`, `/journey`, `/dex`, `/dex/:id`, Dex sub-routes
(`moves`, `abilities`, `locations`, `quiz`), `/search`, `/search/reference`,
`/search/companion` (and legacy companion sub-paths), `/search/sleep-tools`,
`/search/reference/json`, `/journey/ask`, `/settings`, and Settings
media/companion-position sub-routes.

**Dex offline dir** (`dex_offline/` in app documents): mirrors CDN bundle — see [CLOUDFLARE_DEX_CDN.md](./CLOUDFLARE_DEX_CDN.md).

**Reference-data priority:** a complete/preferred offline install reads `dex_offline/` first and only uses CDN for a missing file; Lite reads CDN first and falls back to any local cache. The Offline APK seed is installed into `dex_offline/` before it is used.

---

## Dex CDN (maintainers)

| CDN prefix | Bundle version | Species |
| --- | --- | --- |
| `/v2/` | v4 | 493 (legacy) |
| `/v3/` | v5 | 1025 (rollback / older clients) |
| `/v4/` | v6 | 1025 + forms + exact-version modern encounters (rollback) |
| `/v5/` | **v20** | current — v19 audited form media and complete item text/icons + v20 reference/gameplay projections and bounded Worker shards |

Bundle v19 was built with `tools/patch_dex_bundle_v19_items.py`,
`tools/audit_item_media_v19.py`, `tools/verify_dex_v19_items.py`, and the
version-specific `.github/workflows/upload-dex-bundle.yml`. That workflow
requires live v18 as its base and must not be used to republish now that live
production is v20. The v20 path
`.github/workflows/release-dex-bundle-v20.yml` published the current bundle: it
bound the approved live v19 manifest/archive/staging to a frozen candidate,
fully read back every versioned `/v5/` object, then switched and publicly
verified the root manifest in a separate protected phase. Its rollback workflow
restores only the saved v19 root manifest and never deletes objects or touches `/v4/`.

- Config: `flutter/lib/features/dex/dex_cdn_config.dart` (compile-time `TITODEX_DEX_*` env).
- **Do not** paste production CDN URLs in public README / release notes.
- **Bundle version and CDN prefix are decoupled.** Every release since v7 patched in place over the same `/v5/` prefix; immutability applies to individual object keys, not the prefix. Reading `/v5/` as "bundleVersion 7" wrongly implies a new `/v6/` is needed.
- Historical v14 compact-media seed: `python3 tools/patch_dex_bundle_v14_compact_media.py`. It byte-compares all 1,340 `artwork/` files against their `sprites/` peers before removing only the duplicate archive copies; loose online artwork remains in R2. v0.9.0 no longer reuses that seed: the Offline APK embeds the current verified v20 archive.
- Body style / colour / growth rate / habitat Chinese labels are canonical in `data/l10n/zh/dex_axes.json`; Flutter's fallback map is generated from it. New bundle builds persist labels beside slugs, while v19 remains compatible through the APK fallback.
- Release order: upload and verify every immutable `/v5/` object, then update root `bundle-manifest.json` last. Never overwrite or delete `/v4/`. Clients only upgrade when `remote.bundleVersion > local.version`.
- Worker state uses a dedicated `MANIFEST_KV` namespace for hot manifest cache and last health/dispatch records; never bind the unrelated `FODI_CACHE`.
- Secrets: [PERMISSIONS.md](./PERMISSIONS.md) — `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID` (and optional `R2_*` for bulk upload).

---

## Build, test, release (RG APK)

```bash
cd flutter
flutter pub get
flutter test --no-pub           # regression gate
flutter build apk --release --target-platform android-arm64  # v0.9.18: 29.13 MB Lite / 95.25 MB Offline
../tools/verify_release_apk.sh build/app/outputs/flutter-apk/app-release.apk
cp build/app/outputs/flutter-apk/app-release.apk ../releases/TitoDex-<ver>-lite-rg-arm64.apk
```

| Rule | Detail |
| --- | --- |
| ABI | arm64-v8a Flutter runtime; small plugin helpers may include other ABIs |
| Filename | `releases/TitoDex-<ver>-{lite,offline}-rg-arm64.apk` |
| SDK | compile/target 36, min 24 |
| Size | Artifact-dependent; verify contents, ABI and signer, not a historical size estimate |
| Signing | `flutter/android/key.properties` + upload keystore |

Full checklist: [RELEASE_BUILD.md](./RELEASE_BUILD.md).

Bump `flutter/pubspec.yaml` **before** building. Tag `v<x.y.z>` + GitHub Release with APK asset.

---

## iOS platform (merged source, Android-only distribution)

Same codebase, no diverging fork — `ios/` generated via
`flutter create --platforms=ios --org com.tito .` (bundle id
`com.tito.titodex`). Dart-side platform guards (`Platform.isAndroid` /
`kIsWeb`) keep iOS off the Android-only paths.

- **Save import (iOS)**: `file_picker` grants a short-lived temporary URL, so
  `PlatformSaveDocumentSource` persists a copy under app documents
  (`save_import/`) and re-reads from there; `release()` deletes only that
  copy. No security-scoped bookmark channel yet.
- **Emulator launcher**: iOS cannot enumerate/launch other apps; the entry
  falls through to the existing "模拟器启动目前仅支持 Android" hint.
- **Icons / launch**: `tools/render_ios_icons.py` (Pillow) renders the AppIcon
  set from the Android adaptive-icon vector; launch screen is solid deep blue
  `#2F4361` matching Android.
- **Info.plist**: display name `TitoDex`,
  `NSPhotoLibraryUsageDescription` for trainer-avatar picking (gallery only).
- **Last iOS build verification (2026-07-23, v0.7.0)**: `pod install`,
  `flutter analyze`, 215 Flutter tests, and
  `flutter build ios --no-codesign --release` under Xcode 27 (27.6 MB
  Runner.app). v0.9.18 passes the shared Dart suite, but its iOS no-codesign
  build has not been repeated; generated Pods/build files are not committed.
- Signing, IPA, TestFlight, and App Store distribution are intentionally not
  part of the Android release and require an Apple Developer account.

---

## Cloud agent / VM environment

- **Flutter 3.44+** at `~/flutter/bin` (on PATH in login shells).
- **Web** is the default dev target when no Android SDK; `flutter run -d chrome`.
- **APK builds** require Android SDK + release keystore (may be unavailable in some cloud VMs).
- `flutter pub get` on startup (the old root npm mock was removed in the 0.6.5 cleanup).

Every route owns a `Scaffold`, so Settings, Search and Dex sub-pages participate in web smoke coverage. Android RG remains the real shipping target.

**Known baseline:** `flutter analyze --no-pub` is expected to be clean;
`flutter test --no-pub` is the regression gate.

**Current source verification is recorded per change.** Regression gates are
`flutter analyze --no-pub`, full `flutter test --no-pub`, Python tool tests,
Journey Assistant Worker typecheck/Vitest/dry-run, bundled-data byte equality,
legacy companion Gradle checks, and physical-device host update tests.
Release artifacts are verified through the Android release workflows;
the optional extension is additionally checked for the same V2 signer as the host.

Optional tooling venv: `~/.venv-titodex-tools` (`tools/dex_bundle_requirements.txt`).

---

## Contributor guardrails

### Do
- Product code lives in **`flutter/`**, including Android native code when needed. Match tests to the affected layer.
- Default UI copy in **Chinese** (`app_zh.dart`, `game_zh.dart`).
- Write commits and pull requests in **English**. GitHub Release titles and
  bodies are **Simplified Chinese by default**, following `docs/RELEASES.md`;
  keep the standalone English README current instead of duplicating every
  release note bilingually.
- Prefer small, focused diffs; match existing patterns.
- Run checks appropriate to the change; App releases require analysis and the full Flutter suite. Documentation-only changes require consistency/link checks.
- Follow [CONTRIBUTING.md](CONTRIBUTING.md): configure hooks, preserve human attribution, push a `code/` branch and pass `Commit authorship` before updating main. Do not merge pre-cleanup history back; historical release tags and artifact source SHAs remain unchanged.

### Do not
- Runtime-fetch 52poke/PokeAPI for zh catalog in the app.
- Put hand-drawn nav icons on CDN (APK assets only).
- Expand TitoDex into a full wiki mirror or competitive simulator without an explicit product decision.
- Overwrite manual journey timeline on save import without merge rules ([PARSER_PROPOSAL.md](./PARSER_PROPOSAL.md)).
- Publish private CDN base URLs in user-facing copy.

---

## Localization

- UI: `lib/l10n/app_zh.dart` + `lib/l10n/app_en.dart`
- Locale: OS / Android per-app language via `lib/l10n/app_locale.dart` (no in-app switch)
- Game terms / locations: `lib/l10n/game_zh.dart`
- Zh catalog runtime: `lib/l10n/zh_catalog.dart` (offline l10n first)

### English follow-ups (not claimed done)

Chrome follows the OS / Android per-app language. These surfaces may still
read as Chinese in an English UI and are a later pass — do not treat them as
regressions of the 0.9.15 language work:

- Stored companion name is `nameZh` only (Ask TitoDex loading / home sticker)
- Journey Assistant Worker answers stay Simplified Chinese
- Dex flavor text, location catalog, and many move/ability prose strings fall back to source language
- Search aliases and parser / `progression_hints` matching stay Chinese on purpose (playthrough matching)

---

## Human documentation index

| Doc | Purpose |
| --- | --- |
| [README.md](../README.md) | 中文项目介绍与快速开始（默认） |
| [README.en.md](../README.en.md) | Maintained English project overview |
| [ROADMAP.md](../ROADMAP.md) | Release history & what's next |
| [RELEASES.md](./RELEASES.md) | 中文优先的 GitHub Release 文案规范与近期历史 |
| [ARCHITECTURE.md](./ARCHITECTURE.md) | Technology choice, structure and platform boundaries |
| [CONTRIBUTING.md](./CONTRIBUTING.md) | Human attribution, required checks and history migration |
| [APP_UPDATE_AND_ONBOARDING.md](./APP_UPDATE_AND_ONBOARDING.md) | App updater, onboarding and trainer shortcuts |
| [ASK_STRUCTURED_DATA.md](./ASK_STRUCTURED_DATA.md) | Resource queries and final fact ownership |
| [JOURNEY_ASSISTANT.md](./JOURNEY_ASSISTANT.md) | Assistant flow and privacy |
| [FIRST_OPEN_LOADING.md](./FIRST_OPEN_LOADING.md) | Loading behavior and original performance audit |
| [RELEASE_BUILD.md](./RELEASE_BUILD.md) | APK checklist |
| [CLOUDFLARE_DEX_CDN.md](./CLOUDFLARE_DEX_CDN.md) | R2 / Worker / bundle layout |
| [DEX_BUNDLE_V20.md](./DEX_BUNDLE_V20.md) | v19-read-only v20 build, protected publication, provenance and stable entity-index contract |
| [PERMISSIONS.md](./PERMISSIONS.md) | GitHub Actions secrets |
| [DESIGN_SYSTEM.md](./DESIGN_SYSTEM.md) | Visual, typography, layout and interaction rules |
| [PARSER_PROPOSAL.md](./PARSER_PROPOSAL.md) | Save parser design |

Completed plans and handoff notes are consolidated into this file, `ROADMAP.md`
and Git history rather than kept as parallel documentation.

---

## Communication

- Product discussions and public Release Notes use **Chinese** by default;
  commits and pull requests use English. The root README is Chinese and links
  to the maintained English edition.
- When unsure between reference breadth and playthrough utility, choose **playthrough utility**.
