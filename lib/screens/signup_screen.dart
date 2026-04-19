import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/constants.dart';
import '../widgets/auth_widgets.dart';
import 'onboarding_screen.dart'; // 🌟 เพิ่มบรรทัดนี้

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController     = TextEditingController();
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isObscure    = true;
  bool _isAgreed     = false;
  bool _isLoading    = false;
  String _errorMessage = '';

  Future<void> _signUp() async {
    if (!_isAgreed) {
      setState(() => _errorMessage = 'Please agree to the Terms & Conditions');
      return;
    }
    final email = _emailController.text.trim();
    if (!email.endsWith('@lamduan.mfu.ac.th')) {
      setState(() => _errorMessage = 'Please use @lamduan.mfu.ac.th email');
      return;
    }

    setState(() { _isLoading = true; _errorMessage = ''; });

    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: _passwordController.text.trim(),
      );
      await cred.user?.updateDisplayName(_nameController.text.trim());
      
      // 🌟 เปลี่ยนจากการ pop ให้เป็นการ pushReplacement ไปหน้า Onboarding
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        );
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _errorMessage = e.message ?? 'An error occurred');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        iconTheme: const IconThemeData(color: kSlate400),
        title: const Text(
          'Create Account',
          style: TextStyle(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(color: kSlate700, thickness: 1, height: 1),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              // ── Header ───────────────────────────────────────────
              const Text(
                'Join LNDR',
                style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.w700,
                  color: Colors.white, letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Use your MFU email to register',
                style: TextStyle(fontSize: 14, color: kSlate400),
              ),
              const SizedBox(height: 36),

              // ── Full Name ─────────────────────────────────────────
              const _FieldLabel('Full Name'),
              const SizedBox(height: 8),
              AuthField(
                controller: _nameController,
                hint: 'e.g. Somchai Thongdee',
                icon: Icons.person_outline_rounded,
              ),
              const SizedBox(height: 20),

              // ── Email ─────────────────────────────────────────────
              const _FieldLabel('Email Address'),
              const SizedBox(height: 8),
              AuthField(
                controller: _emailController,
                hint: 'xxxxx@lamduan.mfu.ac.th',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),

              // ── Password ──────────────────────────────────────────
              const _FieldLabel('Password'),
              const SizedBox(height: 8),
              AuthField(
                controller: _passwordController,
                hint: 'At least 6 characters',
                icon: Icons.lock_outline_rounded,
                isPassword: true, 
                isObscure: _isObscure, 
                onToggleVisibility: () => setState(() => _isObscure = !_isObscure), 
              ),
              const SizedBox(height: 24),

              // ── Terms checkbox ────────────────────────────────────
              GestureDetector(
                onTap: () => setState(() => _isAgreed = !_isAgreed),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: kSurface,
                    border: Border.all(
                      color: _isAgreed ? kBlue : kSlate700,
                      width: _isAgreed ? 1.5 : 1,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 22, height: 22,
                        decoration: BoxDecoration(
                          color: _isAgreed ? kBlue : Colors.transparent,
                          border: Border.all(
                            color: _isAgreed ? kBlue : kSlate600,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: _isAgreed
                            ? const Icon(Icons.check,
                                size: 14, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: RichText(
                          text: const TextSpan(
                            style: TextStyle(fontSize: 13, color: kSlate400),
                            children: [
                              TextSpan(text: 'I agree to the '),
                              TextSpan(
                                text: 'Terms & Conditions',
                                style: TextStyle(
                                  color: kBlue,
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.underline,
                                  decorationColor: kBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Error ─────────────────────────────────────────────
              if (_errorMessage.isNotEmpty)
                AuthErrorBanner(message: _errorMessage),

              // ── Sign Up button ────────────────────────────────────
              AuthPrimaryBtn(
                label: 'Create Account',
                isLoading: _isLoading,
                onPressed: _isLoading ? null : _signUp, 
              ),
              const SizedBox(height: 32),

              // ── Divider ───────────────────────────────────────────
              const Row(children: [
                Expanded(child: Divider(color: kSlate700, thickness: 1)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'MFU Students Only',
                    style: TextStyle(
                      color: kSlate600, fontSize: 11,
                      fontWeight: FontWeight.w600, letterSpacing: 0.5,
                    ),
                  ),
                ),
                Expanded(child: Divider(color: kSlate700, thickness: 1)),
              ]),
              const SizedBox(height: 32),

              // ── Already have account ──────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Already have an account?',
                      style: TextStyle(color: kSlate400, fontSize: 14)),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      foregroundColor: kBlue,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    child: const Text('Log In',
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

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13, fontWeight: FontWeight.w700,
        color: kSlate400, letterSpacing: 0.3,
      ),
    );
  }
}