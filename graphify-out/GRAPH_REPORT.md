# Graph Report - Expense-Tracker-Riverpod  (2026-08-21)

## Corpus Check
- 161 files · ~726,980 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 428 nodes · 621 edges · 16 communities (15 shown, 1 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `63d8fab5`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- home_screen.dart
- settings_screen.dart
- category_budget_banner.dart
- remote_config_service.dart
- package:hooks_riverpod/hooks_riverpod.dart
- create_update_expense_provider.dart
- GeneratedPluginRegistrant.swift
- expense_entity.dart
- settings_controller.dart
- add_edit_upcoming_dialog.dart
- firebase_constants.dart
- settingsControllerProvider
- settingsControllerProvider
- balance_card.dart
- salary_cycle_tracker_screen.dart
- nepali_cycle_provider.dart

## God Nodes (most connected - your core abstractions)
1. `settingsControllerProvider` - 17 edges
2. `nepaliCycleProvider` - 6 edges
3. `_HomeScreenState` - 6 edges
4. `_SalaryCycleTrackerScreenState` - 5 edges
5. `_BalanceCardState` - 5 edges
6. `_NepaliMonthPickerDialogState` - 5 edges
7. `_CategoryExclusionCalculatorDialogState` - 4 edges
8. `SettingsScreen` - 4 edges
9. `build` - 4 edges
10. `_AddEditUpcomingDialogState` - 4 edges

## Surprising Connections (you probably didn't know these)
- `initState` --references--> `nepaliCycleProvider`  [EXTRACTED]
  lib/features/expense/widgets/nepali_month_picker_dialog.dart → lib/features/expense/provider/nepali_cycle_provider.dart
- `build` --references--> `settingsControllerProvider`  [EXTRACTED]
  lib/features/expense/widgets/balance_card.dart → lib/features/settings/controller/settings_controller.dart
- `build` --references--> `settingsControllerProvider`  [EXTRACTED]
  lib/features/expense/widgets/category_budget_banner.dart → lib/features/settings/controller/settings_controller.dart
- `initState` --references--> `settingsControllerProvider`  [EXTRACTED]
  lib/features/expense/widgets/category_exclusion_calculator_dialog.dart → lib/features/settings/controller/settings_controller.dart
- `build` --references--> `settingsControllerProvider`  [EXTRACTED]
  lib/features/expense/widgets/restaurant_alert_banner.dart → lib/features/settings/controller/settings_controller.dart

## Import Cycles
- None detected.

## Communities (16 total, 1 thin omitted)

### Community 0 - "home_screen.dart"
Cohesion: 0.06
Nodes (33): AutomaticKeepAliveClientMixin, ../entity/home_entity.dart, ../../../helper/expense_query_helper.dart, ../../../helper/firebase_query_handler.dart, HomeEntity get, homeEntityProvider, HomeNotifier get, homeSortByProvider (+25 more)

### Community 1 - "settings_screen.dart"
Cohesion: 0.06
Nodes (37): AppIconOption, _AppIconPicker, _AppIconPickerState, availableCategories, _buildAppIconSection, _buildSectionHeader, _buildSettingCard, createState (+29 more)

### Community 2 - "category_budget_banner.dart"
Cohesion: 0.05
Nodes (41): _BannerUI, _calculateCategorySpend, category, CategoryOverBudgetInfo, endDate, info, limit, _parseExpenses (+33 more)

### Community 3 - "remote_config_service.dart"
Cohesion: 0.05
Nodes (44): @immutable, dart:async, DateTime, FirebaseRemoteConfig, build, _listenToRealtimeUpdates, _readCurrentState, _realtimeSubscription (+36 more)

### Community 4 - "package:hooks_riverpod/hooks_riverpod.dart"
Cohesion: 0.08
Nodes (27): bottomNavBarProvider, ../controller/remote_config_controller.dart, CupertinoPageRoute, CupertinoSheetRoute, ../expense/screen/home_screen.dart, int get, build, createState (+19 more)

### Community 5 - "create_update_expense_provider.dart"
Cohesion: 0.12
Nodes (15): ChangeNotifier, addUpdateExpense, amountError, categoryError, defaultIsCash, expenseEntity, ExpenseNotifier, expenseProvider (+7 more)

### Community 6 - "GeneratedPluginRegistrant.swift"
Cohesion: 0.20
Nodes (9): cloud_firestore, firebase_core, firebase_remote_config, firebase_storage, FlutterMacOS, FlutterPluginRegistry, Foundation, RegisterGeneratedPlugins() (+1 more)

### Community 7 - "expense_entity.dart"
Cohesion: 0.07
Nodes (28): bool?, dart:convert, int?, amount, category, copyWith, ExpenseEntity, fromJson (+20 more)

### Community 8 - "settings_controller.dart"
Cohesion: 0.06
Nodes (35): AsyncNotifier, _accentColorKey, accentColorValue, billingEndDay, _billingEndDayKey, billingStartDay, _billingStartDayKey, build (+27 more)

### Community 9 - "add_edit_upcoming_dialog.dart"
Cohesion: 0.12
Nodes (16): bool get, FormState, _amountController, build, _buildLabel, createState, dispose, existingExpense (+8 more)

### Community 10 - "firebase_constants.dart"
Cohesion: 0.15
Nodes (12): balanceCollection, balanceDocID, expenseCategoryCollection, expenseCollection, FirebaseConstants, savingsCollection, savingsDocID, savingsGoalsCollection (+4 more)

### Community 11 - "settingsControllerProvider"
Cohesion: 0.10
Nodes (30): ConsumerState, ConsumerStatefulWidget, ConsumerWidget, nepaliCycleProvider, build, SalaryCycleTrackerScreen, _SalaryCycleTrackerScreenState, BalanceCard (+22 more)

### Community 13 - "balance_card.dart"
Cohesion: 0.07
Nodes (30): BehaviorSubject, createState, englishNow, initState, _isBankObscured, _isCashObscured, _loadPreferences, nepaliNow (+22 more)

### Community 14 - "salary_cycle_tracker_screen.dart"
Cohesion: 0.10
Nodes (24): class, Color, createState, _customExcludedCategories, build, createState, _excludedCategories, expenses (+16 more)

### Community 15 - "nepali_cycle_provider.dart"
Cohesion: 0.12
Nodes (17): copyWith, defaultCycle, endDay, getCycle, goToNextMonth, goToPreviousMonth, isCurrent, month (+9 more)

## Knowledge Gaps
- **232 isolated node(s):** `year`, `month`, `settings`, `startDay`, `endDay` (+227 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **1 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `settingsControllerProvider` connect `settingsControllerProvider` to `settings_controller.dart`?**
  _High betweenness centrality (0.031) - this node is a cross-community bridge._
- **Why does `_HomeScreenState` connect `home_screen.dart` to `settingsControllerProvider`?**
  _High betweenness centrality (0.013) - this node is a cross-community bridge._
- **What connects `year`, `month`, `settings` to the rest of the system?**
  _232 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `home_screen.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.062388591800356503 - nodes in this community are weakly interconnected._
- **Should `settings_screen.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.05668016194331984 - nodes in this community are weakly interconnected._
- **Should `category_budget_banner.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.05180388529139685 - nodes in this community are weakly interconnected._
- **Should `remote_config_service.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.04717853839037928 - nodes in this community are weakly interconnected._