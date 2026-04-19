import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 🌟 เพิ่ม import สำหรับอัปเดต Firebase
import '../models/machine.dart';
import '../state/app_state.dart';
import '../utils/constants.dart';
import '../widgets/shared_widgets.dart';
import 'report_screen.dart';

class DetailScreen extends StatelessWidget {
  final int machineId;
  final AppState state;
  const DetailScreen({super.key, required this.machineId, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final m = state.machines.firstWhere((x) => x.id == machineId);
        final isMyRunning = m.id == state.myMachineId && m.status == MachineStatus.inUse;

        if (isMyRunning) return _TimerScreen(machine: m, state: state);

        final st = kStatusStyle[m.status]!;
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: CustomAppBar(title: m.label, subtitle: 'Floor ${m.floor}'),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Status card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: st.bg,
                  border: Border.all(color: st.border),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 64, height: 64,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Icon(Icons.local_laundry_service_rounded, color: st.dot, size: 32),
                    ),
                    const SizedBox(height: 12),
                    StatusBadge(status: m.status),
                    if (m.status == MachineStatus.inUse && m.timeLeft != null) ...[
                      const SizedBox(height: 12),
                      Text(fmtTime(m.timeLeft!),
                        style: TextStyle(fontFamily: 'Courier', fontSize: 28, fontWeight: FontWeight.w700, color: st.text)),
                    ],
                    if (m.status == MachineStatus.broken && m.reportedBy != null) ...[
                      const SizedBox(height: 8),
                      Text('Reported by ${m.reportedBy}',
                        style: const TextStyle(fontSize: 12, color: Color(0xFFB91C1C))),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Info rows
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFF1F5F9)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    InfoRow('Machine', m.label),
                    InfoRow('Floor', m.floor),
                    InfoRow('Status', st.label, last: true),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Actions
              if (m.status == MachineStatus.available)
                PrimaryBtn(
                  label: 'Start Timer for This Machine',
                  color: kBlue,
                  onTap: () {
                    state.startTimer(m.id);
                  },
                ),
              if (m.status != MachineStatus.broken) ...[
                const SizedBox(height: 12),
                OutlineBtn(
                  label: 'Report Issue',
                  color: kRed,
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => ReportScreen(machineId: m.id, state: state),
                  )),
                ),
              ],
              
              // 🌟 แก้ไขส่วนนี้: เพิ่มปุ่ม Mark as Fixed เข้าไป
              if (m.status == MachineStatus.broken)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        border: Border.all(color: const Color(0xFFFCA5A5)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'This machine has been flagged as broken. Dorm staff have been notified.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: Color(0xFFB91C1C)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlineBtn(
                      label: 'Mark as Fixed (Staff Only)',
                      color: kGreen, // สีเขียวเพื่อให้ดูเป็นการแก้ไขปัญหา
                      onTap: () async {
                        // สั่งอัปเดต Firestore ให้กลับมาใช้งานได้ และลบข้อมูลคนแจ้งออก
                        await FirebaseFirestore.instance
                            .collection('machines')
                            .doc(m.id.toString())
                            .update({
                          'status': 'available',
                          'reportedBy': FieldValue.delete(), 
                        });
                        if (context.mounted) Navigator.pop(context); // ปิดหน้านี้กลับไปหน้าหลัก
                      },
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _TimerScreen extends StatelessWidget {
  final Machine machine;
  final AppState state;
  const _TimerScreen({required this.machine, required this.state});

  @override
  Widget build(BuildContext context) {
    final pct = (machine.timeLeft ?? 0) / kCycleDuration;
    return Scaffold(
      backgroundColor: kBg,
      appBar: CustomAppBar(title: machine.label, subtitle: 'Floor ${machine.floor}', dark: true),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Circle progress
            SizedBox(
              width: 200, height: 200,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 200, height: 200,
                    child: CircularProgressIndicator(
                      value: pct,
                      strokeWidth: 10,
                      backgroundColor: kSurface,
                      valueColor: const AlwaysStoppedAnimation<Color>(kBlue),
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(fmtTime(machine.timeLeft ?? 0),
                        style: const TextStyle(fontFamily: 'Courier', fontSize: 38,
                            fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 2)),
                      const SizedBox(height: 4),
                      const Text('REMAINING',
                        style: TextStyle(fontSize: 11, color: kSlate400, letterSpacing: 1.5)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            const Text('Washing in progress',
              style: TextStyle(fontSize: 16, color: kSlate400)),
            const SizedBox(height: 8),
            const Text(
              'You can go back to your room. We will send a\nnotification when it\'s done.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Color(0xFF475569)),
            ),
            const SizedBox(height: 32),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: kSurface, borderRadius: BorderRadius.circular(16)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Your machine', style: TextStyle(fontSize: 13, color: kSlate400)),
                  StatusBadge(status: MachineStatus.inUse),
                ],
              ),
            ),
            const SizedBox(height: 40),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: kSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: kSlate700),
                ),
                child: const Center(
                  child: Text('Back to Dashboard',
                    style: TextStyle(color: kSlate400, fontWeight: FontWeight.w700, fontSize: 15)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}