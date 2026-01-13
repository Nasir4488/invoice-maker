// lib/main.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invoice_maker/screens/clients.dart';
import 'package:invoice_maker/screens/settings/settings_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'controllers/theme_controller.dart';
import 'controllers/firebase_data_controller.dart';
import 'controllers/ui_reminder_controller.dart';
import 'controllers/currency_tax_controller.dart';
import 'controllers/main_screen_controller.dart';
import 'screens/invoice.dart';
import 'screens/invoice_home_screen.dart';
import 'screens/app_lock_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize controllers
  Get.put(ThemeController());
  Get.put(FirebaseDataController());
  Get.put(UIReminderController());
  Get.put(CurrencyTaxController());
  Get.put(MainScreenController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Initialize ThemeController
    final themeController = Get.find<ThemeController>();

    return Obx(() => GetMaterialApp(
      title: 'Invoice Pro',
      theme: themeController.theme,
      home: const AppLockWrapper(),
      debugShowCheckedModeBanner: false,
      // GetX Configuration
      defaultTransition: Transition.cupertino,
      transitionDuration: const Duration(milliseconds: 300),
    ));
  }
}

class AppLockWrapper extends StatefulWidget {
  const AppLockWrapper({super.key});

  @override
  State<AppLockWrapper> createState() => _AppLockWrapperState();
}

class _AppLockWrapperState extends State<AppLockWrapper> with WidgetsBindingObserver {
  bool _isLocked = false;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAppLock();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (!mounted) return;
    
    if (state == AppLifecycleState.resumed) {
      // Check lock when app comes to foreground
      _checkAppLockOnResume();
    }
    // Note: We don't clear unlock time on pause to allow 30-second grace period
    // when switching between apps quickly
  }

  Future<void> _checkAppLock() async {
    final prefs = await SharedPreferences.getInstance();
    final appLockEnabled = prefs.getBool('app_lock_enabled') ?? false;
    final savedPin = prefs.getString('app_pin');
    
    if (!appLockEnabled || savedPin == null || savedPin.isEmpty) {
      // Clear any existing unlock time if PIN is disabled
      await prefs.remove('last_unlock_time');
      if (mounted) {
        setState(() {
          _isChecking = false;
          _isLocked = false;
        });
      }
      return;
    }

    // On app start, always require PIN (don't check last_unlock_time)
    // This ensures PIN is always required on fresh app launch

    // Show PIN screen
    if (mounted) {
      setState(() {
        _isChecking = false;
        _isLocked = true;
      });
    }
  }

  Future<void> _checkAppLockOnResume() async {
    final prefs = await SharedPreferences.getInstance();
    final appLockEnabled = prefs.getBool('app_lock_enabled') ?? false;
    final savedPin = prefs.getString('app_pin');
    
    if (!appLockEnabled || savedPin == null || savedPin.isEmpty) {
      return;
    }

    // Check if we recently unlocked (within 30 seconds) - only for foreground/background switch
    final lastUnlockTimeMillis = prefs.getInt('last_unlock_time');
    if (lastUnlockTimeMillis != null) {
      final lastUnlockTime = DateTime.fromMillisecondsSinceEpoch(lastUnlockTimeMillis);
      final now = DateTime.now();
      final difference = now.difference(lastUnlockTime);
      
      if (difference.inSeconds < 30) {
        return; // Recently unlocked, don't show PIN
      }
    }

    // Show PIN screen when resuming (app came to foreground)
    if (mounted && !_isLocked) {
      setState(() {
        _isLocked = true;
      });
    }
  }

  void _onUnlock() {
    if (mounted) {
      setState(() {
        _isLocked = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Scaffold(
        backgroundColor: Color(0xFF667EEA),
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    if (_isLocked) {
      return AppLockVerification(
        onUnlocked: _onUnlock,
      );
    }

    return const MainScreen();
  }
}

// Wrapper widget to handle PIN verification
class AppLockVerification extends StatefulWidget {
  final VoidCallback onUnlocked;
  
  const AppLockVerification({
    super.key,
    required this.onUnlocked,
  });

  @override
  State<AppLockVerification> createState() => _AppLockVerificationState();
}

class _AppLockVerificationState extends State<AppLockVerification> {
  @override
  Widget build(BuildContext context) {
    return AppLockScreen(
      onUnlocked: widget.onUnlocked,
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final MainScreenController _mainScreenController = Get.find<MainScreenController>();
  
  void checkProfileStatus(){

  }

  final List<Widget> _screens= [
    InvoiceHomeScreen(),
    Invoice(),
    Clients(),
    SettingScreen(),
  ];

  Widget _buildBeautifulBottomNav() {
    return Container(
      margin: const EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: 16,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 25,
            offset: const Offset(0, -5),
            spreadRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          height: 90,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                icon: Icons.dashboard_outlined,
                selectedIcon: Icons.dashboard,
                label: "Dashboard",
                index: 0,
              ),
              _buildNavItem(
                icon: Icons.receipt_long_outlined,
                selectedIcon: Icons.receipt_long,
                label: "Invoices",
                index: 1,
              ),
              _buildNavItem(
                icon: Icons.people_outline,
                selectedIcon: Icons.people,
                label: "Clients",
                index: 2,
              ),
              _buildNavItem(
                icon: Icons.settings_outlined,
                selectedIcon: Icons.settings,
                label: "Settings",
                index: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required int index,
  }) {
    return Expanded(
      child: Obx(() {
        final isSelected = _mainScreenController.selectedIndex.value == index;
        return InkWell(
          onTap: () {
            _mainScreenController.changeTab(index);
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? const Color(0xFF667EEA).withOpacity(0.15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      isSelected ? selectedIcon : icon,
                      key: ValueKey(isSelected),
                      color: isSelected 
                          ? const Color(0xFF667EEA)
                          : Colors.grey.shade600,
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: TextStyle(
                    fontSize: isSelected ? 13 : 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected 
                        ? const Color(0xFF667EEA)
                        : Colors.grey.shade600,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (themeController) {

        return Obx(() => Scaffold(
          body: _screens[_mainScreenController.selectedIndex.value],

          // Beautiful Bottom Navigation Bar
          bottomNavigationBar: _buildBeautifulBottomNav(),
        ));
      }
    );
  }
}
