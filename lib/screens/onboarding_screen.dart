import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/constants.dart';
import '../widgets/auth_widgets.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController  = PageController();
  final _roomController  = TextEditingController();
  int _currentPage = 0;
  bool _isLoading  = false;
  String _errorMessage = '';

  final List<_SlideData> _slides = const [
    _SlideData(
      icon: Icons.dashboard_rounded,
      color: Color(0xFF3B82F6),
      bgColor: Color(0xFF1E3A5F),
      title: 'Live Machine Status',
      subtitle: 'See every washing machine in your dorm in real-time — Available, In Use, or Broken — before you even leave your room.',
    ),
    _SlideData(
      icon: Icons.notifications_active_rounded,
      color: Color(0xFF22C55E),
      bgColor: Color(0xFF14532D),
      title: 'Smart Notifications',
      subtitle: 'Start a timer when you load your laundry. We\'ll ping you the moment your cycle finishes so nothing sits waiting.',
    ),
    _SlideData(
      icon: Icons.flag_rounded,
      color: Color(0xFFF59E0B),
      bgColor: Color(0xFF78350F),
      title: 'Report Issues Instantly',
      subtitle: 'Found a broken machine? Flag it with one tap. Your report is visible to everyone immediately.',
    ),
  ];

  Future<void> _saveRoomAndFinish() async {
    final room = _roomController.text.trim();
    if (room.isEmpty) {
      setState(() => _errorMessage = 'Please enter your room number');
      return;
    }
    setState(() { _isLoading = true; _errorMessage = ''; });

    try {
      final user = FirebaseAuth.instance.currentUser!;
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'name':       user.displayName ?? '',
        'email':      user.email ?? '',
        'roomNumber': room,
        'createdAt':  FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (mounted) {
        Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const HomeScreen()));
      }
    } catch (e) {
      setState(() { _errorMessage = 'Failed to save. Please try again.'; _isLoading = false; });
    }
  }

  void _nextPage() {
    if (_currentPage < _slides.length) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Column(
          children: [
            // ── Page indicator ───────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Row(
                children: [
                  const Icon(Icons.local_laundry_service_rounded,
                      color: kBlue, size: 22),
                  const SizedBox(width: 8),
                  const Text('LNDR',
                      style: TextStyle(color: Colors.white,
                          fontWeight: FontWeight.w700, fontSize: 16)),
                  const Spacer(),
                  Row(
                    children: List.generate(_slides.length + 1, (i) {
                      final active = i == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: active ? 20 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active ? kBlue : kSlate700,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),

            // ── Pages ────────────────────────────────────────────
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  // Feature slides
                  ..._slides.map((s) => _SlidePage(data: s)),

                  // Room number setup slide (last page)
                  _RoomSetupPage(
                    controller: _roomController,
                    isLoading: _isLoading,
                    errorMessage: _errorMessage,
                    onSave: _saveRoomAndFinish,
                  ),
                ],
              ),
            ),

            // ── Bottom nav ───────────────────────────────────────
            if (_currentPage < _slides.length)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => _pageController.animateToPage(
                        _slides.length,
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                      ),
                      style: TextButton.styleFrom(foregroundColor: kSlate400),
                      child: const Text('Skip',
                          style: TextStyle(fontSize: 14,
                              fontWeight: FontWeight.w600)),
                    ),
                    GestureDetector(
                      onTap: _nextPage,
                      child: Container(
                        width: 56, height: 56,
                        decoration: BoxDecoration(
                          color: kBlue, shape: BoxShape.circle,
                          boxShadow: [BoxShadow(
                            color: kBlue.withOpacity(0.4),
                            blurRadius: 16, offset: const Offset(0, 6),
                          )],
                        ),
                        child: const Icon(Icons.arrow_forward_rounded,
                            color: Colors.white, size: 24),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Slide page ────────────────────────────────────────────────────

class _SlideData {
  final IconData icon;
  final Color color, bgColor;
  final String title, subtitle;
  const _SlideData({
    required this.icon, required this.color, required this.bgColor,
    required this.title, required this.subtitle,
  });
}

class _SlidePage extends StatelessWidget {
  final _SlideData data;
  const _SlidePage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              color: data.bgColor, shape: BoxShape.circle,
              border: Border.all(
                color: data.color.withOpacity(0.3), width: 2),
            ),
            child: Icon(data.icon, color: data.color, size: 56),
          ),
          const SizedBox(height: 48),
          Text(data.title,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700,
                color: Colors.white, letterSpacing: -0.5),
            textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text(data.subtitle,
            style: const TextStyle(fontSize: 15, color: kSlate400, height: 1.6),
            textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ─── Room setup page ───────────────────────────────────────────────

class _RoomSetupPage extends StatelessWidget {
  final TextEditingController controller;
  final bool isLoading;
  final String errorMessage;
  final VoidCallback onSave;

  const _RoomSetupPage({
    required this.controller, required this.isLoading,
    required this.errorMessage, required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 32),
          Center(
            child: Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF78350F), shape: BoxShape.circle,
                border: Border.all(
                    color: kAmber.withOpacity(0.3), width: 2)),
              child: const Icon(Icons.meeting_room_rounded,
                  color: kAmber, size: 40),
            ),
          ),
          const SizedBox(height: 28),
          const Text('What\'s your room?',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700,
                color: Colors.white, letterSpacing: -0.5),
            textAlign: TextAlign.center),
          const SizedBox(height: 12),
          const Text(
            'Your room number is shown when you report\na machine issue — so others know who flagged it.',
            style: TextStyle(fontSize: 14, color: kSlate400, height: 1.6),
            textAlign: TextAlign.center),
          const SizedBox(height: 40),

          // Room number input
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: kSurface,
              border: Border.all(color: kSlate700),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Room Number',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                      color: kSlate400, letterSpacing: 0.5)),
                const SizedBox(height: 10),
                AuthField(
                  controller: controller,
                  hint: 'e.g. 204, 312, 506',
                  icon: Icons.door_front_door_outlined,
                  keyboardType: TextInputType.text,
                ),
                const SizedBox(height: 10),
                const Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        color: kSlate600, size: 14),
                    SizedBox(width: 6),
                    Text('Shown as "Reported by Room XXX"',
                      style: TextStyle(fontSize: 12, color: kSlate600)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          if (errorMessage.isNotEmpty)
            AuthErrorBanner(message: errorMessage),

          AuthPrimaryBtn(
            label: 'Start Using LNDR',
            isLoading: isLoading,
            onPressed: isLoading ? null : onSave, // 🌟 แก้ตรงนี้: เปลี่ยน onTap เป็น onPressed และเอา icon ออก
          ),
        ],
      ),
    );
  }
}