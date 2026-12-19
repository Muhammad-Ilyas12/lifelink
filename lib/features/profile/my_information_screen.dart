import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/them/app_color.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';
import '../../services/location_service.dart';
import '../../shared/widgets/custome_button.dart';
import '../../shared/widgets/custom_text_field.dart';
import '../auth/auth_provider.dart';
import 'profile_provider.dart';

const _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
const _genders = ['Male', 'Female'];

class MyInformationScreen extends ConsumerStatefulWidget {
  const MyInformationScreen({super.key});

  @override
  ConsumerState<MyInformationScreen> createState() => _MyInformationScreenState();
}

class _MyInformationScreenState extends ConsumerState<MyInformationScreen> {
  final _ageController = TextEditingController();
  final _hospitalAreaController = TextEditingController();
  String? _selectedGroup;
  String? _selectedGender;
  bool _isDonor = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    final data = await ref.read(firestoreServiceProvider).getUserProfile(user.uid);
    if (data != null && mounted) {
      setState(() {
        _selectedGroup = data['bloodGroup'];
        _selectedGender = data['gender'];
        _ageController.text = data['age']?.toString() ?? '';
        _hospitalAreaController.text = data['hospitalArea'] ?? '';
        _isDonor = data['isDonor'] ?? false;
        _loading = false;
      });
    } else if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    if (_isDonor && (_selectedGroup == null || _selectedGender == null || _ageController.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Blood group, gender and age are required to become a donor')),
      );
      return;
    }

    setState(() => _loading = true);

    final profileData = {
      'bloodGroup': _selectedGroup,
      'gender': _selectedGender,
      'age': int.tryParse(_ageController.text.trim()),
      'hospitalArea': _hospitalAreaController.text.trim(),
      'isDonor': _isDonor,
    };

    await ref.read(firestoreServiceProvider).createUserProfile(user.uid, profileData);

    if (_isDonor) {
      // Location is optional: if it is not available, the donor profile is still
      // created and the map shows a default position.
      final position = await LocationService().getCurrentLocation();
      await ref.read(firestoreServiceProvider).setDonorProfile(user.uid, {
        'name': user.displayName ?? 'Donor',
        'bloodGroup': _selectedGroup,
        'age': int.tryParse(_ageController.text.trim()) ?? 0,
        'gender': _selectedGender,
        'hospitalArea': _hospitalAreaController.text.trim(),
        'isAvailable': true,
        'phone': user.phoneNumber ?? '',
        'distanceKm': 0.0,
        'latitude': position?.latitude ?? 34.0151,
        'longitude': position?.longitude ?? 71.5249,
      });
    } else {
      await ref.read(firestoreServiceProvider).removeDonorProfile(user.uid);
    }

    if (mounted) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Information saved successfully')));
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _ageController.dispose();
    _hospitalAreaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('My Information', style: AppTextStyles.heading3.copyWith(fontSize: context.sp(16))),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(context.w(AppConstants.paddingL)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Blood Group', style: AppTextStyles.label.copyWith(fontSize: context.sp(13))),
              SizedBox(height: context.h(AppConstants.paddingS)),
              Wrap(
                spacing: context.w(8),
                runSpacing: context.h(8),
                children: _bloodGroups.map((g) {
                  final isSelected = g == _selectedGroup;
                  return ChoiceChip(
                    label: Text(g, style: TextStyle(fontSize: context.sp(13))),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedGroup = g),
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary),
                    side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
                  );
                }).toList(),
              ),
              SizedBox(height: context.h(AppConstants.paddingM)),

              Text('Gender', style: AppTextStyles.label.copyWith(fontSize: context.sp(13))),
              SizedBox(height: context.h(AppConstants.paddingS)),
              Row(
                children: _genders.map((g) {
                  final isSelected = g == _selectedGender;
                  return Padding(
                    padding: EdgeInsets.only(right: context.w(8)),
                    child: ChoiceChip(
                      label: Text(g, style: TextStyle(fontSize: context.sp(13))),
                      selected: isSelected,
                      onSelected: (_) => setState(() => _selectedGender = g),
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary),
                      side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: context.h(AppConstants.paddingM)),

              CustomTextField(
                label: 'Age',
                hint: 'Enter your age',
                prefixIcon: Icons.cake_outlined,
                controller: _ageController,
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: context.h(AppConstants.paddingM)),

              CustomTextField(
                label: 'Area / Hospital Nearby',
                hint: 'e.g. Peshawar, Hayatabad',
                prefixIcon: Icons.location_on_outlined,
                controller: _hospitalAreaController,
              ),
              SizedBox(height: context.h(AppConstants.paddingL)),

              Container(
                padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
                decoration: BoxDecoration(
                  color: AppColors.surfaceTint,
                  borderRadius: BorderRadius.circular(context.w(AppConstants.radiusMedium)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Available as Donor',
                              style: AppTextStyles.heading3.copyWith(fontSize: context.sp(14))),
                          Text('Other people will see your profile in Find Donors',
                              style: AppTextStyles.bodySmall.copyWith(fontSize: context.sp(11))),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isDonor,
                      activeColor: AppColors.primary,
                      onChanged: (val) => setState(() => _isDonor = val),
                    ),
                  ],
                ),
              ),
              SizedBox(height: context.h(AppConstants.paddingXL)),

              CustomButton(label: 'Save', onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}