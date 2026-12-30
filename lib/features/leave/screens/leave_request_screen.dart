
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:dio/dio.dart';

import '../provider/leave_provider.dart';
import '../../attendance/providers/connectivity_provider.dart';

const Color _primary = Color(0xFF3157D5);
const Color _background = Color(0xFFF5F7FC);
const Color _dark = Color(0xFF17233C);
const Color _muted = Color(0xFF7B8498);

class LeaveRequestScreen extends ConsumerStatefulWidget {
  const LeaveRequestScreen({super.key});

  @override
  ConsumerState<LeaveRequestScreen> createState() =>
      _LeaveRequestScreenState();
}

class _LeaveRequestScreenState
    extends ConsumerState<LeaveRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();

  String _leaveType = 'CASUAL';
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(bool isStart) async {
    final today = DateUtils.dateOnly(DateTime.now());

    final selected = await showDatePicker(
      context: context,
      initialDate: isStart
          ? (_startDate ?? today)
          : (_endDate ?? _startDate ?? today),
      firstDate: isStart ? today : (_startDate ?? today),
      lastDate: DateTime(today.year + 2),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: _dark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected == null) return;

    setState(() {
      if (isStart) {
        _startDate = selected;

        if (_endDate != null && _endDate!.isBefore(selected)) {
          _endDate = null;
        }
      } else {
        _endDate = selected;
      }
    });
  }

  void _showMessage(String message, {bool success = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: success
              ? const Color(0xFF16865D)
              : const Color(0xFFCF4148),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          content: Row(
            children: [
              Icon(
                success
                    ? Icons.check_circle_outline
                    : Icons.error_outline,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 4),
        ),
      );
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    if (_startDate == null || _endDate == null) {
      _showMessage('Please select start and end dates');
      return;
    }

    if (_endDate!.isBefore(_startDate!)) {
      _showMessage('End date cannot be before start date');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final isConnected = await ref.read(connectivityProvider.future);

      if (!isConnected) {
        throw Exception(
          'Internet connection required to submit leave request.',
        );
      }

      final balance = await ref.read(leaveBalanceProvider.future);

      final availableDays =
          _leaveType == 'CASUAL' ? balance.casual : balance.sick;

      final numberOfDays =
          _endDate!.difference(_startDate!).inDays + 1;

      if (numberOfDays > availableDays) {
        throw Exception(
          'Insufficient leave balance. Available: $availableDays days',
        );
      }

      final requests = await ref.read(leaveRequestsProvider.future);

      for (final request in requests) {
        final status = request.status.toUpperCase();

        if (status != 'PENDING' && status != 'APPROVED') {
          continue;
        }

        final existingStart = DateTime.parse(request.startDate);
        final existingEnd = DateTime.parse(request.endDate);

        final isOverlapping =
            !_endDate!.isBefore(existingStart) &&
            !_startDate!.isAfter(existingEnd);

        if (isOverlapping) {
          throw Exception(
            'Selected dates overlap with an existing leave request',
          );
        }
      }

      await ref.read(leaveServiceProvider).submitLeaveRequest(
        leaveType: _leaveType,
        startDate: DateFormat('yyyy-MM-dd').format(_startDate!),
        endDate: DateFormat('yyyy-MM-dd').format(_endDate!),
        reason: _reasonController.text.trim(),
      );

      ref.invalidate(leaveBalanceProvider);
      ref.invalidate(leaveRequestsProvider);

      if (!mounted) return;

      _showMessage(
        'Leave request submitted successfully',
        success: true,
      );

      Navigator.pop(context);
    } on DioException catch (e) {
      final data = e.response?.data;

      final message = data is Map && data['message'] != null
          ? data['message'].toString()
          : 'Internet connection unavailable. Please try again.';

      _showMessage(message);
    } catch (e) {
      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final balanceState = ref.watch(leaveBalanceProvider);
    final numberOfDays = _startDate != null && _endDate != null
        ? _endDate!.difference(_startDate!).inDays + 1
        : 0;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        title: const Text(
          'Leave Request',
          style: TextStyle(
            color: _dark,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Take a break when you need it.',
                style: TextStyle(
                  color: _dark,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Fill in the details to submit your leave request.',
                style: TextStyle(color: _muted, fontSize: 13),
              ),

              const SizedBox(height: 23),

              _sectionTitle('Available Leave Balance'),
              const SizedBox(height: 12),

              balanceState.when(
                loading: () => const _BalanceLoading(),
                error: (e, st) => _BalanceError(
                  onRetry: () => ref.invalidate(leaveBalanceProvider),
                ),
                data: (balance) => Row(
                  children: [
                    Expanded(
                      child: _BalanceCard(
                        title: 'Casual Leave',
                        days: balance.casual,
                        icon: Icons.beach_access_rounded,
                        color: const Color(0xFF536DFE),
                        background: const Color(0xFFEEF1FF),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _BalanceCard(
                        title: 'Sick Leave',
                        days: balance.sick,
                        icon: Icons.medical_services_rounded,
                        color: const Color(0xFF12A886),
                        background: const Color(0xFFE9F8F3),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              _sectionTitle('Select Leave Type'),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _LeaveTypeCard(
                      title: 'Casual Leave',
                      subtitle: 'Personal reasons',
                      icon: Icons.beach_access_rounded,
                      selected: _leaveType == 'CASUAL',
                      onTap: () => setState(() {
                        _leaveType = 'CASUAL';
                      }),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _LeaveTypeCard(
                      title: 'Sick Leave',
                      subtitle: 'Health reasons',
                      icon: Icons.medical_services_rounded,
                      selected: _leaveType == 'SICK',
                      onTap: () => setState(() {
                        _leaveType = 'SICK';
                      }),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              _sectionTitle('Select Leave Dates'),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _DateCard(
                      title: 'START DATE',
                      date: _startDate,
                      onTap: () => _selectDate(true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DateCard(
                      title: 'END DATE',
                      date: _endDate,
                      onTap: () => _selectDate(false),
                    ),
                  ),
                ],
              ),

              if (numberOfDays > 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF1FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_rounded,
                        color: _primary,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Total leave duration',
                          style: TextStyle(
                            color: _dark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '$numberOfDays ${numberOfDays == 1 ? 'Day' : 'Days'}',
                        style: const TextStyle(
                          color: _primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 25),

              _sectionTitle('Reason for Leave'),
              const SizedBox(height: 12),

              TextFormField(
                controller: _reasonController,
                maxLines: 4,
                minLines: 4,
                maxLength: 300,
                style: const TextStyle(
                  color: _dark,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: 'Explain why you need leave...',
                  hintStyle: const TextStyle(
                    color: _muted,
                    fontSize: 13,
                  ),
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(bottom: 75),
                    child: Icon(
                      Icons.edit_note_rounded,
                      color: _primary,
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  counterStyle: const TextStyle(color: _muted),
                  contentPadding: const EdgeInsets.all(16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: Color(0xFFE5E9F2),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: Color(0xFFE5E9F2),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: _primary,
                      width: 1.5,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Colors.red),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 10) {
                    return 'Reason must contain at least 10 characters';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 23),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    disabledBackgroundColor: _primary.withOpacity(0.65),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: _isSubmitting
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: 21,
                              width: 21,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Submitting...',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.send_rounded, size: 19),
                            SizedBox(width: 10),
                            Text(
                              'Submit Leave Request',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: _dark,
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final String title;
  final int days;
  final IconData icon;
  final Color color;
  final Color background;

  const _BalanceCard({
    required this.title,
    required this.days,
    required this.icon,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE9ECF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(height: 13),
          Text(
            '$days Days',
            style: const TextStyle(
              color: _dark,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: _muted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaveTypeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _LeaveTypeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEEF1FF) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? _primary : const Color(0xFFE5E9F2),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: selected ? _primary : _muted,
                  size: 23,
                ),
                const Spacer(),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: selected ? _primary : _muted,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 13),
            Text(
              title,
              style: const TextStyle(
                color: _dark,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: _muted,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateCard extends StatelessWidget {
  final String title;
  final DateTime? date;
  final VoidCallback onTap;

  const _DateCard({
    required this.title,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E9F2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.calendar_month_rounded,
              color: _primary,
              size: 23,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: _muted,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              date == null
                  ? 'Select date'
                  : DateFormat('dd MMM yyyy').format(date!),
              style: const TextStyle(
                color: _dark,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceLoading extends StatelessWidget {
  const _BalanceLoading();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: const Center(
        child: CircularProgressIndicator(
          color: _primary,
          strokeWidth: 3,
        ),
      ),
    );
  }
}

class _BalanceError extends StatelessWidget {
  final VoidCallback onRetry;

  const _BalanceError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Unable to load leave balance',
              style: TextStyle(color: _dark),
            ),
          ),
          IconButton(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, color: _primary),
          ),
        ],
      ),
    );
  }
}
