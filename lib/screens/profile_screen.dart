import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/constants.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<Map<String, dynamic>?> _loadProfile() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    final doc = await FirebaseFirestore.instance
        .collection('users').doc(uid).get();
    return doc.data();
  }

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Log Out',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        content: const Text('Are you sure you want to log out?',
            style: TextStyle(color: kSlate400)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: kSlate400, fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log Out',
                style: TextStyle(color: kRed, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        iconTheme: const IconThemeData(color: kSlate400),
        title: const Text('Profile',
            style: TextStyle(color: Colors.white,
                fontSize: 16, fontWeight: FontWeight.w700)),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(color: kSlate700, thickness: 1, height: 1),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _loadProfile(),
        builder: (context, snap) {
          final data = snap.data;
          final name       = data?['name']       ?? user.displayName ?? '—';
          final roomNumber = data?['roomNumber']  ?? '—';
          final email      = data?['email']       ?? user.email ?? '—';

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [

              // ── Avatar card ──────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: kSurface,
                  border: Border.all(color: kSlate700),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 72, height: 72,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E3A5F),
                        shape: BoxShape.circle,
                        border: Border.all(color: kBlue.withOpacity(0.4), width: 2),
                      ),
                      child: Center(
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : '?',
                          style: const TextStyle(fontSize: 30,
                              fontWeight: FontWeight.w700, color: kBlue),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(name,
                      style: const TextStyle(fontSize: 20,
                          fontWeight: FontWeight.w700, color: Colors.white)),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 6, height: 6,
                          decoration: const BoxDecoration(
                              color: kGreen, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        const Text('MFU Student',
                          style: TextStyle(fontSize: 13, color: kSlate400)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── Info section ─────────────────────────────────────
              _SectionTitle('Account Info'),
              const SizedBox(height: 10),
              _InfoCard(rows: [
                _InfoRow(Icons.person_outline_rounded,  'Full Name',    name),
                _InfoRow(Icons.email_outlined,           'Email',        email),
                _InfoRow(Icons.meeting_room_rounded,     'Room Number',  roomNumber),
              ]),
              const SizedBox(height: 20),

              // ── App section ──────────────────────────────────────
              _SectionTitle('App'),
              const SizedBox(height: 10),
              _InfoCard(rows: [
                _InfoRow(Icons.apartment_rounded, 'Dormitory', 'Lamduan A'),
                
              ]),
              const SizedBox(height: 32),

              // ── Edit room button ─────────────────────────────────
              _ActionBtn(
                icon: Icons.edit_outlined,
                label: 'Edit Room Number',
                color: kBlue,
                onTap: () => _showEditRoom(context, roomNumber),
              ),
              const SizedBox(height: 12),

              // ── Logout button ────────────────────────────────────
              _ActionBtn(
                icon: Icons.logout_rounded,
                label: 'Log Out',
                color: kRed,
                onTap: () => _logout(context),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text('LNDR v1.0 · MFU',
                  style: const TextStyle(fontSize: 11, color: kSlate700)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditRoom(BuildContext context, String current) {
    final ctrl = TextEditingController(text: current == '—' ? '' : current);
    showModalBottomSheet(
      context: context,
      backgroundColor: kSurface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
          24, 24, 24,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Container(width: 40, height: 4,
                decoration: BoxDecoration(
                  color: kSlate700, borderRadius: BorderRadius.circular(2))),
            ], mainAxisAlignment: MainAxisAlignment.center),
            const SizedBox(height: 20),
            const Text('Edit Room Number',
              style: TextStyle(color: Colors.white,
                  fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              autofocus: true,
              keyboardType: TextInputType.text,
              style: const TextStyle(color: Colors.white),
              cursorColor: kBlue,
              decoration: InputDecoration(
                hintText: 'e.g. 204, 312',
                hintStyle: const TextStyle(color: kSlate600),
                prefixIcon: const Icon(
                    Icons.door_front_door_outlined, color: kSlate400),
                filled: true, fillColor: kBg,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: kSlate700)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: kBlue, width: 1.5)),
                contentPadding: const EdgeInsets.symmetric(vertical: 18),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                final room = ctrl.text.trim();
                if (room.isEmpty) return;
                final uid = FirebaseAuth.instance.currentUser?.uid;
                if (uid != null) {
                  await FirebaseFirestore.instance
                      .collection('users').doc(uid)
                      .update({'roomNumber': room});
                }
                if (context.mounted) Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: kBlue, foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: const Text('Save',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Local widgets ─────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
        color: kSlate400, letterSpacing: 1.0));
}

class _InfoRow {
  final IconData icon;
  final String label, value;
  const _InfoRow(this.icon, this.label, this.value);
}

class _InfoCard extends StatelessWidget {
  final List<_InfoRow> rows;
  const _InfoCard({required this.rows});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kSurface,
        border: Border.all(color: kSlate700),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: rows.asMap().entries.map((e) {
          final i = e.key; final r = e.value;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              border: i < rows.length - 1
                  ? const Border(bottom: BorderSide(color: Color(0xFF1E293B)))
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: kBg, borderRadius: BorderRadius.circular(8)),
                  child: Icon(r.icon, color: kSlate400, size: 16),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(r.label,
                  style: const TextStyle(fontSize: 14, color: kSlate400))),
                Text(r.value,
                  style: const TextStyle(fontSize: 14,
                      fontWeight: FontWeight.w700, color: Colors.white)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.label,
      required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: kSurface,
          border: Border.all(color: color.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 14),
            Text(label, style: TextStyle(fontSize: 15,
                fontWeight: FontWeight.w700, color: color)),
            const Spacer(),
            Icon(Icons.chevron_right, color: color.withOpacity(0.4), size: 18),
          ],
        ),
      ),
    );
  }
}