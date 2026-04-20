import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // 🌟 เพิ่ม import FirebaseAuth สำหรับดึง uid ผู้ใช้
import '../models/machine.dart';
import '../utils/constants.dart';

class AppState extends ChangeNotifier {
  List<Machine> machines = []; 
  
  int? myMachineId;
  bool showDoneNotification = false;
  String? doneMachineName;
  
  Timer? _timer;
  StreamSubscription? _machineSub; 

  AppState() {
    _listenToFirestore(); 
    _timer = Timer.periodic(const Duration(seconds: 1), _tick);
  }

  // ─── 1. ฟังการเปลี่ยนแปลงจาก Firestore แบบ Real-time ─────────
  void _listenToFirestore() {
    _machineSub = FirebaseFirestore.instance.collection('machines').snapshots().listen((snap) async {
      if (snap.docs.isEmpty) {
        await _initializeFirestoreData();
        return;
      }

      final List<Machine> loaded = [];
      for (var doc in snap.docs) {
        final data = doc.data();
        
        MachineStatus status = MachineStatus.available;
        if (data['status'] == 'inUse') status = MachineStatus.inUse;
        if (data['status'] == 'broken') status = MachineStatus.broken;

        int? timeLeft;
        if (status == MachineStatus.inUse && data['endTime'] != null) {
          final endTime = (data['endTime'] as Timestamp).toDate();
          final diff = endTime.difference(DateTime.now()).inSeconds;
          timeLeft = diff > 0 ? diff : 0;
        }

        loaded.add(Machine(
          id: int.tryParse(doc.id) ?? data['id'] ?? 0,
          label: data['name'] ?? data['label'] ?? 'Unknown',          
          floor: data['floor'] ?? 'B1',
          status: status,
          timeLeft: timeLeft,
          reportedBy: data['reportedBy'],
        ));
      }
      
      loaded.sort((a, b) => a.id.compareTo(b.id));
      machines = loaded;
      notifyListeners();
    });
  }

  Machine? get myMachine =>
      myMachineId == null ? null : machines.firstWhere((m) => m.id == myMachineId, orElse: () => machines[0]);

  // ─── 2. นาฬิกานับถอยหลังในเครื่อง ──────────────────────────────
  void _tick(Timer _) {
    bool changed = false;
    for (int i = 0; i < machines.length; i++) {
      final m = machines[i];
      if (m.status == MachineStatus.inUse && m.timeLeft != null) {
        final next = m.timeLeft! - 1;
        
        if (next <= 0) {
          if (m.id == myMachineId) {
            doneMachineName = m.label;
            showDoneNotification = true;
            myMachineId = null; 
            
            FirebaseFirestore.instance.collection('machines').doc(m.id.toString()).update({
              'status': 'available',
              'endTime': FieldValue.delete(), 
              'reportedBy': FieldValue.delete(),
            });
          }
          machines[i] = m.copyWith(status: MachineStatus.available, clearTime: true);
        } else {
          machines[i] = m.copyWith(timeLeft: next);
        }
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  // ─── 3. ฟังก์ชันเริ่มซักผ้า (อัปเดตสถานะ + บันทึกประวัติ) ────────
  Future<void> startTimer(int id) async {
    myMachineId = id;
    final startTime = DateTime.now();
    final endTime = startTime.add(const Duration(seconds: kCycleDuration));
    
    // 3.1 โยนข้อมูลอัปเดตสถานะเครื่องขึ้น Firebase
    await FirebaseFirestore.instance.collection('machines').doc(id.toString()).update({
      'status': 'inUse',
      'endTime': Timestamp.fromDate(endTime),
    });

    // 🌟 3.2 บันทึกประวัติลงตาราง history
    final uid = FirebaseAuth.instance.currentUser?.uid;
    // หาเครื่องที่กำลังถูกใช้งาน
    final m = machines.firstWhere((x) => x.id == id, orElse: () => machines[0]);
    
    if (uid != null) {
      await FirebaseFirestore.instance.collection('history').add({
        'userId': uid,
        'machineId': id,
        'machineName': m.label,
        'floor': m.floor,
        'startedAt': Timestamp.fromDate(startTime),
        'finishedAt': Timestamp.fromDate(endTime), // บันทึกเวลาเสร็จล่วงหน้า
      });
    }
  }

  // ─── 4. ฟังก์ชันแจ้งซ่อม ───────────────────────────────────────
  Future<void> reportBroken(int id, String note) async {
    await FirebaseFirestore.instance.collection('machines').doc(id.toString()).update({
      'status': 'broken',
      'reportedBy': note,
      'endTime': FieldValue.delete(),
    });
  }

  void dismissNotification() {
    showDoneNotification = false;
    doneMachineName = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _machineSub?.cancel(); 
    super.dispose();
  }

  // ─── Helper: สร้างข้อมูลตั้งต้นใน Firebase ให้คลิกเดียวจบ ───────
  Future<void> _initializeFirestoreData() async {
    final initialMachines = [
      {'id': 1, 'label': 'Machine 1', 'floor': 'B1', 'status': 'available'},
      {'id': 2, 'label': 'Machine 2', 'floor': 'B1', 'status': 'available'},
      {'id': 3, 'label': 'Machine 3', 'floor': 'B1', 'status': 'available'},
      {'id': 4, 'label': 'Machine 4', 'floor': 'B1', 'status': 'available'},
      {'id': 5, 'label': 'Machine 5', 'floor': 'B2', 'status': 'available'},
      {'id': 6, 'label': 'Machine 6', 'floor': 'B2', 'status': 'available'},
      {'id': 7, 'label': 'Machine 7', 'floor': 'B2', 'status': 'available'},
      {'id': 8, 'label': 'Machine 8', 'floor': 'B2', 'status': 'available'},
    ];

    for (var m in initialMachines) {
      await FirebaseFirestore.instance.collection('machines').doc(m['id'].toString()).set(m);
    }
  }
}