import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter_app/screens/widgets/safety_helper.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/theme.dart';
import '../screens/members/model/member_model.dart';
// import 'profile/ui/profile_edit_screen.dart';

class MemberDetailScreen extends StatelessWidget {
  final Member member;

  const MemberDetailScreen({super.key, required this.member});

  bool _isNotEmpty(String? value) => value != null && value.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(member.name),
        backgroundColor: AppTheme.ssjsSecondaryBlue,
        actions: [
          if (Platform.isIOS)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'block') {
                  SafetyHelper.showBlockDialog(context, member.id.toString());
                }
              },
              itemBuilder: (BuildContext context) {
                return [
                  const PopupMenuItem(
                    value: 'block',
                    child: Text('Block User', style: TextStyle(color: Colors.red)),
                  ),
                ];
              },
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: 24),
                color: AppTheme.backgroundGrey,
                child: Column(
                  children: [
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.25 + 60,
                      child: Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          // Background Image
                          Container(
                            height: MediaQuery.of(context).size.height * 0.25,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryBlue,
                              image: member.backgroundImage != null
                                  ? DecorationImage(
                                      image: NetworkImage(member.backgroundImage!),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                          ),
                          // Avatar
                          Positioned(
                            bottom: 0,
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: AppTheme.backgroundWhite,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 4),
                              ),
                              child: ClipOval(
                                child: member.image != null && member.image!.isNotEmpty
                                    ? Image.network(
                                        member.image!,
                                        fit: BoxFit.cover,
                                        loadingBuilder: (context, child, loadingProgress) {
                                          if (loadingProgress == null) return child;
                                          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                                        },
                                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, color: AppTheme.primaryBlue, size: 80),
                                      )
                                    : const Icon(Icons.person, color: AppTheme.primaryBlue, size: 80),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      member.name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              // Contact Information
              _buildSection(
                context,
                title: 'Contact Information',
                children: [
                  if (_isNotEmpty(member.mobile))
                    _buildInfoRow(context, 'Mobile', member.mobile, Icons.phone),
                  if (_isNotEmpty(member.whatsapp))
                    _buildInfoRow(context, 'WhatsApp', member.whatsapp!, Icons.chat),
                  if (_isNotEmpty(member.email))
                    _buildInfoRow(context, 'Email', member.email!, Icons.email),
                ],
              ),

              // Personal Information
              _buildSection(
                context,
                title: 'Personal Information',
                children: [
                  if (_isNotEmpty(member.labelName))
                    _buildInfoRow(context, 'Label Name', member.labelName!, Icons.label),
                  if (_isNotEmpty(member.fatherName))
                    _buildInfoRow(context, 'Father Name', member.fatherName!, Icons.person),
                  if (_isNotEmpty(member.gender))
                    _buildInfoRow(context, 'Gender', member.gender!, Icons.wc),
                  if (member.age != null)
                    _buildInfoRow(context, 'Age', '${member.age} years', Icons.calendar_today),
                  if (_isNotEmpty(member.bloodGroup))
                    _buildInfoRow(context, 'Blood Group', member.bloodGroup!, Icons.bloodtype),
                  if (_isNotEmpty(member.nativePlace))
                    _buildInfoRow(context, 'Native Place', member.nativePlace!, Icons.place),
                  if (_isNotEmpty(member.gotra))
                    _buildInfoRow(context, 'Gotra', member.gotra!, Icons.account_tree),
                  if (_isNotEmpty(member.education))
                    _buildInfoRow(context, 'Education', member.education!, Icons.school),
                  if (_isNotEmpty(member.occupation))
                    _buildInfoRow(context, 'Occupation', member.occupation!, Icons.work),
                  if (_isNotEmpty(member.hobbies))
                    _buildInfoRow(context, 'Hobbies', member.hobbies!, Icons.sports),
                  if (member.dateOfBirth != null)
                    _buildInfoRow(
                      context,
                      'Date of Birth',
                      DateFormat('yyyy MMM dd').format(member.dateOfBirth!),
                      Icons.cake,
                    ),
                  if (member.anniversaryDate != null)
                    _buildInfoRow(
                      context,
                      'Anniversary',
                      DateFormat('yyyy MMM dd').format(member.anniversaryDate!),
                      Icons.favorite,
                    ),
                ],
              ),

              // Business Information
              if (_isNotEmpty(member.businessType) ||
                  _isNotEmpty(member.businessName) ||
                  _isNotEmpty(member.productService) ||
                  _isNotEmpty(member.officeAddress) ||
                  _isNotEmpty(member.msFirmName))
                _buildSection(
                  context,
                  title: 'Business Information',
                  children: [
                    if (_isNotEmpty(member.businessType))
                      _buildInfoRow(context, 'Business Type', member.businessType!, Icons.business),
                    if (_isNotEmpty(member.businessName))
                      _buildInfoRow(context, 'Business Name', member.businessName!, Icons.store),
                    if (_isNotEmpty(member.msFirmName))
                      _buildInfoRow(context, 'Firm Name', member.msFirmName!, Icons.apartment),
                    if (_isNotEmpty(member.productService))
                      _buildInfoRow(context, 'Products/Services', member.productService!, Icons.inventory),
                    if (_isNotEmpty(member.officeAddress))
                      _buildInfoRow(context, 'Office Address', member.officeAddress!, Icons.business_center),
                  ],
                ),

              // Address Information
              if (_isNotEmpty(member.dno) ||
                  _isNotEmpty(member.streetRoad) ||
                  _isNotEmpty(member.address2) ||
                  _isNotEmpty(member.city) ||
                  _isNotEmpty(member.pincode) ||
                  _isNotEmpty(member.state) ||
                  _isNotEmpty(member.district) ||
                  _isNotEmpty(member.area) ||
                  (member.village != null && _isNotEmpty(member.village!.name)))
                _buildSection(
                  context,
                  title: 'Address Information',
                  children: [
                    if (_isNotEmpty(member.dno))
                      _buildInfoRow(context, 'Door No', member.dno!, Icons.door_front_door),
                    if (_isNotEmpty(member.streetRoad))
                      _buildInfoRow(context, 'Street/Road', member.streetRoad!, Icons.add_road),
                    if (_isNotEmpty(member.area))
                      _buildInfoRow(context, 'Area', member.area!, Icons.map),
                    if (_isNotEmpty(member.address2))
                      _buildInfoRow(context, 'Address', member.address2!, Icons.location_on),
                    if (member.village != null && _isNotEmpty(member.village!.name))
                      _buildInfoRow(context, 'Village', member.village!.name, Icons.holiday_village),
                    if (_isNotEmpty(member.city))
                      _buildInfoRow(context, 'City', member.city!, Icons.location_city),
                    if (_isNotEmpty(member.district))
                      _buildInfoRow(context, 'District', member.district!, Icons.map),
                    if (_isNotEmpty(member.state))
                      _buildInfoRow(context, 'State', member.state!, Icons.map),
                    if (_isNotEmpty(member.pincode))
                      _buildInfoRow(context, 'Pincode', member.pincode!, Icons.pin_drop),
                  ],
                ),

              // Family Members Section
              // Family Members Section (full details, null-safe, no image)
              if (member.familyMembers.isNotEmpty)
                _buildSection(
                  context,
                  title: 'Family Members',
                  children: member.familyMembers.map((fm) {
                    final List<Widget> rows = [];

                    void addRow(String label, String? value, IconData icon) {
                      if (value != null && value.trim().isNotEmpty) {
                        rows.add(_buildInfoRow(context, label, value, icon));
                      }
                    }

                    // Mandatory name
                    if (fm.name.trim().isNotEmpty) {
                      rows.add(
                        _buildInfoRow(context, 'Name', fm.name, Icons.person),
                      );
                    }

                    addRow('Relationship', fm.relationship, Icons.group);
                    addRow('Mobile', fm.mobile, Icons.phone);
                    addRow('Gender', fm.gender, Icons.wc);
                    addRow('Gotra', fm.gotra, Icons.account_tree);
                    addRow('Education', fm.education, Icons.school);
                    addRow('Occupation', fm.occupation, Icons.work);
                    addRow('Blood Group', fm.bloodGroup, Icons.bloodtype);
                    addRow('Hobbies', fm.hobbies, Icons.sports);
                    addRow('Native Place', fm.nativePlace, Icons.place);
                    addRow('Notes', fm.notes, Icons.note);

                    if (fm.dateOfBirth != null) {
                      rows.add(
                        _buildInfoRow(
                          context,
                          'Date of Birth',
                          DateFormat('yyyy MMM dd').format(fm.dateOfBirth!),
                          Icons.cake,
                        ),
                      );
                    }

                    if (fm.anniversaryDate != null) {
                      rows.add(
                        _buildInfoRow(
                          context,
                          'Anniversary',
                          DateFormat('yyyy MMM dd').format(fm.anniversaryDate!),
                          Icons.favorite,
                        ),
                      );
                    }

                    // Matrimony flag (only if true)
                    // if (fm.matrimony) {
                    //   rows.add(
                    //     _buildInfoRow(
                    //       context,
                    //       'Matrimony',
                    //       'Yes',
                    //       Icons.favorite_border,
                    //     ),
                    //   );
                    // }

                    // If no valid fields → render nothing
                    if (rows.isEmpty) return const SizedBox.shrink();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...rows,
                        const Divider(height: 24),
                      ],
                    );
                  }).toList(),
                ),



              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.primaryBlue,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: AppTheme.primaryBlue,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textGrey,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          if(member.mobile.isNotEmpty && label == 'Mobile')
            IconButton(
              icon: const Icon(Icons.call, color: Colors.green),
              onPressed: () async {
                final phone = member.mobile;
                if ( phone.isEmpty) {
                  return;
                }

                final Uri callUri = Uri(scheme: 'tel', path: phone);

                if (await canLaunchUrl(callUri)) {
                  await launchUrl(callUri);
                } else {
                  debugPrint('Could not launch dialer');
                }
              },
            ),
          if(member.whatsapp != null && member.whatsapp!.isNotEmpty && label == 'WhatsApp')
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
        ],
      ),
    );
  }
}
