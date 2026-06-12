import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_app/screens/profile/notifier/profile_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../config/theme.dart';

import 'package:flutter/material.dart';
import 'package:flutter_app/screens/profile/notifier/profile_notifier.dart';
import 'package:flutter_app/screens/profile/model/family_member_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';

class FamilyDetailsScreen extends ConsumerStatefulWidget {
  const FamilyDetailsScreen({super.key});

  @override
  ConsumerState<FamilyDetailsScreen> createState() => _FamilyDetailsScreenState();
}

class _FamilyDetailsScreenState extends ConsumerState<FamilyDetailsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(profileNotifierProvider.notifier).loadMember();
    });
  }

  void _addFamilyMember() {
    showDialog(
      context: context,
      builder: (context) => _AddFamilyMemberDialog(
        onAdd: (memberPayload, imageFile) async {
          await ref.read(profileNotifierProvider.notifier).addFamily(context,imageFile, memberPayload,);
          // Refresh list after adding
          ref.read(profileNotifierProvider.notifier).loadMember();
        },
      ),
    );
  }

  void _editFamilyMember(FamilyMember member) {
    showDialog(
      context: context,
      builder: (context) => _AddFamilyMemberDialog(
        // Pass the model's current data to the dialog
        initialData: member.toJson(),
        onAdd: (memberPayload,f) async {
          await ref.read(profileNotifierProvider.notifier).updateFamily(
            context,
            member.id.toString(),
            f,
            memberPayload,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // WATCH the state here. When state change in Notifier, this UI rebuilds.
    final profileState = ref.watch(profileNotifierProvider);
    final familyMembers = profileState.familyMember ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Family Details'),
        backgroundColor: AppTheme.ssjsSecondaryBlue,
        foregroundColor: AppTheme.backgroundWhite,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addFamilyMember,
          ),
        ],
      ),
      body: SafeArea(
        child: profileState.isLoading && familyMembers.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : familyMembers.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
          itemCount: familyMembers.length,
          padding: const EdgeInsets.symmetric(vertical: 12), // Added padding top/bottom
          itemBuilder: (context, index) {
            final member = familyMembers[index];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.white, Color(0xFFF8FAFC)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryBlue.withOpacity(0.06),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          transitionDuration: const Duration(milliseconds: 400),
                          pageBuilder: (_, __, ___) => FamilyMemberDetailScreen(member: member),
                          transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          // Avatar with gradient border
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppTheme.primaryBlue,
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.ssjsPrimaryBlue.withOpacity(0.4),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 28,
                              backgroundColor: Colors.white,
                              child: ClipOval(
                                child: (member.image != null && member.image!.isNotEmpty)
                                    ? Image.network(
                                        member.image!,
                                        width: 56,
                                        height: 56,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) => _buildDefaultIcon(member),
                                      )
                                    : _buildDefaultIcon(member),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  member.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E293B),
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryBlue.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    member.relationship.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.primaryBlue,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Edit Button
                          IconButton(
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(Icons.edit_rounded, color: AppTheme.primaryBlue, size: 20),
                            ),
                            onPressed: () => _editFamilyMember(member),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addFamilyMember,
        backgroundColor: AppTheme.primaryBlue,
        child: const Icon(Icons.add),
      ),
    );
  }
  Widget _buildDefaultIcon(FamilyMember member) {
    return Container(
      color: AppTheme.primaryBlue,
      child: Icon(
        _getRelationIcon(member.relationship), // Ensure this matches your model field
        color: Colors.white,
        size: 24,
      ),
    );
  }
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.family_restroom, size: 80, color: AppTheme.textGrey.withAlpha(128)),
          const SizedBox(height: 16),
          const Text('No family members added'),
        ],
      ),
    );
  }

  IconData _getRelationIcon(String relation) {
    switch (relation.toLowerCase()) {
      case 'spouse': case 'husband': case 'wife': return Icons.favorite;
      case 'father': case 'mother': case 'parent': return Icons.elderly;
      case 'son': case 'daughter': case 'child': return Icons.child_care;
      case 'brother': case 'sister': case 'sibling': return Icons.people;
      default: return Icons.person;
    }
  }                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     
}

class _AddFamilyMemberDialog extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final Function(Map<String, dynamic>, File?) onAdd;

  const _AddFamilyMemberDialog({
    this.initialData,
    required this.onAdd,
  });

  @override
  State<_AddFamilyMemberDialog> createState() => _AddFamilyMemberDialogState();
}

