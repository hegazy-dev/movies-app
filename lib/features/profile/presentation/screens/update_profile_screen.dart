import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:movies/core/constants/app_assets.dart';
import 'package:movies/features/auth/presentation/screens/forget_password_screen.dart';
import 'package:movies/features/profile/data/repositories/profile_repository.dart';
import 'package:movies/features/profile/presentation/widgets/avatar_picker.dart';
import 'package:movies/features/profile/presentation/widgets/update_profile_form.dart';
import 'package:movies/core/theme/app_colors.dart';
import 'package:movies/shared/widgets/default_elevated_button.dart';

class UpdateProfileScreen extends StatefulWidget {
  final UserProfile profile;

  const UpdateProfileScreen({super.key, required this.profile});

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late int _selectedAvatarIndex = widget.profile.avatarIndex;
  late final _nameController = TextEditingController(text: widget.profile.name);
  late final _phoneController = TextEditingController(
    text: widget.profile.phone,
  );
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final index = await showModalBottomSheet<int>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: AvatarPicker(
            selectedIndex: _selectedAvatarIndex,
            onAvatarSelected: (index) => Navigator.pop(context, index),
          ),
        ),
      ),
    );

    if (mounted && index != null) {
      setState(() => _selectedAvatarIndex = index);
    }
  }

  Future<void> _saveProfile() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final profile = UserProfile(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      avatarIndex: _selectedAvatarIndex,
    );

    try {
      await ProfileRepository().saveProfile(user.uid, profile);
      if (mounted) Navigator.pop(context, profile);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not update your profile. Try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final canResetPassword =
        user?.providerData.any(
          (provider) => provider.providerId == 'password',
        ) ??
        false;

    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: const Text('Pick Avatar')),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Semantics(
                          label: 'Pick avatar',
                          button: true,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: _saving ? null : _pickAvatar,
                            child: Image.asset(
                              AppAssets.avatars[_selectedAvatarIndex],
                              width: 144,
                              height: 144,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        UpdateProfileFields(
                          nameController: _nameController,
                          phoneController: _phoneController,
                          onResetPassword: canResetPassword && !_saving
                              ? () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ForgetPasswordScreen(
                                      initialEmail: user?.email ?? '',
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton(
                      onPressed: null,
                      style: ElevatedButton.styleFrom(
                        disabledBackgroundColor: AppColors.red.withValues(
                          alpha: 0.25,
                        ),
                        minimumSize: const Size(0, 48),
                      ),
                      child: const Text('Delete Account'),
                    ),
                    const SizedBox(height: 12),
                    DefaultElevatedButton(
                      label: _saving ? 'Saving…' : 'Update Data',
                      onPressed: _saving ? null : _saveProfile,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
