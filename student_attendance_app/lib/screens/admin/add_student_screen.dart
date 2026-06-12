import 'package:flutter/material.dart';
import '../../db/database_helper.dart';
import '../../models/user.dart';
import '../../utils/colors.dart';
import '../../utils/constants.dart';

class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({super.key});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final _formKey         = GlobalKey<FormState>();
  final _nameCtrl        = TextEditingController();
  final _usernameCtrl    = TextEditingController();
  final _passwordCtrl    = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  bool _obscurePassword        = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading              = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  // ─── Auto-generate username from name ────────────────────────────────────

  void _onNameChanged(String value) {
    final generated = value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'[^a-z0-9_]'), '');
    _usernameCtrl.text = generated;
  }

  // ─── Save student ─────────────────────────────────────────────────────────

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final newStudent = User(
      name:     _nameCtrl.text.trim(),
      username: _usernameCtrl.text.trim(),
      password: _passwordCtrl.text.trim(),
      role:     AppConstants.roleStudent,
    );

    final result = await DatabaseHelper.instance.addStudent(newStudent);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result == -1) {
      // Username already exists
      _showError('Username "${newStudent.username}" is already taken. '
          'Please choose a different one.');
      return;
    }

    // Success
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            '${newStudent.name} added successfully!'),
        backgroundColor: AppColors.success,
        behavior:        SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
      ),
    );

    Navigator.pop(context); // return to admin dashboard
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: AppColors.error),
            SizedBox(width: 8),
            Text('Error',
                style: TextStyle(
                    color: AppColors.error,
                    fontWeight: FontWeight.w700)),
          ],
        ),
        content: Text(message,
            style: const TextStyle(fontSize: 14)),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blushWhite,
      appBar: AppBar(
        title:           const Text('Add student'),
        leading: IconButton(
          icon:      const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child:   Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopCard(),
              const SizedBox(height: 20),
              _buildFormCard(),
              const SizedBox(height: 24),
              _buildSaveButton(),
              const SizedBox(height: 12),
              _buildCancelButton(),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Info card ────────────────────────────────────────────────────────────

  Widget _buildTopCard() {
    return Container(
      width:        double.infinity,
      padding:      const EdgeInsets.all(16),
      decoration:   BoxDecoration(
        color:        AppColors.deepSea,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding:    const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color:        AppColors.pinkLady.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.person_add_rounded,
                color: AppColors.pinkLady, size: 24),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('New student',
                    style: TextStyle(
                        color:      AppColors.pinkLady,
                        fontSize:   16,
                        fontWeight: FontWeight.w700)),
                SizedBox(height: 2),
                Text(
                  'Student will use these credentials to log in',
                  style: TextStyle(
                      color:    AppColors.pinkLady,
                      fontSize: 12,
                      fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Form card ────────────────────────────────────────────────────────────

  Widget _buildFormCard() {
    return Container(
      padding:    const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.dustyRose),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Full name
          _label('Full name'),
          const SizedBox(height: 6),
          TextFormField(
            controller:      _nameCtrl,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            onChanged:       _onNameChanged,
            decoration: const InputDecoration(
              hintText:   'e.g. Arun Kumar',
              prefixIcon: Icon(Icons.badge_outlined,
                  color: AppColors.slateBlue),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Full name is required';
              }
              if (v.trim().length < 2) {
                return 'Name must be at least 2 characters';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Username
          _label('Username'),
          const SizedBox(height: 6),
          TextFormField(
            controller:      _usernameCtrl,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              hintText:   'Auto-generated or enter manually',
              prefixIcon: Icon(Icons.alternate_email_rounded,
                  color: AppColors.slateBlue),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Username is required';
              }
              if (v.trim().length < 3) {
                return 'Username must be at least 3 characters';
              }
              if (RegExp(r'\s').hasMatch(v)) {
                return 'Username cannot contain spaces';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Password
          _label('Password'),
          const SizedBox(height: 6),
          TextFormField(
            controller:      _passwordCtrl,
            obscureText:     _obscurePassword,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              hintText:   'Min. 6 characters',
              prefixIcon: const Icon(Icons.lock_outline,
                  color: AppColors.slateBlue),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppColors.slateBlue,
                ),
                onPressed: () => setState(
                    () => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Password is required';
              }
              if (v.trim().length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Confirm password
          _label('Confirm password'),
          const SizedBox(height: 6),
          TextFormField(
            controller:      _confirmPassCtrl,
            obscureText:     _obscureConfirmPassword,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _saveStudent(),
            decoration: InputDecoration(
              hintText:   'Re-enter password',
              prefixIcon: const Icon(Icons.lock_outline,
                  color: AppColors.slateBlue),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppColors.slateBlue,
                ),
                onPressed: () => setState(() =>
                    _obscureConfirmPassword =
                        !_obscureConfirmPassword),
              ),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Please confirm the password';
              }
              if (v.trim() != _passwordCtrl.text.trim()) {
                return 'Passwords do not match';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  // ─── Buttons ──────────────────────────────────────────────────────────────

  Widget _buildSaveButton() {
    return SizedBox(
      width:  double.infinity,
      height: 52,
      child:  ElevatedButton.icon(
        onPressed: _isLoading ? null : _saveStudent,
        icon: _isLoading
            ? const SizedBox(
                width:  18,
                height: 18,
                child:  CircularProgressIndicator(
                    strokeWidth: 2,
                    color:       AppColors.pinkLady),
              )
            : const Icon(Icons.check_rounded),
        label: Text(_isLoading ? 'Saving...' : 'Add student'),
      ),
    );
  }

  Widget _buildCancelButton() {
    return SizedBox(
      width:  double.infinity,
      height: 48,
      child:  OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.slateBlue,
          side: const BorderSide(color: AppColors.dustyRose),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
    );
  }

  // ─── Label helper ─────────────────────────────────────────────────────────

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        color:      AppColors.deepSea,
        fontSize:   13,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}