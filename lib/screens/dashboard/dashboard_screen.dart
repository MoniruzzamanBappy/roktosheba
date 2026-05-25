import 'package:flutter/material.dart';
import 'package:roktosheba/screens/profile/profile_screen.dart';

import '../../screens/donor/donor_list_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/request/blood_request_list_screen.dart';
import '../../widgets/common_bottom_nav.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  static const String routeName = '/dashboard';

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(showHeader: false),
    DonorListScreen(showHeader: false),
    BloodRequestListScreen(showHeader: false),
    ProfileScreen(showHeader: false),
  ];

  void _onTabChange(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: CommonBottomNav(
        currentIndex: _currentIndex,
        onTap: _onTabChange,
      ),
    );
  }
}
