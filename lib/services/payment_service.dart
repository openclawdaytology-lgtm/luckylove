import 'dart:io';
import 'package:purchases_flutter/purchases_flutter.dart';

class PaymentService {
  static const String _apiKey = 'goog_your_api_key_here'; // RevenueCat API Key

  Future<void> init() async {
    await Purchases.setLogLevel(LogLevel.debug);
    
    PurchasesConfiguration configuration;
    if (Platform.isAndroid) {
      configuration = PurchasesConfiguration(_apiKey);
    } else {
      configuration = PurchasesConfiguration('appl_your_api_key_here');
    }
    await Purchases.configure(configuration);
  }

  Future<bool> isPremium() async {
    try {
      CustomerInfo customerInfo = await Purchases.getCustomerInfo();
      return customerInfo.entitlements.all['premium']?.isActive ?? false;
    } catch (e) {
      return false;
    }
  }

  Future<void> purchasePremium() async {
    try {
      Offerings offerings = await Purchases.getOfferings();
      if (offerings.current != null && offerings.current!.availablePackages.isNotEmpty) {
        await Purchases.purchasePackage(offerings.current!.availablePackages.first);
      }
    } catch (e) {
      // Handle error
    }
  }
}
