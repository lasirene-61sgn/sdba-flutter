import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/screens/dashboard/model/banner_model.dart';
import 'package:flutter_app/screens/dashboard/model/dashboard_model.dart';
import 'package:flutter_app/screens/dashboard/model/notifiction_model.dart';
import 'package:flutter_app/screens/members/model/member_model.dart';
import 'package:flutter_app/services/local_storage/shared_preference.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_app/services/api/api_client/api_client.dart';
import 'package:flutter_app/services/api/repo/repo.dart';

class DashboardState {
  final bool isLoading;
  final bool isSaving;
  final bool isLoaded;
  final String? error;

  final int todayBirthdayCount;
  final Map<String, Map<String, List<Member>>> birthdayData;
  final int todayAnniversaryCount;
  final Map<String, Map<String, List<Member>>> anniversaryData;
  final List<AppNotification> notification;
  final List<BannerModel> banners;
  final SocialLinksModel? socialLinks;
  final DashboardCountersModel? dashboardCounters;

  const DashboardState({
    this.isLoading = false,
    this.isSaving = false,
    this.isLoaded = false,
    this.error,
    this.todayBirthdayCount = 0,
    this.birthdayData = const {},
    this.todayAnniversaryCount = 0,
    this.anniversaryData = const {},
    this.notification = const [],
    this.banners = const [],
    this.socialLinks,
    this.dashboardCounters,
  });

