# Feature Update Request — Category Filter

**Document Version:** 1.0
**Date:** 2026-04-02
**App:** Daily Quote (오늘의 명언)
**Platform:** Flutter (iOS & Android)
**Audience:** Development Team
**Author:** Senior Lead Developer

---

## Table of Contents

1. [Background & Context](#1-background--context)
2. [Feature Overview](#2-feature-overview)
3. [User Flow](#3-user-flow)
4. [UI Specification](#4-ui-specification)
5. [Filter Logic Specification](#5-filter-logic-specification)
6. [State Management Changes](#6-state-management-changes)
7. [Data Layer Changes](#7-data-layer-changes)
8. [Edge Cases & Acceptance Criteria](#8-edge-cases--acceptance-criteria)
9. [File & Component Changes](#9-file--component-changes)
10. [Out of Scope](#10-out-of-scope)
11. [Deliverables & Testing](#11-deliverables--testing)

---

## 1. Background & Context

This document specifies a feature update for the **Daily Quote (오늘의 명언)** Flutter app. If you have not read the original development request, here is the essential context:

- The app displays Korean quotes loaded from a local JSON file (`assets/data/quotes.json`)
- Each quote has a `category` field. The 8 categories currently in use are: `철학`, `성공`, `도전`, `희망`, `용기`, `사랑`, `지혜`, `인생`
- The home screen shows one quote card at a time; the user navigates between quotes by swiping left/right or tapping the previous/next buttons
- There is no backend, no user accounts, and no network calls — everything is local

**What this update adds:** A category filter that lets the user tap a filter button, choose a category, and see only the quotes belonging to that category.

---

## 2. Feature Overview

| Item         | Detail                                                                                                     |
| ------------ | ---------------------------------------------------------------------------------------------------------- |
| Feature name | Category Filter                                                                                            |
| Entry point  | Filter icon button in the top-right of the home screen                                                     |
| Trigger      | User taps the filter button                                                                                |
| Interaction  | A bottom sheet opens showing all category options as tappable chips                                        |
| Result       | The quote list is filtered to the selected category; navigation and progress bar reflect the filtered list |
| Reset        | User can select "전체" (All) to remove the filter and return to the full list                              |

---

## 3. User Flow

```
Home Screen
    │
    ▼
User taps filter icon (top-right)
    │
    ▼
Category Bottom Sheet opens
    │
    ├─ Shows "전체" chip (선택됨 / selected by default if no filter active)
    ├─ Shows one chip per category: 철학 / 성공 / 도전 / 희망 / 용기 / 사랑 / 지혜 / 인생
    │
    ▼
User taps a category chip (e.g. "희망")
    │
    ├─ Chip becomes selected (active style)
    ├─ Bottom sheet closes automatically
    │
    ▼
Home screen updates:
    ├─ Quote list is filtered to "희망" quotes only
    ├─ currentIndex resets to 0 (first quote in filtered list)
    ├─ Progress bar reflects filtered list length
    ├─ Counter shows e.g. "1 / 8"
    ├─ Active filter badge appears on the filter icon
    │
    ▼
User navigates quotes normally (swipe / buttons)
    │   (only within the filtered list)
    │
    ▼
User taps filter icon again → bottom sheet reopens
    │
    └─ User selects "전체" → filter is cleared → full list restored
```

---

## 4. UI Specification

### 4.1 Filter Button (Home Screen — Top Row)

- **Position:** Top-right of the home screen, same row as the app title and date label
- **Widget:** `IconButton` using a filter/funnel icon (`Icons.tune` or similar)
- **Default state:** Icon color `#AEABA4` (muted, matching the date label)
- **Active state (filter applied):** Show a small filled dot badge on the top-right corner of the icon in color `#2C2A26` (dark charcoal) to indicate a filter is currently active
- **Size:** Icon 20px, tap target minimum 44×44px

### 4.2 Category Bottom Sheet

- **Widget:** `showModalBottomSheet` with `shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24)))`
- **Background:** `#FFFFFF`
- **Handle bar:** Centered at the top, `width: 40px`, `height: 4px`, `color: #EDE9E2`, `borderRadius: 2px`
- **Top padding:** 12px above handle, 16px below handle before title
- **Sheet title:** "카테고리 선택" — font size 15sp, weight 500, color `#2C2A26`
- **Sheet subtitle:** "원하는 카테고리를 선택하세요" — font size 12sp, color `#AEABA4`
- **Bottom padding:** safe area aware (`SafeArea` or `MediaQuery.padding.bottom`)
- **Height:** `fit content` — do not use a fixed height. The sheet expands to fit the chips.
- **isDismissible:** `true` — tapping outside closes the sheet without changing the filter

### 4.3 Category Chips

- **Layout:** `Wrap` widget with `spacing: 8px` and `runSpacing: 8px`, horizontal padding 20px
- **Chip list order:**
  1. 전체 (always first)
  2. 철학
  3. 성공
  4. 도전
  5. 희망
  6. 용기
  7. 사랑
  8. 지혜
  9. 인생

**Unselected chip style:**

```
background:   #F3F0EB
border:       0.5px solid #E8E4DE
border-radius: 999px (pill)
padding:      8px 16px
font-size:    13sp
font-weight:  400
text-color:   #8C8880
```

**Selected chip style:**

```
background:   #2C2A26
border:       none
border-radius: 999px (pill)
padding:      8px 16px
font-size:    13sp
font-weight:  500
text-color:   #FAFAF8
```

**Tap behavior:**

- Tapping an unselected chip → selects it, closes the bottom sheet
- Tapping the already-selected chip → no change, closes the bottom sheet
- Tapping "전체" → clears any active filter, closes the bottom sheet

### 4.4 Home Screen — Active Filter Indicator

When a category filter is active, display a small label below the app title row to inform the user:

```
[필터: 희망]   ×
```

- Font size: 11sp, color `#8C8880`
- The `×` button clears the filter immediately without opening the bottom sheet
- If no filter is active, this label row is hidden (use `Visibility` or conditional rendering — do not use `Opacity`)
- This label sits between the app title row and the sub-label "매일 새로운 영감을 만나보세요"

### 4.5 Empty State

If a selected category has zero matching quotes (should not happen with current data, but must be handled):

- Hide the card stack and navigation row
- Show a centered message:
  - Icon: a simple outlined circle with a question mark, or use `Icons.search_off`
  - Text: "해당 카테고리의 명언이 없습니다." — 14sp, color `#AEABA4`
  - Sub-text: "다른 카테고리를 선택해보세요." — 12sp, color `#C2BFB9`
- Do NOT show the progress bar or counter in this state

---

## 5. Filter Logic Specification

### 5.1 Filtering

```dart
List<Quote> getFilteredQuotes(List<Quote> all, String? selectedCategory) {
  if (selectedCategory == null || selectedCategory == '전체') {
    return all;
  }
  return all.where((q) => q.category == selectedCategory).toList();
}
```

- `selectedCategory == null` means no filter is active (same as "전체")
- Filtering is case-sensitive — category strings must match exactly as defined in the JSON

### 5.2 Index Reset on Filter Change

Whenever the selected category changes, **always reset `currentIndex` to `0`**.

Do NOT attempt to preserve the previous index — the filtered list is a different list with a different length, and index carryover will cause out-of-bounds errors.

### 5.3 Date Seed Behavior with Filter

The date seed (used to determine the first quote shown on launch) applies **only to the unfiltered full list** on app startup.

- On app startup with no filter: start index = `seed % allQuotes.length` (existing behavior, unchanged)
- When a filter is applied: start index = `0` (always the first quote in the filtered list)
- This is intentional — the date-based starting point is a "daily discovery" feature for the default view, not for filtered browsing

### 5.4 Navigation Wrapping with Filter

Navigation (next / previous / swipe) must wrap correctly within the **filtered list**, not the full list.

```dart
// next
currentIndex = (currentIndex + 1) % filteredQuotes.length;

// previous
currentIndex = (currentIndex - 1 + filteredQuotes.length) % filteredQuotes.length;
```

---

## 6. State Management Changes

Extend the existing `QuoteState` and `QuoteNotifier` to include filter state.

### 6.1 Updated QuoteState

```dart
class QuoteState {
  final List<Quote> allQuotes;         // full list, never mutated
  final List<Quote> filteredQuotes;    // derived: allQuotes filtered by selectedCategory
  final int currentIndex;              // index within filteredQuotes
  final bool isLoading;
  final String? selectedCategory;      // null = no filter (show all)
}
```

### 6.2 New Method: selectCategory

Add a `selectCategory(String? category)` method to `QuoteNotifier`:

```dart
void selectCategory(String? category) {
  final filtered = category == null || category == '전체'
      ? state.allQuotes
      : state.allQuotes.where((q) => q.category == category).toList();

  state = state.copyWith(
    selectedCategory: (category == '전체') ? null : category,
    filteredQuotes: filtered,
    currentIndex: 0,
  );
}
```

### 6.3 Existing Methods — Required Updates

Update `next()` and `previous()` to use `filteredQuotes.length` instead of `allQuotes.length`:

```dart
void next() {
  if (state.filteredQuotes.isEmpty) return;
  state = state.copyWith(
    currentIndex: (state.currentIndex + 1) % state.filteredQuotes.length,
  );
}

void previous() {
  if (state.filteredQuotes.isEmpty) return;
  state = state.copyWith(
    currentIndex: (state.currentIndex - 1 + state.filteredQuotes.length)
        % state.filteredQuotes.length,
  );
}
```

### 6.4 Current Quote Accessor

```dart
Quote? get currentQuote {
  if (state.filteredQuotes.isEmpty) return null;
  return state.filteredQuotes[state.currentIndex];
}
```

---

## 7. Data Layer Changes

### 7.1 No changes to quotes.json

The JSON schema does not change. The `category` field already exists on every quote.

### 7.2 Category List — Derive, Don't Hardcode

The list of available category chips must be **derived dynamically** from `allQuotes` at runtime, not hardcoded in the UI layer.

```dart
List<String> get availableCategories {
  final cats = state.allQuotes.map((q) => q.category).toSet().toList();
  cats.sort(); // or use a custom order if desired
  return ['전체', ...cats];
}
```

This ensures that if the JSON is updated with new categories in the future, the chip list updates automatically without any code change.

---

## 8. Edge Cases & Acceptance Criteria

| Case                                               | Expected Behavior                                                                          | Priority |
| -------------------------------------------------- | ------------------------------------------------------------------------------------------ | -------- |
| Filter applied → navigate to last quote → tap next | Wraps back to first quote **in filtered list**                                             | Must     |
| Filter changed while not on index 0                | `currentIndex` resets to 0 immediately                                                     | Must     |
| Category with only 1 quote                         | Progress bar shows 1 segment (fully active). Next/previous both wrap to the same quote.    | Must     |
| Category with 0 quotes                             | Empty state shown. No crash. No progress bar.                                              | Must     |
| Tap outside bottom sheet                           | Sheet dismisses, filter does not change                                                    | Must     |
| Filter active → app killed and relaunched          | Filter is **not** persisted. App relaunches with no filter (full list, date seed applies). | Must     |
| "전체" selected when no filter is active           | No-op — state does not change, sheet closes                                                | Should   |
| Counter display with filter                        | Shows position within filtered list, e.g. "2 / 6", not "2 / 50"                            | Must     |
| Progress bar with filter                           | Shows segments equal to filtered list length only                                          | Must     |
| Filter icon badge visibility                       | Badge visible only when a non-null category is selected                                    | Must     |
| Swipe gesture with filter                          | Swipe navigates within filtered list only                                                  | Must     |

---

## 9. File & Component Changes

### 9.1 New Files

```
lib/
  features/
    home/
      widgets/
        filter_button.dart          ← Filter icon button with active badge overlay
        category_bottom_sheet.dart  ← Bottom sheet widget with chip list
        filter_indicator.dart       ← "필터: 희망  ×" label shown below title row
        empty_filter_state.dart     ← Empty state widget for zero-result categories
```

### 9.2 Modified Files

```
lib/
  core/
    providers/
      quote_provider.dart           ← Add selectedCategory to QuoteState
                                      Add selectCategory() method
                                      Update next() / previous() to use filteredQuotes
  features/
    home/
      home_screen.dart              ← Add filter_button to top row
                                      Add filter_indicator below title row
                                      Conditionally show empty_filter_state
                                      Pass filteredQuotes to card_stack, progress_bar, nav_row
      widgets/
        progress_bar.dart           ← Already uses list length; verify it reads filteredQuotes
```

### 9.3 No Changes Required

The following files require **no changes** for this feature:

- `quote_card.dart` — renders a single `Quote` object, agnostic of filtering
- `card_stack.dart` — decorative only
- `author_avatar.dart`
- `category_badge.dart`
- `nav_row.dart` — calls `next()` / `previous()` on the notifier; logic change is in the notifier
- `assets/data/quotes.json`
- `quote.dart` (data model)
- `date_seed.dart`

---

## 10. Out of Scope

The following are **not part of this update**. Do not implement:

- Multi-select filtering (selecting more than one category at a time)
- Saving the selected filter across app restarts (`shared_preferences`)
- Search by keyword within quotes
- Sorting quotes by author name or any other field
- Animating the bottom sheet chips (no staggered entrance animations)
- Any changes to the quote card design or the daily seed logic

---

## 11. Deliverables & Testing

### 11.1 Unit Tests

Add the following unit tests to `test/core/quote_provider_test.dart`:

- `selectCategory('희망')` → `filteredQuotes` contains only quotes with `category == '희망'`
- `selectCategory('전체')` → `filteredQuotes` equals `allQuotes`
- `selectCategory(null)` → `filteredQuotes` equals `allQuotes`
- After `selectCategory(...)`, `currentIndex == 0`
- `next()` wraps correctly when `filteredQuotes.length == 1`
- `next()` and `previous()` do not throw when `filteredQuotes` is empty

### 11.2 Widget Tests

- Tapping the filter button opens the bottom sheet
- Tapping a category chip closes the sheet and updates `selectedCategory` in the provider
- Filter indicator is visible when `selectedCategory != null`
- Filter indicator `×` button clears the filter
- Empty state widget renders when `filteredQuotes.isEmpty`

### 11.3 Manual QA Checklist

- [ ] Filter button renders correctly in both default and active states
- [ ] All 8 category chips + "전체" chip appear in the bottom sheet
- [ ] Selecting a category filters the quote list correctly
- [ ] Counter and progress bar reflect the filtered list, not the full list
- [ ] Navigation wraps correctly within the filtered list
- [ ] Tapping outside the bottom sheet does not change the filter
- [ ] Selecting "전체" restores the full list
- [ ] Filter indicator appears and disappears correctly
- [ ] Filter indicator `×` clears the filter without opening the sheet
- [ ] Empty state is shown correctly if a category has no quotes
- [ ] Filter is not persisted after app restart
- [ ] Tested on iOS Simulator and Android Emulator

---

> **Note to developer:** The core logic change in this update is entirely within `QuoteNotifier`. The UI components (`category_bottom_sheet.dart`, `filter_button.dart`, `filter_indicator.dart`) are purely presentational and should contain no business logic. All filtering decisions live in the provider layer.
>
> If the category list in `quotes.json` changes in the future, the chip list in the bottom sheet updates automatically — no code change needed.

_End of Document — v1.0_
