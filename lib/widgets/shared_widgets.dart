import 'package:flutter/material.dart';
import '../models/machine.dart';
import '../utils/constants.dart';
import '../state/app_state.dart';

class StatusBadge extends StatelessWidget {
  final MachineStatus status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final st = kStatusStyle[status]!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: st.bg,
        border: Border.all(color: st.border),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: st.dot, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(st.label,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: st.text)),
        ],
      ),
    );
  }
}

class MachineCard extends StatelessWidget {
  final Machine machine;
  final bool isMine;
  final AppState state;
  final VoidCallback onTap;
  const MachineCard({super.key, required this.machine, required this.isMine, required this.state, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final st = kStatusStyle[machine.status]!;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: isMine ? const Color(0xFF93C5FD) : const Color(0xFFF1F5F9), width: isMine ? 2 : 1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: st.bg, borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.local_laundry_service_rounded, color: st.dot, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(machine.label,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kSlate900)),
                      if (isMine) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            border: Border.all(color: const Color(0xFFBFDBFE)),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('YOURS',
                            style: TextStyle(fontSize: 9, color: kBlue, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  AnimatedBuilder(
                    animation: state,
                    builder: (_, __) {
                      final m = state.machines.firstWhere((x) => x.id == machine.id);
                      if (m.status == MachineStatus.inUse && m.timeLeft != null) {
                        return Text('${fmtTime(m.timeLeft!)} remaining',
                          style: const TextStyle(fontSize: 12, color: kSlate400, fontFamily: 'Courier'));
                      } else if (m.status == MachineStatus.broken && m.reportedBy != null) {
                        return Text('Reported by ${m.reportedBy}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFFF87171)));
                      }
                      return const Text('Ready to use',
                        style: TextStyle(fontSize: 12, color: kSlate400));
                    },
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StatusBadge(status: machine.status),
                const SizedBox(height: 6),
                const Icon(Icons.chevron_right, color: Color(0xFFCBD5E1), size: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SummaryPill extends StatelessWidget {
  final String label;
  final Color dot, bg;
  const SummaryPill({super.key, required this.label, required this.dot, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(fontSize: 11, color: dot, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class FilterChipWidget extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const FilterChipWidget({super.key, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEFF6FF) : Colors.white,
          border: Border.all(color: selected ? kBlue : const Color(0xFFE2E8F0)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
              color: selected ? const Color(0xFF1D4ED8) : kSlate400)),
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  final String key2, value;
  final bool last;
  const InfoRow(this.key2, this.value, {super.key, this.last = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(key2, style: const TextStyle(fontSize: 14, color: kSlate400)),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kSlate900)),
        ],
      ),
    );
  }
}

class PrimaryBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const PrimaryBtn({super.key, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
        child: Center(
          child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
        ),
      ),
    );
  }
}

class OutlineBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const OutlineBtn({super.key, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: color.withOpacity(0.4)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 15)),
        ),
      ),
    );
  }
}

PreferredSizeWidget CustomAppBar({required String title, String? subtitle, bool dark = false}) {
  return AppBar(
    backgroundColor: dark ? kBg : Colors.white,
    elevation: 0,
    iconTheme: IconThemeData(color: dark ? kSlate400 : kSlate600),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
              color: dark ? Colors.white : kSlate900)),
        if (subtitle != null)
          Text(subtitle,
            style: TextStyle(fontSize: 12, color: dark ? const Color(0xFF64748B) : kSlate400,
                fontWeight: FontWeight.w400)),
      ],
    ),
    bottom: dark
        ? null
        : PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: const Color(0xFFF1F5F9)),
          ),
  );
}