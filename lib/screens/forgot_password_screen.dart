import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/constants.dart';
import '../widgets/auth_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isLoading  = false;
  bool _isSent     = false;
  String _errorMessage = '';

  Future<void> _sendReset() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      setState(() => _errorMessage = 'Please enter your email address');
      return;
    }
    if (!email.endsWith('@lamduan.mfu.ac.th')) {
      setState(() => _errorMessage = 'Please use your MFU email (@lamduan.mfu.ac.th)');
      return;
    }

    setState(() { _isLoading = true; _errorMessage = ''; });

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) setState(() { _isSent = true; _isLoading = false; });
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessage = e.code == 'user-not-found'
            ? 'No account found with this email'
            : e.message ?? 'An error occurred';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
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
          'Forgot Password',
          style: TextStyle(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(color: kSlate700, thickness: 1, height: 1),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: _isSent ? _SentState(email: _emailController.text.trim()) : _FormState(
              emailController: _emailController,
              isLoading: _isLoading,
              errorMessage: _errorMessage,
              onSend: _sendReset,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Form state (before sending) ──────────────────────────────────

class _FormState extends StatelessWidget {
  final TextEditingController emailController;
  final bool isLoading;
  final String errorMessage;
  final VoidCallback onSend;

  const _FormState({
    required this.emailController,
    required this.isLoading,
    required this.errorMessage,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('form'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [

        // ── Icon ──────────────────────────────────────────────────
        Center(
          child: Container(
            width: 72, height: 72,
            decoration: BoxDecoration(
              color: kSurface,
              shape: BoxShape.circle,
              border: Border.all(color: kSlate700),
            ),
            child: const Icon(Icons.lock_reset_rounded, color: kBlue, size: 34),
          ),
        ),
        const SizedBox(height: 24),

        // ── Title ─────────────────────────────────────────────────
        const Text(
          'Reset your password',
          style: TextStyle(
            fontSize: 22, fontWeight: FontWeight.w700,
            color: Colors.white, letterSpacing: -0.3,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        const Text(
          // 🌟 แก้ไขการใช้เครื่องหมายคำพูด (Quote) ให้ถูกต้อง
          "Enter your MFU email and we'll send\na reset link to your inbox.",
          style: TextStyle(fontSize: 14, color: kSlate400, height: 1.5),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 40),

        // ── Email field ───────────────────────────────────────────
        const _FieldLabel('Email Address'),
        const SizedBox(height: 8),
        AuthField(
          controller: emailController,
          hint: 'xxxxx@lamduan.mfu.ac.th',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 20),

        // ── Error ─────────────────────────────────────────────────
        if (errorMessage.isNotEmpty) AuthErrorBanner(message: errorMessage),

        // ── Send button ───────────────────────────────────────────
        AuthPrimaryBtn(
          label: 'Send Reset Link',
          // 🌟 เอา icon: ออก และเปลี่ยน onTap: เป็น onPressed:
          isLoading: isLoading,
          onPressed: isLoading ? null : onSend,
        ),
        const SizedBox(height: 32),

        // ── Info box ──────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: kSurface,
            border: Border.all(color: kSlate700),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, color: kBlue, size: 18),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Only @lamduan.mfu.ac.th email addresses are accepted. Check your spam folder if the email doesn\'t arrive within a few minutes.',
                  style: TextStyle(
                      fontSize: 12, color: kSlate400, height: 1.6),
                ),
              ),
            ],
          ),
        ),

        const Spacer(),

        // ── Back to login ─────────────────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Remember your password?',
                style: TextStyle(color: kSlate400, fontSize: 14)),
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                foregroundColor: kBlue,
                padding: const EdgeInsets.symmetric(horizontal: 6),
              ),
              child: const Text('Log In',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            ),
          ],
        ),
      ],
    );
  }
}

// ─── Success state (after sending) ────────────────────────────────

class _SentState extends StatelessWidget {
  final String email;
  const _SentState({required this.email});

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('sent'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),

        // ── Check icon ────────────────────────────────────────────
        Center(
          child: Container(
            width: 80, height: 80,
            decoration: const BoxDecoration(
              color: Color(0xFF14532D), shape: BoxShape.circle,
            ),
            child: const Icon(Icons.mark_email_read_outlined,
                color: kGreen, size: 40),
          ),
        ),
        const SizedBox(height: 28),

        // ── Text ──────────────────────────────────────────────────
        const Text(
          'Check your inbox',
          style: TextStyle(
            fontSize: 24, fontWeight: FontWeight.w700,
            color: Colors.white, letterSpacing: -0.3,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          'We sent a password reset link to\n$email',
          style: const TextStyle(fontSize: 14, color: kSlate400, height: 1.6),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),

        // ── Email card ────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: kSurface,
            border: Border.all(color: kSlate700),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3A5F),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.email_outlined, color: kBlue, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Reset link sent',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700,
                            color: Colors.white)),
                    const SizedBox(height: 2),
                    Text(email,
                        style: const TextStyle(fontSize: 12, color: kSlate400),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              Container(
                width: 28, height: 28,
                decoration: const BoxDecoration(
                  color: Color(0xFF14532D), shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, size: 14, color: kGreen),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),

        // ── Steps ─────────────────────────────────────────────────
        const _StepRow(number: '1', text: 'Open the email from LNDR'),
        const SizedBox(height: 12),
        const _StepRow(number: '2', text: 'Tap the "Reset Password" link'),
        const SizedBox(height: 12),
        const _StepRow(number: '3', text: 'Create a new password and log in'),

        const Spacer(),

        // ── Back to login button ──────────────────────────────────
        AuthPrimaryBtn(
          label: 'Back to Log In',
          // 🌟 เอา icon: ออก และเปลี่ยน onTap: เป็น onPressed:
          onPressed: () => Navigator.pop(context),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

// ─── Local helpers ─────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
      style: const TextStyle(
        fontSize: 13, fontWeight: FontWeight.w700,
        color: kSlate400, letterSpacing: 0.3,
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final String number, text;
  const _StepRow({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28, height: 28,
          decoration: BoxDecoration(
            color: kSurface,
            border: Border.all(color: kSlate700),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(number,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700, color: kBlue)),
          ),
        ),
        const SizedBox(width: 14),
        Text(text, style: const TextStyle(fontSize: 14, color: kSlate400)),
      ],
    );
  }
}