class _AddFamilyMemberDialogState extends State<_AddFamilyMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  // TEXT CONTROLLERS
  late TextEditingController _nameController;
  late TextEditingController _relationController;
  late TextEditingController _mobileController;
  late TextEditingController _gotraController;
  late TextEditingController _occupationController;
  late TextEditingController _educationController;
  late TextEditingController _bloodGroupController;
  late TextEditingController _hobbiesController;
  late TextEditingController _nativePlaceController;
  late TextEditingController _notesController;

  // DATE
  DateTime? _selectedDob;
  DateTime? _selectedAnniversary;

  // IMAGE
  File? _selectedImage;

  String _selectedGender = 'male';
  bool _isMatrimony = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.initialData?['name']);
    _relationController = TextEditingController(text: widget.initialData?['relationship']);
    _mobileController = TextEditingController(text: widget.initialData?['mobile']);
    _gotraController = TextEditingController(text: widget.initialData?['gotra']);
    _occupationController = TextEditingController(text: widget.initialData?['occupation']);
    _educationController = TextEditingController(text: widget.initialData?['education']);
    _bloodGroupController = TextEditingController(text: widget.initialData?['blood_group']);
    _hobbiesController = TextEditingController(text: widget.initialData?['hobbies']);
    _nativePlaceController = TextEditingController(text: widget.initialData?['native_place']);
    _notesController = TextEditingController(text: widget.initialData?['notes']);

    _selectedGender = widget.initialData?['gender'] ?? 'male';
    _isMatrimony = widget.initialData?['matrimony'] ?? false;

    if (widget.initialData?['date_of_birth'] != null) {
      _selectedDob = DateTime.tryParse(widget.initialData!['date_of_birth']);
    }
    if (widget.initialData?['anniversary_date'] != null) {
      _selectedAnniversary = DateTime.tryParse(widget.initialData!['anniversary_date']);
    }
  }

  @override
  void dispose() {
    for (var c in [
      _nameController,
      _relationController,
      _mobileController,
      _gotraController,
      _occupationController,
      _educationController,
      _bloodGroupController,
      _hobbiesController,
      _nativePlaceController,
      _notesController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // IMAGE PICKER
  Future<void> _pickImage(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
      });
    }
  }

  // DATE PICKER
  Future<void> _selectDate(bool isDob) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        isDob ? _selectedDob = picked : _selectedAnniversary = picked;
      });
    }
  }

  String _formatDate(DateTime? d) =>
      d == null ? 'Select Date' : DateFormat('dd MMM yyyy').format(d);

  String? _apiDate(DateTime? d) =>
      d?.toIso8601String().split('T').first;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialData == null ? 'Add Family Member' : 'Edit Family Member'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            children: [

              // 🔥 IMAGE PICKER UI
              GestureDetector(
                onTap: () => _showImageSourceSheet(),
                child: CircleAvatar(
                  radius: 45,
                  backgroundColor: Colors.grey.shade300,
                  backgroundImage: _selectedImage != null
                      ? FileImage(_selectedImage!)
                      : null,
                  child: _selectedImage == null
                      ? const Icon(Icons.camera_alt, size: 28)
                      : null,
                ),
              ),
              const SizedBox(height: 16),

              _buildField(_nameController, 'Name', Icons.person, isRequired: true),
              _buildField(_relationController, 'Relationship', Icons.family_restroom, isRequired: true),
              _buildField(_mobileController, 'Mobile', Icons.phone, keyboard: TextInputType.phone),

              _dateTile('Date of Birth', true),
              _dateTile('Anniversary Date', false),

              _buildField(_gotraController, 'Gotra', Icons.groups),
              _buildField(_educationController, 'Education', Icons.school),
              _buildField(_occupationController, 'Occupation', Icons.work),
              _buildField(_bloodGroupController, 'Blood Group', Icons.bloodtype),
              _buildField(_nativePlaceController, 'Native Place', Icons.home),
              _buildField(_hobbiesController, 'Hobbies', Icons.palette),
              _buildField(_notesController, 'Notes', Icons.note, maxLines: 2),

              Row(
                children: [
                  const Text("Gender: "),
                  Radio(value: 'male', groupValue: _selectedGender, onChanged: (v) => setState(() => _selectedGender = v!)),
                  const Text("Male"),
                  Radio(value: 'female', groupValue: _selectedGender, onChanged: (v) => setState(() => _selectedGender = v!)),
                  const Text("Female"),
                ],
              ),

              CheckboxListTile(
                title: const Text("Open for Matrimony"),
                value: _isMatrimony,
                onChanged: (v) => setState(() => _isMatrimony = v!),
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              widget.onAdd({
                "name": _nameController.text,
                "relationship": _relationController.text,
                "mobile": _mobileController.text,
                "date_of_birth": _apiDate(_selectedDob),
                "anniversary_date": _apiDate(_selectedAnniversary),
                "gotra": _gotraController.text,
                "occupation": _occupationController.text,
                "education": _educationController.text,
                "blood_group": _bloodGroupController.text,
                "hobbies": _hobbiesController.text,
                "native_place": _nativePlaceController.text,
                "notes": _notesController.text,
                "gender": _selectedGender,
                "matrimony": _isMatrimony? 1 : 0,
              }, _selectedImage);

              Navigator.pop(context);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }

  Widget _dateTile(String label, bool isDob) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(isDob ? Icons.cake : Icons.favorite),
      title: Text(label),
      subtitle: Text(_formatDate(isDob ? _selectedDob : _selectedAnniversary)),
      onTap: () => _selectDate(isDob),
    );
  }

  Widget _buildField(
      TextEditingController controller,
      String label,
      IconData icon, {
        bool isRequired = false,
        TextInputType? keyboard,
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        validator: (v) =>
        isRequired && (v == null || v.isEmpty) ? 'Enter $label' : null,
      ),
    );
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }
}
class FamilyMemberDetailScreen extends StatelessWidget {
  final FamilyMember member;

