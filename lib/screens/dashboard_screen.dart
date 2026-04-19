import 'package:flutter/material.dart';
import '../models/machine.dart';
import '../state/app_state.dart';
import '../utils/constants.dart';
import '../widgets/shared_widgets.dart';
import 'detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  final AppState state;
  const DashboardScreen({super.key, required this.state});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  MachineStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final all = s.machines;
    final filtered = _filter == null ? all : all.where((m) => m.status == _filter).toList();
    final floors = all.map((m) => m.floor).toSet().toList()..sort();
    final availCount = all.where((m) => m.status == MachineStatus.available).length;
    final inUseCount = all.where((m) => m.status == MachineStatus.inUse).length;
    final brokenCount = all.where((m) => m.status == MachineStatus.broken).length;
    final myM = s.myMachine;

    return Scaffold(
      backgroundColor: Colors.black, 
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 450, 
          ),
          child: Container(
            color: kScaffold, 
            child: Column(
              children: [
                // Header
                Container(
                  color: kBg,
                  padding: const EdgeInsets.only(top: 56, left: 20, right: 20, bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Dormitory laundry',
                          style: TextStyle(fontSize: 11, color: kSlate400, letterSpacing: 1.2, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      const Text('LNDR',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          SummaryPill(label: '$availCount Available', dot: kGreen, bg: const Color(0xFF14532D)),
                          const SizedBox(width: 8),
                          SummaryPill(label: '$inUseCount In Use', dot: kAmber, bg: const Color(0xFF78350F)),
                          const SizedBox(width: 8),
                          SummaryPill(label: '$brokenCount Broken', dot: kRed, bg: const Color(0xFF7F1D1D)),
                        ],
                      ),
                    ],
                  ),
                ),

                // My machine banner
                if (myM != null && myM.status == MachineStatus.inUse)
                  GestureDetector(
                    onTap: () => _goDetail(context, myM),
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: kBlueDark,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(color: const Color(0xFF1D4ED8), borderRadius: BorderRadius.circular(10)),
                            child: const Icon(Icons.timer_outlined, color: Color(0xFF93C5FD), size: 18),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('YOUR MACHINE',
                                    style: TextStyle(fontSize: 10, color: Color(0xFF93C5FD), fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                                AnimatedBuilder(
                                  animation: widget.state,
                                  builder: (_, __) => Text(
                                    '${myM.label} — ${fmtTime(myM.timeLeft ?? 0)} left',
                                    style: const TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: Color(0xFF93C5FD), size: 18),
                        ],
                      ),
                    ),
                  ),

                // Filter tabs
                Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      FilterChipWidget(label: 'All (${all.length})', selected: _filter == null,
                          onTap: () => setState(() => _filter = null)),
                      const SizedBox(width: 6),
                      FilterChipWidget(label: 'Available', selected: _filter == MachineStatus.available,
                          onTap: () => setState(() => _filter = MachineStatus.available)),
                      const SizedBox(width: 6),
                      FilterChipWidget(label: 'In Use', selected: _filter == MachineStatus.inUse,
                          onTap: () => setState(() => _filter = MachineStatus.inUse)),
                      const SizedBox(width: 6),
                      FilterChipWidget(label: 'Broken', selected: _filter == MachineStatus.broken,
                          onTap: () => setState(() => _filter = MachineStatus.broken)),
                    ],
                  ),
                ),

                // Machine list
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: [
                      for (final floor in floors)
                        if (filtered.any((m) => m.floor == floor)) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: 16, bottom: 8, left: 4),
                            child: Text('FLOOR $floor',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                                    color: kSlate400, letterSpacing: 1.2)),
                          ),
                          for (final m in filtered.where((m) => m.floor == floor)) ...[
                            MachineCard(
                              machine: m,
                              isMine: m.id == s.myMachineId,
                              state: s,
                              onTap: () => _goDetail(context, m),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _goDetail(BuildContext context, Machine m) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => DetailScreen(machineId: m.id, state: widget.state),
    ));
  }
}