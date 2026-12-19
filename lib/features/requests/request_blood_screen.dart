import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/them/app_text_style.dart';
import '../../core/constant/app_constant.dart';
import '../../core/utils/responsive.dart';
import '../../shared/widgets/custome_button.dart';
import '../../shared/widgets/custom_text_field.dart';
import '../auth/auth_provider.dart';
import '../donors/donors_provider.dart';
import 'requests_provider.dart';

class RequestBloodScreen extends ConsumerStatefulWidget {
  /// Optional. If given (coming from Find Donors), the recipient is pre-selected.
  final String? toUid;
  final String? toName;
  const RequestBloodScreen({super.key, this.toUid, this.toName});

  @override
  ConsumerState<RequestBloodScreen> createState() => _RequestBloodScreenState();
}

class _RequestBloodScreenState extends ConsumerState<RequestBloodScreen> {
  final _formKey = GlobalKey<FormState>();
  String _bloodGroup = 'A+';
  String? _selectedUid;
  String? _selectedName;
  final _unitsController = TextEditingController(text: '1');
  final _hospitalController = TextEditingController();
  final _reasonController = TextEditingController();

  bool get _hasPreselectedRecipient => widget.toUid != null;

  @override
  void initState() {
    super.initState();
    _selectedUid = widget.toUid;
    _selectedName = widget.toName;
  }

  @override
  void dispose() {
    _unitsController.dispose();
    _hospitalController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedUid == null) return;

    final ok = await ref.read(requestFormControllerProvider.notifier).submit(
      toUid: _selectedUid!,
      toName: _selectedName ?? 'User',
      bloodGroup: _bloodGroup,
      units: int.parse(_unitsController.text.trim()),
      hospitalName: _hospitalController.text.trim(),
      reason: _reasonController.text.trim(),
    );
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request sent successfully')),
      );
      Navigator.of(context).pop();
    } else {
      final error = ref.read(requestFormControllerProvider).error;
      final message = error.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  /// Label shown above a field, same placement as CustomTextField labels.
  Widget _label(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: context.h(6)),
      child: Text(text, style: AppTextStyles.label.copyWith(fontSize: context.sp(12))),
    );
  }

  Widget _recipientField() {
    // Coming from Find Donors: show the chosen person, no dropdown needed.
    if (_hasPreselectedRecipient) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Send request to'),
          InputDecorator(
            decoration: const InputDecoration(),
            child: Text(_selectedName ?? ''),
          ),
        ],
      );
    }

    final currentUid = ref.watch(authStateProvider).value?.uid;
    final usersAsync = ref.watch(usersDirectoryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Send request to'),
        usersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => const Text('Could not load users'),
          data: (users) {
            final others = users.where((u) => u.id != currentUid).toList();
            if (others.isEmpty) {
              return const Text('No other users found yet');
            }
            return DropdownButtonFormField<String>(
              value: _selectedUid,
              isExpanded: true,
              hint: const Text('Select a person'),
              items: others
                  .map((u) => DropdownMenuItem<String>(
                value: u.id,
                child: Text(
                  u.bloodGroup == null ? u.name : '${u.name} (${u.bloodGroup})',
                  overflow: TextOverflow.ellipsis,
                ),
              ))
                  .toList(),
              onChanged: (id) {
                setState(() {
                  _selectedUid = id;
                  _selectedName = others.firstWhere((u) => u.id == id).name;
                });
              },
              validator: (v) => v == null ? 'Please select a person' : null,
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(requestFormControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(_hasPreselectedRecipient
            ? 'Request ${widget.toName}'
            : 'New Request'),
      ),
      body: Padding(
        padding: EdgeInsets.all(context.w(AppConstants.paddingM)),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _recipientField(),
              SizedBox(height: context.h(16)),
              _label('Blood Group'),
              DropdownButtonFormField<String>(
                value: _bloodGroup,
                items: ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-']
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) => setState(() => _bloodGroup = v ?? _bloodGroup),
              ),
              SizedBox(height: context.h(16)),
              CustomTextField(
                label: 'Units Needed',
                hint: 'e.g. 1',
                controller: _unitsController,
                keyboardType: TextInputType.number,
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Please enter the number of units';
                  final units = int.tryParse(text);
                  if (units == null) return 'Units must be a number';
                  if (units < 1 || units > 10) {
                    return 'Units must be between 1 and 10';
                  }
                  return null;
                },
              ),
              SizedBox(height: context.h(16)),
              CustomTextField(
                label: 'Hospital Name',
                hint: 'e.g. Lady Reading Hospital',
                controller: _hospitalController,
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Please enter the hospital name';
                  if (text.length < 3) return 'Hospital name is too short';
                  return null;
                },
              ),
              SizedBox(height: context.h(16)),
              CustomTextField(
                label: 'Reason',
                hint: 'e.g. Surgery, accident, etc.',
                controller: _reasonController,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a reason';
                  }
                  return null;
                },
              ),
              SizedBox(height: context.h(24)),
              CustomButton(
                label: 'Send Request',
                isLoading: state.isLoading,
                onPressed: state.isLoading ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}