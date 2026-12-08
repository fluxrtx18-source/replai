# ReplAI · Figma handoff — 4C Midnight Editorial system v1

- File: [ReplAI Figma](https://www.figma.com/design/6qQkUk6xh5pFLEFpGsRMJr/ReplAI) (`6qQkUk6xh5pFLEFpGsRMJr`)
- Date: 2026-12-08
- Named version: **"4C System v1"**. The plugin API cannot save versions (`saveVersionHistoryAsync` is not supported), so save it by hand: File → Save to version history.
- Modes: dark only (the app forces dark). Type collection `ReplAI / Type` has the modes **Default** (`100:1`) and **AX3** (`100:2`, Accessibility XXXL).
- PNG exports in this folder: `figma-library.png`, `figma-screens.png`, `figma-handoff.png`.
- **This file is authoritative.** After the Figma call budget ran out, a code audit (Codex) corrected five points here: screen margin, the restore label, when Continue is enabled, the unavailable-plans messages, and today's VoiceOver behavior. The Figma Handoff board (`111:1096`) still shows the older wording for these five points.

## Pages

| Page | Node | Content |
|---|---|---|
| 1 Library | [`100:2`](https://www.figma.com/design/6qQkUk6xh5pFLEFpGsRMJr/ReplAI?node-id=100-2) | Foundations board `102:740`, components board `102:487` |
| 2 Screens & Prototype | [`100:3`](https://www.figma.com/design/6qQkUk6xh5pFLEFpGsRMJr/ReplAI?node-id=100-3) | 25 frames in 6 sections, 43 prototype links, 4 flows |
| 3 Handoff | [`100:4`](https://www.figma.com/design/6qQkUk6xh5pFLEFpGsRMJr/ReplAI?node-id=100-4) | Handoff board `111:1096` (the same content as this file) |
| Phase B · archive | `51:2` | Old source, read-only reference |

## 1. Semantic tokens (collection `ReplAI / Semantic`)

| Figma variable | ID | Swift (`ReplAI/Design/AppDesign.swift`) | Use |
|---|---|---|---|
| surface/base | 100:6 | `Color.background` | screen backgrounds |
| surface/raised | 100:7 | `Color.surface` | cards, plan rows, badges |
| surface/overlay | 100:8 | — | sheets, alert body |
| text/primary | 100:9 | `Color.textPrimary` | body and titles |
| text/secondary | 100:10 | `Color.textSecondary` | captions, legal, hints |
| text/on-accent | 100:11 | — | label on an accent fill |
| accent/primary | 100:12 | `Color.accent` / `accentText` | CTA, selection, links |
| border/subtle | 100:13 | `Color.border` | card strokes, dividers |
| status/danger | 100:14 | system `.red` (`PaywallFooterView.swift:17`), no token yet | purchase / restore errors |
| radius/card · radius/control | 100:15 · 100:16 | `Radius.sm` (10) · no token (8) | corner radii |
| space/xs … xxl · space/screen | 100:17–22 · 100:23 | `Spacing.xs … xxl` (4/8/16/24/32/48). Screen margin: Figma 24; code today `Spacing.md` (16): `HomeView.swift:28`, `PaywallView.swift:27`, `AnalysisResultsView.swift:46` | gaps and paddings |

The library and the screens are bound to these variables. The only unbound paint is the alert scrim (`#000` at 50%), which is the system alert dimming and is not tokenized.

**The names map, but the values do not yet.** `AppDesign.swift` still holds the old purple palette: background `#11111A`, accent `rgb(0.52, 0.32, 0.95)`, and `.rounded` fonts. The 4C values (surface/base `#1b1917`, accent/primary `#d29a77`, serif titles in New York and mono numbers in SF Mono) replace them in the code redesign. That redesign also adds `status/danger` and `text/on-accent` as tokens.

### Contrast (computed from the variables, WCAG 2.x)

| Foreground | Background | Ratio | Result |
|---|---|---|---|
| text/primary | surface/base | 15.08 | pass |
| text/primary | surface/raised | 13.07 | pass |
| text/secondary | surface/base | 8.44 | pass |
| text/secondary | surface/raised | 7.32 | pass |
| accent/primary | surface/base | 7.20 | pass |
| text/on-accent | accent/primary | 7.20 | pass |
| status/danger | surface/base | 6.90 | pass |
| accent/primary | surface/raised | 6.24 | pass |

### Type

- 25 text styles, each named `ReplAI/T/<iOS text style>/<design weight size>`, for example `ReplAI/T/headline/Sans Semibold 17`.
- Each style's font size is bound to `type/<style>/<size>`. Default mode uses the design size. AX3 mode uses size × (Apple AX3 size / base size): caption2 11→29, caption 12→32, footnote 13→33, subheadline 15→36, callout 16→38, body and headline 17→40, title3 20→43, title2 22→44, title 28→48, largeTitle 34→52.
- SwiftUI: `.font(.system(.<style>, design: …))`, or `Font.custom(name, size:, relativeTo: .<style>)` for custom sizes. The status bar is not a text style and never scales.

## 2. Components → SwiftUI (manual Code Connect)

The same mapping is in each component's description, which shows in Dev Mode.

| Component | Node | Variants / properties | SwiftUI |
|---|---|---|---|
| Reply card | 102:492 | State=Unlocked/Locked/Copied | `ReplyCardView` — `ReplAI/Features/Analysis/ReplyCardView.swift:4` |
| Primary button | 102:526 | state variants | `MainActionButton` + `MainActionButtonLabel` — `ReplAI/Features/Home/MainActionButton.swift:6`; Continue button in `PaywallView` |
| Plan row | 102:542 | State=Default/Selected | `PlanRowView` + `SelectionIndicator` — `ReplAI/Features/Paywall/PlanRowView.swift:4`, `:118` |
| Step row | 102:570 | Number, Step (TEXT) | `StepRowView` — `ReplAI/Features/Home/StepRowView.swift:3` |
| Usage badge | 102:574 | — | `UsageBadgeView` — `ReplAI/Features/Home/UsageBadgeView.swift:4` |
| Status bar | 102:589 | — | system; not built in code |
| Nav bar | 102:613 | Type=Sheet/Paywall/Action/Home | NavigationStack toolbar in `HomeView`, `AnalysisView`, `PaywallView`, `ActionView` |
| Paywall header | 102:618 | — | `PaywallHeaderView` — `ReplAI/Features/Paywall/PaywallHeaderView.swift:3` |
| Feature row | 102:627 | Divider=On/Off | `FeatureRowView` — `ReplAI/Features/Paywall/FeatureRowView.swift:3` (inside `PaywallFeaturesCard`) |
| Paywall footer | 102:670 | State=Default/Restoring/Error/Notice; Message (TEXT) | `PaywallFooterView` — `ReplAI/Features/Paywall/PaywallFooterView.swift:3` |
| Loading stages | 102:679 | Stage=Reading/Analyzing | `LoadingView` — `ReplAI/Features/Analysis/LoadingView.swift:3` |
| Error state | 102:688 | Title, Message (TEXT) | `AnalysisErrorView` (ContentUnavailableView) — `ReplAI/Features/Analysis/AnalysisErrorView.swift:3` |
| Summary card | 102:701 | State=Locked/Unlocked | `AnalysisSummaryCard` — `ReplAI/Features/Analysis/AnalysisSummaryCard.swift:4` |
| Badge | 102:711 | Kind=Best Value/Savings/Suggested | `BadgeView` — `ReplAI/Features/Paywall/PlanRowView.swift:103`; Suggested pill in `ReplyCardView` |

## 3. Screens (page `100:3`)

| Section | Frame | State id | Node |
|---|---|---|---|
| Home | Home — free | home.free | 103:488 |
| Home | Home — subscribed | home.subscribed | 106:1017 |
| Home | Home — photo load error | picker.err.unreadable | 106:1071 |
| Analysis | Loading — reading | loading.reading | 103:607 |
| Analysis | Loading — analyzing | loading.analyzing | 103:627 |
| Analysis | Analysis — error | error.vision.noText | 103:647 |
| Results | Results — free (locked) | results.free | 103:670 |
| Results | Results — premium | results.premium | 103:698 |
| Results | Results — premium, copied | results.copied | 103:723 |
| Paywall | Paywall — default | paywall.default | 103:749 |
| Paywall | Paywall — plans loading | paywall.loading | 103:793 |
| Paywall | Paywall — plans unavailable | paywall.failed | 103:837 |
| Paywall | Paywall — purchasing | paywall.purchasing | 103:882 |
| Paywall | Paywall — purchase error | paywall.purchaseError | 103:926 |
| Paywall | Paywall — pending (Ask to Buy) | paywall.pending | 103:2481 |
| Paywall | Paywall — restoring | paywall.restoring | 103:971 |
| Paywall | Paywall — restore: none found | paywall.restore.none | 103:1016 |
| Extensions | Share — opening ReplAI | share.opening | 103:1062 |
| Extensions | Share — open failed | share.openFailed | 103:1078 |
| Extensions | Share — image cancelled | share.error | 103:1094 |
| Extensions | Action — reading | action.shell | 103:1110 |
| Extensions | Action — results (free) | action.free | 103:1128 |
| Accessibility — AX3 | Home — free · AX3 | home.free | 103:2568 |
| Accessibility — AX3 | Paywall — default · AX3 | paywall.default | 103:2609 |
| Accessibility — AX3 | Results — free (locked) · AX3 | results.free | 103:2625 |

Prototype flow starting points: **Main flow** (Home free), **Paywall**, **Share extension**, **Action extension**. Main path: Home → Loading reading → Loading analyzing → Results free. A locked card, the summary card or Upgrade opens the Paywall. Continue → Purchasing → Results premium. Restore → Restoring → None found. Try Again → Loading.

## 4. Paywall state matrix

Strings are copied from the code. The error strings below are the Release strings; Debug builds show the raw error text instead (`SubscriptionManager.swift:70`, `:96`, `:127`). Continue is enabled when `selectedProduct != nil && !isPurchasing` (`PaywallView.swift:61`); loading and errors do not disable it on their own. While no products have loaded, nothing is selected, so Continue is disabled in practice. When products arrive, the yearly plan is preselected if it exists (`PaywallView.swift:68`); otherwise Continue stays disabled until the user picks a plan. `paywall.success` and `restore.success` dismiss the sheet, so they have no screen. The cancelled states are silent. Restore is available before products load (`PaywallFooterView.swift:42`), so in the restore rows Continue depends only on whether a plan is selected.

| State | Continue | Restore | Message | Frame |
|---|---|---|---|---|
| paywall.loading | disabled (no selection yet) | enabled | spinner in the plan area | 103:793 |
| paywall.failed | disabled (no selection) | enabled | Plan area: "Could not load plans" + Retry (`PaywallView.swift:85`). Footer: "Could not load plans. Please check your connection and try again." when loading throws (`SubscriptionManager.swift:72`), or "Plans unavailable. Please try again later." when the release build gets an empty response (`SubscriptionManager.swift:62`) | 103:837 |
| paywall.default | enabled (yearly preselected; disabled if there is no yearly product until the user picks one) | enabled | — | 103:749 |
| paywall.purchasing | disabled (spinner) | enabled | — | 103:882 |
| paywall.pending | enabled | enabled | "Your purchase is awaiting approval. Premium will unlock once it is approved." (text/primary, announced) | 103:2481 |
| paywall.purchaseError | enabled | enabled | "Purchase couldn't be completed. Please try again." (system red) | 103:926 |
| paywall.restoring | enabled if a plan is selected | disabled: "Restoring..." (`PaywallFooterView.swift:34`) | — | 103:971 |
| paywall.restore.none | enabled if a plan is selected | re-enabled | "No active subscription found for this Apple ID." | 103:1016 |
| paywall.restore.failed | enabled if a plan is selected | re-enabled | "Restore couldn't be completed. Please try again." | footer variant State=Error |
| paywall.success / restore.success | — | — | sheet dismisses → Results premium | 103:698 |
| paywall.cancelled / restore.cancelled | enabled if a plan is selected | enabled | silent | 103:749 |

## 5. Accessibility

Dev Mode annotations (category "Accessibility") sit on the screens. There are 15: Upgrade, usage badge, Choose Screenshot, locked reply, Copy, summary card, plan row, Continue, footer, pending notice, loading stages, error state, and the 3 AX3 frames.

| Topic | Rule |
|---|---|
| Dynamic Type | Text never truncates. Rows that hold text wrap. Long labels wrap at a max width. Containers hug their content with a min height. AX3 frames `103:2568`, `103:2609` and `103:2625` show the result. |
| Hit targets | Every control is at least 44×44 pt: Upgrade (min size on its tap target), Close/Done, the Copy pill, Restore, the legal links and the plan rows. |
| VoiceOver | **Target:** a locked reply reads as "<Tone> reply, locked. Upgrade to unlock". **Today:** it reads as "<Tone> reply — locked" with the hint "Double-tap to upgrade" (`ReplyCardView.swift:20`). Target: the selected plan row has `.isSelected`. Paywall errors and the pending notice are already announced (`PaywallFooterView.swift:60`). `AnalysisErrorView` is not announced yet (gap). |
| Contrast | All text pairs pass 4.5:1 (see section 1). |
| Motion | The prototype uses dissolve and move-in transitions. With Reduce Motion on, use dissolve only. |

## 6. Open decisions

1. **K-3 (approved):** the paywall subtitle is "All 6 tones. Full emotional insight." The code still says "Unlimited analyses. Always the right words." (`PaywallHeaderView.swift:16`). Changing it needs a code edit and 32 translations.
2. **Home steps:** Figma 4C uses mono numbers 01/02/03 (Step row `102:570`). `StepRowView` draws the number in an accent circle. Figma is the target.
3. **Alert scrim:** `#000` at 50% is the system alert dimming and is left untokenized on purpose.
4. **Timing of the code redesign:** 1.0.1 (review prep) or 1.1. Recommended: 1.1.
5. **Results — premium, copied** (`103:723`) is a scrolling viewport, so the content below the fold is clipped on purpose.

## MCP call log

- Paid Figma MCP calls: 30 of the budget of 30, at no more than 1 per 10 s. Of these, 1 call failed and was retried idempotently.
- Work on the Library page: semantic variables, Type modes, 25 text styles and 14 components.
- Work on the Screens page: 25 frames, swaps to the library, rebinding, the prototype, three Dynamic Type passes, the AX3 frames and fixes after visual checks.
- Work on the Handoff page: annotations, the handoff board and the token-name corrections.
- Exports and checks: final PNG exports plus screenshots used for visual checks.
