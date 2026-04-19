import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../state/app_state.dart';
import 'dashboard_screen.dart';
import 'done_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AppState _state = AppState();
  int _selectedIndex = 0; // ตัวแปรเก็บว่ากำลังเปิดแท็บไหนอยู่

  @override
  void initState() {
    super.initState();
    // 🌟 เอา _state.init(); ออกไปแล้ว
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        
        // 🌟 ถ้าระบบแจ้งว่าซักเสร็จ ให้โชว์หน้า DoneScreen ก่อนเลย
        if (_state.showDoneNotification) {
          return DoneScreen(
            machineName: _state.doneMachineName ?? '',
            onDismiss: () {
              _state.dismissNotification();
            },
          );
        }

        // 🌟 ถ้าไม่ได้ซักเสร็จ ให้โชว์หน้าจอหลักที่มี Bottom Nav
        final List<Widget> pages = [
          DashboardScreen(state: _state), // แท็บ 0
          const HistoryScreen(),          // แท็บ 1
          const ProfileScreen(),          // แท็บ 2
        ];

        return Scaffold(
          backgroundColor: kBg,
          body: IndexedStack(
            index: _selectedIndex,
            children: pages,
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: kSlate700, width: 1)),
            ),
            child: BottomNavigationBar(
              backgroundColor: kBg,
              currentIndex: _selectedIndex,
              onTap: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              selectedItemColor: kBlue,
              unselectedItemColor: kSlate400,
              showSelectedLabels: true,
              showUnselectedLabels: true,
              type: BottomNavigationBarType.fixed,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11, height: 1.5),
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11, height: 1.5),
              items: const [
                BottomNavigationBarItem(
                  icon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.dashboard_rounded)),
                  label: 'Machines',
                ),
                BottomNavigationBarItem(
                  icon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.history_rounded)),
                  label: 'History',
                ),
                BottomNavigationBarItem(
                  icon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.person_rounded)),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}