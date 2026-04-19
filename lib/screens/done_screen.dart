import 'package:flutter/material.dart';
import '../utils/constants.dart';

class DoneScreen extends StatelessWidget {
  final String machineName;
  final VoidCallback onDismiss;
  const DoneScreen({super.key, required this.machineName, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                width: 80, height: 80,
                decoration: const BoxDecoration(color: kGreen, shape: BoxShape.circle),
                child: const Icon(Icons.check, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 24),
              const Text('Cycle Complete',
                style: TextStyle(fontSize: 12, color: kSlate400, letterSpacing: 1.5,
                    fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(machineName,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 12),
              const Text(
                'Your laundry is done! Pick up within 5 minutes\nto free up the machine.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: kSlate400),
              ),
              const SizedBox(height: 40),
              // Notification card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: kSurface, borderRadius: BorderRadius.circular(16)),
                child: Row(
                  children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.local_laundry_service, color: kGreen, size: 22),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('LNDR',
                            style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                          const SizedBox(height: 2),
                          Text('$machineName done! Pick up in 5 mins 🛁',
                            style: const TextStyle(fontSize: 13, color: Color(0xFFF1F5F9),
                                fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: onDismiss,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(color: kGreen, borderRadius: BorderRadius.circular(14)),
                  child: const Center(
                    child: Text('Got it — heading now',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}