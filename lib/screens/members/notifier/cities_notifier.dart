import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_app/services/api/api_client/api_client.dart';
import 'package:flutter_app/screens/members/model/city_model.dart';

class CitiesState {
  final bool isLoading;
  final List<CityModel> allCities;
  final List<CityModel> citiesList;
  final String? error;

  const CitiesState({
    this.isLoading = false,
    this.allCities = const [],
    this.citiesList = const [],
    this.error,
  });

  CitiesState copyWith({
    bool? isLoading,
    List<CityModel>? allCities,
    List<CityModel>? citiesList,
    String? error,
  }) {
    return CitiesState(
      isLoading: isLoading ?? this.isLoading,
      allCities: allCities ?? this.allCities,
      citiesList: citiesList ?? this.citiesList,
      error: error,
    );
  }
}

class CitiesNotifier extends StateNotifier<CitiesState> {
  int _requestId = 0;
  CitiesNotifier() : super(const CitiesState());

  Future<void> loadCities(String url) async {
    final currentRequestId = ++_requestId;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await ApiClient().get(url);
      if (currentRequestId != _requestId) return; // Ignore stale response
      if (response["status"] == "success" || response["status"] == 1) {
        final dynamic rawData = response['data']?['data'];
        if (rawData is List) {
          final cities = rawData.map((e) => CityModel.fromJson(e)).toList();
          state = state.copyWith(
            isLoading: false,
            allCities: cities,
            citiesList: cities,
          );
        }
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void filterByField(String value) {
    final results = state.allCities.where((s) {
      return s.city.toLowerCase().contains(value.toLowerCase());
    }).toList();
    state = state.copyWith(citiesList: results);
  }

  void resetFilter() {
    state = state.copyWith(citiesList: state.allCities);
  }
}

final citiesNotifierProvider =
    StateNotifierProvider<CitiesNotifier, CitiesState>(
      (ref) => CitiesNotifier(),
    );
