import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/feedback.dart';
import '../../core/utils/validators.dart';
import '../../models/availability_slot.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_chip.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/availability_editor.dart';
import '../../widgets/bottom_action_bar.dart';
import '../../widgets/section_header.dart';

/// CSC661 Core Process #1 - "User Profile Setup":
/// interests, preferred categories and available time slots.
/// Also collects the details needed to register (name, ID, phone, faculty).
///
/// Used twice: [isInitialSetup] true right after sign-up (no back button),
/// false when editing from the Profile tab.
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, required this.isInitialSetup});

  final bool isInitialSetup;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _studentId;
  late final TextEditingController _phone;
  String? _faculty;
  late List<String> _interests;
  late List<String> _categories;
  late List<AvailabilitySlot> _slots;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user!;
    _name = TextEditingController(text: user.name);
    _studentId = TextEditingController(text: user.studentId);
    _phone = TextEditingController(text: user.phone);
    _faculty = Faculties.list.contains(user.faculty) ? user.faculty : null;
    _interests = [...user.interests];
    _categories = [...user.preferredCategories];
    _slots = [...user.availability];
  }

  @override
  void dispose() {
    _name.dispose();
    _studentId.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final updated = auth.user!.copyWith(
      name: _name.text.trim(),
      studentId: _studentId.text.trim(),
      phone: _phone.text.trim(),
      faculty: _faculty,
      interests: _interests,
      preferredCategories: _categories,
      availability: _slots,
      profileSetupDone: true,
    );
    final ok = await runGuarded(
      () => auth.updateProfile(updated),
      successMessage: 'Profile saved',
    );
    // On first setup AppRoot swaps to the home screen by itself.
    if (ok && !widget.isInitialSetup && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<AuthProvider, bool>((a) => a.isBusy);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.isInitialSetup,
        title: Text(
            widget.isInitialSetup ? 'Set up your profile' : 'Edit profile'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            if (widget.isInitialSetup) ...[
              Text(
                'Tell us what you like and when you are free. We use this to recommend events and build your timetable.',
                style: AppText.bodyMuted,
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
            const SectionHeader('About you',
                subtitle: 'Needed to register for events'),
            AppTextField(
              label: 'Full name',
              controller: _name,
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.required(v, 'Name'),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Student ID',
              controller: _studentId,
              hint: '2024643144',
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              validator: Validators.studentId,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Phone number',
              controller: _phone,
              hint: '013-6390992',
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              validator: Validators.phone,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Faculty', style: AppText.subtitle.copyWith(fontSize: 13)),
            const SizedBox(height: AppSpacing.sm - 2),
            DropdownButtonFormField<String>(
              initialValue: _faculty,
              hint: const Text('Select faculty'),
              items: [
                for (final f in Faculties.list)
                  DropdownMenuItem(value: f, child: Text(f)),
              ],
              onChanged: (v) => setState(() => _faculty = v),
              validator: (v) => v == null ? 'Faculty is required' : null,
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader('Your interests',
                subtitle:
                    'Pick all that apply - strongest signal for matching'),
            MultiChipSelector(
              options: Interests.list,
              selected: _interests,
              onChanged: (v) => setState(() => _interests = v),
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader('Preferred categories'),
            MultiChipSelector(
              options: EventCategories.list,
              selected: _categories,
              onChanged: (v) => setState(() => _categories = v),
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader('Free time slots',
                subtitle: 'Your timetable only suggests events inside these'),
            AvailabilityEditor(
              slots: _slots,
              onChanged: (v) => setState(() => _slots = v),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: AppButton(
          label: widget.isInitialSetup ? 'Save and continue' : 'Save changes',
          isLoading: busy,
          onPressed: _save,
        ),
      ),
    );
  }
}
