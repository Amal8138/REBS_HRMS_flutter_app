import 'package:flutter/material.dart';
import 'package:flutter_app/core/network/dio_client.dart';

class ApiSettingsScreen extends StatefulWidget {
  const ApiSettingsScreen({super.key});

  @override
  State<ApiSettingsScreen> createState() => _ApiSettingsScreenState();
}

class _ApiSettingsScreenState extends State<ApiSettingsScreen> {
  late final TextEditingController urlController;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    urlController = TextEditingController(
      text: DioClient.currentBaseUrl,
    );
  }

  @override
  void dispose() {
    urlController.dispose();
    super.dispose();
  }

  Future<void> saveUrl() async {
    final url = urlController.text.trim();

    if (url.isEmpty) {
      showMessage('Please enter a URL', isError: true);
      return;
    }

    setState(() => isSaving = true);

    try {
      await DioClient.updateBaseUrl(url);

      if (!mounted) return;

      showMessage('API Base URL updated successfully');

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  void showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? Colors.red : const Color(0xFF15803D),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const dark = Color(0xFF172554);
    const primary = Color(0xFF3457D5);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FC),
      appBar: AppBar(
        title: const Text(
          'API Configuration',
          style: TextStyle(
            color: dark,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: dark,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFFE8ECF5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.cloud_outlined,
                      color: primary,
                      size: 25,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Backend Server URL',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Change the backend URL used by the application.',
                  style: TextStyle(
                    color: Color(0xFF8993A8),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Current / New Base URL',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: urlController,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    hintText: 'https://your-backend-url',
                    prefixIcon: const Icon(
                      Icons.link_rounded,
                      color: primary,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF5F7FC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : saveUrl,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isSaving
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text(
                            'Save Changes',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  color: primary,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'The updated URL will be saved on this device and used for future API requests, even after restarting the app.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: dark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}