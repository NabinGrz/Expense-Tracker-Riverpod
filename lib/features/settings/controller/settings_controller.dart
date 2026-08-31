import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker_flutter/constants/app_color.dart';
import 'package:expense_tracker_flutter/constants/firebase_constants.dart';
import 'package:expense_tracker_flutter/helper/firebase_query_handler.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState {
  final int billingStartDay;
  final int? billingEndDay;
  final int restaurantLimit;
  final ThemeMode themeMode;
  final Map<String, int> categoryLimits;
  final int accentColorValue;
  final bool defaultIsCash;
  final List<String> excludedCategories;
  final List<String> excludedExpenseIds;

  SettingsState({
    required this.billingStartDay,
    this.billingEndDay,
    required this.restaurantLimit,
    required this.themeMode,
    required this.categoryLimits,
    required this.accentColorValue,
    required this.defaultIsCash,
    required this.excludedCategories,
    this.excludedExpenseIds = const [],
  });

  SettingsState copyWith({
    int? billingStartDay,
    int? billingEndDay,
    bool clearBillingEndDay = false,
    int? restaurantLimit,
    ThemeMode? themeMode,
    Map<String, int>? categoryLimits,
    int? accentColorValue,
    bool? defaultIsCash,
    List<String>? excludedCategories,
    List<String>? excludedExpenseIds,
  }) {
    return SettingsState(
      billingStartDay: billingStartDay ?? this.billingStartDay,
      billingEndDay: clearBillingEndDay
          ? null
          : (billingEndDay ?? this.billingEndDay),
      restaurantLimit: restaurantLimit ?? this.restaurantLimit,
      themeMode: themeMode ?? this.themeMode,
      categoryLimits: categoryLimits ?? this.categoryLimits,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      defaultIsCash: defaultIsCash ?? this.defaultIsCash,
      excludedCategories: excludedCategories ?? this.excludedCategories,
      excludedExpenseIds: excludedExpenseIds ?? this.excludedExpenseIds,
    );
  }
}

final settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, SettingsState>(
      SettingsController.new,
    );

class SettingsController extends AsyncNotifier<SettingsState> {
  static const String _billingStartDayKey = 'billing_start_day';
  static const String _billingEndDayKey = 'billing_end_day';
  static const String _restaurantLimitKey = 'restaurant_limit';
  static const String _themeModeKey = 'theme_mode';
  static const String _categoryLimitsKey = 'category_limits';
  static const String _accentColorKey = 'accent_color';
  static const String _defaultPaymentMethodKey = 'default_payment_method';
  static const String _excludedCategoriesKey = 'excluded_categories';
  static const String _excludedExpenseIdsKey = 'excluded_expense_ids';

  StreamSubscription? _settingsSubscription;

  @override
  Future<SettingsState> build() async {
    final prefs = await SharedPreferences.getInstance();
    final billingStartDay = prefs.getInt(_billingStartDayKey) ?? 7;
    final billingEndDay = prefs.getInt(_billingEndDayKey);
    final restaurantLimit = prefs.getInt(_restaurantLimitKey) ?? 4000;
    final themeModeIndex = prefs.getInt(_themeModeKey) ?? 0;
    final accentColorVal = prefs.getInt(_accentColorKey) ?? 0xff428a78;
    final defaultIsCash = prefs.getBool(_defaultPaymentMethodKey) ?? true;
    final excludedCategories =
        prefs.getStringList(_excludedCategoriesKey) ?? [];
    final excludedExpenseIds =
        prefs.getStringList(_excludedExpenseIdsKey) ?? [];

    AppColor.primary = Color(accentColorVal);

    Map<String, int> initialCategoryLimits = {};
    final limitsJsonStr = prefs.getString(_categoryLimitsKey);
    if (limitsJsonStr != null) {
      try {
        final decoded = jsonDecode(limitsJsonStr) as Map<String, dynamic>;
        initialCategoryLimits = decoded.map(
          (k, v) => MapEntry(k, (v as num).toInt()),
        );
      } catch (_) {}
    }
    if (!initialCategoryLimits.containsKey('restaurant/cafe')) {
      initialCategoryLimits['restaurant/cafe'] = restaurantLimit;
    }

    final initialState = SettingsState(
      billingStartDay: billingStartDay,
      billingEndDay: billingEndDay,
      restaurantLimit:
          initialCategoryLimits['restaurant/cafe'] ?? restaurantLimit,
      themeMode: ThemeMode.values[themeModeIndex],
      categoryLimits: initialCategoryLimits,
      accentColorValue: accentColorVal,
      defaultIsCash: defaultIsCash,
      excludedCategories: excludedCategories,
      excludedExpenseIds: excludedExpenseIds,
    );

    // Listen to real-time updates from Firebase Firestore
    _listenToFirestoreSettings();

    return initialState;
  }