  const FamilyMemberDetailScreen({super.key, required this.member});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppTheme.ssjsSecondaryBlue,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  Positioned.fill(
                    child: CustomPaint(painter: AbstractShapesPainter()),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 50),
                      Hero(
                        tag: 'avatar_${member.id}',
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 56,
                            backgroundColor: Colors.white,
                            backgroundImage: (member.image != null && member.image!.isNotEmpty)
                                ? NetworkImage(member.image!)
                                : null,
                            child: (member.image == null || member.image!.isEmpty)
                                ? const Icon(Icons.person, size: 56, color: Colors.grey)
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        member.name,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [Shadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          member.relationship.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Personal Information",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildStaggeredDetails(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaggeredDetails() {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        _buildDetailCard('Mobile', member.mobile, Icons.phone_rounded, AppTheme.darkBlue),
        _buildDetailCard('Gender', member.gender, Icons.wc_rounded, AppTheme.ssjsPrimaryBlue),
        _buildDetailCard('Birthday', member.dateOfBirth, Icons.cake_rounded, AppTheme.accentOrange),
        _buildDetailCard('Anniversary', member.anniversaryDate, Icons.favorite_rounded, AppTheme.lightOrange),
        _buildDetailCard('Gotra', member.gotra, Icons.groups_rounded, AppTheme.secondaryBlue),
        _buildDetailCard('Education', member.education, Icons.school_rounded, AppTheme.darkBlue),
        _buildDetailCard('Occupation', member.occupation, Icons.work_rounded, AppTheme.ssjsSecondaryBlue),
        _buildDetailCard('Blood Group', member.bloodGroup, Icons.bloodtype_rounded, AppTheme.accentOrange),
        _buildDetailCard('Native Place', member.nativePlace, Icons.home_rounded, AppTheme.secondaryBlue),
        _buildDetailCard('Hobbies', member.hobbies, Icons.palette_rounded, AppTheme.lightOrange),
        _buildDetailCard('Notes', member.notes, Icons.note_rounded, AppTheme.darkBlue),
      ],
    );
  }

  Widget _buildDetailCard(String label, dynamic value, IconData icon, Color color) {
    if (value == null || value.toString().trim().isEmpty) {
      return const SizedBox.shrink();
    }

    String displayValue = value.toString();
    if (value is DateTime) {
      displayValue = DateFormat('dd MMM yyyy').format(value);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade500,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  displayValue,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AbstractShapesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.2), 80, paint);
    canvas.drawCircle(Offset(size.width * 0.9, size.height * 0.8), 120, paint);
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.1), 50, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
