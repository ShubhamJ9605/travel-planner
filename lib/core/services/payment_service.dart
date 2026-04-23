import 'package:uuid/uuid.dart';

/// Result from the Payment Service
class PaymentResult {
  const PaymentResult({
    required this.success,
    this.transactionId,
    this.errorMessage,
  });

  final bool success;
  final String? transactionId;
  final String? errorMessage;
}

/// Simulated Payment Gateway.
/// In a production environment, this would be replaced by the Stripe or Razorpay SDK.
class PaymentService {
  PaymentService._();

  /// Processes a payment and returns the result.
  static Future<PaymentResult> processPayment({
    required double amount,
    required String currency,
  }) async {
    // Simulate network latency & processing time
    await Future.delayed(const Duration(seconds: 2));

    // For demonstration, we'll simulate a 90% success rate.
    // Replace this logic with genuine SDK calls.
    final isSuccess = DateTime.now().millisecond % 10 != 0;

    if (isSuccess) {
      final transactionId = const Uuid().v4();
      return PaymentResult(success: true, transactionId: transactionId);
    } else {
      return const PaymentResult(
        success: false,
        errorMessage: 'Payment declined by simulator. Please try again.',
      );
    }
  }
}
