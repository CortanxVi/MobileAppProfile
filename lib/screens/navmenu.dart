import 'package:flutter/material.dart';
import 'package:mobilekakkak/screens/dashboard.dart';
import 'package:mobilekakkak/screens/signup_screen.dart';
import 'package:mobilekakkak/screens/login_screen.dart';
import 'package:mobilekakkak/screens/weather_screen.dart'; // เพิ่มบรรทัดนี้
import 'package:mobilekakkak/theme/punk_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NavigationMenu extends StatefulWidget {
  const NavigationMenu({super.key});

  @override
  State<NavigationMenu> createState() => _NavigationMenuState();
}

class _NavigationMenuState extends State<NavigationMenu> {
  int selectedIndex = 0;
  bool isLoggedIn = false;
  bool _isLoading = true;
  Device? _selectedDevice;
  String _profileScreen = 'signup';

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool('isLoggedIn') ?? false;
    setState(() {
      isLoggedIn = loggedIn;
      _profileScreen = loggedIn ? 'profile' : 'signup';
      _isLoading = false;
    });
  }

  void _onDeviceTap(Device device) {
    setState(() {
      _selectedDevice = device;
    });
  }

  void _onDetailClose() {
    setState(() {
      _selectedDevice = null;
    });
  }

  void _goToLogin() {
    setState(() {
      _profileScreen = 'login';
    });
  }

  void _goToSignup() {
    setState(() {
      _profileScreen = 'signup';
    });
  }

  // ฟังก์ชันสำหรับ Login สำเร็จ
  void _onLoginSuccess() {
    setState(() {
      isLoggedIn = true;
      selectedIndex = 0; // ไปที่ tab Dashboard
      _selectedDevice = null;
    });
  }

  // ฟังก์ชันสำหรับ Signup สำเร็จ
  void _onSignupSuccess() {
    setState(() {
      _profileScreen = 'login'; // เปลี่ยนเป็นหน้า Login
    });
  }

  @override
  Widget build(BuildContext context) {
    // Loading State
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: PunkColors.background,
        body: Center(
          child: CircularProgressIndicator(color: PunkColors.primary),
        ),
      );
    }

    // สร้าง Profile Widget
    Widget profileWidget;
    if (_profileScreen == 'login') {
      profileWidget = LoginScreen(onGoToSignup: _goToSignup);
    } else {
      profileWidget = SignupScreen(onGoToLogin: _goToLogin);
    }

    // เลือก Body ที่จะแสดง
    Widget body;
    if (_selectedDevice != null && selectedIndex == 0) {
      body = DeviceDetailPage(
        device: _selectedDevice!,
        onClose: _onDetailClose,
      );
    } else {
      body = IndexedStack(
        index: selectedIndex,
        children: [
          DashboardPage(onDeviceTap: _onDeviceTap),
          const SearchPage(),
          const WeatherScreen(), // เพิ่ม Weather Screen
          const AutomationPage(),
          profileWidget,
        ],
      );
    }

    return Scaffold(
      backgroundColor: PunkColors.background,
      body: body,
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: PunkColors.surface,
          indicatorColor: PunkColors.primary.withOpacity(0.2),
          labelTextStyle: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return PunkTextStyles.label.copyWith(color: PunkColors.primary);
            }
            return PunkTextStyles.label.copyWith(
              color: PunkColors.onBackground.withOpacity(0.5),
            );
          }),
          iconTheme: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return const IconThemeData(color: PunkColors.primary);
            }
            return IconThemeData(
              color: PunkColors.onBackground.withOpacity(0.5),
            );
          }),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (int index) {
            if (index == 4) {
              // เปลี่ยนจาก 3 เป็น 4 เพราะเพิ่ม Weather tab
              _checkLoginStatus();
            }
            setState(() {
              selectedIndex = index;
              _selectedDevice = null;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'HOME',
            ),
            NavigationDestination(
              icon: Icon(Icons.search_outlined),
              label: 'SEARCH',
            ),
            NavigationDestination(
              icon: Icon(Icons.cloud_outlined), // เพิ่ม Weather
              label: 'WEATHER',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_awesome_outlined),
              label: 'AUTO',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outlined),
              label: 'PROFILE',
            ),
          ],
        ),
      ),
    );
  }
}
