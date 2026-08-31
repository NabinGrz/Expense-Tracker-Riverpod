# Graph Report - Expense-Tracker-Riverpod  (2026-08-31)

## Corpus Check
- 174 files · ~739,061 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 1014 nodes · 1515 edges · 68 communities (62 shown, 6 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `6c647bb5`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- home_screen.dart
- settings_screen.dart
- upcoming_expense_helper.dart
- remote_config_service.dart
- dashboard.dart
- create_expense_dialog.dart
- GeneratedPluginRegistrant.swift
- upcoming_expense_model.dart
- settings_controller.dart
- add_edit_upcoming_dialog.dart
- mcp_server_config.dart
- date_filter_row.dart
- settingsControllerProvider
- balance_card.dart
- salary_cycle_tracker_screen.dart
- nepali_cycle_provider.dart
- expense_chat_screen.dart
- search_screen.dart
- filter_provider.dart
- chat_provider.dart
- mcp_client_service.dart
- category_expense.dart
- chat_message.dart
- package:flutter/material.dart
- expense_ai_agent_service.dart
- savings_screen.dart
- expense_tile.dart
- mcp_exceptions.dart
- Key conventions
- expense_model.dart
- expense_entity.dart
- home_body_content.dart
- State
- add_saving_dialog.dart
- expense_utils.dart
- chat_message_bubble.dart
- home_expenses_list_content.dart
- category_budget_banner.dart
- upcoming_expenses_screen.dart
- custom_input_dialog.dart
- home_expenses_list.dart
- remote_config_state.dart
- app_icon_service.dart
- search_text_field.dart
- date_extension.dart
- category_exclusion_calculator_dialog.dart
- restaurant_alert_banner.dart
- iterable_extension.dart
- mcp_client_test.dart
- List
- StatelessWidget
- home_entity.dart
- home_provider.dart
- snackbar.dart
- package:flutter/services.dart
- sizebox_extension.dart
- TextEditingController
- package:hooks_riverpod/hooks_riverpod.dart
- @immutable
- _CategoryExpensesState
- package:expense_tracker_flutter/utils/expense_utils.dart
- ChatState
- AppIconOption
- package:expense_tracker_flutter/shared/widget/expense_tile.dart
- remoteConfigControllerProvider

## God Nodes (most connected - your core abstractions)
1. `settingsControllerProvider` - 17 edges
2. `McpException` - 10 edges
3. `Key conventions` - 8 edges
4. `hometabProvider` - 8 edges
5. `Expense Tracker Flutter — AGENTS.md` - 6 edges
6. `chatProvider` - 6 edges
7. `HomeNotifier` - 6 edges
8. `homeEntityProvider` - 6 edges
9. `nepaliCycleProvider` - 6 edges
10. `_DateFilterRowState` - 6 edges

## Surprising Connections (you probably didn't know these)
- `build` --references--> `chatProvider`  [EXTRACTED]
  lib/features/chat/screen/expense_chat_screen.dart → lib/features/chat/provider/chat_provider.dart
- `_handleSend` --references--> `chatProvider`  [EXTRACTED]
  lib/features/chat/screen/expense_chat_screen.dart → lib/features/chat/provider/chat_provider.dart
- `initState` --references--> `chatProvider`  [EXTRACTED]
  lib/features/chat/widgets/api_key_dialog.dart → lib/features/chat/provider/chat_provider.dart
- `_DateFilterRowState` --references--> `homeEntityProvider`  [EXTRACTED]
  lib/features/expense/widgets/date_filter_row.dart → lib/features/expense/provider/home_provider.dart
- `build` --references--> `homeEntityProvider`  [EXTRACTED]
  lib/features/expense/widgets/home_body_content.dart → lib/features/expense/provider/home_provider.dart

## Import Cycles
- None detected.

## Communities (68 total, 6 thin omitted)

### Community 0 - "home_screen.dart"
Cohesion: 0.07
Nodes (28): AutomaticKeepAliveClientMixin, HomeEntity get, homeEntityProvider, HomeNotifier get, homeSortByProvider, bottomNavBarProvider, build, controller (+20 more)

### Community 1 - "settings_screen.dart"
Cohesion: 0.10
Nodes (19): availableCategories, _buildAppIconSection, _buildSectionHeader, _buildSettingCard, createState, _getDaySuffix, initState, isDark (+11 more)

### Community 2 - "upcoming_expense_helper.dart"
Cohesion: 0.05
Nodes (33): addDataToDocument, deleteDocumentOfCollection, firebaseFireStore, FirebaseQueryHelper, getCollectionAsFuture, getCollectionAsStream, getPaginatedCollectionAsFuture, getPaginatedCollectionAsStream (+25 more)

### Community 3 - "remote_config_service.dart"
Cohesion: 0.05
Nodes (41): dart:async, FirebaseRemoteConfig, build, _listenToRealtimeUpdates, _readCurrentState, _realtimeSubscription, refreshConfig, RemoteConfigController (+33 more)

### Community 4 - "dashboard.dart"
Cohesion: 0.09
Nodes (22): bottomNavBarProvider, CupertinoPageRoute, CupertinoSheetRoute, ../expense/screen/home_screen.dart, int get, build, createState, currentIndex (+14 more)

### Community 5 - "create_expense_dialog.dart"
Cohesion: 0.06
Nodes (32): ChangeNotifier, ../../../helper/firebase_query_handler.dart, CategoryExpenseNotifier, SearchNotifier, build, _buildLabel, createState, CreateUpdateDialog (+24 more)

### Community 6 - "GeneratedPluginRegistrant.swift"
Cohesion: 0.20
Nodes (9): cloud_firestore, firebase_core, firebase_remote_config, firebase_storage, FlutterMacOS, FlutterPluginRegistry, Foundation, RegisterGeneratedPlugins() (+1 more)

### Community 7 - "upcoming_expense_model.dart"
Cohesion: 0.14
Nodes (13): amount, category, createdAt, docId, fromJson, fromMap, id, isCash (+5 more)

### Community 8 - "settings_controller.dart"
Cohesion: 0.05
Nodes (38): AsyncNotifier, _accentColorKey, accentColorValue, billingEndDay, _billingEndDayKey, billingStartDay, _billingStartDayKey, build (+30 more)

### Community 9 - "add_edit_upcoming_dialog.dart"
Cohesion: 0.13
Nodes (14): FormState, _amountController, build, _buildLabel, createState, dispose, existingExpense, _formKey (+6 more)

### Community 10 - "mcp_server_config.dart"
Cohesion: 0.07
Nodes (28): balanceCollection, balanceDocID, expenseCategoryCollection, expenseCollection, FirebaseConstants, savingsCollection, savingsDocID, savingsGoalsCollection (+20 more)

### Community 11 - "date_filter_row.dart"
Cohesion: 0.05
Nodes (51): Animation, AnimationController, ../../../constants/app_color.dart, ConsumerState, ConsumerStatefulWidget, ConsumerWidget, ../controller/remote_config_controller.dart, nepaliCycleProvider (+43 more)

### Community 13 - "balance_card.dart"
Cohesion: 0.14
Nodes (13): BehaviorSubject, build, createState, englishNow, initState, _isBankObscured, _isCashObscured, _loadPreferences (+5 more)

### Community 14 - "salary_cycle_tracker_screen.dart"
Cohesion: 0.12
Nodes (16): class, Color, build, _prompts, createState, _customExcludedCategories, _customExcludedExpenseIds, createState (+8 more)

### Community 15 - "nepali_cycle_provider.dart"
Cohesion: 0.17
Nodes (12): copyWith, getCycle, goToNextMonth, goToPreviousMonth, isCurrent, month, NepaliCycleNotifier, NepaliCycleState (+4 more)

### Community 16 - "expense_chat_screen.dart"
Cohesion: 0.05
Nodes (41): ../config/mcp_server_config.dart, FocusNode, chatProvider, build, _buildBottomInputBar, _buildEmptyState, _buildFeatureRow, _buildLoadingBubble (+33 more)

### Community 17 - "search_screen.dart"
Cohesion: 0.05
Nodes (37): ../../../constants/firebase_constants.dart, DocumentSnapshot?, ../../../helper/expense_query_helper.dart, activeCategory, activeSearchQuery, _applyFilters, _documents, fetchSearchResults (+29 more)

### Community 18 - "filter_provider.dart"
Cohesion: 0.08
Nodes (33): build, HomeExpensesListContent, copyWith, DateRangeModel, DateRangeNotifier, dateRangeProvider, filteredExpensesSubject, from (+25 more)

### Community 19 - "chat_provider.dart"
Cohesion: 0.06
Nodes (32): _agentService, apiKey, checkMcpHealth, clearChat, client, copyWith, currentStatus, _defaultApiKeyEnv (+24 more)

### Community 20 - "mcp_client_service.dart"
Cohesion: 0.07
Nodes (31): @visibleForTesting, Client?, Client get, dart:io, apiKey, baseUrl, buildHeaders, callTool (+23 more)

### Community 21 - "category_expense.dart"
Cohesion: 0.11
Nodes (17): CategoryExpenseNotifier get, IconData, amount, build, controller, createState, daysCount, expenseData (+9 more)

### Community 22 - "chat_message.dart"
Cohesion: 0.11
Nodes (17): arguments, ChatRole, content, copyWith, id, isAssistant, isError, isSystem (+9 more)

### Community 23 - "package:flutter/material.dart"
Cohesion: 0.14
Nodes (14): bool?, build, createState, build, isFilter, tabItem, isFilter, package:expense_tracker_flutter/extension/enum_extension.dart (+6 more)

### Community 24 - "expense_ai_agent_service.dart"
Cohesion: 0.12
Nodes (16): apiKey, _buildSystemInstruction, _callGenerateContent, _conversationHistory, ExpenseAiAgentService, fallbackModels, _getToolDeclarations, initSession (+8 more)

### Community 25 - "savings_screen.dart"
Cohesion: 0.12
Nodes (16): amountController, build, createState, currentAmount, dispose, _getGoalIcon, initState, _isObscured (+8 more)

### Community 26 - "expense_tile.dart"
Cohesion: 0.13
Nodes (14): category_expense.dart, ../../features/expense/widgets/create_expense_dialog.dart, build, createState, sortedCategories, touchedIndex, build, expenseData (+6 more)

### Community 27 - "mcp_exceptions.dart"
Cohesion: 0.18
Nodes (15): Exception, int?, code, details, McpAuthException, McpException, McpHostMisdirectedException, McpNetworkException (+7 more)

### Community 28 - "Key conventions"
Cohesion: 0.14
Nodes (13): Codegen / generated files, Common gotchas, Expense models, Expense Tracker Flutter — AGENTS.md, Firebase, Key conventions, Nepali billing cycle (`expense_utils.dart`), Project structure (+5 more)

### Community 29 - "expense_model.dart"
Cohesion: 0.14
Nodes (13): amount, category, createAt, docId, Expense, fromJson, fromMap, id (+5 more)

### Community 30 - "expense_entity.dart"
Cohesion: 0.15
Nodes (12): amount, category, copyWith, ExpenseEntity, fromJson, fromMap, initial, isCash (+4 more)

### Community 31 - "home_body_content.dart"
Cohesion: 0.18
Nodes (11): homeEntityProvider, build, controller, HomeBodyContent, homeEntity, originalExpenseList, searchController, build (+3 more)

### Community 32 - "State"
Cohesion: 0.23
Nodes (12): AnalyticsWidget, _AnalyticsWidgetState, UpdateSavingsDialog, _UpdateSavingsDialogState, _AppIconPicker, _AppIconPickerState, TestScreen, _TestScreenState (+4 more)

### Community 33 - "add_saving_dialog.dart"
Cohesion: 0.18
Nodes (11): AddSavingDialog, _AddSavingDialogState, amountController, amountError, build, createState, dispose, isLoading (+3 more)

### Community 34 - "expense_utils.dart"
Cohesion: 0.17
Nodes (11): DateRange, displayCycleText, displayEnd, end, ExpenseUtils, getNepaliBillingCycle, getNepaliBillingCycleForMonth, sortBy (+3 more)

### Community 35 - "chat_message_bubble.dart"
Cohesion: 0.18
Nodes (10): build, _buildRichInlineText, ChatMessageBubble, _formatToolName, _getToolIcon, isError, isUser, message (+2 more)

### Community 36 - "home_expenses_list_content.dart"
Cohesion: 0.20
Nodes (10): HomeEntity, HomeNotifier, controller, homeEntity, originalExpenseList, searchController, package:expense_tracker_flutter/features/expense/widgets/home_expenses_list.dart, package:expense_tracker_flutter/features/expense/widgets/search_text_field.dart (+2 more)

### Community 37 - "category_budget_banner.dart"
Cohesion: 0.18
Nodes (10): _calculateCategorySpend, category, CategoryOverBudgetInfo, endDate, info, limit, _parseExpenses, startDate (+2 more)

### Community 38 - "upcoming_expenses_screen.dart"
Cohesion: 0.18
Nodes (10): build, _buildUpcomingItemCard, _confirmClearAll, _confirmDelete, createState, _openAddNoteDialog, _openEditNoteDialog, _showCompleteDialog (+2 more)

### Community 39 - "custom_input_dialog.dart"
Cohesion: 0.18
Nodes (10): build, child, CustomInputDecoration, inputDecoration, isPrimaryButtonEnabled, onPrimaryPressed, primaryButtonText, title (+2 more)

### Community 40 - "home_expenses_list.dart"
Cohesion: 0.22
Nodes (9): analytics_widget.dart, analyticsWidget, createState, HomeExpenseList, _HomeExpenseListState, package:expense_tracker_flutter/extension/date_extension.dart, ../../../shared/provider/tab_bar_provider.dart, ../../../shared/widget/custom_empty_state.dart (+1 more)

### Community 41 - "remote_config_state.dart"
Cohesion: 0.20
Nodes (9): DateTime, DateExtension, announcementMessage, copyWith, isMaintenanceMode, lastUpdated, minAppVersion, showAnnouncement (+1 more)

### Community 42 - "app_icon_service.dart"
Cohesion: 0.20
Nodes (9): defaultIcon,
  dark,, AppIconOption, AppIconService, getCurrentIcon, gold, _kPrefsKey, switchIcon, package:flutter_dynamic_icon_plus/flutter_dynamic_icon_plus.dart (+1 more)

### Community 43 - "search_text_field.dart"
Cohesion: 0.20
Nodes (9): ../entity/home_entity.dart, build, _clearSearch, controller, homeEntity, _onSearchChanged, originalExpenseList, searchController (+1 more)

### Community 44 - "date_extension.dart"
Cohesion: 0.20
Nodes (9): daysDifferenceBetweenFirstAndLast, firstDate, formatCustomDate, isDateInRange, isSameDateAs, isYesterday, lastDate, toFormattedDateString (+1 more)

### Community 45 - "category_exclusion_calculator_dialog.dart"
Cohesion: 0.20
Nodes (9): build, createState, _excludedCategories, expenses, _saveAsDefault, _selectAll, title, _toggleCategory (+1 more)

### Community 46 - "restaurant_alert_banner.dart"
Cohesion: 0.20
Nodes (9): _calculateTotalSpend, endDate, limit, _parseExpenses, startDate, totalSpend, NepaliDateTime, package:expense_tracker_flutter/constants/app_strings.dart (+1 more)

### Community 47 - "iterable_extension.dart"
Cohesion: 0.25
Nodes (8): bool get, Iterable, ExpenseIterableExtension, expensesByDate, isNotNullAndNotEmpty, sum, SumExtension, totalAmountByCategory

### Community 48 - "mcp_client_test.dart"
Cohesion: 0.22
Nodes (8): dart:convert, McpNotFoundException, package:expense_tracker_flutter/features/chat/config/mcp_server_config.dart, package:expense_tracker_flutter/features/chat/services/mcp_client_service.dart, package:expense_tracker_flutter/features/chat/services/mcp_exceptions.dart, package:http/http.dart, package:http/testing.dart, main

### Community 49 - "List"
Cohesion: 0.22
Nodes (8): DateDifferenceExtension, IterableExtension, isSortByDate, originalExpenseData, sortedExpenseData, List, ../models/expense_model.dart, package:flutter/widgets.dart

### Community 50 - "StatelessWidget"
Cohesion: 0.22
Nodes (9): _FormattedMessageText, QuickPromptChips, _BannerUI, PetrolCategoryDetail, _VehicleStatTile, _BannerUI, SearchTextField, CustomInputDialog (+1 more)

### Community 51 - "home_entity.dart"
Cohesion: 0.25
Nodes (7): copyWith, dateFilter, expenses, initial, totalAmount, DateFilter, ../provider/home_provider.dart

### Community 52 - "home_provider.dart"
Cohesion: 0.25
Nodes (7): dateWiseExpenses, populateExpenses, selectDate, sortedExpenseSubject, updateTotalAmount, package:expense_tracker_flutter/extension/iterable_extension.dart, package:expense_tracker_flutter/features/expense/entity/home_entity.dart

### Community 53 - "snackbar.dart"
Cohesion: 0.25
Nodes (7): backgroundColorToUse, finalMessage, showSnackBar, SnackBarTypes, textColorToUse, title, package:fluttertoast/fluttertoast.dart

### Community 54 - "package:flutter/services.dart"
Cohesion: 0.29
Nodes (6): features/dashboard/dashboard.dart, firebase_options.dart, initializeApp, main, setPreferredOrientations, package:flutter/services.dart

### Community 55 - "sizebox_extension.dart"
Cohesion: 0.33
Nodes (5): hGap, SizedShape, wGap, num, SizedBox get

### Community 56 - "TextEditingController"
Cohesion: 0.33
Nodes (5): build, controller, FilterDateCard, title, TextEditingController

### Community 57 - "package:hooks_riverpod/hooks_riverpod.dart"
Cohesion: 0.50
Nodes (3): package:expense_tracker_flutter/features/upcoming_expenses/widgets/add_edit_upcoming_dialog.dart, package:hooks_riverpod/hooks_riverpod.dart, main

### Community 58 - "@immutable"
Cohesion: 0.67
Nodes (3): @immutable, ChatMessage, RemoteConfigState

### Community 59 - "_CategoryExpensesState"
Cohesion: 0.67
Nodes (3): categoryExpenseProvider, CategoryExpenses, _CategoryExpensesState

## Knowledge Gaps
- **589 isolated node(s):** `Quick commands`, `Project structure`, `State management (Riverpod)`, `Firebase`, `Expense models` (+584 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **6 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `settingsControllerProvider` connect `date_filter_row.dart` to `settings_controller.dart`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **What connects `Quick commands`, `Project structure`, `State management (Riverpod)` to the rest of the system?**
  _589 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `home_screen.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.07389162561576355 - nodes in this community are weakly interconnected._
- **Should `settings_screen.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.1 - nodes in this community are weakly interconnected._
- **Should `upcoming_expense_helper.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.05405405405405406 - nodes in this community are weakly interconnected._
- **Should `remote_config_service.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.049682875264270614 - nodes in this community are weakly interconnected._
- **Should `dashboard.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.08666666666666667 - nodes in this community are weakly interconnected._