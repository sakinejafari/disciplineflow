import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../../providers/auth_provider.dart';
import '../../core/themes/app_colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  int _selectedAvatarIndex = 0;
  bool _isEditing = false;
  bool _isSaving = false;
  bool _isLoading = true;

// ========== User Photo Path ==========

  String? _userImagePath;
  final ImagePicker _imagePicker = ImagePicker();

  // ========== Default avatars ==========
  final List<Map<String, dynamic>> _avatars = [
    {'emoji': '🥰', 'color': const Color(0xFFFF6B9D), 'name': 'Cute Love'},
    {'emoji': '😊', 'color': const Color(0xFFFFB800), 'name': 'Happy'},
    {'emoji': '🌟', 'color': const Color(0xFF6C63FF), 'name': 'Star'},
    {'emoji': '🌸', 'color': const Color(0xFFFF8A5C), 'name': 'Sakura'},
    {'emoji': '🦋', 'color': const Color(0xFFA855F7), 'name': 'Butterfly'},
    {'emoji': '🌈', 'color': const Color(0xFF00D2A0), 'name': 'Rainbow'},
    {'emoji': '🎀', 'color': const Color(0xFFFF6B9D), 'name': 'Ribbon'},
    {'emoji': '🌺', 'color': const Color(0xFFFF8A5C), 'name': 'Hibiscus'},
    {'emoji': '🐱', 'color': const Color(0xFFFFB800), 'name': 'Kitty'},
    {'emoji': '🐶', 'color': const Color(0xFF6C63FF), 'name': 'Puppy'},
    {'emoji': '🦊', 'color': const Color(0xFFFF8A5C), 'name': 'Fox'},
    {'emoji': '🐼', 'color': const Color(0xFF8888A8), 'name': 'Panda'},
    {'emoji': '🐨', 'color': const Color(0xFF8888A8), 'name': 'Koala'},
    {'emoji': '🦄', 'color': const Color(0xFFA855F7), 'name': 'Unicorn'},
    {'emoji': '🐧', 'color': const Color(0xFF4A4A6A), 'name': 'Penguin'},
    {'emoji': '🐳', 'color': const Color(0xFF2DD4BF), 'name': 'Whale'},
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // ==========Loading data ==========
  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final user = authProvider.currentUser;

      String savedName = user?.displayName ?? 'User';
      String savedEmail = user?.email ?? '';
      String savedPhone = user?.phoneNumber ?? '';

      try {
        final box = await Hive.openBox('userProfile');
        if (box.containsKey('displayName')) {
          savedName = box.get('displayName') as String;
        }
        if (box.containsKey('email')) {
          savedEmail = box.get('email') as String;
        }
        if (box.containsKey('phoneNumber')) {
          savedPhone = box.get('phoneNumber') as String;
        }
        if (box.containsKey('avatarIndex')) {
          _selectedAvatarIndex = box.get('avatarIndex') as int;
        }
        if (box.containsKey('userImagePath')) {
          _userImagePath = box.get('userImagePath') as String?;
          if (_userImagePath != null && !File(_userImagePath!).existsSync()) {
            _userImagePath = null;
          }
        }
      } catch (e) {
        print('Error loading profile from Hive: $e');
      }

      _nameController.text = savedName;
      _emailController.text = savedEmail;
      _phoneController.text = savedPhone;
    } catch (e) {
      print('Error loading user data: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // ==========Select photo from gallery ==========
  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 300,
        maxHeight: 300,
        imageQuality: 80,
      );

      if (image == null) return;

      final appDir = await getApplicationDocumentsDirectory();
      final fileName = 'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedPath = path.join(appDir.path, fileName);

      final File savedImage = await File(image.path).copy(savedPath);

      setState(() {
        _userImagePath = savedImage.path;
      });

      final box = await Hive.openBox('userProfile');
      await box.put('userImagePath', savedImage.path);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Avatar image updated!'),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error picking image: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  // ========== Delete user photo ==========
  Future<void> _removeImage() async {
    if (_userImagePath == null) return;

    try {
      final file = File(_userImagePath!);
      if (await file.exists()) {
        await file.delete();
      }

      setState(() {
        _userImagePath = null;
      });

      final box = await Hive.openBox('userProfile');
      await box.delete('userImagePath');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Avatar image removed'),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error removing image: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  // ========== Save profile ==========
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final authProvider = context.read<AuthProvider>();

      await authProvider.updateProfile(
        displayName: _nameController.text.trim(),
      );

      final box = await Hive.openBox('userProfile');
      await box.put('displayName', _nameController.text.trim());
      await box.put('email', _emailController.text.trim());
      await box.put('phoneNumber', _phoneController.text.trim());
      await box.put('avatarIndex', _selectedAvatarIndex);

      setState(() => _isEditing = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Profile saved successfully!'),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error saving profile: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  // ==========Exit dialog==========
  Future<void> _showLogoutDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (result == true) {
      final authProvider = context.read<AuthProvider>();
      await authProvider.signOut();
      if (mounted) {
        context.go('/welcome');
      }
    }
  }

  // ========== Coming Soon dialog ==========
  void _showComingSoonDialog(String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        title: Row(
          children: [
            const Icon(Icons.construction, color: AppColors.warning),
            const SizedBox(width: 8),
            Text(feature),
          ],
        ),
        content: const Text(
          'This feature is coming soon! 🚀\nWe\'re working hard to bring you this functionality.',
          style: TextStyle(fontSize: 14, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // ==========  About dialog ==========
  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        title: const Text('About DisciplineFlow'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              '🎯',
              style: TextStyle(fontSize: 48),
            ),
            const SizedBox(height: 12),
            const Text(
              'DisciplineFlow',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Version 1.0.0',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: 12),
            const Divider(color: AppColors.divider),
            const SizedBox(height: 8),
            const Text(
              'Master your focus, achieve your goals',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '© ${DateTime.now().year} DisciplineFlow',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  final _formKey = GlobalKey<FormState>();

  // ========== Get current avatar==========
  Widget _getCurrentAvatar({double size = 120}) {
    if (_userImagePath != null && File(_userImagePath!).existsSync()) {
      return ClipOval(
        child: Image.file(
          File(_userImagePath!),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _getDefaultAvatar(size: size);
          },
        ),
      );
    }
    return _getDefaultAvatar(size: size);
  }

  Widget _getDefaultAvatar({double size = 120}) {
    final avatar = _avatars[_selectedAvatarIndex];
    final color = avatar['color'] as Color;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Center(
        child: Text(
          avatar['emoji'],
          style: TextStyle(fontSize: size * 0.5),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit),
            onPressed: _isEditing
                ? _saveProfile
                : () {
                    setState(() => _isEditing = true);
                  },
            tooltip: _isEditing ? 'Save' : 'Edit Profile',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _showLogoutDialog,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  _buildAvatarSection(),
                  const SizedBox(height: AppSpacing.xl),
                  _buildUserInfoForm(user),
                  const SizedBox(height: AppSpacing.xl),
                  _buildAccountInfo(user),
                  const SizedBox(height: AppSpacing.xl),
                  _buildSettingsOptions(),
                ],
              ),
            ),
    );
  }

  // ========== Avatar section ==========
  Widget _buildAvatarSection() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            children: [
              _getCurrentAvatar(size: 120),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.camera_alt,
                        color: Colors.white, size: 22),
                    onPressed: _pickImage,
                    padding: const EdgeInsets.all(8),
                    constraints: const BoxConstraints(),
                    iconSize: 22,
                  ),
                ),
              ),
              if (_userImagePath != null)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.close,
                          color: Colors.white, size: 16),
                      onPressed: _removeImage,
                      padding: const EdgeInsets.all(6),
                      constraints: const BoxConstraints(),
                      iconSize: 16,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            _userImagePath != null
                ? 'Custom Photo'
                : _avatars[_selectedAvatarIndex]['name'],
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.photo_library),
            label: const Text('Choose from Gallery'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            '— or choose an avatar —',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 180,
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.0,
              ),
              itemCount: _avatars.length,
              itemBuilder: (context, index) {
                final isSelected =
                    index == _selectedAvatarIndex && _userImagePath == null;
                final avatar = _avatars[index];
                final color = avatar['color'] as Color;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedAvatarIndex = index;
                      _userImagePath = null;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? LinearGradient(
                              colors: [color, color.withOpacity(0.6)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isSelected ? null : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: isSelected
                          ? Border.all(color: color, width: 3)
                          : Border.all(color: Colors.transparent, width: 2),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: color.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        avatar['emoji'],
                        style: TextStyle(
                          fontSize: isSelected ? 32 : 26,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ========== User Profile Form ==========
  Widget _buildUserInfoForm(dynamic user) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Personal Information',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                if (_isEditing)
                  TextButton(
                    onPressed: _saveProfile,
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Save All'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _nameController,
              enabled: _isEditing,
              decoration: InputDecoration(
                labelText: 'Name',
                hintText: 'Enter your name',
                prefixIcon: Icon(Icons.person, color: AppColors.primary),
                filled: true,
                fillColor:
                    _isEditing ? AppColors.background : AppColors.surfaceLight,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: _isEditing
                    ? null
                    : const Icon(Icons.lock_outline,
                        size: 16, color: AppColors.textTertiary),
              ),
              style: TextStyle(
                color:
                    _isEditing ? AppColors.textPrimary : AppColors.textTertiary,
              ),
              validator: (val) =>
                  val == null || val.isEmpty ? 'Enter your name' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _emailController,
              enabled: false,
              decoration: InputDecoration(
                labelText: 'Email',
                hintText: 'Not set',
                prefixIcon: Icon(Icons.email, color: AppColors.primary),
                filled: true,
                fillColor: AppColors.surfaceLight,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: const Icon(Icons.lock_outline,
                    size: 16, color: AppColors.textTertiary),
                helperText: 'Email cannot be changed',
                helperStyle:
                    TextStyle(fontSize: 11, color: AppColors.textTertiary),
              ),
              style: const TextStyle(color: AppColors.textTertiary),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _phoneController,
              enabled: false,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                hintText: 'Not set',
                prefixIcon: Icon(Icons.phone, color: AppColors.primary),
                filled: true,
                fillColor: AppColors.surfaceLight,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: const Icon(Icons.lock_outline,
                    size: 16, color: AppColors.textTertiary),
                helperText: 'Phone number cannot be changed',
                helperStyle:
                    TextStyle(fontSize: 11, color: AppColors.textTertiary),
              ),
              style: const TextStyle(color: AppColors.textTertiary),
            ),
            if (_isEditing) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: AppColors.warning.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        color: AppColors.warning, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Email and phone number can only be changed through Firebase authentication',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ==========Account information ==========
  Widget _buildAccountInfo(dynamic user) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Account Information',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildInfoRow('User ID', user?.uid ?? 'N/A'),
          const Divider(height: 32, color: AppColors.divider),
          _buildInfoRow('Account Created', 'Recently'),
          const Divider(height: 32, color: AppColors.divider),
          _buildInfoRow(
              'Email Verified', user?.emailVerified == true ? '✅ Yes' : '❌ No'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  // ========== Settings ==========
  Widget _buildSettingsOptions() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Settings',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // ========== Notifications ==========
          _buildSettingTile(
            icon: Icons.notifications,
            title: 'Notifications',
            subtitle: 'Manage your notifications',
            color: AppColors.primary,
            onTap: () => context.push('/notifications'),
          ),

          // ========== Backup & Sync  ==========
          _buildSettingTile(
            icon: Icons.cloud_upload,
            title: 'Backup & Sync',
            subtitle: 'Backup your data to Google Drive',
            color: AppColors.primary,
            onTap: () => context.push('/settings'),
          ),

          // ==========  Privacy & Security ==========
          _buildSettingTile(
            icon: Icons.security,
            title: 'Privacy & Security',
            subtitle: 'Manage your privacy settings',
            color: AppColors.purple,
            onTap: () => _showComingSoonDialog('Privacy & Security'),
          ),

          // ========== Help & Support ==========
          _buildSettingTile(
            icon: Icons.help,
            title: 'Help & Support',
            subtitle: 'Get help and support',
            color: AppColors.teal,
            onTap: () => _showComingSoonDialog('Help & Support'),
          ),

          // ==========  About ==========
          _buildSettingTile(
            icon: Icons.info,
            title: 'About',
            subtitle: 'Version 1.0.0',
            color: AppColors.textSecondary,
            onTap: () => _showAboutDialog(),
          ),

          const SizedBox(height: AppSpacing.md),

          // ========== Logout ==========
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.error.withOpacity(0.3)),
            ),
            child: ListTile(
              leading: Icon(Icons.logout, color: AppColors.error),
              title: Text(
                'Logout',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: const Text('Sign out of your account'),
              trailing:
                  Icon(Icons.chevron_right, color: AppColors.textTertiary),
              onTap: _showLogoutDialog,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.divider.withOpacity(0.5)),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textTertiary,
                ),
              )
            : null,
        trailing: const Icon(Icons.chevron_right,
            size: 20, color: AppColors.textTertiary),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }
}
