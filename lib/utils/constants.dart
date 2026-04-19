import 'package:flutter/material.dart';
import '../models/machine.dart';

const int kCycleDuration = 90; // seconds (demo)

const Color kBg        = Color(0xFF0F172A);
const Color kSurface   = Color(0xFF1E293B);
const Color kCard      = Color(0xFFFFFFFF);
const Color kScaffold  = Color(0xFFF8FAFC);
const Color kBlue      = Color(0xFF3B82F6);
const Color kBlueDark  = Color(0xFF1E40AF);
const Color kGreen     = Color(0xFF22C55E);
const Color kAmber     = Color(0xFFF59E0B);
const Color kRed       = Color(0xFFEF4444);
const Color kSlate400  = Color(0xFF94A3B8);
const Color kSlate600  = Color(0xFF475569);
const Color kSlate700  = Color(0xFF334155);
const Color kSlate800  = Color(0xFF1E293B);
const Color kSlate900  = Color(0xFF0F172A);

class StatusStyle {
  final Color bg, text, dot, border;
  final String label;
  const StatusStyle({
    required this.bg, required this.text,
    required this.dot, required this.border,
    required this.label,
  });
}

const Map<MachineStatus, StatusStyle> kStatusStyle = {
  MachineStatus.available: StatusStyle(
    bg: Color(0xFFDCFCE7), text: Color(0xFF15803D),
    dot: Color(0xFF22C55E), border: Color(0xFF86EFAC), label: 'Available',
  ),
  MachineStatus.inUse: StatusStyle(
    bg: Color(0xFFFEF3C7), text: Color(0xFFB45309),
    dot: Color(0xFFF59E0B), border: Color(0xFFFCD34D), label: 'In Use',
  ),
  MachineStatus.broken: StatusStyle(
    bg: Color(0xFFFEE2E2), text: Color(0xFFB91C1C),
    dot: Color(0xFFEF4444), border: Color(0xFFFCA5A5), label: 'Broken',
  ),
};

String fmtTime(int secs) {
  final m = (secs ~/ 60).toString().padLeft(2, '0');
  final s = (secs % 60).toString().padLeft(2, '0');
  return '$m:$s';
}