  DashboardState copyWith({
    bool? isLoading,
    bool? isSaving,
    bool? isLoaded,
    String? error,
    int? todayBirthdayCount,
    Map<String, Map<String, List<Member>>>? birthdayData,
    int? todayAnniversaryCount,
    Map<String, Map<String, List<Member>>>? anniversaryData,
    List<AppNotification>? notification,
    List<BannerModel>? banners,
    SocialLinksModel? socialLinks,
    DashboardCountersModel? dashboardCounters,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      isLoaded: isLoaded ?? this.isLoaded,
      error: error,
      todayBirthdayCount: todayBirthdayCount ?? this.todayBirthdayCount,
      birthdayData: birthdayData ?? this.birthdayData,
      todayAnniversaryCount: todayAnniversaryCount ?? this.todayAnniversaryCount,
      anniversaryData: anniversaryData ?? this.anniversaryData,
      notification: notification ?? this.notification,
      banners: banners ?? this.banners,
      socialLinks: socialLinks ?? this.socialLinks,
      dashboardCounters: dashboardCounters ?? this.dashboardCounters,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  DashboardNotifier() : super(const DashboardState());

  /// ======================
  /// LOAD BIRTHDAY LIST
  /// ======================
  Future<void> loadBirthdays() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await ApiClient().get('api/customer/today-birthdays');

      if (response['status'] == 1) {
        final decoded = response['data'] is Map ? response['data'] : {};
        final int count = decoded['today_count'] ?? 0;
        final rawData = decoded['data'];

        final Map<String, Map<String, List<Member>>> map = {};
        if (rawData is Map) {
          rawData.forEach((monthKey, monthData) {
            if (monthData is Map) {
              final Map<String, List<Member>> dateMap = {};
              monthData.forEach((dateKey, dateList) {
                if (dateList is List) {
                  final List<Member> list = [];
                  for (var item in dateList) {
                    if (item is Map<String, dynamic>) {
                      try {
                        list.add(Member.fromJson(item));
                      } catch(e) {
                        debugPrint("Error parsing birthday member in $dateKey: $e");
                      }
                    }
                  }
                  if (list.isNotEmpty) {
                    dateMap[dateKey.toString()] = list;
                  }
                }
              });
              map[monthKey.toString()] = dateMap;
            }
          });
        }

        state = state.copyWith(
          isLoading: false,
          isLoaded: true,
          todayBirthdayCount: count,
          birthdayData: map,
        );
      } else {
         state = state.copyWith(
          isLoading: false,
          error: 'Failed to load birthdays',
        );
      }
    } catch (e, stacktrace) {
      debugPrint("Error loading birthdays: $e\n$stacktrace");
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load birthdays: $e',
      );
    }
  }

  Future<void> loadBanner() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await ApiClient().get('api/customer/banner');

      if (response['status'] == 1) {
        final rawData = response['data']?['data'] as List? ?? [];

        final list =
        rawData.map((e) => BannerModel.fromJson(e)).toList();
        print("this is a banner : $list");

        state = state.copyWith(
          isLoading: false,
          isLoaded: true,
          banners: list,
        );
      }
      else{
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to load banner',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load banners',
      );
    }
  }
  
  Future<void> loadNotification() async {
    state = state.copyWith(isSaving: true, error: null);

    try {
      final response =
      await ApiClient().get('api/customer/all-notifications');

      if (response['status'] == 1) {
        final rawData = response['data']?['data'] as List? ?? [];

        final list =
        rawData.map((e) => AppNotification.fromJson(e)).toList();

        state = state.copyWith(
          isSaving: false,
          notification: list,
        );
      }
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: 'Failed to load notifications',
      );
    }
  }

  Future<void> loadNotificationPost() async {
    try {
      final response = await ApiClient()
          .post(url: 'api/customer/notifications/mark-all-read');

      if (response['status'] == 1) {
        await loadNotification();
      }
    } catch (e) {
      debugPrint("Error marking notifications as read: ${e.toString()}");
    }
  }

  Future<void> loadSingleNotificationPost(String id) async {
    try {
      final response = await ApiClient()
          .post(url: 'api/customer/notifications/$id/read');
      print("marking Single notifications as read: $response");
      if (response['status'] == 1) {
        await loadNotification();
      }
    } catch (e) {
      debugPrint("Error marking notifications as read: ${e.toString()}");
    }
  }

  Future<void> loadAnniversaries() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await ApiClient().get('api/customer/today-anniversaries');

      if (response['status'] == 1) {
        final decoded = response['data'] is Map ? response['data'] : {};
        final int count = decoded['today_count'] ?? 0;
        final rawData = decoded['data'];

        final Map<String, Map<String, List<Member>>> map = {};
        if (rawData is Map) {
          rawData.forEach((monthKey, monthData) {
            if (monthData is Map) {
              final Map<String, List<Member>> dateMap = {};
              monthData.forEach((dateKey, dateList) {
                if (dateList is List) {
                  final List<Member> list = [];
                  for (var item in dateList) {
                    if (item is Map<String, dynamic>) {
                      try {
                        list.add(Member.fromJson(item));
                      } catch(e) {
                        debugPrint("Error parsing anniversary member in $dateKey: $e");
                      }
                    }
                  }
                  if (list.isNotEmpty) {
                    dateMap[dateKey.toString()] = list;
                  }
                }
              });
              map[monthKey.toString()] = dateMap;
            }
          });
        }

        state = state.copyWith(
          isLoading: false,
          isLoaded: true,
          todayAnniversaryCount: count,
          anniversaryData: map,
        );
      } else {
         state = state.copyWith(
          isLoading: false,
          error: 'Failed to load anniversaries',
        );
      }
    } catch (e, stacktrace) {
      debugPrint("Error loading anniversaries: $e\n$stacktrace");
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load anniversaries: $e',
      );
    }
  }

  Future<void> loadSocialLinks() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await ApiClient().get('api/customer/social-links');

      if (response['status'] == 1) {
        final Map<String, dynamic>? responseData = response['data'] as Map<String, dynamic>?;
        
        Map<String, dynamic>? rawData;
        if (responseData != null) {
          if (responseData['data'] is Map<String, dynamic>) {
            rawData = responseData['data'] as Map<String, dynamic>;
          } else {
            rawData = responseData;
          }
        }

        final socialLinksModel = rawData != null ? SocialLinksModel.fromJson(rawData) : null;

        state = state.copyWith(
          isLoading: false,
          socialLinks: socialLinksModel,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Server returned error status for social links',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load social links',
      );
    }
  }

  Future<void> loadDashboardCounters() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await ApiClient().get('api/customer/dashboard-counters');

      if (response['status'] == 1) {
        final Map<String, dynamic>? responseData = response['data'] as Map<String, dynamic>?;
        
        // Sometimes APIs wrap the payload in 'data' or 'counters' again
        Map<String, dynamic>? rawData;
        if (responseData != null) {
          if (responseData.containsKey('counters')) {
            rawData = responseData['counters'] as Map<String, dynamic>?;
          } else if (responseData['data'] is Map<String, dynamic>) {
            rawData = responseData['data'] as Map<String, dynamic>;
          } else {
            rawData = responseData;
          }
        }

        final countersModel = rawData != null ? DashboardCountersModel.fromJson(rawData) : null;

        state = state.copyWith(
          isLoading: false,
          dashboardCounters: countersModel,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Server returned error status for dashboard counters',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load dashboard counters',
      );
    }
  }
}

final dashboardNotifierProvider =
StateNotifierProvider<DashboardNotifier, DashboardState>(
      (ref) => DashboardNotifier(),
);
