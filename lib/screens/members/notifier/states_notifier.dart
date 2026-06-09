import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_app/services/api/api_client/api_client.dart';
import 'package:flutter_app/screens/members/model/state_model.dart';

class StatesState {
  final bool isLoading;
  final List<StateModel> allStates;
  final List<StateModel> statesList;
  final String? error;

  const StatesState({
    this.isLoading = false,
    this.allStates = const [],
    this.statesList = const [],
    this.error,
  });

  StatesState copyWith({
    bool? isLoading,
    List<StateModel>? allStates,
    List<StateModel>? statesList,
    String? error,
  }) {
    return StatesState(
      isLoading: isLoading ?? this.isLoading,
      allStates: allStates ?? this.allStates,
      statesList: statesList ?? this.statesList,
      error: error,
    );
  }
}

class StatesNotifier extends StateNotifier<StatesState> {
  int _requestId = 0;
  StatesNotifier() : super(const StatesState());

  Future<void> loadStates(String url) async {
    final currentRequestId = ++_requestId;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await ApiClient().get(url);
      if (currentRequestId != _requestId) return; // Ignore stale response
      if (response["status"] == "success" || response["status"] == 1) {
        final dynamic rawData = response['data']?['data'];
        if (rawData is List) {
          final states = rawData.map((e) => StateModel.fromJson(e)).toList();
          state = state.copyWith(
            isLoading: false,
            allStates: states,
            statesList: states,
          );
        }
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void filterByField(String value) {
    final results = state.allStates.where((s) {
      return s.state.toLowerCase().contains(value.toLowerCase());
    }).toList();
    state = state.copyWith(statesList: results);
  }

  void resetFilter() {
    state = state.copyWith(statesList: state.allStates);
  }
}

final statesNotifierProvider =
    StateNotifierProvider<StatesNotifier, StatesState>(
      (ref) => StatesNotifier(),
    );
