import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class PaymentService {
  Razorpay? _razorpay;

  Future<void> payForAppointment({
    required BuildContext context,
    required String appointmentId,
    required int amountInPaise,
  }) async {
    _razorpay ??= Razorpay()
      ..on(Razorpay.EVENT_PAYMENT_SUCCESS, (response) {
        _onPaymentSuccess(appointmentId, response);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment successful')),
        );
      })
      ..on(Razorpay.EVENT_PAYMENT_ERROR, (response) {
        _onPaymentError(appointmentId, response);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment failed')),
        );
      })
      ..on(Razorpay.EVENT_EXTERNAL_WALLET, (_) {});

    final options = {
      'key': 'rzp_test_yourkeyhere', // TODO: replace with your test key
      'amount': amountInPaise,
      'name': 'HealthTech',
      'description': 'Appointment Payment',
      'prefill': {
        'contact': '',
        'email': '',
      },
      'timeout': 120,
    };

    _razorpay!.open(options);
  }

  Future<void> _onPaymentSuccess(String appointmentId, PaymentSuccessResponse _) async {
    await FirebaseFirestore.instance
        .collection('appointments')
        .doc(appointmentId)
        .update({
      'paymentStatus': 'paid',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _onPaymentError(String appointmentId, PaymentFailureResponse _) async {
    await FirebaseFirestore.instance
        .collection('appointments')
        .doc(appointmentId)
        .update({
      'paymentStatus': 'failed',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  void dispose() {
    _razorpay?.clear();
  }
}

