
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_app/core/network/dio_client.dart';

class OfficeLocationSettingsScreen extends StatefulWidget {
  const OfficeLocationSettingsScreen({super.key});

  @override
  State<OfficeLocationSettingsScreen> createState() =>
      _OfficeLocationSettingsScreenState();
}

class _OfficeLocationSettingsScreenState
    extends State<OfficeLocationSettingsScreen> {
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();
  final radiusController = TextEditingController();

  bool isLoading = true;
  bool isSaving = false;

  static const primary = Color(0xFF3457D5);
  static const dark = Color(0xFF172554);

  @override
  void initState() {
    super.initState();
    loadOfficeLocation();
  }

  @override
  void dispose() {
    latitudeController.dispose();
    longitudeController.dispose();
    radiusController.dispose();
    super.dispose();
  }

  Future<void> loadOfficeLocation() async {
    setState(() => isLoading = true);

    try {
      final response = await DioClient.dio.get(
        '/attendance/office/location',
      );

      final data = response.data['data'];

      latitudeController.text = data['latitude'].toString();
      longitudeController.text = data['longitude'].toString();
      radiusController.text = data['radius'].toString();
    } catch (e) {
      if (mounted) {
        showMessage('Unable to load office location', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> saveOfficeLocation() async {
    final latitude = double.tryParse(latitudeController.text.trim());
    final longitude = double.tryParse(longitudeController.text.trim());
    final radius = double.tryParse(radiusController.text.trim());

    if (latitude == null ||
        longitude == null ||
        radius == null ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180 ||
        radius <= 0 ||
        radius > 10000) {
      showMessage('Please enter valid location details', isError: true);
      return;
    }

    setState(() => isSaving = true);

    try {
      final response = await DioClient.dio.put(
        '/attendance/office/location',
        data: {
          'latitude': latitude,
          'longitude': longitude,
          'radius': radius,
        },
      );

      if (response.data['success'] == true) {
        if (!mounted) return;

        showMessage('Office location updated successfully');
        Navigator.pop(context, true);
      } else {
        throw Exception(
          response.data['message'] ?? 'Update failed',
        );
      }
    } on DioException catch (e) {
      if (!mounted) return;

      showMessage(
        e.response?.data?['message']?.toString() ??
            'Unable to update office location',
        isError: true,
      );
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

  Widget locationField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: dark,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: primary),
            filled: true,
            fillColor: const Color(0xFFF5F7FC),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FC),
      appBar: AppBar(
        title: const Text(
          'Office Location',
          style: TextStyle(
            color: dark,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: dark,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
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
                            Icons.location_on_rounded,
                            color: primary,
                            size: 25,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Office Coordinates',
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
                        'Configure the official workplace location used for attendance verification.',
                        style: TextStyle(
                          color: Color(0xFF8993A8),
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      locationField(
                        label: 'Office Latitude',
                        hint: 'Enter latitude',
                        controller: latitudeController,
                        icon: Icons.explore_outlined,
                      ),
                      const SizedBox(height: 18),
                      locationField(
                        label: 'Office Longitude',
                        hint: 'Enter longitude',
                        controller: longitudeController,
                        icon: Icons.public_rounded,
                      ),
                      const SizedBox(height: 18),
                      locationField(
                        label: 'Allowed Radius (Meters)',
                        hint: '200',
                        controller: radiusController,
                        icon: Icons.radar_rounded,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: isSaving
                              ? null
                              : saveOfficeLocation,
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
                          'Employees can check in or check out only within the configured radius from this office location. Changes are saved on the backend.',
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