  void _listenToFirestoreSettings() {
    _settingsSubscription?.cancel();
    final stream = FirebaseQueryHelper.getSingleDocumentAsStream(
      collectionPath: FirebaseConstants.settingsCollection,
      docID: FirebaseConstants.settingsDocID,
    );

    if (stream != null) {
      _settingsSubscription = stream.listen((snapshot) async {
        if (snapshot.exists && snapshot.data() != null) {
          final data = snapshot.data()!;
          final current = state.value;

          final billingStartDay =
              (data['billing_start_day'] as num?)?.toInt() ??
              current?.billingStartDay ??
              7;

          final billingEndDay =
              (data['billing_end_day'] as num?)?.toInt() ??
              current?.billingEndDay;

          final rawThemeIndex = (data['theme_mode'] as num?)?.toInt();
          final themeMode = rawThemeIndex != null
              ? ThemeMode.values[rawThemeIndex]
              : (current?.themeMode ?? ThemeMode.system);

          final accentColorVal =
              (data['accent_color'] as num?)?.toInt() ??
              current?.accentColorValue ??
              0xff428a78;

          AppColor.primary = Color(accentColorVal);

          Map<String, int> categoryLimits = {};
          if (data['category_limits'] != null) {
            final rawMap = data['category_limits'] as Map<String, dynamic>;
            categoryLimits = rawMap.map(
              (k, v) => MapEntry(k, (v as num).toInt()),
            );
          } else if (data['restaurant_limit'] != null) {
            categoryLimits['restaurant/cafe'] =
                (data['restaurant_limit'] as num).toInt();
          } else if (current != null) {
            categoryLimits = Map<String, int>.from(current.categoryLimits);
          }

          if (!categoryLimits.containsKey('restaurant/cafe')) {
            categoryLimits['restaurant/cafe'] = 4000;
          }

          final defaultIsCash =
              (data['default_is_cash'] as bool?) ??
              current?.defaultIsCash ??
              true;

          List<String> excludedCategories = [];
          if (data['excluded_categories'] != null) {
            excludedCategories = List<String>.from(
              data['excluded_categories'] as List,
            );
          } else if (current != null) {
            excludedCategories = List<String>.from(current.excludedCategories);
          }

          List<String> excludedExpenseIds = [];
          if (data['excluded_expense_ids'] != null) {
            excludedExpenseIds = List<String>.from(
              data['excluded_expense_ids'] as List,
            );
          } else if (current != null) {
            excludedExpenseIds = List<String>.from(current.excludedExpenseIds);
          }

          final newState = SettingsState(
            billingStartDay: billingStartDay,
            billingEndDay: billingEndDay,
            restaurantLimit: categoryLimits['restaurant/cafe'] ?? 4000,
            themeMode: themeMode,
            categoryLimits: categoryLimits,
            accentColorValue: accentColorVal,
            defaultIsCash: defaultIsCash,
            excludedCategories: excludedCategories,
            excludedExpenseIds: excludedExpenseIds,
          );

          // Update local SharedPreferences cache
          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt(_billingStartDayKey, billingStartDay);
          if (billingEndDay != null) {
            await prefs.setInt(_billingEndDayKey, billingEndDay);
          } else {
            await prefs.remove(_billingEndDayKey);
          }
          await prefs.setInt(_themeModeKey, themeMode.index);
          await prefs.setInt(_accentColorKey, accentColorVal);
          await prefs.setBool(_defaultPaymentMethodKey, defaultIsCash);
          await prefs.setStringList(_excludedCategoriesKey, excludedCategories);
          await prefs.setStringList(_excludedExpenseIdsKey, excludedExpenseIds);
          await prefs.setString(_categoryLimitsKey, jsonEncode(categoryLimits));

          state = AsyncValue.data(newState);
        }
      });
    }
  }

