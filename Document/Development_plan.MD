# Flutter Development Request — Daily Quote App

**Document Version:** 1.0 — Initial Release
**Date:** 2026-04-01
**Platform:** Flutter (iOS & Android)
**Audience:** Development Team
**Author:** Senior Lead Developer

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Core Concept & User Flow](#2-core-concept--user-flow)
3. [Feature Specification](#3-feature-specification)
4. [Design System & UI Guidelines](#4-design-system--ui-guidelines)
5. [Data Specification](#5-data-specification)
6. [Technical Specification](#6-technical-specification)
7. [Edge Cases & Acceptance Criteria](#7-edge-cases--acceptance-criteria)
8. [Project Structure](#8-project-structure)
9. [Out of Scope (v1.0)](#9-out-of-scope-v10)
10. [Deliverables & Handoff](#10-deliverables--handoff)

---

## 1. Project Overview

This document is a complete development specification for a **Daily Quote** mobile application built with Flutter. It is written for developers who have **zero prior context** on this project. Every requirement, design decision, and logic detail needed to build and ship this app is documented here. Do not make assumptions — if something is unclear, raise it before implementation begins.

### 1.1 Purpose

The app delivers a fresh, meaningful Korean quote to users every day. The experience is intentionally **minimal and distraction-free**: no accounts, no notifications, no social features. The user opens the app, reads today's quote, and can swipe through additional quotes if they wish.

### 1.2 Target Users

- Korean-speaking users looking for daily inspiration or motivation
- Anyone who wants a calm, simple reading experience with no friction

### 1.3 Design Philosophy

- **Simple over complex** — every feature that is not essential has been deliberately excluded
- **Bright and warm** — light mode only, off-white tones, paper-like feel, not clinical or cold
- **Modern and trendy** — clean typography, generous whitespace, card-stack depth effect
- **Zero backend** — the app works entirely offline; no login, no server, no analytics

---

## 2. Core Concept & User Flow

### 2.1 The Daily Quote Mechanic

The app determines which quote to show first using **today's date as a seed**:

```
startIndex = (year × 10000 + month × 100 + day) % totalQuotes
```

This ensures:

- The same quote always appears first on the same calendar date
- The quote automatically changes the next day without any user action
- The behavior is fully deterministic — no randomness, no server call required

### 2.2 User Flow

```
App Launch
    │
    ▼
Home Screen loads
    │
    ├─ Calculate today's start index from date seed
    │
    ▼
Display today's quote card
    │
    ├─ User swipes left  → next quote (index + 1, wraps around)
    ├─ User swipes right → previous quote (index - 1, wraps around)
    ├─ User taps "다음 명언" button → next quote
    └─ User taps back arrow button → previous quote
```

There is only **one screen**. No navigation stack, no tabs, no routing needed.

---

## 3. Feature Specification

### 3.1 Feature Table

| Feature               | Description                                                   | Priority |
| --------------------- | ------------------------------------------------------------- | -------- |
| Daily quote display   | Show one quote card on launch, determined by date seed        | Must     |
| Card swipe navigation | Swipe left/right to go to next/previous quote                 | Must     |
| Button navigation     | Previous (icon) and Next (full-width button) below the card   | Must     |
| Progress indicator    | A row of dots/bars showing current position in the quote list | Must     |
| Quote counter         | Text label showing current position, e.g. `3 / 30`            | Must     |
| Card stack effect     | Two faint cards visible behind the main card to imply depth   | Must     |
| Transition animation  | Slide + fade animation when navigating between quotes         | Must     |
| Category badge        | Small pill label on each card showing the quote's category    | Must     |
| Author display        | Author name + role/description below the quote text           | Must     |
| Author avatar         | Circle with the first two characters of the author's name     | Must     |
| Date display          | Today's date shown in top-right corner (`YYYY.MM.DD`)         | Must     |

### 3.2 Feature Details

#### 3.2.1 Card Swipe Navigation

- Detect horizontal drag gesture on the quote card
- Threshold: if drag distance exceeds **40px**, trigger navigation
- Swipe **left** → go to next quote
- Swipe **right** → go to previous quote
- Navigation wraps around: after the last quote, next goes to the first; before the first, previous goes to the last
- Both touch (mobile) and mouse drag (for emulator testing) must be supported

#### 3.2.2 Transition Animation

When navigating to the next quote:

1. Current card fades out and slides left (translateX: 0 → -24px, opacity: 1 → 0), duration: **220ms**
2. New card content is applied while invisible
3. New card slides in from the right (translateX: +24px → 0, opacity: 0 → 1), duration: **200ms**

When navigating to the previous quote, reverse the slide direction.

Use `AnimationController` + `SlideTransition` + `FadeTransition` in Flutter, or the `flutter_animate` package.

#### 3.2.3 Progress Indicator

- Displayed as a horizontal row of thin bars below the card stack
- Each bar represents one quote in the list
- States:
  - **Past** (index < current): muted warm gray (`#C2BFB9`)
  - **Active** (index == current): dark charcoal (`#2C2A26`), slightly wider
  - **Future** (index > current): light warm gray (`#EDE9E2`)
- Animate the color transition when navigating

#### 3.2.4 Card Stack Effect

- Three visible layers stacked vertically:
  - **Layer 1 (back):** offset `top: 12px`, `left/right: 8px`, color `#EDE9E2`, border-radius `24px`
  - **Layer 2 (middle):** offset `top: 6px`, `left/right: 4px`, color `#F5F2ED`, border-radius `26px`
  - **Layer 3 (front):** offset `top: 0`, full width, white `#FFFFFF`, border-radius `28px` — this is the interactive card
- The back layers are non-interactive decorative elements only
- Implement using a `Stack` widget in Flutter

---

## 4. Design System & UI Guidelines

### 4.1 Color Palette

| Token               | Hex       | Usage                                   |
| ------------------- | --------- | --------------------------------------- |
| Background          | `#F0EDE8` | App scaffold background, warm off-white |
| Surface primary     | `#FAFAF8` | Phone/screen background                 |
| Card white          | `#FFFFFF` | Main quote card background              |
| Card back 1         | `#F5F2ED` | Middle decorative card                  |
| Card back 2         | `#EDE9E2` | Furthest decorative card                |
| Text primary        | `#2C2A26` | Quote body text, main button background |
| Text secondary      | `#3D3B37` | Author name                             |
| Text muted          | `#AEABA4` | Date label, hint text                   |
| Text faint          | `#C2BFB9` | Swipe hint, progress future dots        |
| Category badge bg   | `#F3F0EB` | Category pill background                |
| Category badge text | `#8C8880` | Category pill text                      |
| Quote mark          | `#D4C9B8` | Large decorative quotation mark         |
| Divider             | `#F0EDE8` | Horizontal rule above author row        |
| Progress active     | `#2C2A26` | Active progress bar segment             |
| Progress past       | `#C2BFB9` | Past progress bar segment               |
| Progress future     | `#EDE9E2` | Future progress bar segment             |

> **Important:** This app is **light mode only**. Do not implement dark mode. Do not use `ThemeMode.system`. Force light theme explicitly.

### 4.2 Typography

| Element                   | Font                  | Size | Weight | Color     |
| ------------------------- | --------------------- | ---- | ------ | --------- |
| App title ("오늘의 명언") | Pretendard            | 15sp | 500    | `#1A1814` |
| Date label                | Pretendard            | 11sp | 400    | `#AEABA4` |
| Sub-label                 | Pretendard            | 11sp | 400    | `#C2BFB9` |
| Category badge            | Pretendard            | 10sp | 400    | `#8C8880` |
| Quote mark `"`            | Serif (Noto Serif KR) | 40sp | 400    | `#D4C9B8` |
| Quote body                | Pretendard            | 16sp | 400    | `#2C2A26` |
| Author name               | Pretendard            | 13sp | 500    | `#3D3B37` |
| Author sub                | Pretendard            | 10sp | 400    | `#AEABA4` |
| Next button label         | Pretendard            | 13sp | 500    | `#FAFAF8` |
| Counter                   | Pretendard            | 11sp | 400    | `#C2BFB9` |
| Swipe hint                | Pretendard            | 10sp | 400    | `#C2BFB9` |

**Font:** Flutter basic free font.

Line height for quote body: **1.75**. Enable `word-break: keep-all` equivalent in Flutter using `softWrap: true` with appropriate locale settings.

### 4.3 Spacing & Layout

- Screen horizontal padding: **20px** on each side
- Card internal padding: **28px top/bottom, 24px left/right**
- Gap between app title row and sub-label: **6px**
- Gap between sub-label and card stack: **24px**
- Gap between card stack and progress row: **16px**
- Gap between progress row and swipe hint: **20px** (implicit)
- Gap between swipe hint and nav row: **16px**

### 4.4 Border Radius

| Element                  | Radius       |
| ------------------------ | ------------ |
| Main quote card          | 28px         |
| Middle decorative card   | 26px         |
| Back decorative card     | 24px         |
| Category badge           | 999px (pill) |
| Previous button (circle) | 50%          |
| Next button              | 999px (pill) |
| Author avatar            | 50%          |

### 4.5 Screen Layout (Top to Bottom)

```
┌─────────────────────────────────────┐
│  Status bar                         │
├─────────────────────────────────────┤
│  [오늘의 명언]          [2026.04.01] │  ← top row
│  매일 새로운 영감을 만나보세요         │  ← sub-label
│                                     │
│       ┌──────────────────────┐      │
│      ┌┤                      ├┐     │  ← card stack
│     ┌┤│   [category badge]   │├┐    │
│     │││                      │││    │
│     │││  " Quote text here   │││    │
│     │││    spans multiple    │││    │
│     │││    lines as needed   │││    │
│     │││                      │││    │
│     │││  ─────────────────   │││    │
│     │││  [AV]  Author Name   │││    │
│     └┤│        Author role   │├┘    │
│      └┤                      ├┘     │
│       └──────────────────────┘      │
│                                     │
│  [▪▪▪▫▫▫▫▫▫▫▫▫▫▫▫▫▫▫▫▫▫▫▫▫▫▫▫▫▫▫]  │  ← progress bar
│                                     │
│        ← 스와이프하거나 버튼으로 →    │  ← swipe hint
│                                     │
│  [◀]  [──── 다음 명언  → ────────]  │  ← nav row
│                                     │
│              3 / 30                 │  ← counter
└─────────────────────────────────────┘
```

---

## 5. Data Specification

### 5.1 JSON Structure

Store all quotes in a single JSON file bundled with the app as a **Flutter asset**. No network call is ever made to fetch quotes.

**File location:** `assets/data/quotes.json`

**Schema:**

```json
{
  "quotes": [
    {
      "id": 1,
      "text": "인생은 자전거 타기와 같다. 균형을 잡으려면 계속 움직여야 한다.",
      "author": "알베르트 아인슈타인",
      "author_role": "물리학자",
      "category": "철학"
    },
    {
      "id": 2,
      "text": "당신이 할 수 있다고 믿든, 할 수 없다고 믿든 — 당신이 옳다.",
      "author": "헨리 포드",
      "author_role": "기업가",
      "category": "성공"
    }
  ]
}
```

**Field definitions:**

| Field         | Type    | Required | Description                                                                                |
| ------------- | ------- | -------- | ------------------------------------------------------------------------------------------ |
| `id`          | integer | Yes      | Unique identifier. Sequential, starting from 1.                                            |
| `text`        | string  | Yes      | The quote body in Korean. No surrounding quotation marks — the UI adds them.               |
| `author`      | string  | Yes      | Full name of the author in Korean.                                                         |
| `author_role` | string  | Yes      | Author's role or description (e.g. 물리학자, 소설가, 철학자). Shown below the author name. |
| `category`    | string  | Yes      | One of: 철학, 성공, 도전, 희망, 용기, 사랑, 지혜, 인생. Shown as a badge on the card.      |

### 5.2 Data Requirements

- Minimum **30 quotes** for v1.0
- All text must be in **Korean only** — no English quotes
- No duplicate authors within the first 7 quotes (to avoid seeing the same author on consecutive days in a week)
- Categories should be distributed reasonably evenly — no single category should exceed 40% of the total

### 5.3 Loading the Data

Load the JSON file once at app startup using `rootBundle.loadString()`. Parse it into a `List<Quote>` and hold it in the app state for the session. Do **not** reload it on every navigation action.

```dart
final String raw = await rootBundle.loadString('assets/data/quotes.json');
final Map<String, dynamic> json = jsonDecode(raw);
final List<Quote> quotes = (json['quotes'] as List)
    .map((e) => Quote.fromJson(e))
    .toList();
```

---

## 6. Technical Specification

### 6.1 Flutter Stack

| Item             | Choice                                                            |
| ---------------- | ----------------------------------------------------------------- |
| Flutter SDK      | Latest stable (3.x)                                               |
| Language         | Dart                                                              |
| State management | `flutter_riverpod` (preferred) or `provider`                      |
| Min iOS          | 14.0                                                              |
| Min Android      | API 21 (Android 5.0)                                              |
| Orientation      | Portrait only — lock with `SystemChrome.setPreferredOrientations` |
| Theme            | Light mode only — `ThemeData` with `brightness: Brightness.light` |
| Backend          | None                                                              |
| Network          | None                                                              |
| Authentication   | None                                                              |

### 6.2 Packages

| Package            | Version | Purpose                        | Priority |
| ------------------ | ------- | ------------------------------ | -------- |
| `flutter_riverpod` | latest  | State management               | Must     |
| `google_fonts`     | latest  | Pretendard / font loading      | Must     |
| `flutter_animate`  | latest  | Card transition animations     | Should   |
| `intl`             | latest  | Date formatting (`YYYY.MM.DD`) | Must     |

> Do **not** add packages for features that are out of scope (notifications, sharing, local storage, etc.).

### 6.3 State Management Design

Use a single `QuoteNotifier` (Riverpod `StateNotifier`) to manage:

```dart
class QuoteState {
  final List<Quote> quotes;    // full list loaded from JSON
  final int currentIndex;      // currently displayed quote
  final bool isLoading;        // true while JSON is being parsed
}
```

Expose two methods:

- `next()` — increment index, wrap at end
- `previous()` — decrement index, wrap at beginning

The initial `currentIndex` is calculated once when the notifier is initialized:

```dart
final now = DateTime.now();
final seed = now.year * 10000 + now.month * 100 + now.day;
currentIndex = seed % quotes.length;
```

### 6.4 Quote Data Model

```dart
class Quote {
  final int id;
  final String text;
  final String author;
  final String authorRole;
  final String category;

  const Quote({
    required this.id,
    required this.text,
    required this.author,
    required this.authorRole,
    required this.category,
  });

  factory Quote.fromJson(Map<String, dynamic> json) => Quote(
    id: json['id'] as int,
    text: json['text'] as String,
    author: json['author'] as String,
    authorRole: json['author_role'] as String,
    category: json['category'] as String,
  );
}
```

---

## 7. Edge Cases & Acceptance Criteria

| Case                                    | Expected Behavior                                                                                  | Priority |
| --------------------------------------- | -------------------------------------------------------------------------------------------------- | -------- |
| JSON file missing or malformed          | Show a fallback error state with a hardcoded default quote. Do not crash.                          | Must     |
| Quote list is empty                     | Show fallback state. Guard against division by zero in seed calculation.                           | Must     |
| Very long quote text                    | Text must wrap gracefully within the card. Card height expands — do not truncate with ellipsis.    | Must     |
| Very long author name                   | Truncate with ellipsis at one line max.                                                            | Must     |
| Navigation wraps around                 | After last quote, next → first. Before first, previous → last.                                     | Must     |
| Same date always shows same first quote | Verify with at least 5 different hardcoded dates in unit tests.                                    | Must     |
| Portrait-only orientation               | Locking orientation must be set at launch. Test by rotating device.                                | Must     |
| First launch (cold start)               | Quote must be visible within 500ms. No loading spinner unless JSON parsing exceeds this threshold. | Should   |

---

## 8. Project Structure

```
lib/
  main.dart                        ← App entry. Force light theme. Lock portrait. Run app.
  core/
    models/
      quote.dart                   ← Quote data class + fromJson factory
    providers/
      quote_provider.dart          ← QuoteNotifier + QuoteState (Riverpod)
    utils/
      date_seed.dart               ← calculateStartIndex(DateTime, int total) → int
  features/
    home/
      home_screen.dart             ← Single screen widget. Consumes QuoteNotifier.
      widgets/
        quote_card.dart            ← The main interactive card (gesture detector + content)
        card_stack.dart            ← Stack of 3 layered cards with decorative backs
        progress_bar.dart          ← Horizontal row of progress segments
        nav_row.dart               ← Previous button + Next button row
        author_avatar.dart         ← Circle avatar with initials
        category_badge.dart        ← Pill badge with category label
assets/
  data/
    quotes.json                    ← All 30+ quotes
test/
  core/
    date_seed_test.dart            ← Unit tests for seed calculation
    quote_model_test.dart          ← Unit tests for JSON parsing
  features/
    home/
      home_screen_test.dart        ← Widget smoke test
```

---

## 9. Out of Scope (v1.0)

The following features are **explicitly excluded**. Do not implement them, even partially:

- Push notifications or local notifications of any kind
- Daily streak / consecutive view tracking
- Saving or bookmarking quotes
- User accounts or authentication
- Sharing quotes as image cards
- Search or filter by category
- Multiple languages (English, etc.)
- Dark mode
- iPad / tablet layout optimization
- Home screen OS widget
- Any network request or remote data source
- Analytics or crash reporting

---

## 10. Deliverables & Handoff

### 10.1 Code

- Source code pushed to the agreed Git repository (`main` branch, clean commit history)
- No debug `print()` statements in production code
- No commented-out code blocks
- All hardcoded strings in Korean must be kept in a single constants file or directly in the widget — do not use `flutter_localizations` (Korean only, no i18n needed)

### 10.2 Documentation

- `README.md` must include:
  - How to clone and run the project
  - How to run unit tests
  - How to add new quotes to the JSON file
  - Flutter and Dart version used

### 10.3 Testing

- Unit tests for `date_seed.dart` with at least 5 date test cases
- Unit test for `Quote.fromJson()` with valid and malformed input
- Widget smoke test confirming the home screen renders without errors
- Manual QA on both iOS Simulator and Android Emulator before delivery

### 10.4 Assets

- App icon: to be supplied by the design team in a separate ticket
- Splash screen: to be supplied by the design team in a separate ticket
- Quotes JSON: 30+ entries required before handoff — developer is responsible for populating this unless otherwise specified

---

> **Questions:** If any requirement in this document conflicts with technical constraints or is ambiguous, flag it to the project lead **before** implementation begins. Do not make assumptions on UI behavior or business logic.

_End of Document — v1.0_
