import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/app_motion.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const String routeName = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _getFirebaseErrorMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return error.message ?? 'Login failed. Please try again.';
    }
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      await AuthService.loginWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (r) => false);
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      _showError(_getFirebaseErrorMessage(error));
    } catch (error) {
      if (!mounted) return;
      _showError('Login failed: $error');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loginWithGoogle() async {
    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final credential = await AuthService.signInWithGoogle();
      if (credential == null) return;
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (r) => false);
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      _showError(_getFirebaseErrorMessage(error));
    } catch (error) {
      if (!mounted) return;
      _showError('Google login failed: $error');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: AppColors.error,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedSoftBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Logo hero
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 80),
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.35),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.bloodtype_rounded,
                            size: 50, color: Colors.white),
                      ),
                    ),

                    const SizedBox(height: 28),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 160),
                      child: const Text(
                        'Welcome Back',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),

                    const SizedBox(height: 6),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 220),
                      child: const Text(
                        'Login to continue with RoktoSheba',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 15, color: AppColors.textSecondary),
                      ),
                    ),

                    const SizedBox(height: 36),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 300),
                      child: TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          hintText: 'Enter your email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Email is required';
                          }
                          if (!v.contains('@')) return 'Enter a valid email';
                          return null;
                        },
                      ),
                    ),

                    const SizedBox(height: 14),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 360),
                      child: TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _login(),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          hintText: 'Enter your password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword),
                            icon: Icon(_obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined),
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
                    ),

                    const SizedBox(height: 28),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 420),
                      child: GradientButton(
                        label: 'Login',
                        onPressed: _login,
                        icon: Icons.login_rounded,
                        isLoading: _isLoading,
                      ),
                    ),

                    const SizedBox(height: 20),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 460),
                      child: Row(
                        children: [
                          Expanded(
                              child: Divider(
                                  color: AppColors.border, thickness: 1)),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 14),
                            child: Text('OR',
                                style: TextStyle(
                                    color: AppColors.textLight,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13)),
                          ),
                          Expanded(
                              child: Divider(
                                  color: AppColors.border, thickness: 1)),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 500),
                      child: OutlinedButton(
                        onPressed: _isLoading ? null : _loginWithGoogle,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.primaryLight),
                              child: const Icon(Icons.g_mobiledata,
                                  size: 22, color: AppColors.primary),
                            ),
                            const SizedBox(width: 10),
                            const Text('Continue with Google'),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    FadeSlideIn(
                      delay: const Duration(milliseconds: 540),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Don't have an account?",
                              style: TextStyle(color: AppColors.textSecondary)),
                          TextButton(
                            onPressed: _isLoading
                                ? null
                                : () => Navigator.pushNamed(
                                    context, '/register'),
                            child: const Text('Register'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
