<!--
Sync Impact Report
- Version change: 1.4.1 → 2.0.0 (MAJOR: principles II and VI redefined, V changed)
- Reason: Osman adopted design system v2 "التذكرة" on 2026-12-29 in place of "Volt"
- Modified principles:
  - I. The Repository Is the Source of Truth: names the v2 folder and the design canvas
  - II. Tokens Only, One Identity: palette "Ticket" replaces "Volt"
  - V. Arabic First, Adaptive, Accessible: new width classes, one look with native behaviour,
    web equals mobile, two size exceptions
  - VI. Design Source: the design canvas replaces Figma
- Modified sections: Product Constraints (Cairo 800 added)
- Added sections: none
- Removed sections: none
- Templates and guidance:
  - ✅ .specify/templates/*: no edit needed
  - ✅ CLAUDE.md, docs/decisions.md and docs/BRD.md: updated in the same pull request
  - ✅ .claude/skills/design-check/SKILL.md: marked paused
- Deferred TODOs: the code still runs on the v1 tokens until step 2 of
  docs/design-system-v2/handoff.md; design-check needs a rewrite for the canvas
-->
# Sprint (سبرنت) Constitution

## Core Principles

### I. The Repository Is the Source of Truth
`docs/` wins over the design canvas, over Figma and over the claude.ai artifacts. The design
system is `docs/design-system-v2/`; `docs/design-system/` (v1) only feeds the generated code until
the move in `docs/design-system-v2/handoff.md` replaces it. Any change to requirements, tokens or
components lands in this repository first, through a pull request; the canvas and Flutter follow.
Every spec cites the BRD
IDs it covers (`US-xx`, `FR-xx`, `BR-xx`). A decision recorded in `docs/decisions.md` MUST NOT be
reopened without Osman, and a new decision MUST be added there with its date and reason.
Rationale: one source prevents three conflicting copies (repo, canvas, code).

### II. Tokens Only, One Identity
Colours come from `SprintColors` (a `ThemeExtension` with light and dark instances); spacing,
radius and size from `SprintSpacing`, `SprintRadius`, `SprintSize`; durations and curves from
`SprintMotion`; type from the token text styles. Token names are identical in `tokens.json`
and Flutter. Widgets MUST NOT contain hex colours or magic numbers. Palette
"Ticket": `primary` only for the single main action per screen, and `primary-ink` when it is text
or an icon; `selected` for what is chosen; `danger` for errors and `success` for done, always with
a word or an icon. The cut ticket (body, stub and a real notch) is the shape bookings, payment,
sign-in and sessions share. QR modules are always dark on white. Dark lifts surfaces instead of
using shadows.
Rationale: tokens are what keep the brand identical across platforms and themes.

### III. Settings, Not Constants
Every number or behaviour the BRD marks as a setting (booking window, capacity, booking mode,
hold minutes, cancellation cutoff, refund percent, reminder lead time, and the rest) MUST be read
from the `Settings` repository with university → facility → unit inheritance, falling back to the
BRD default. It MUST NOT be hard-coded in a screen or in logic.
Rationale: the business rules are not final and must change without code changes.

### IV. Every Data Source Behind a Repository
Presentation code talks only to repository interfaces (feature-first Clean Architecture). Phase
P1 ships in-memory implementations on seed data, and the real backend replaces them without
touching presentation code. The fake repositories MUST enforce the same availability, conflict,
pricing, refund and permission rules the backend will, because the server is the future source
of truth. `PaymentProvider` is an interface: booking code never knows which gateway answers.
Rationale: the UI is built first, and the backend (Supabase or Firebase) is decided later.

### V. Arabic First, Adaptive, Accessible
Arabic RTL is the default and English the second language; all strings live in l10n files.
Layout follows window width (compact below 600, medium 600–1023, expanded 1024 and above, large
1200 and above), never device names, and respects foldable hinges while keeping state. Navigation,
titles, menus and dialogs are Sprint's own and look the same everywhere, while back gestures,
scroll physics, haptics, page transitions, switches and loaders follow the platform; iOS MUST NOT
look like Material. The web launches first and MUST NOT differ from mobile: wide windows place the
same screens side by side and change nothing in their words or steps. Copy uses a
light Egyptian dialect with no imperative verbs, Western digits, 12-hour time, and
"120 ج.م" / "EGP 120". Interactive targets are at least 48dp; every state carries a word or an
icon, never colour alone; text scales to 300% (about AX5 on iOS) with a global safety clamp at 3.0
and a minimum size of 12, except the tab label (11) and the day name (10); animation respects the
reduce-motion setting. Two tests MUST pass in CI: a token contrast test over the colour pairs in
`tokens.json` (text 4.5:1, controls and focus 3:1, in both themes), and a no-truncation text test
that fails when any text is cut with an ellipsis at text scale 1.0, 1.5, 2.0 and 3.0 (refactor 000,
decisions C1, T1 and H2). Two exceptions: an app bar title, which may end in "…" the platform's
way only when the full name shows in the page body and screen readers read it in full (decision T3),
and a field placeholder, which may end in "…" after three lines at text scale 3.0 only (decision T4).
Rationale: the users are Egyptian university students on every kind of device.

### VI. Design Source
The live source for screens is the design canvas named in `CLAUDE.md` § Design source; Figma stops
at v1. Tokens, rules and components live in `docs/design-system-v2/` and win over the canvas
(Principle I). `screens-map.md` lists the screens and points to their files; specs hold only that
pointer and MUST NOT describe a screen.
- Before specify, and before each step of the move from v1, the screens are read from the canvas
  copy and compared with the BRD. Osman decides each gap: fix the design, change the BRD, or
  continue with a note.
- The canvas copy (`canvas/` and `screens/`) is on Osman's machine and not in git. When it is
  missing, or older than the canvas, implementers stop and ask Osman; they MUST NOT guess a screen.
- After implementing, design QA compares the running app with the canvas before the pull request is
  opened.
- New strings are taken word for word from the canvas. Names, prices and numbers on it are samples.
- The canvas is Arabic only, and Dark is drawn for the phone only. English, and Dark on wide sizes,
  are checked in the running app, on top of the test matrices (refactor 000, decision E1).
Rationale: one live screen source avoids stale screen descriptions, and a local copy lets every
session build from the design's own numbers instead of guesses.

## Product Constraints

- Stack: Flutter, Riverpod (codegen), Freezed, GoRouter, Clean Architecture, feature-first.
- Phase P1 is for the thesis demonstration. Payments run in sandbox or test mode only. There is
  no SMS and no paid service: notifications are push and in-app, and account confirmation and
  password reset go by email.
- There is no AI, no cash payment and no no-show penalty in the system.
- Fonts are bundled static-weight assets: Cairo only (400, 500, 600, 700, 800) for every text style,
  including headings, buttons, numbers and booking codes (decisions.md, 2026-11-15). Every
  `TextStyle` sets its token `height`.
- Motion is mostly code, timed by `SprintMotion`. Lottie is used only for booking and payment
  success, payment failure and empty states, plays once and stays within 100KB. No GIF or video.
- Times display in Africa/Cairo and are stored in UTC.

## Development Workflow

- Spec Kit is followed strictly in order: specify → clarify → plan → tasks → implement.
- Every UI-only feature spec has a mandatory "Out of scope" section listing backend, real
  payments, SMS and anything from P2.
- One branch and one pull request per feature. History MUST NOT be rewritten: no force-push and
  no rebase of shared branches. `main` and `develop` are protected and change only by pull request.
- Commit messages and pull request descriptions reference BRD IDs.
- `develop` deploys to GitHub Pages through CI. A pull request and a publish require static
  analysis, all automated tests and a web build to pass.
- Osman decides and reviews; Claude Code plans and reviews; OpenCode implements. When something
  is not settled in the BRD (§11) or in `docs/decisions.md`, ask Osman instead of guessing and
  record the assumption in the spec's clarify step.

## Governance

This constitution supersedes other practices. Every plan and pull request MUST check compliance
with it, and any deviation MUST be written in the plan's complexity section with a reason.
Amendments require a pull request that updates this file, states the reason, and is approved by
Osman; changes to what a principle means also update `CLAUDE.md` and `docs/decisions.md` in the
same pull request. Versioning follows semantic rules: MAJOR for removing or redefining a
principle, MINOR for adding a principle or materially expanding one, PATCH for wording fixes.
`CLAUDE.md` is the runtime guidance for day-to-day work and is kept consistent with this file.

**Version**: 2.0.0 | **Ratified**: 2026-11-10 | **Last Amended**: 2026-12-29
