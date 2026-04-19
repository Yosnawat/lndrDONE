import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../state/app_state.dart';
import '../utils/constants.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/shared_widgets.dart';

class ReportScreen extends StatefulWidget {
  final int machineId;
  final AppState state;
  const ReportScreen({super.key, required this.machineId, required this.state});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _issueController = TextEditingController();
  bool _isLoading = false;
  String _errorMessage = '';

  // ตัวเลือกปัญหาที่เจอบ่อย (Quick tags)
  String? _selectedTag;
  final List<String> _tags = [
    'Doesn\'t start', 'Water leaking', 'Error code', 'Bad smell', 'Other'
  ];

  Future<void> _submitReport() async {
    final description = _issueController.text.trim();
    if (_selectedTag == null && description.isEmpty) {
      setState(() => _errorMessage = 'Please select an issue or type details');
      return;
    }

    setState(() { _isLoading = true; _errorMessage = ''; });

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      // 1. ดึง Room Number จาก Firestore (ไม่ต้องให้ User กรอก)
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final roomNumber = userDoc.data()?['roomNumber'] ?? 'Unknown Room';

      // 2. บันทึก Report ลง Firestore
      await FirebaseFirestore.instance.collection('reports').add({
        'machineId': widget.machineId,
        'userId': uid,
        'roomNumber': roomNumber,
        'issueType': _selectedTag ?? 'Other',
        'description': description,
        'status': 'pending', 
        'timestamp': FieldValue.serverTimestamp(),
      });

      // 3. อัปเดตสถานะเครื่องซักผ้าให้เป็น 'broken'
      await FirebaseFirestore.instance.collection('machines').doc(widget.machineId.toString()).update({
        'status': 'broken',
        'reportedBy': 'Room $roomNumber', 
      });

      if (mounted) {
        // กลับไปหน้าเดิมเมื่อเสร็จสิ้น
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Issue reported successfully. Thank you!'),
            backgroundColor: kGreen,
          ),
        );
      }
    } catch (e) {
      setState(() => _errorMessage = 'Failed to submit report: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _issueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      // 🌟 จุดที่ 1: ลบคำว่า const ออกจาก CustomAppBar
      appBar: CustomAppBar(title: 'Report Issue', dark: true),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header Info ──────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: kSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kSlate700),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFF78350F), 
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.warning_amber_rounded, color: kAmber),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Machine ${widget.machineId}', 
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                          const Text('Please describe the problem', 
                            style: TextStyle(fontSize: 13, color: kSlate400)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // ── Quick Tags ────────────────────────────────────────
              const Text('What is the issue?', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: _tags.map((tag) {
                  final isSelected = _selectedTag == tag;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedTag = isSelected ? null : tag),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? kRed.withOpacity(0.1) : kSurface,
                        border: Border.all(color: isSelected ? kRed : kSlate700),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(tag, 
                        style: TextStyle(fontSize: 13, color: isSelected ? kRed : kSlate400, fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal)),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),

              // ── Description Input ─────────────────────────────────
              const Text('Additional details (Optional)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
              const SizedBox(height: 12),
              TextField(
                controller: _issueController,
                maxLines: 4,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Tell us more about the problem...',
                  hintStyle: const TextStyle(color: kSlate600),
                  filled: true, fillColor: kSurface,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: kSlate700),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: kBlue),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Note about Room Number ────────────────────────────
              Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: kSlate600, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    // 🌟 จุดที่ 2: ลบ const หน้า Text ออก และเปลี่ยนเป็น kSlate400 (เผื่อ kSlate500 ไม่มีในระบบ)
                    child: Text('Your room number will be attached automatically to this report.', 
                      style: TextStyle(fontSize: 12, color: kSlate400)),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // ── Error Banner ──────────────────────────────────────
              if (_errorMessage.isNotEmpty)
                AuthErrorBanner(message: _errorMessage),

              // ── Submit Button ─────────────────────────────────────
              AuthPrimaryBtn(
                label: 'Submit Report',
                isLoading: _isLoading,
                onPressed: _isLoading ? null : _submitReport,
              ),
            ],
          ),
        ),
      ),
    );
  }
}