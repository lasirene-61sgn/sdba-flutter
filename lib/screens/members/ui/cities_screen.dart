import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import 'package:flutter_app/screens/members/notifier/cities_notifier.dart';
import 'package:flutter_app/screens/members/model/city_model.dart';
import 'package:flutter_app/screens/members/ui/customers_screen.dart';

class CitiesScreen extends ConsumerStatefulWidget {
  final String stateName;
  const CitiesScreen({super.key, required this.stateName});

  @override
  ConsumerState<CitiesScreen> createState() => _CitiesScreenState();
}

class _CitiesScreenState extends ConsumerState<CitiesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      // Assuming we pass state=StateName to filter by state on backend, or fetch all cities.
      // Adjust the URL if the backend API expects something else for filtering by state!
      ref
          .read(citiesNotifierProvider.notifier)
          .loadCities('api/customer/cities?state=${widget.stateName}');
    });
  }

  void _resetList() {
    _searchController.clear();
    ref.read(citiesNotifierProvider.notifier).resetFilter();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.ssjsSecondaryBlue,
        title: Text('Cities in ${widget.stateName}'),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CustomersScreen(),
                ),
              );
            },
            child: const Text(
              'All Members',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(4.0),
              margin: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        if (value.isEmpty) {
                          ref
                              .read(citiesNotifierProvider.notifier)
                              .loadCities(
                                'api/customer/cities?state=${widget.stateName}',
                              );
                        } else {
                          ref
                              .read(citiesNotifierProvider.notifier)
                              .loadCities(
                                'api/customer/cities?state=${widget.stateName}&search=$value',
                              );
                        }
                        ;
                        setState(() {});
                      },
                      decoration: InputDecoration(
                        hintText: 'Search city',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: AppTheme.backgroundGrey.withOpacity(0.5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () async {
                                  _searchController.clear();
                                  await ref
                                      .read(citiesNotifierProvider.notifier)
                                      .loadCities(
                                        'api/customer/cities?state=${widget.stateName}',
                                      );
                                  setState(() {});
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.ssjsSecondaryBlue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      tooltip: 'Reset List',
                      onPressed: _resetList,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    final state = ref.watch(citiesNotifierProvider);
    if (state.isLoading)
      return const Center(child: CircularProgressIndicator());
    if (state.error != null) return Center(child: Text(state.error!));
    if (state.citiesList.isEmpty)
      return const Center(child: Text("No cities found."));

    return ListView.builder(
      itemCount: state.citiesList.length,
      itemBuilder: (context, index) => _buildCityTile(state.citiesList[index]),
    );
  }

  Widget _buildCityTile(CityModel cityModel) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CustomersScreen(cityName: cityModel.city),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppTheme.dividerGrey, width: 0.5),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppTheme.ssjsSecondaryBlue.withOpacity(0.2),
              child: const Icon(
                Icons.location_city,
                color: AppTheme.ssjsSecondaryBlue,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cityModel.city,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${cityModel.totalCustomers} Members',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
