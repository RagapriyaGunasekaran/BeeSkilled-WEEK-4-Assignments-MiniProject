import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/user.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import 'admin/admin_dashboard.dart';
import 'student/student_dashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey          = GlobalKey<FormState>();
  final _usernameCtrl     = TextEditingController();
  final _passwordCtrl     = TextEditingController();
  bool  _obscurePassword  = true;
  bool  _isLoading        = false;
  String? _errorMessage;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  // ─── Login logic ─────────────────────────────────────────────────────────

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading    = true;
      _errorMessage = null;
    });

    final username = _usernameCtrl.text.trim();
    final password = _passwordCtrl.text.trim();

    final User? user = await DatabaseHelper.instance.loginUser(
      username,
      password,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (user == null) {
      setState(() => _errorMessage = 'Invalid username or password.');
      return;
    }

    // Route based on role
    final Widget destination = user.role == AppConstants.roleAdmin
        ? AdminDashboard(admin: user)
        : StudentDashboard(student: user);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => destination),
    );
  }

  // ─── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepSea,
      body: SafeArea(
        child: SingleChildScrollView(
          child: SizedBox(
            height: MediaQuery.of(context).size.height -
                MediaQuery.of(context).padding.top,
            child: Column(
              children: [
                // ── Top branding half ──
                Expanded(
                  flex: 2,
                  child: _buildHeader(),
                ),

                // ── Login card ──
                Expanded(
                  flex: 3,
                  child: _buildCard(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Header ──────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width:  80,
          height: 80,
          decoration: BoxDecoration(
            color:        AppColors.pinkLady,
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Icon(
            Icons.school_rounded,
            size:  42,
            color: AppColors.deepSea,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'AttendEase',
          style: TextStyle(
            color:      AppColors.pinkLady,
            fontSize:   26,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Sign in to continue',
          style: TextStyle(
            color:    AppColors.pinkLady.withOpacity(0.65),
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  // ─── Card ────────────────────────────────────────────────────────────────

  Widget _buildCard() {
    return Container(
      width:        double.infinity,
      padding:      const EdgeInsets.fromLTRB(24, 32, 24, 24),
      decoration:   const BoxDecoration(
        color:        AppColors.blushWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome back',
              style: TextStyle(
                color:      AppColors.deepSea,
                fontSize:   22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Enter your credentials to sign in',
              style: TextStyle(
                color:    AppColors.slateBlue,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 28),

            // Username field
            _buildLabel('Username'),
            const SizedBox(height: 6),
            TextFormField(
              controller:     _usernameCtrl,
              keyboardType:   TextInputType.text,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText:    'Enter your username',
                prefixIcon:  Icon(Icons.person_outline, color: AppColors.slateBlue),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Username is required' : null,
            ),

            const SizedBox(height: 16),

            // Password field
            _buildLabel('Password'),
            const SizedBox(height: 6),
            TextFormField(
              controller:     _passwordCtrl,
              obscureText:    _obscurePassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _login(),
              decoration: InputDecoration(
                hintText:   'Enter your password',
                prefixIcon: const Icon(Icons.lock_outline, color: AppColors.slateBlue),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: AppColors.slateBlue,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Password is required' : null,
            ),

            const SizedBox(height: 12),

            // Error message
            if (_errorMessage != null)
              Container(
                padding:      const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                decoration:   BoxDecoration(
                  color:        AppColors.error.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border:       Border.all(
                      color: AppColors.error.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline,
                        color: AppColors.error, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(
                          color:    AppColors.error,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            // Login button
            SizedBox(
              width:  double.infinity,
              height: 52,
              child:  ElevatedButton(
                onPressed: _isLoading ? null : _login,
                child: _isLoading
                    ? const SizedBox(
                        width:  22,
                        height: 22,
                        child:  CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color:       AppColors.pinkLady,
                        ),
                      )
                    : const Text('Sign In'),
              ),
            ),

            
            
          ],
        ),
      ),
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  Widget _buildLabel(String text) {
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