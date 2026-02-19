import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../../services/payment_service.dart';

class AppointmentBookingPage extends ConsumerStatefulWidget {
  const AppointmentBookingPage({super.key});

  @override
  ConsumerState<AppointmentBookingPage> createState() =>
      _AppointmentBookingPageState();
}

class _AppointmentBookingPageState
    extends ConsumerState<AppointmentBookingPage> {
  DateTime _selectedDateTime = DateTime.now().add(const Duration(hours: 2));
  bool _isLoading = false;
  String? _message;

  Future<void> _bookAndPay() async {
    setState(() {
      _isLoading = true;
      _message = null;
    });

    try {
      final authState = ref.read(authStateProvider).value;
      final firestore = FirebaseFirestore.instance;
      final paymentService = PaymentService();

      if (authState == null) {
        setState(() {
          _message = 'Not logged in';
        });
        return;
      }

      // For demo, we pick a fixed doctor ID and fee.
      const doctorId = 'doc_1';
      const hospitalId = 'hosp_1';
      const fee = 800; // INR

      final appointmentRef =
          await firestore.collection('appointments').add(<String, dynamic>{
        'patientId': authState.id,
        'doctorId': doctorId,
        'hospitalId': hospitalId,
        'scheduledAt': Timestamp.fromDate(_selectedDateTime),
        'status': 'booked',
        'mode': 'online_video',
        'paymentStatus': 'pending',
        'fee': fee,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await paymentService.payForAppointment(
        context: context,
        appointmentId: appointmentRef.id,
        amountInPaise: fee * 100,
      );

      setState(() {
        _message = 'Appointment booked and payment initiated.';
      });
    } catch (e) {
      setState(() {
        _message = 'Error: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Appointment'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select time (demo fixed doctor & fee):'),
            const SizedBox(height: 8),
            Text(_selectedDateTime.toString()),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _bookAndPay,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Confirm & Pay (Razorpay Test)'),
              ),
            ),
            const SizedBox(height: 12),
            if (_message != null)
              Text(
                _message!,
                style: const TextStyle(color: Colors.green),
              ),
          ],
        ),
      ),
    );
  }
}

