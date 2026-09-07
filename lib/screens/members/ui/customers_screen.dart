import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../config/theme.dart';
import 'package:flutter_app/screens/members/notifier/member_notifier.dart';
import 'package:flutter_app/screens/members/model/member_model.dart';
import 'package:flutter_app/screens/member_detail_screen.dart';
import 'package:flutter_app/services/safety_service.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  final String? cityName;
  const CustomersScreen({super.key, this.cityName});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      // Assuming we pass city or search query to filter customers
      ref
          .read(membersNotifierProvider.notifier)
          .loadMembers(
            widget.cityName == null
                ? 'api/customer/customers'
                : 'api/customer/customers?city=${widget.cityName}',
          );
    });
  }

  void _resetList() {
    _searchController.clear();
    final state = ref.read(membersNotifierProvider);
    ref.read(membersNotifierProvider.notifier).state = state.copyWith(
      membersList: state.allMembers,
      error: null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.cityName == null
              ? 'All Members'
              : 'Members in ${widget.cityName}',
        ),
        actions: [
          if (widget.cityName != null)
            TextButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CustomersScreen(),
                  ),
                );
              },
              child: const Text(
                'All Members',
                style: TextStyle(
                  color: Colors.black,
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
                              .read(membersNotifierProvider.notifier)
                              .loadMembers(
                                widget.cityName == null
                                    ? 'api/customer/customers'
                                    : 'api/customer/customers?city=${widget.cityName}',
                              );
                        } else {
                          ref
                              .read(membersNotifierProvider.notifier)
                              .loadMembers(
                                widget.cityName == null
                                    ? 'api/customer/customers?search=$value'
                                    : 'api/customer/customers?city=${widget.cityName}&search=$value',
                              );
                        }
                        setState(() {});
                      },
                      decoration: InputDecoration(
                        hintText: 'Search member',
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
                                      .read(membersNotifierProvider.notifier)
                                      .loadMembers(
                                        widget.cityName == null
                                            ? 'api/customer/customers'
                                            : 'api/customer/customers?city=${widget.cityName}',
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
    final state = ref.watch(membersNotifierProvider);
    if (state.isLoading)
      return const Center(child: CircularProgressIndicator());
    if (state.error != null) return Center(child: Text(state.error!));
    
    // Filter out blocked users
    final filteredMembers = state.membersList.where((member) {
      return !SafetyService().isUserBlocked(member.id.toString());
    }).toList();

    if (filteredMembers.isEmpty)
      return const Center(child: Text("No members found."));

    return ListView.builder(
      itemCount: filteredMembers.length,
      itemBuilder: (context, index) =>
          _buildMemberTile(filteredMembers[index]),
    );
  }

  Widget _buildMemberTile(Member member) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (c) => MemberDetailScreen(member: member)),
      ),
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
              backgroundColor: Colors.grey.shade200,
              child: ClipOval(
                child: (member.image != null && member.image!.isNotEmpty)
                    ? Image.network(
                        member.image!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.person, color: Colors.grey),
                      )
                    : const Icon(Icons.person, color: Colors.grey),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    member.mobile,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            if (member.mobile.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.call, color: Colors.green),
                onPressed: () async {
                  final phone = member.mobile;
                  if (phone.isEmpty) return;
                  final Uri callUri = Uri(scheme: 'tel', path: phone);
                  if (await canLaunchUrl(callUri)) {
                    await launchUrl(callUri);
                  } else {
                    debugPrint('Could not launch dialer');
                  }
                },
              ),
            if (member.whatsapp != null && member.whatsapp!.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.wechat, color: Colors.green),
                onPressed: () async {
                  final phone = member.whatsapp!;
                  if (phone.isEmpty) return;
                  final Uri whatsappUri = Uri.parse('https://wa.me/$phone');
                  if (await canLaunchUrl(whatsappUri)) {
                    await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
                  } else {
                    debugPrint('Could not launch WhatsApp');
                  }
                },
              ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
