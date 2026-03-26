import '../core/env_config.dart';
import 'supabase_service.dart';

/// Razorpay payment integration for prepaid wallet recharge.
class PaymentService {
  /// Create a recharge order on the backend and return the Razorpay order payload.
  static Future<Map<String, dynamic>> createRechargeIntent({
    required String shopId,
    required String packCode,
  }) async {
    // Call Supabase Edge Function to create order
    final response = await SupabaseService.client.functions.invoke(
      'create-recharge-intent',
      body: {
        'shop_id': shopId,
        'pack_code': packCode,
      },
    );

    if (response.status != 200) {
      throw PaymentServiceException('Failed to create recharge intent');
    }

    return response.data as Map<String, dynamic>;
  }

  /// Get Razorpay checkout options for the Flutter SDK
  static Map<String, dynamic> getCheckoutOptions({
    required String orderId,
    required int amountPaise,
    required String packName,
    required String shopName,
    required String ownerPhone,
  }) {
    return {
      'key': EnvConfig.razorpayKeyId,
      'amount': amountPaise,
      'currency': 'INR',
      'name': 'Vyapar Pilot AI',
      'description': '$packName for $shopName',
      'order_id': orderId,
      'prefill': {
        'contact': ownerPhone,
      },
      'theme': {
        'color': '#0066FF',
      },
      'method': {
        'upi': true,
        'card': true,
        'netbanking': true,
        'wallet': true,
      },
    };
  }

  /// Verify payment on the backend (called after Razorpay success callback)
  static Future<Map<String, dynamic>> verifyPayment({
    required String paymentId,
    required String orderId,
    required String signature,
  }) async {
    final response = await SupabaseService.client.functions.invoke(
      'verify-payment',
      body: {
        'razorpay_payment_id': paymentId,
        'razorpay_order_id': orderId,
        'razorpay_signature': signature,
      },
    );

    if (response.status != 200) {
      throw PaymentServiceException('Payment verification failed');
    }

    return response.data as Map<String, dynamic>;
  }

  /// Pack definitions matching PRD pricing
  static const packs = {
    'starter': {'name': 'Starter Pack', 'price': 999, 'credits': 1000},
    'growth': {'name': 'Growth Pack', 'price': 1999, 'credits': 2200},
    'boss': {'name': 'Boss Pack', 'price': 4999, 'credits': 5800},
  };
}

class PaymentServiceException implements Exception {
  final String message;
  PaymentServiceException(this.message);

  @override
  String toString() => 'PaymentServiceException: $message';
}
