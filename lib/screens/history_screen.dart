import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/constants.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Stream<QuerySnapshot> _historyStream() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('history')
        .where('userId', isEqualTo: uid)
        .orderBy('startedAt', descending: true)
        .limit(30)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        iconTheme: const IconThemeData(color: kSlate400),
        title: const Text('Laundry History',
            style: TextStyle(color: Colors.white,
                fontSize: 16, fontWeight: FontWeight.w700)),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(color: kSlate700, thickness: 1, height: 1),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _historyStream(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: kBlue, strokeWidth: 2));
          }

          final docs = snap.data?.docs ?? [];

          if (docs.isEmpty) return const _EmptyState();

          // Group by date
          final Map<String, List<QueryDocumentSnapshot>> grouped = {};
          for (final doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            final ts = (data['startedAt'] as Timestamp?)?.toDate();
            final key = ts == null ? 'Unknown' : _dateLabel(ts);
            grouped.putIfAbsent(key, () => []).add(doc);
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              // ── Summary strip ──────────────────────────────────
              _SummaryStrip(totalSessions: docs.length),
              const SizedBox(height: 20),

              // ── Grouped list ───────────────────────────────────
              for (final entry in grouped.entries) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8, left: 4),
                  child: Text(entry.key,
                    style: const TextStyle(fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: kSlate400, letterSpacing: 1.2)),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: kSurface,
                    border: Border.all(color: kSlate700),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: entry.value.asMap().entries.map((e) {
                      final i    = e.key;
                      final data = e.value.data() as Map<String, dynamic>;
                      return _HistoryItem(
                        data: data,
                        isLast: i == entry.value.length - 1,
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ],
          );
        },
      ),
    );
  }

  String _dateLabel(DateTime dt) {
    final now   = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d     = DateTime(dt.year, dt.month, dt.day);
    if (d == today) return 'TODAY';
    if (d == today.subtract(const Duration(days: 1))) return 'YESTERDAY';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

// ─── Summary strip ─────────────────────────────────────────────────

class _SummaryStrip extends StatelessWidget {
  final int totalSessions;
  const _SummaryStrip({required this.totalSessions});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A5F), Color(0xFF1E293B)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        border: Border.all(color: kBlue.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: kBg, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.history_rounded, color: kBlue, size: 22),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$totalSessions Sessions',
                style: const TextStyle(fontSize: 20,
                    fontWeight: FontWeight.w700, color: Colors.white)),
              const Text('Total laundry runs',
                style: TextStyle(fontSize: 12, color: kSlate400)),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── History item ──────────────────────────────────────────────────

class _HistoryItem extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool isLast;
  const _HistoryItem({required this.data, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final machine  = data['machineName']  as String? ?? 'Unknown Machine';
    final floor    = data['floor']        as String? ?? '—';
    final startTs  = (data['startedAt']   as Timestamp?)?.toDate();
    final endTs    = (data['finishedAt']  as Timestamp?)?.toDate();
    final duration = (startTs != null && endTs != null)
        ? endTs.difference(startTs).inMinutes
        : null;

    final startTime = startTs != null
        ? '${startTs.hour.toString().padLeft(2,'0')}:${startTs.minute.toString().padLeft(2,'0')}'
        : '—';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(
          bottom: BorderSide(color: Color(0xFF0F172A))),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF14532D),
              borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.local_laundry_service_rounded,
                color: kGreen, size: 20),
          ),
          const SizedBox(width: 14),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(machine,
                  style: const TextStyle(fontSize: 14,
                      fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 2),
                Text('Floor $floor · $startTime',
                  style: const TextStyle(fontSize: 12, color: kSlate400)),
              ],
            ),
          ),

          // Duration badge
          if (duration != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: kBg,
                border: Border.all(color: kSlate700),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('${duration}m',
                style: const TextStyle(fontSize: 12,
                    fontWeight: FontWeight.w700, color: kSlate400)),
            ),
        ],
      ),
    );
  }
}

// ─── Empty state ───────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: kSurface, shape: BoxShape.circle,
                border: Border.all(color: kSlate700)),
              child: const Icon(Icons.history_rounded,
                  color: kSlate600, size: 36),
            ),
            const SizedBox(height: 24),
            const Text('No history yet',
              style: TextStyle(fontSize: 18,
                  fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 8),
            const Text('Your laundry sessions will appear here\nafter you start your first timer.',
              style: TextStyle(fontSize: 14, color: kSlate400, height: 1.6),
              textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}