  Future<void> updateExcludedExpenseIds(List<String> ids) async {
    try {
      final docRef = FirebaseQueryHelper.firebaseFireStore
          .collection(FirebaseConstants.settingsCollection)
          .doc(FirebaseConstants.settingsDocID);

      await docRef.set({'excluded_expense_ids': ids}, SetOptions(merge: true));

      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_excludedExpenseIdsKey, ids);

      if (state.value != null) {
        state = AsyncValue.data(state.value!.copyWith(excludedExpenseIds: ids));
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleExcludedExpenseId(String id) async {
    final current = state.value?.excludedExpenseIds ?? [];
    final updated = List<String>.from(current);
    if (updated.contains(id)) {
      updated.remove(id);
    } else {
      updated.add(id);
    }
    await updateExcludedExpenseIds(updated);
  }

  Future<void> updateExcludedCategories(List<String> categories) async {
    try {
      final docRef = FirebaseQueryHelper.firebaseFireStore
          .collection(FirebaseConstants.settingsCollection)
          .doc(FirebaseConstants.settingsDocID);

      await docRef.set({
        'excluded_categories': categories,
      }, SetOptions(merge: true));

      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_excludedCategoriesKey, categories);

      if (state.value != null) {
        state = AsyncValue.data(
          state.value!.copyWith(excludedCategories: categories),
        );
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleExcludedCategory(String category) async {
    final current = state.value?.excludedCategories ?? [];
    final updated = List<String>.from(current);
    if (updated.contains(category)) {
      updated.remove(category);
    } else {
      updated.add(category);
    }
    await updateExcludedCategories(updated);
  }

  Future<void> updateDefaultPaymentMethod(bool isCash) async {
    try {
      final docRef = FirebaseQueryHelper.firebaseFireStore
          .collection(FirebaseConstants.settingsCollection)
          .doc(FirebaseConstants.settingsDocID);

      await docRef.set({'default_is_cash': isCash}, SetOptions(merge: true));

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_defaultPaymentMethodKey, isCash);

      if (state.value != null) {
        state = AsyncValue.data(state.value!.copyWith(defaultIsCash: isCash));
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateAccentColor(int colorValue) async {
    try {
      AppColor.primary = Color(colorValue);

      final docRef = FirebaseQueryHelper.firebaseFireStore
          .collection(FirebaseConstants.settingsCollection)
          .doc(FirebaseConstants.settingsDocID);

      await docRef.set({'accent_color': colorValue}, SetOptions(merge: true));

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_accentColorKey, colorValue);

      if (state.value != null) {
        state = AsyncValue.data(
          state.value!.copyWith(accentColorValue: colorValue),
        );
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateBillingStartDay(int day) async {
    try {
      final docRef = FirebaseQueryHelper.firebaseFireStore
          .collection(FirebaseConstants.settingsCollection)
          .doc(FirebaseConstants.settingsDocID);

      await docRef.set({'billing_start_day': day}, SetOptions(merge: true));

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_billingStartDayKey, day);

      if (state.value != null) {
        state = AsyncValue.data(state.value!.copyWith(billingStartDay: day));
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateBillingEndDay(int? day) async {
    try {
      final docRef = FirebaseQueryHelper.firebaseFireStore
          .collection(FirebaseConstants.settingsCollection)
          .doc(FirebaseConstants.settingsDocID);

      if (day != null) {
        await docRef.set({'billing_end_day': day}, SetOptions(merge: true));
      } else {
        try {
          await docRef.update({'billing_end_day': FieldValue.delete()});
        } catch (_) {
          await docRef.set({'billing_end_day': null}, SetOptions(merge: true));
        }
      }

      final prefs = await SharedPreferences.getInstance();
      if (day != null) {
        await prefs.setInt(_billingEndDayKey, day);
      } else {
        await prefs.remove(_billingEndDayKey);
      }

      if (state.value != null) {
        state = AsyncValue.data(
          day != null
              ? state.value!.copyWith(billingEndDay: day)
              : state.value!.copyWith(clearBillingEndDay: true),
        );
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateBillingCycleDays({
    required int startDay,
    int? endDay,
  }) async {
    try {
      final docRef = FirebaseQueryHelper.firebaseFireStore
          .collection(FirebaseConstants.settingsCollection)
          .doc(FirebaseConstants.settingsDocID);

      final data = <String, dynamic>{'billing_start_day': startDay};
      if (endDay != null) {
        data['billing_end_day'] = endDay;
      } else {
        data['billing_end_day'] = FieldValue.delete();
      }

      await docRef.set(data, SetOptions(merge: true));

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_billingStartDayKey, startDay);
      if (endDay != null) {
        await prefs.setInt(_billingEndDayKey, endDay);
      } else {
        await prefs.remove(_billingEndDayKey);
      }

      if (state.value != null) {
        state = AsyncValue.data(
          endDay != null
              ? state.value!.copyWith(
                  billingStartDay: startDay,
                  billingEndDay: endDay,
                )
              : state.value!.copyWith(
                  billingStartDay: startDay,
                  clearBillingEndDay: true,
                ),
        );
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateRestaurantLimit(int limit) async {
    await updateCategoryLimit('restaurant/cafe', limit);
  }

  Future<void> updateCategoryLimit(String category, int limit) async {
    try {
      final currentMap = Map<String, int>.from(
        state.value?.categoryLimits ?? {},
      );
      currentMap[category] = limit;

      final docRef = FirebaseQueryHelper.firebaseFireStore
          .collection(FirebaseConstants.settingsCollection)
          .doc(FirebaseConstants.settingsDocID);

      final updateData = <String, dynamic>{'category_limits': currentMap};
      if (category == 'restaurant/cafe') {
        updateData['restaurant_limit'] = limit;
      }

      await docRef.set(updateData, SetOptions(merge: true));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> removeCategoryLimit(String category) async {
    try {
      final currentMap = Map<String, int>.from(
        state.value?.categoryLimits ?? {},
      );
      currentMap.remove(category);

      final docRef = FirebaseQueryHelper.firebaseFireStore
          .collection(FirebaseConstants.settingsCollection)
          .doc(FirebaseConstants.settingsDocID);

      try {
        await docRef.update({'category_limits.$category': FieldValue.delete()});
      } catch (_) {
        await docRef.set({
          'category_limits': currentMap,
        }, SetOptions(merge: true));
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_categoryLimitsKey, jsonEncode(currentMap));

      if (state.value != null) {
        state = AsyncValue.data(
          state.value!.copyWith(categoryLimits: currentMap),
        );
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    try {
      final docRef = FirebaseQueryHelper.firebaseFireStore
          .collection(FirebaseConstants.settingsCollection)
          .doc(FirebaseConstants.settingsDocID);

      await docRef.set({'theme_mode': mode.index}, SetOptions(merge: true));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
