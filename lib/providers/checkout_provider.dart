
import 'package:flutter/material.dart';

class CheckoutProvider extends ChangeNotifier {
  String paymentMethod = 'bKash';

  bool isPaymentSuccessful = false;

  void selectPaymentMethod(String method) {
    paymentMethod = method;

    notifyListeners();
  }

  bool verifyOTP(String otp) {
    if (otp == '123456') {
      isPaymentSuccessful = true;
    } else {
      isPaymentSuccessful = false;
    }

    notifyListeners();

    return isPaymentSuccessful;
  }

  void reset() {
    isPaymentSuccessful = false;

    notifyListeners();
  }
}
