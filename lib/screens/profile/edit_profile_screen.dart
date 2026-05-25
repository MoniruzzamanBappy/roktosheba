import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';
import '../../widgets/app_motion.dart';
import '../../widgets/common_header.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  static const String routeName = '/edit-profile';

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _photoUrlController = TextEditingController();
  final _districtController = TextEditingController();
  final _areaController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;

  User? get _user => AuthService.currentUser;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _photoUrlController.dispose();
    _districtController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final user = _user;
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final data = doc.data() ?? {};

      _nameController.text = (data['name'] ?? user.displayName ?? '')
          .toString();
      _phoneController.text = (data['phone'] ?? user.phoneNumber ?? '')
          .toString();
      _photoUrlController.text = (data['photoUrl'] ?? user.photoURL ?? '')
          .toString();
      _districtController.text = (data['district'] ?? '').toString();
      _areaController.text = (data['area'] ?? '').toString();
    } catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, 'Could not load profile: $error');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final user = _user;
    if (user == null) {
      showErrorSnackBar(context, 'Please login again to update your profile.');
      return;
    }

    setState(() => _isSaving = true);

    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final photoUrl = _photoUrlController.text.trim();
    final district = _districtController.text.trim();
    final area = _areaController.text.trim();

    try {
      await user.updateDisplayName(name);
      await user.updatePhotoURL(photoUrl.isEmpty ? null : photoUrl);
      await user.reload();

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': name,
        'email': user.email ?? '',
        'phone': phone,
        'photoUrl': photoUrl,
        'district': district,
        'area': area,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;
      showSuccessSnackBar(context, 'Profile updated successfully.');
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, 'Profile update failed: $error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final imageUrl = _photoUrlController.text.trim().isNotEmpty
        ? _photoUrlController.text.trim()
        : user?.photoURL;
    final userInitials = user?.displayName?.isNotEmpty == true
        ? user!.displayName![0].toUpperCase()
        : (user?.email?.isNotEmpty == true)
        ? user!.email![0].toUpperCase()
        : 'U';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CommonHeader(title: 'Edit Profile', showBackButton: true),
      body: AnimatedSoftBackground(
        child: SafeArea(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 40),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ── Avatar & title ──
                        FadeSlideIn(
                          child: ModernCard(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Stack(
                                  alignment: Alignment.bottomRight,
                                  children: [
                                    Hero(
                                      tag: 'profile_avatar',
                                      child: Container(
                                        width: 100,
                                        height: 100,
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryLight,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.primary
                                                  .withValues(alpha: 0.20),
                                              blurRadius: 20,
                                              offset: const Offset(0, 8),
                                            ),
                                          ],
                                          image:
                                              imageUrl != null &&
                                                  imageUrl.isNotEmpty
                                              ? DecorationImage(
                                                  image: NetworkImage(imageUrl),
                                                  fit: BoxFit.cover,
                                                )
                                              : null,
                                        ),
                                        child:
                                            imageUrl == null || imageUrl.isEmpty
                                            ? Center(
                                                child: Text(
                                                  userInitials,
                                                  style: const TextStyle(
                                                    color: AppColors.primary,
                                                    fontSize: 38,
                                                    fontWeight: FontWeight.w900,
                                                  ),
                                                ),
                                              )
                                            : null,
                                      ),
                                    ),
                                    Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        gradient: AppColors.heroGradient,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.edit_rounded,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Update your profile',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  user?.email ?? 'No email found',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // ── Form fields ──
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 80),
                          child: ModernCard(
                            child: Column(
                              children: [
                                _ProfileField(
                                  controller: _nameController,
                                  label: 'Full Name',
                                  icon: Icons.person_outline_rounded,
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return 'Please enter your name';
                                    }
                                    if (v.trim().length < 2) {
                                      return 'Name is too short';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                _ProfileField(
                                  controller: _phoneController,
                                  label: 'Phone Number',
                                  icon: Icons.phone_outlined,
                                  keyboardType: TextInputType.phone,
                                  validator: (v) {
                                    final t = v?.trim() ?? '';
                                    if (t.isEmpty) return null;
                                    if (t.length < 8) {
                                      return 'Enter a valid phone number';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                _ProfileField(
                                  controller: _photoUrlController,
                                  label: 'Photo URL (optional)',
                                  icon: Icons.image_outlined,
                                  keyboardType: TextInputType.url,
                                  onChanged: (_) => setState(() {}),
                                ),
                                const SizedBox(height: 14),
                                _ProfileField(
                                  controller: _districtController,
                                  label: 'District',
                                  icon: Icons.location_city_outlined,
                                ),
                                const SizedBox(height: 14),
                                _ProfileField(
                                  controller: _areaController,
                                  label: 'Area',
                                  icon: Icons.place_outlined,
                                  textInputAction: TextInputAction.done,
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        FadeSlideIn(
                          delay: const Duration(milliseconds: 160),
                          child: GradientButton(
                            label: _isSaving ? 'Saving…' : 'Save Changes',
                            icon: Icons.check_rounded,
                            isLoading: _isSaving,
                            onPressed: _saveProfile,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _ProfileField extends StatefulWidget {
  const _ProfileField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.textInputAction = TextInputAction.next,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;

  @override
  State<_ProfileField> createState() => _ProfileFieldState();
}

class _ProfileFieldState extends State<_ProfileField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _anim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (f) {
        setState(() => _focused = f);
        if (f) {
          _ctrl.forward();
        } else {
          _ctrl.reverse();
        }
      },
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, child) => Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Color.lerp(
                AppColors.border,
                AppColors.primary,
                _anim.value,
              )!,
              width: 1.0 + _anim.value * 0.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: _anim.value * 0.08),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
            color: AppColors.surface,
          ),
          child: child,
        ),
        child: TextFormField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          validator: widget.validator,
          onChanged: widget.onChanged,
          textInputAction: widget.textInputAction,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
            fontSize: 15,
          ),
          decoration: InputDecoration(
            labelText: widget.label,
            labelStyle: TextStyle(
              color: _focused ? AppColors.primary : AppColors.textSecondary,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
            prefixIcon: Icon(
              widget.icon,
              color: _focused ? AppColors.primary : AppColors.textLight,
              size: 20,
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            filled: false,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ),
    );
  }
}
