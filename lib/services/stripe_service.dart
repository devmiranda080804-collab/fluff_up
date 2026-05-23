import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'api_service.dart';

class StripeService {
  static Future<Map<String, dynamic>> processPayment({
    required double amount,
  }) async {
    try {
      // STEP 1: Call Laravel backend
      final response = await ApiService.createPaymentIntent(amount);

      if (response == null) {
        return {
          'success': false,
          'message': 'Could not connect to payment server.',
        };
      }

      final paymentData =
    await ApiService.createPaymentIntent(amount);

if (paymentData == null) {
  return {
    'success': false,
    'message': 'Could not connect to payment server.',
  };
}

final clientSecret = paymentData['client_secret'];
final paymentIntentId = paymentData['payment_intent_id'];

      // STEP 2: Initialize Stripe Payment Sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'FluffUp Pet Shop',
          style: ThemeMode.light,
          appearance: const PaymentSheetAppearance(
            colors: PaymentSheetAppearanceColors(
              primary: Color(0xFFF5A623),
            ),
          ),
          billingDetailsCollectionConfiguration:
              const BillingDetailsCollectionConfiguration(
            address: AddressCollectionMode.never,
          ),
        ),
      );

      // STEP 3: Show Payment Sheet
      await Stripe.instance.presentPaymentSheet();

      // SUCCESS
      return {
        'success': true,
        'client_secret': clientSecret,
        'payment_intent_id': paymentIntentId, // ✅ NOW CORRECT
      };

    } on StripeException catch (e) {
      if (e.error.code == FailureCode.Canceled) {
        return {
          'success': false,
          'message': 'Payment cancelled.',
        };
      }

      return {
        'success': false,
        'message': e.error.localizedMessage ?? 'Payment failed.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Something went wrong: $e',
      };
    }
  }
}