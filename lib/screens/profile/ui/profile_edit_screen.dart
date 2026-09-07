import 'package:flutter/material.dart';
import 'package:flutter_app/config/theme.dart';
import 'package:flutter_app/screens/profile/notifier/profile_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

class ProfileEditScreen extends ConsumerStatefulWidget {
  // final Member member;

  const ProfileEditScreen({super.key,});

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

// ... imports remain the same

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController(); // Read-only
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _fatherNameController = TextEditingController();
  final TextEditingController _educationController = TextEditingController();
  final TextEditingController _occupationController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _gotraController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();

  // VILLAGE
  final TextEditingController _villageController = TextEditingController(); // Read-only

  // BUSINESS
  final TextEditingController _firmNameController = TextEditingController(); // ms_firm_name
  final TextEditingController _businessTypeController = TextEditingController();
  final TextEditingController _productServiceController = TextEditingController();
  final TextEditingController _officeAddressController = TextEditingController();

  // ADDRESS
  final TextEditingController _addressController = TextEditingController(); // address2
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();

  DateTime? _selectedDateOfBirth;
  DateTime? _selectedDateOfAnniversary;
  File? _profileImage;
  File? _backgroundImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(profileNotifierProvider.notifier).loadProfile();
      loadData();
    });
  }

  void loadData() {
    final profile = ref.read(profileNotifierProvider).profile;
    if (profile == null) return;

    setState(() {
      _nameController.text = profile.name;
      _mobileController.text = profile.mobile;
      _emailController.text = profile.email ?? '';
      _villageController.text = profile.villageName ?? '';
      _fatherNameController.text = profile.fatherName ?? '';
      _educationController.text = profile.education ?? '';
      _occupationController.text = profile.occupation ?? '';
      _genderController.text = profile.gender ?? '';
      _ageController.text = profile.age ?? '';
      _gotraController.text = profile.gotra ?? '';
      _whatsappController.text = profile.whatsapp ?? '';

      _firmNameController.text = profile.msFirmName ?? '';
      _businessTypeController.text = profile.businessType ?? '';
      _productServiceController.text = profile.productService ?? '';
      _officeAddressController.text = profile.officeAddress ?? '';

      _addressController.text = profile.address2 ?? '';
      _cityController.text = profile.city ?? '';
      _stateController.text = profile.state ?? '';
      _districtController.text = profile.district ?? '';
      _pincodeController.text = profile.pincode ?? '';

      _selectedDateOfBirth = profile.dateOfBirth;
      _selectedDateOfAnniversary = profile.anniversaryDate;
    });
  }

  // ... _selectDate, _pickImage, and _buildImageSourceButton remain same ...

  Future<void> _saveProfile() async {
    final state = ref.watch(profileNotifierProvider);
    if (!_formKey.currentState!.validate()) return;

    Map<String, dynamic> updatedMember = {
      "id": state.profile?.id,
      "name": _nameController.text,
      "email": _emailController.text,
      "father_name": _fatherNameController.text,
      "mobile": _mobileController.text, // Sent but read-only in UI
      "ms_firm_name": _firmNameController.text,
      "address2": _addressController.text,
      "city": _cityController.text,
      "pincode": _pincodeController.text,
      "business_type": _businessTypeController.text,
      "business_name": _firmNameController.text, // Same as firm name usually
      "product_service": _productServiceController.text,
      "office_address": _officeAddressController.text,
      "gender": _genderController.text,
      "age": _ageController.text,
      "education": _educationController.text,
      "occupation": _occupationController.text,
      "date_of_birth": _selectedDateOfBirth != null ? DateFormat('yyyy-MM-dd').format(_selectedDateOfBirth!) : null,
      "anniversary_date": _selectedDateOfAnniversary != null ? DateFormat('yyyy-MM-dd').format(_selectedDateOfAnniversary!) : null,
      "status": "active",
      "admin_customer_id": state.profile?.adminCustomerId.toString(),
      "admin_id": state.profile?.adminId.toString(),
      "village_id": null,
      "area": '',
      // "image": null,
      "gotra": _gotraController.text,
      "label_name": "",
      "state": _stateController.text,
      "district": _districtController.text,
      "dno": "",
      "street_road": "",
      "otp_expires_at": null,
      "is_password_set": 1,
      "whatsapp": _whatsappController.text,
      "blood_group": "",
      "hobbies": "",
      "native_place": "",
      "created_at": state.profile?.createdAt ?? "2025-12-22T10:04:07.000000Z",
      "updated_at": DateTime.now().toIso8601String()
    };

    await ref.read(profileNotifierProvider.notifier).submitProfile(
      context, 
      updatedMember, 
      _profileImage,
      backgroundImage: _backgroundImage,
    );
  }
  Future<void> _pickImage(ImageSource source, {bool isBackground = false}) async {
    // Request appropriate permissions
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (status.isPermanentlyDenied) {
        _showPermissionDeniedDialog('camera');
        return;
      } else if (!status.isGranted && !status.isLimited) {
        return;
      }
    } else if (source == ImageSource.gallery) {
      if (Platform.isIOS) {
        final status = await Permission.photos.request();
        if (status.isPermanentlyDenied) {
          _showPermissionDeniedDialog('photo gallery');
          return;
        } else if (!status.isGranted && !status.isLimited) {
          return;
        }
      } else {
        // For Android 13+, PhotoPicker handles this without explicit runtime permissions.
        // For older Android, image_picker asks automatically if needed.
      }
    }

    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80, // compress
        maxWidth: 800,
      );

      if (pickedFile != null) {
        setState(() {
          if (isBackground) {
            _backgroundImage = File(pickedFile.path);
          } else {
            _profileImage = File(pickedFile.path);
          }
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  Future<void> _showPermissionDeniedDialog(String permissionName) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Required'),
        content: Text('You need to grant $permissionName access to use this feature. Please allow it in settings to continue.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }
  void _showImagePickerSheet(BuildContext context, {bool isBackground = false}) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera, isBackground: isBackground);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery, isBackground: isBackground);
              },
            ),
          ],
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.25 + 55,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Stack(
                        children: [
                          Container(
                            height: MediaQuery.of(context).size.height * 0.25,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryBlue,
                              image: _backgroundImage != null
                                  ? DecorationImage(
                                      image: FileImage(_backgroundImage!),
                                      fit: BoxFit.cover,
                                    )
                                  : (state.profile?.backgroundImage != null
                                      ? DecorationImage(
                                          image: NetworkImage(state.profile!.backgroundImage!),
                                          fit: BoxFit.cover,
                                        )
                                      : null),
                            ),
                          ),
                          Positioned(
                            top: 16,
                            right: 16,
                            child: InkWell(
                              onTap: () => _showImagePickerSheet(context, isBackground: true),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.5),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Positioned(
                        bottom: 0,
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 4),
                              ),
                              child: CircleAvatar(
                                radius: 55,
                                backgroundColor: AppTheme.backgroundGrey,
                                backgroundImage: _profileImage != null
                                    ? FileImage(_profileImage!)
                                    : (state.profile?.image != null
                                    ? NetworkImage(state.profile!.image!)
                                    : null) as ImageProvider?,
                                child: (_profileImage == null && state.profile?.image == null)
                                    ? const Icon(Icons.person, size: 50)
                                    : null,
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: InkWell(
                                onTap: () => _showImagePickerSheet(context),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryBlue,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      // Basic Info
                      TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name', prefixIcon: Icon(Icons.person)),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _mobileController,
                  readOnly: true,
                  decoration: const InputDecoration(labelText: 'Mobile', prefixIcon: Icon(Icons.phone)),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _whatsappController,
                  decoration: const InputDecoration(labelText: 'WhatsApp', prefixIcon: Icon(Icons.chat)),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),

                const SizedBox(height: 16),
                InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                    prefixIcon: Icon(Icons.wc),
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: _genderController.text == 'male',
                        onChanged: (value) {
                          setState(() {
                            if (value == true) _genderController.text = 'male';
                          });
                        },
                      ),
                      const Text('male'),
                      const SizedBox(width: 16),
                      Checkbox(
                        value: _genderController.text == 'female',
                        onChanged: (value) {
                          setState(() {
                            if (value == true) _genderController.text = 'female';
                          });
                        },
                      ),
                      const Text('female'),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
                TextFormField(
                  controller: _ageController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Age',
                    prefixIcon: Icon(Icons.cake),
                  ),
                ),

                const SizedBox(height: 16),
                TextFormField(
                  controller: _fatherNameController,
                  decoration: const InputDecoration(labelText: 'Father Name', prefixIcon: Icon(Icons.person_outline)),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _educationController,
                  decoration: const InputDecoration(labelText: 'Education', prefixIcon: Icon(Icons.school)),
                ),
                const SizedBox(height: 16),

                // Date Pickers
                _buildDatePicker(context, 'Date of Birth', true),
                const SizedBox(height: 16),
                _buildDatePicker(context, 'Anniversary Date', false),

                const SizedBox(height: 24),
                // Business Info (Mapped to JSON Keys)
                TextFormField(
                  controller: _gotraController,
                  decoration: const InputDecoration(labelText: 'Gotra ', prefixIcon: Icon(Icons.business)),
                ),

                const SizedBox(height: 24),
                Text(
                  'Business Details',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _firmNameController,
                  decoration: const InputDecoration(labelText: 'Firm Name (ms_firm_name)', prefixIcon: Icon(Icons.business)),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _occupationController,
                  decoration: const InputDecoration(labelText: 'Occupation', prefixIcon: Icon(Icons.work)),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _businessTypeController,
                  decoration: const InputDecoration(
                    labelText: 'Business Type',
                    prefixIcon: Icon(Icons.store),
                  ),
                ),

                const SizedBox(height: 16),
                TextFormField(
                  controller: _productServiceController,
                  decoration: const InputDecoration(
                    labelText: 'Product / Service',
                    prefixIcon: Icon(Icons.category),
                  ),
                ),

                const SizedBox(height: 16),
                TextFormField(
                  controller: _officeAddressController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Office Address',
                    prefixIcon: Icon(Icons.business_center),
                  ),
                ),

                const SizedBox(height: 24),
                Text(
                  'Address Details',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: 'Address (Home)', prefixIcon: Icon(Icons.location_on)),
                  maxLines: 2,
                ),


                const SizedBox(height: 16),
                TextFormField(
                  controller: _cityController,
                  decoration: const InputDecoration(
                    labelText: 'City',
                    prefixIcon: Icon(Icons.location_on),
                  ),
                ),

                const SizedBox(height: 16),
                TextFormField(
                  controller: _stateController,
                  decoration: const InputDecoration(
                    labelText: 'State',
                    prefixIcon: Icon(Icons.map_outlined),
                  ),
                ),

                const SizedBox(height: 16),
                TextFormField(
                  controller: _districtController,
                  decoration: const InputDecoration(
                    labelText: 'District',
                    prefixIcon: Icon(Icons.map),
                  ),
                ),

                const SizedBox(height: 16),
                TextFormField(
                  controller: _pincodeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Pincode',
                    prefixIcon: Icon(Icons.pin),
                  ),
                ),

                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: state.isSaving ? null : _saveProfile,
                  child: Text(state.isSaving ? 'Saving...' : 'Update Profile'),
                ),
                const SizedBox(height: 24),

                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Future<void> _selectDate(BuildContext context, bool isDateOfBirth) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isDateOfBirth
          ? (_selectedDateOfBirth ?? DateTime.now())
          : (_selectedDateOfAnniversary ?? DateTime.now()),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (isDateOfBirth) {
          _selectedDateOfBirth = picked;
        } else {
          _selectedDateOfAnniversary = picked;
        }
      });
    }
  }
  Widget _buildDatePicker(BuildContext context, String label, bool isDOB) {
    DateTime? date = isDOB ? _selectedDateOfBirth : _selectedDateOfAnniversary;
    return InkWell(
      onTap: () => _selectDate(context, isDOB),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, prefixIcon: const Icon(Icons.calendar_month)),
        child: Text(date != null ? DateFormat('dd MMM yyyy').format(date) : 'Select Date'),
      ),
    );
  }
}
