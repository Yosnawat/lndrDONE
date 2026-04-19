import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/constants.dart';
import '../widgets/auth_widgets.dart';
import 'home_screen.dart';
import 'signup_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading       = false;
  bool _obscurePassword = true;
  String _errorMessage  = '';

  Future<void> _login() async {
    setState(() { _isLoading = true; _errorMessage = ''; });

    final email    = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (!email.endsWith('@lamduan.mfu.ac.th')) {
      setState(() {
        _errorMessage = 'Please use MFU email (@lamduan.mfu.ac.th)';
        _isLoading    = false;
      });
      return;
    }

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email, password: password,
      );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessage =
            (e.code == 'user-not-found' || e.code == 'invalid-credential')
                ? 'Invalid email or password'
                : e.code == 'wrong-password'
                    ? 'Wrong password'
                    : 'Error: ${e.message}';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),

              // ── Logo ─────────────────────────────────────────────
              Center(
                child: Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    color: kSurface,
                    shape: BoxShape.circle,
                    border: Border.all(color: kSlate700),
                  ),
                  child: const Icon(
                    Icons.local_laundry_service_rounded,
                    color: kBlue, size: 40,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Title ─────────────────────────────────────────────
              const Text(
                'LNDR',
                style: TextStyle(
                  fontSize: 28, fontWeight: FontWeight.w700,
                  color: Colors.white, letterSpacing: -0.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              const Text(
                'DORMITORY A — MFU',
                style: TextStyle(
                  fontSize: 11, color: kSlate400,
                  letterSpacing: 1.5, fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),

              // ── Email ─────────────────────────────────────────────
              AuthField(
                controller: _emailController,
                hint: 'Email Address',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),

              // ── Password ──────────────────────────────────────────
              AuthField(
                controller: _passwordController,
                hint: 'Password',
                icon: Icons.lock_outline_rounded,
                isPassword: true, 
                isObscure: _obscurePassword, 
                onToggleVisibility: () => 
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
              const SizedBox(height: 8),

              // ── Forgot password ───────────────────────────────────
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  // 🌟 เพิ่มคำสั่งตรงนี้เพื่อไปยังหน้า Forgot Password 🌟
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: kBlue,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  child: const Text(
                    'Forgot Password?',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ), 
              ),
              const SizedBox(height: 16),

              // ── Error ─────────────────────────────────────────────
              if (_errorMessage.isNotEmpty)
                AuthErrorBanner(message: _errorMessage),

              // ── Login button ──────────────────────────────────────
              AuthPrimaryBtn(
                label: 'Log In',
                isLoading: _isLoading,
                onPressed: _isLoading ? null : _login, 
              ),
              const SizedBox(height: 40),

              

              // ── Sign up prompt ────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account?",
                      style: TextStyle(color: kSlate400, fontSize: 14)),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SignUpScreen()),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: kBlue,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    child: const Text('Sign Up',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}