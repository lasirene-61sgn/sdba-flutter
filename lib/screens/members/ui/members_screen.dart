import 'package:flutter/material.dart';
import 'package:flutter_app/screens/members/ui/customers_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import 'package:flutter_app/screens/members/notifier/states_notifier.dart';
import 'package:flutter_app/screens/members/model/state_model.dart';
import 'package:flutter_app/screens/members/ui/cities_screen.dart';

class MembersScreen extends ConsumerStatefulWidget {
  const MembersScreen({super.key});

  @override
  ConsumerState<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends ConsumerState<MembersScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref
          .read(statesNotifierProvider.notifier)
          .loadStates('api/customer/states');
    });
  }

  void _resetList() {
    _searchController.clear();
    ref.read(statesNotifierProvider.notifier).resetFilter();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("View reset to all states"),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.ssjsSecondaryBlue,
        title: const Text('Member States'),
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
                        // ref.read(statesNotifierProvider.notifier).loadStates('api/customer/states?search=$value');
                        // Local search for simplicity
                        ref
                            .read(statesNotifierProvider.notifier)
                            .filterByField(value);
                        setState(() {});
                      },
                      decoration: InputDecoration(
                        hintText: 'Search state',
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
                                      .read(statesNotifierProvider.notifier)
                                      .loadStates('api/customer/states');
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
    final state = ref.watch(statesNotifierProvider);
    if (state.isLoading)
      return const Center(child: CircularProgressIndicator());
    if (state.error != null) return Center(child: Text(state.error!));
    if (state.statesList.isEmpty)
      return const Center(child: Text("No states found."));

    return ListView.builder(
      itemCount: state.statesList.length,
      itemBuilder: (context, index) => _buildStateTile(state.statesList[index]),
    );
  }

  Widget _buildStateTile(StateModel stateModel) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CitiesScreen(stateName: stateModel.state),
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
              child: const Icon(Icons.map, color: AppTheme.ssjsSecondaryBlue),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stateModel.state,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${stateModel.totalCustomers} Cities',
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
