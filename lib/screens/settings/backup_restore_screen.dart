import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:invoice_maker/controllers/firebase_data_controller.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  final FirebaseDataController _firebaseController = Get.find<FirebaseDataController>();
  bool _isExporting = false;
  bool _isImporting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Backup & Restore",
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info Card
            _buildInfoCard(),
            const SizedBox(height: 24),

            // Backup Section
            _buildSectionCard(
              title: "Backup Your Data",
              icon: Icons.cloud_upload_outlined,
              children: [
                _buildActionTile(
                  icon: Icons.download_outlined,
                  title: "Export All Data",
                  subtitle: "Save your invoices, clients, and settings to a file",
                  onTap: _exportData,
                  isLoading: _isExporting,
                ),
                const Divider(height: 1),
                _buildInfoTile(
                  icon: Icons.info_outline,
                  title: "What gets backed up?",
                  content: "• All invoices\n• All clients\n• Business information\n• Personal information\n• Settings",
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Restore Section
            _buildSectionCard(
              title: "Restore Your Data",
              icon: Icons.cloud_download_outlined,
              children: [
                _buildActionTile(
                  icon: Icons.upload_file_outlined,
                  title: "Import from File",
                  subtitle: "Restore your data from a backup file",
                  onTap: _importData,
                  isLoading: _isImporting,
                ),
                const Divider(height: 1),
                _buildWarningTile(
                  icon: Icons.warning_amber_outlined,
                  title: "Important",
                  content: "Importing will merge with existing data. Duplicate invoices may be created.",
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Cloud Sync Status
            if (_firebaseController.isAuthenticated) _buildCloudSyncCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667EEA).withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.backup_outlined,
                color: Colors.white,
                size: 32,
              ),
              SizedBox(width: 16),
              Expanded(
                child: Text(
                  "Backup & Restore",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _firebaseController.isAuthenticated
                ? "Your data is automatically synced to the cloud. You can also export a backup file for extra safety."
                : "Export your data to a file to keep it safe. You can restore it anytime on any device.",
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: const Color(0xFF667EEA),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required bool isLoading,
  }) {
    return InkWell(
      onTap: isLoading ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF667EEA).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF667EEA),
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            if (isLoading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF667EEA),
                ),
              )
            else
              const Icon(
                Icons.chevron_right,
                color: Colors.grey,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.blue,
            size: 20,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningTile({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.orange,
            size: 20,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCloudSyncCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          Icon(
            Icons.cloud_done,
            color: Colors.green.shade700,
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Cloud Sync Active",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Your data is automatically backed up to the cloud",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.green.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportData() async {
    // Show dialog to choose export method
    final exportMethod = await _showExportMethodDialog();
    if (exportMethod == null) {
      return; // User cancelled
    }

    setState(() => _isExporting = true);

    try {
      // Export data from Firebase
      final data = await _firebaseController.exportAllData();
      
      // Convert to JSON
      final jsonString = const JsonEncoder.withIndent('  ').convert(data);
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.')[0];
      final fileName = 'invoice_backup_$timestamp.json';

      if (exportMethod == 'download') {
        // Download to device
        await _downloadToDevice(jsonString, fileName);
      } else {
        // Share file
        await _shareFile(jsonString, fileName);
      }
    } catch (e) {
      Get.snackbar(
        'Export Failed',
        'Error exporting data: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.error, color: Colors.white),
      );
    } finally {
      setState(() => _isExporting = false);
    }
  }

  Future<String?> _showExportMethodDialog() async {
    return await Get.dialog<String>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.download_outlined, color: Color(0xFF667EEA), size: 28),
            SizedBox(width: 12),
            Text("Export Backup"),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Choose how you want to export your backup:",
              style: TextStyle(fontSize: 14),
            ),
            SizedBox(height: 16),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: null),
            child: const Text("Cancel"),
          ),
          ElevatedButton.icon(
            onPressed: () => Get.back(result: 'share'),
            icon: const Icon(Icons.share_outlined, size: 18),
            label: const Text("Share"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => Get.back(result: 'download'),
            icon: const Icon(Icons.download, size: 18),
            label: const Text("Download to Device"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF667EEA),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadToDevice(String jsonString, String fileName) async {
    // Show initial loading message
    Get.snackbar(
      'Preparing Download...',
      'Preparing backup file...',
      backgroundColor: Colors.blue,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      icon: const Icon(Icons.cloud_download, color: Colors.white),
    );

    try {
      // Initialize with default directory first
      Directory downloadDirectory = await getApplicationDocumentsDirectory();
      String locationDescription = 'App Documents folder';
      
      if (Platform.isAndroid) {
        bool isAndroid13Plus = await _isAndroid13OrAbove();
        bool isDownloadsFolder = false;
        
        // For Android 13+, we'll use app's external storage (no permission needed)
        // For Android 12 and below, try Downloads folder if permission is granted
        if (!isAndroid13Plus) {
          // Android 12 and below - try Downloads folder if we have permission
          final storageStatus = await Permission.storage.status;
          if (storageStatus.isGranted) {
            try {
              final downloadsPath = '/storage/emulated/0/Download';
              final downloadsDir = Directory(downloadsPath);
              if (await downloadsDir.exists()) {
                // Test write permission
                try {
                  final testFile = File('${downloadsDir.path}/.test_write_${DateTime.now().millisecondsSinceEpoch}');
                  await testFile.writeAsString('test');
                  await testFile.delete();
                  downloadDirectory = downloadsDir;
                  isDownloadsFolder = true;
                  locationDescription = 'Downloads folder';
                } catch (e) {
                  print('Cannot write to Downloads: $e');
                  // Fall through to app directory
                }
              }
            } catch (e) {
              print('Error accessing Downloads: $e');
            }
          }
        }
        
        // Use app's external storage directory (always works, no permission needed)
        // This will always execute if Downloads folder wasn't used
        if (!isDownloadsFolder) {
          final externalDir = await getExternalStorageDirectory();
          if (externalDir != null) {
            // Create a Downloads subfolder in app's external storage for better organization
            final appDownloadsDir = Directory('${externalDir.path}/Downloads');
            if (!await appDownloadsDir.exists()) {
              await appDownloadsDir.create(recursive: true);
            }
            downloadDirectory = appDownloadsDir;
            locationDescription = 'App Downloads folder (accessible via file manager)';
          } else {
            downloadDirectory = await getApplicationDocumentsDirectory();
            locationDescription = 'App Documents folder';
          }
        }
      } else if (Platform.isIOS) {
        // iOS: Use Documents directory (accessible via Files app)
        downloadDirectory = await getApplicationDocumentsDirectory();
        locationDescription = 'Files app';
      }

      // Show progress message
      Get.snackbar(
        'Downloading...',
        'Saving backup file to your device...',
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        icon: const Icon(Icons.download, color: Colors.white),
      );

      // Create file
      final file = File('${downloadDirectory.path}/$fileName');
      
      // Show writing message
      Get.snackbar(
        'Saving File...',
        'Writing backup data to file...',
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 1),
        icon: const Icon(Icons.save, color: Colors.white),
      );
      
      await file.writeAsString(jsonString);

      // Verify file was created
      if (!await file.exists()) {
        throw Exception('File was not created successfully');
      }

      // Get file size for display
      final fileSize = await file.length();
      final fileSizeMB = (fileSize / (1024 * 1024)).toStringAsFixed(2);
      final fileSizeKB = (fileSize / 1024).toStringAsFixed(2);
      final sizeText = fileSize > 1024 * 1024 ? '$fileSizeMB MB' : '$fileSizeKB KB';

      // Show success message with details
      Get.snackbar(
        'Download Complete ✓',
        'Backup file saved successfully!\nLocation: $locationDescription\nSize: $sizeText',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 5),
        icon: const Icon(Icons.check_circle, color: Colors.white),
        mainButton: TextButton(
          onPressed: () {
            Get.closeCurrentSnackbar();
            _showDownloadSuccessDialog(file.path, fileName, locationDescription);
          },
          child: const Text(
            'View Details',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      );

      // Show dialog with file location after a short delay
      await Future.delayed(const Duration(milliseconds: 800));
      _showDownloadSuccessDialog(file.path, fileName, locationDescription);
    } catch (e) {
      // Detailed error message
      String errorMessage = 'An error occurred while downloading the backup file.';
      String errorDetails = e.toString();
      
      if (errorDetails.contains('Permission')) {
        errorMessage = 'Storage permission was denied or not available.';
        errorDetails = 'Please grant storage permission and try again.';
      } else if (errorDetails.contains('No such file') || errorDetails.contains('directory')) {
        errorMessage = 'Could not access the download directory.';
        errorDetails = 'Please check your device storage and try again.';
      } else if (errorDetails.contains('space') || errorDetails.contains('full')) {
        errorMessage = 'Not enough storage space available.';
        errorDetails = 'Please free up some space on your device and try again.';
      }

      Get.snackbar(
        'Download Failed ✗',
        '$errorMessage\n\n$errorDetails',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 5),
        icon: const Icon(Icons.error_outline, color: Colors.white),
        margin: const EdgeInsets.all(16),
        maxWidth: 400,
      );

      // Also show error dialog for better visibility
      Get.dialog(
        AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: 28),
              SizedBox(width: 12),
              Text("Download Failed"),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                errorMessage,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  errorDetails,
                  style: TextStyle(fontSize: 14, color: Colors.red.shade900),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'What you can try:',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              const Text(
                '• Check if you have enough storage space\n'
                '• Grant storage permission if prompted\n'
                '• Try using the "Share" option instead\n'
                '• Restart the app and try again',
                style: TextStyle(fontSize: 13),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text("OK"),
            ),
            ElevatedButton(
              onPressed: () {
                Get.back();
                // Retry download
                _exportData();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667EEA),
              ),
              child: const Text(
                "Try Again",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _shareFile(String jsonString, String fileName) async {
    try {
      // Save to temporary location first
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(jsonString);

      // Share the file
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Invoice Maker Backup File\n\nSave this file to keep your invoices safe. You can restore it later using the Import feature.',
        subject: 'Invoice Maker Backup',
      );

      Get.snackbar(
        'Backup Exported ✓',
        'Backup file is ready to share. Save it to a safe location (Google Drive, Email, etc.)',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
        icon: const Icon(Icons.check_circle, color: Colors.white),
      );
    } catch (shareError) {
      // Fallback: Show file location
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(jsonString);
      
      Get.snackbar(
        'Backup Exported ✓',
        'Backup saved to: ${file.path}\n\nPlease copy this file manually to a safe location.',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 6),
        icon: const Icon(Icons.check_circle, color: Colors.white),
      );
      
      _showBackupSavedDialog(file.path, fileName);
    }
  }


  Future<bool> _isAndroid13OrAbove() async {
    if (!Platform.isAndroid) return false;
    try {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      return androidInfo.version.sdkInt >= 33; // Android 13 is API level 33
    } catch (e) {
      // Default to assuming newer Android version for safety
      return true;
    }
  }

  void _showDownloadSuccessDialog(String filePath, String fileName, String locationDescription) async {
    // Get file size for display
    try {
      final file = File(filePath);
      final fileSize = await file.length();
      final fileSizeMB = (fileSize / (1024 * 1024)).toStringAsFixed(2);
      final fileSizeKB = (fileSize / 1024).toStringAsFixed(2);
      final sizeText = fileSize > 1024 * 1024 ? '$fileSizeMB MB' : '$fileSizeKB KB';
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 28),
              SizedBox(width: 12),
              Text("Download Complete"),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        Platform.isAndroid
                            ? "Your backup file has been downloaded to the Downloads folder."
                            : Platform.isIOS
                                ? "Your backup file has been saved. You can access it through the Files app."
                                : "Your backup file has been saved successfully!",
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.insert_drive_file, size: 16, color: Colors.grey),
                        const SizedBox(width: 8),
                        const Text(
                          "File Name:",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            sizeText,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    SelectableText(
                      fileName,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    const Row(
                      children: [
                        Icon(Icons.folder_outlined, size: 16, color: Colors.grey),
                        SizedBox(width: 8),
                        Text(
                          "Location:",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    SelectableText(
                      filePath,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
              if (Platform.isAndroid) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Open your file manager app and navigate to Downloads folder to find the file.",
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: filePath));
                Get.back();
                Get.snackbar(
                  'Path Copied ✓',
                  'File path copied to clipboard',
                  backgroundColor: Colors.blue,
                  colorText: Colors.white,
                  snackPosition: SnackPosition.BOTTOM,
                  duration: const Duration(seconds: 2),
                  icon: const Icon(Icons.check, color: Colors.white, size: 18),
                );
              },
              child: const Text("Copy Path"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667EEA),
              ),
              child: const Text(
                "Done",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      // If we can't get file size, still show the dialog without size info
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 28),
              SizedBox(width: 12),
              Text("Download Complete"),
            ],
          ),
          content: Text(
            Platform.isAndroid
                ? "Your backup file has been saved to:\n$locationDescription"
                : Platform.isIOS
                    ? "Your backup file has been saved. You can access it through the Files app."
                    : "Your backup file has been saved successfully!",
            style: const TextStyle(fontSize: 16),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667EEA),
              ),
              child: const Text(
                "OK",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _importData() async {
    setState(() => _isImporting = true);

    try {
      // Pick file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.single.path == null) {
        setState(() => _isImporting = false);
        return;
      }

      // Read file
      final file = File(result.files.single.path!);
      final jsonString = await file.readAsString();
      
      // Parse JSON safely
      dynamic decodedData = jsonDecode(jsonString);
      if (decodedData is! Map) {
        throw Exception('Invalid backup file format');
      }
      final data = Map<String, dynamic>.from(decodedData);

      // Show confirmation dialog
      final invoiceCount = data['invoices'] is List ? (data['invoices'] as List).length : 0;
      final clientCount = data['clients'] is List ? (data['clients'] as List).length : 0;
      
      final shouldImport = await Get.dialog<bool>(
        AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Import Data"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("This will import:"),
              const SizedBox(height: 8),
              Text("• $invoiceCount invoices"),
              Text("• $clientCount clients"),
              const SizedBox(height: 16),
              const Text(
                "Note: This will merge with your existing data. Duplicate invoices may be created.",
                style: TextStyle(fontSize: 12, color: Colors.orange),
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
                backgroundColor: const Color(0xFF667EEA),
              ),
              child: const Text(
                "Import",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );

      if (shouldImport != true) {
        setState(() => _isImporting = false);
        return;
      }

      // Import invoices
      if (data['invoices'] != null && data['invoices'] is List) {
        final invoices = data['invoices'] as List<dynamic>;
        int importedCount = 0;
        int errorCount = 0;
        
        for (var invoice in invoices) {
          try {
            // Safely convert to Map<String, dynamic>
            Map<String, dynamic> invoiceData;
            if (invoice is Map<String, dynamic>) {
              invoiceData = Map<String, dynamic>.from(invoice);
            } else if (invoice is Map) {
              invoiceData = Map<String, dynamic>.from(invoice.map((key, value) => 
                MapEntry(key.toString(), value)));
            } else {
              print('Skipping invalid invoice entry: $invoice');
              errorCount++;
              continue;
            }
            
            // Remove metadata fields to create new entries
            invoiceData.remove('id');
            invoiceData.remove('userId');
            invoiceData.remove('createdAt');
            invoiceData.remove('updatedAt');
            
            // Ensure required fields exist
            if (invoiceData['invoiceNumber'] == null) {
              invoiceData['invoiceNumber'] = 'IMP-${DateTime.now().millisecondsSinceEpoch}';
            }
            
            await _firebaseController.saveInvoice(invoiceData);
            importedCount++;
          } catch (e) {
            print('Error importing invoice: $e');
            errorCount++;
          }
        }
        
        Get.snackbar(
          'Invoices Imported',
          'Imported $importedCount invoices${errorCount > 0 ? " ($errorCount failed)" : ""}',
          backgroundColor: errorCount > 0 ? Colors.orange : Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
        );
      }

      // Import clients
      if (data['clients'] != null && data['clients'] is List) {
        final clients = data['clients'] as List<dynamic>;
        int importedCount = 0;
        int errorCount = 0;
        
        for (var client in clients) {
          try {
            // Safely convert to Map<String, dynamic>
            Map<String, dynamic> clientData;
            if (client is Map<String, dynamic>) {
              clientData = Map<String, dynamic>.from(client);
            } else if (client is Map) {
              clientData = Map<String, dynamic>.from(client.map((key, value) => 
                MapEntry(key.toString(), value)));
            } else {
              print('Skipping invalid client entry: $client');
              errorCount++;
              continue;
            }
            
            // Remove metadata fields
            clientData.remove('id');
            clientData.remove('userId');
            clientData.remove('createdAt');
            clientData.remove('updatedAt');
            
            await _firebaseController.saveClient(clientData);
            importedCount++;
          } catch (e) {
            print('Error importing client: $e');
            errorCount++;
          }
        }
        
        Get.snackbar(
          'Clients Imported',
          'Imported $importedCount clients${errorCount > 0 ? " ($errorCount failed)" : ""}',
          backgroundColor: errorCount > 0 ? Colors.orange : Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
        );
      }

      // Refresh data - invoices and clients are automatically loaded after save
      // But we can trigger a manual refresh by accessing the lists
      _firebaseController.invoices.refresh();
      _firebaseController.clients.refresh();

      Get.snackbar(
        'Import Successful ✓',
        'Your data has been imported successfully',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      Get.snackbar(
        'Import Failed',
        'Error importing data: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      setState(() => _isImporting = false);
    }
  }

  void _showBackupSavedDialog(String filePath, String fileName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 12),
            Text("Backup Saved"),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Your backup file has been saved successfully!",
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "File Location:",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    filePath,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "To share this file:",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              "1. Use a file manager app\n"
              "2. Navigate to the path above\n"
              "3. Copy the file to Google Drive, Email, or another safe location",
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: filePath));
              Get.back();
              Get.snackbar(
                'Path Copied',
                'File path copied to clipboard',
                backgroundColor: Colors.blue,
                colorText: Colors.white,
                snackPosition: SnackPosition.BOTTOM,
                duration: const Duration(seconds: 2),
              );
            },
            child: const Text("Copy Path"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF667EEA),
            ),
            child: const Text(
              "OK",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

