import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';
import '../utils/device_id_generator.dart';

class AppLockScreen extends StatefulWidget {
  final VoidCallback? onUnlocked;
  
  const AppLockScreen({
    super.key,
    this.onUnlocked,
  });

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  final List<String> _enteredPin = [];
  String? _savedPin;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _savedPin = prefs.getString('app_pin');
      _isLoading = false;
    });

    // If PIN screen is shown, it means app lock is enabled and PIN should exist
    // Double-check and unlock only if PIN is truly missing (shouldn't happen)
    if (_savedPin == null || _savedPin!.isEmpty) {
      final appLockEnabled = prefs.getBool('app_lock_enabled') ?? false;
      if (!appLockEnabled) {
        // App lock was disabled - unlock
        Future.microtask(() {
          if (mounted && widget.onUnlocked != null) {
            widget.onUnlocked!();
          }
        });
      }
      // If app lock is enabled but PIN is missing, show error or keep showing PIN screen
      // In this case, user won't be able to unlock - they need to go to settings
    }
    // Otherwise, PIN exists - show PIN entry screen (current UI)
  }

  void _onNumberPressed(String number) {
    // Get max PIN length from saved PIN, or default to 6
    final maxLength = _savedPin != null && _savedPin!.isNotEmpty 
        ? _savedPin!.length 
        : 6;
    
    if (_enteredPin.length < maxLength) {
      setState(() {
        _enteredPin.add(number);
        _errorMessage = '';
      });

      // Auto verify when PIN length exactly matches saved PIN length
      if (_savedPin != null && _savedPin!.isNotEmpty) {
        final savedPinLength = _savedPin!.length;
        if (_enteredPin.length == savedPinLength) {
          // Verify after a short delay to allow user to see the last digit
          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted) {
              final currentPinLength = _enteredPin.length;
              // Double-check that PIN length still matches (in case user deleted)
              if (currentPinLength == savedPinLength && currentPinLength == _savedPin!.length) {
                _verifyPin();
              }
            }
          });
        }
      }
    }
  }

  void _onDeletePressed() {
    if (_enteredPin.isNotEmpty) {
      setState(() {
        _enteredPin.removeLast();
        _errorMessage = '';
      });
    }
  }

  Future<void> _verifyPin() async {
    if (_savedPin == null || _savedPin!.isEmpty) {
      // No PIN set, unlock
      if (mounted && widget.onUnlocked != null) {
        widget.onUnlocked!();
      }
      return;
    }

    if (_enteredPin.isEmpty) {
      return; // Nothing to verify
    }

    final enteredPinString = _enteredPin.join();
    final savedPinString = _savedPin!;

    // Only verify if the entered PIN length matches the saved PIN length
    if (enteredPinString.length != savedPinString.length) {
      // Wait for user to finish entering PIN
      return;
    }

    if (enteredPinString == savedPinString) {
      // Save last unlock time to allow brief access without re-entering PIN
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('last_unlock_time', DateTime.now().millisecondsSinceEpoch);
      
      // Correct PIN - unlock app
      if (mounted && widget.onUnlocked != null) {
        widget.onUnlocked!();
      }
    } else {
      // Wrong PIN - show error and clear
      if (mounted) {
        setState(() {
          _errorMessage = 'Incorrect PIN. Please try again.';
          _enteredPin.clear();
        });
      }
      
      // Vibrate on error (if you want to add haptic feedback)
      // HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF667EEA),
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return PopScope(
      canPop: false, // Prevent back button
      onPopInvoked: (didPop) {
        // Prevent any pop action - user must enter PIN
        if (didPop) {
          // This should not happen, but handle it just in case
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF667EEA),
        body: SafeArea(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Column(
                      children: [
                          SizedBox(height: constraints.maxHeight * 0.08),
                          
                          // App Icon and Title
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.lock_outlined,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            "App Locked",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Enter your PIN to continue",
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          
                          const SizedBox(height: 40),
                          
                          // PIN Dots - dynamically show based on saved PIN length
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              _savedPin != null && _savedPin!.isNotEmpty 
                                  ? _savedPin!.length 
                                  : 6, // Default to 6 if PIN not loaded yet
                              (index) {
                                final isFilled = index < _enteredPin.length;
                                return Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 8),
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isFilled 
                                        ? Colors.white 
                                        : Colors.white.withOpacity(0.3),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.5),
                                      width: 2,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          
                          if (_errorMessage.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              margin: const EdgeInsets.symmetric(horizontal: 40),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.error_outline, color: Colors.white, size: 18),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      _errorMessage,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          
                          SizedBox(height: constraints.maxHeight * 0.08),
                          
                          // Number Pad
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: Column(
                              children: [
                                // Row 1-3
                                for (int row = 0; row < 3; row++)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 14),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: [
                                        for (int col = 1; col <= 3; col++)
                                          _buildNumberButton('${row * 3 + col}'),
                                      ],
                                    ),
                                  ),
                                
                                // Row 0 and Delete
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 14),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      const SizedBox(width: 80, height: 80), // Spacer
                                      _buildNumberButton('0'),
                                      _buildDeleteButton(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          // Forgot PIN Button
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                            child: TextButton(
                              onPressed: _showForgotPinDialog,
                              child: Text(
                                "Forgot PIN?",
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.white.withOpacity(0.8),
                                ),
                              ),
                            ),
                          ),
                          
                          SizedBox(height: constraints.maxHeight * 0.04),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ),
        ),
      ),
    );
  }

  Widget _buildNumberButton(String number) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _onNumberPressed(number),
        borderRadius: BorderRadius.circular(40),
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.2),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _onDeletePressed,
        onLongPress: () {
          // Clear all on long press
          setState(() {
            _enteredPin.clear();
            _errorMessage = '';
          });
        },
        borderRadius: BorderRadius.circular(40),
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.2),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: const Center(
            child: Icon(
              Icons.backspace_outlined,
              color: Colors.white,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }

  void _showForgotPinDialog() {
    final deviceIdController = TextEditingController();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.lock_reset, color: Color(0xFF667EEA), size: 28),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                "Forgot PIN?",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "To reset your PIN, you need to verify your Device ID.",
                style: TextStyle(fontSize: 14, color: Colors.black87),
              ),
              const SizedBox(height: 20),
              FutureBuilder<String>(
                future: DeviceIdGenerator.getDeviceUserId(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  
                  final currentDeviceId = snapshot.data ?? '';
                  
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Current Device ID:",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: SelectableText(
                                currentDeviceId,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontFamily: 'monospace',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.copy, size: 20),
                              onPressed: () async {
                                // Copy to clipboard
                                await Clipboard.setData(ClipboardData(text: currentDeviceId));
                                if (context.mounted) {
                                  Get.snackbar(
                                    'Copied!',
                                    'Device ID copied to clipboard',
                                    backgroundColor: Colors.green,
                                    colorText: Colors.white,
                                    snackPosition: SnackPosition.BOTTOM,
                                    duration: const Duration(seconds: 2),
                                  );
                                }
                              },
                              tooltip: 'Copy Device ID',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: deviceIdController,
                        decoration: InputDecoration(
                          labelText: "Enter Device ID to verify",
                          hintText: "device_xxxxxxxxxxxx",
                          prefixIcon: const Icon(Icons.vpn_key_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Enter your Device ID above to verify and reset your PIN.",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (deviceIdController.text.trim().isEmpty) {
                Get.snackbar(
                  'Error',
                  'Please enter your Device ID',
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }

              final enteredDeviceId = deviceIdController.text.trim();
              final currentDeviceId = await DeviceIdGenerator.getDeviceUserId();

              if (enteredDeviceId == currentDeviceId) {
                // Device ID matches - reset PIN
                Navigator.pop(context);
                await _resetPin();
              } else {
                Get.snackbar(
                  'Invalid Device ID',
                  'The Device ID you entered does not match. Please try again.',
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                  snackPosition: SnackPosition.BOTTOM,
                  duration: const Duration(seconds: 3),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF667EEA),
            ),
            child: const Text(
              "Reset PIN",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _resetPin() async {
    // Show confirmation dialog
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
            SizedBox(width: 12),
            Text("Reset PIN?"),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Are you sure you want to reset your PIN?",
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 12),
            Text(
              "Your app lock will be disabled and you can set a new PIN from Settings.",
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
            ),
            child: const Text(
              "Reset",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('app_lock_enabled', false);
      await prefs.remove('app_pin');
      await prefs.remove('last_unlock_time');

      // Unlock the app
      if (mounted && widget.onUnlocked != null) {
        widget.onUnlocked!();
      }

      Get.snackbar(
        'PIN Reset ✓',
        'App lock has been disabled. You can set a new PIN from Settings > Security.',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
        icon: const Icon(Icons.check_circle, color: Colors.white),
      );
    }
  }
}

