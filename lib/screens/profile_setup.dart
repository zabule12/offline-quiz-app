import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/app_controller.dart';

/// Offline student profile setup and editing screen (Name + Department + optional Student ID).
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({
    super.key,
    required this.controller,
    this.isEditing = false,
    this.onSaved,
  });

  final AppController controller;
  final bool isEditing;
  final VoidCallback? onSaved;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _studentIdController;
  String? _selectedDepartment;
  bool _saving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final existing = widget.controller.activeUser;
    final prefillName = existing != null && existing.name != User.defaultName
        ? existing.name
        : '';
    final prefillDept =
        existing != null &&
            User.availableDepartments.contains(existing.department)
        ? existing.department
        : null;
    final prefillId = existing?.studentId ?? '';

    _nameController = TextEditingController(text: prefillName);
    _studentIdController = TextEditingController(text: prefillId);
    _selectedDepartment = prefillDept;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _studentIdController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() => _errorText = null);

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final dept = _selectedDepartment;
    if (dept == null || dept.isEmpty) {
      return;
    }

    setState(() => _saving = true);
    try {
      final ok = await widget.controller.saveProfile(
        name: _nameController.text.trim(),
        department: dept,
        studentId: User.normalizeStudentId(_studentIdController.text),
      );

      if (!mounted) return;
      if (!ok) {
        setState(() {
          _errorText = 'Could not save profile. Please check your inputs.';
          _saving = false;
        });
        return;
      }

      widget.onSaved?.call();
      if (widget.isEditing && Navigator.of(context).canPop()) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorText = 'Failed to save profile: $e';
      });
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: widget.isEditing
          ? AppBar(title: const Text('Edit Student Profile'))
          : null,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 40).clamp(0, 2000),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(color: colorScheme.outlineVariant),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      Icons.school_rounded,
                                      size: 28,
                                      color: colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          widget.isEditing
                                              ? 'Update Your Profile'
                                              : 'Student Profile Setup',
                                          style: theme.textTheme.titleLarge
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Saved locally on your device • 100% offline',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color:
                                                colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 22),
                              if (_errorText != null) ...[
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: colorScheme.errorContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _errorText!,
                                    style: TextStyle(
                                      color: colorScheme.onErrorContainer,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                              ],
                              TextFormField(
                                key: const Key('profile_name_field'),
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Student Name *',
                                  hintText: 'e.g., Alex Morgan',
                                  prefixIcon: Icon(Icons.person_outline),
                                  border: OutlineInputBorder(),
                                ),
                                validator: User.validateName,
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<String>(
                                key: const Key('profile_department_field'),
                                initialValue: _selectedDepartment,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Department *',
                                  prefixIcon: Icon(Icons.apartment_rounded),
                                  border: OutlineInputBorder(),
                                ),
                                hint: const Text('Select your department'),
                                items: [
                                  for (final dept
                                      in User.availableDepartments)
                                    DropdownMenuItem<String>(
                                      value: dept,
                                      child: Text(dept),
                                    ),
                                ],
                                validator: User.validateDepartment,
                                onChanged: (val) =>
                                    setState(() => _selectedDepartment = val),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                key: const Key('profile_student_id_field'),
                                controller: _studentIdController,
                                textInputAction: TextInputAction.done,
                                decoration: const InputDecoration(
                                  labelText: 'Student ID (Optional)',
                                  hintText: 'Not provided if left blank',
                                  helperText:
                                      'Optional — displays "Not provided" if left empty',
                                  prefixIcon: Icon(Icons.badge_outlined),
                                  border: OutlineInputBorder(),
                                ),
                                onFieldSubmitted: (_) => _submit(),
                              ),
                              const SizedBox(height: 24),
                              FilledButton.icon(
                                key: const Key('profile_continue_button'),
                                onPressed: _saving ? null : _submit,
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                ),
                                icon: _saving
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.arrow_forward_rounded),
                                label: const Text('Continue'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
