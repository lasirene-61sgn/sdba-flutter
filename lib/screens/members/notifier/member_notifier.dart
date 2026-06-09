import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/services/api/api_client/api_client.dart';
import 'package:flutter_app/services/api/repo/repo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_app/screens/members/model/member_model.dart';

class MembersState {
  final bool isLoading;
  final List<Member> allMembers;
  final List<Member> membersList;
  final List<Member> filteredList; // Add this to hold the viewable list
  final String? error;

  const MembersState({
    this.isLoading = false,
    this.allMembers = const [],
    this.membersList = const [],
    this.filteredList = const [],
    this.error,
  });

  MembersState copyWith({
    bool? isLoading,
    List<Member>? allMembers,
    List<Member>? membersList,
    List<Member>? filteredList,
    String? error,
  }) {
    return MembersState(
      isLoading: isLoading ?? this.isLoading,
      allMembers: allMembers ?? this.allMembers,
      membersList: membersList ?? this.membersList,
      filteredList: filteredList ?? this.filteredList,
      error: error,
    );
  }
}

class MembersNotifier extends StateNotifier<MembersState> {
  int _requestId = 0;
  MembersNotifier() : super(const MembersState());

  Future<void> loadMembers(String url) async {
    final currentRequestId = ++_requestId;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await ApiClient().get(url);
      if (currentRequestId != _requestId) return; // Ignore stale response
      if (response["status"] == 1) {
        final dynamic rawData = response['data']?['data'];
        if (rawData is List) {
          final members = rawData.map((e) => Member.fromJson(e)).toList();
          state = state.copyWith(
            isLoading: false,
            allMembers: members,
            membersList: members,
            filteredList: members,
          );
        }
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void filterByField(String fieldName, String value) {
    final results = state.allMembers.where((m) {
      switch (fieldName) {
        case 'Gotra':
          return m.gotra == value;
        case 'Area':
          return m.area == value;
        case 'Street/Road':
          return m.streetRoad == value;
        case 'Pincode':
          return m.pincode == value;
        default:
          return true;
      }
    }).toList();
    state = state.copyWith(membersList: results);
  }

  void resetFilter() {
    state = state.copyWith(filteredList: state.membersList);
  }
}

final membersNotifierProvider =
    StateNotifierProvider<MembersNotifier, MembersState>(
      (ref) => MembersNotifier(),
    );
