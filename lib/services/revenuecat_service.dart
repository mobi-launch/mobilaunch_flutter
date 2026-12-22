import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

import '../config/app_config.dart';

/// Makes the calls to RevenueCat. Screens use `revenueCatProvider` instead.
class RevenueCatService {
  final _proChanges = StreamController<bool>.broadcast();

  /// Whether the person has paid, each time that changes.
  Stream<bool> get proChanges => _proChanges.stream;

  /// Returns false if `.env` has no key for this platform.
  Future<bool> start() async {
    final key = switch (defaultTargetPlatform) {
      TargetPlatform.iOS => dotenv.maybeGet('REVENUECAT_API_KEY_IOS'),
      TargetPlatform.android => dotenv.maybeGet('REVENUECAT_API_KEY_ANDROID'),
      _ => null,
    };
    if (key == null || key.isEmpty) return false;

    await Purchases.configure(PurchasesConfiguration(key));
    Purchases.addCustomerInfoUpdateListener(
      (info) => _proChanges.add(_hasPro(info)),
    );
    return true;
  }

  Future<bool> isPro() async => _hasPro(await Purchases.getCustomerInfo());

  Future<Offering?> currentOffering() async =>
      (await Purchases.getOfferings()).current;

  Future<bool> purchase(Package package) async {
    final result = await Purchases.purchase(PurchaseParams.package(package));
    return _hasPro(result.customerInfo);
  }

  Future<bool> restore() async => _hasPro(await Purchases.restorePurchases());

  /// Opens the paywall you designed in RevenueCat.
  Future<void> showPaywall() => RevenueCatUI.presentPaywallIfNeeded(
    AppConfig.entitlementId,
    displayCloseButton: true,
  );

  /// Connects purchases to an account, so they follow it to a new phone.
  Future<void> logIn(String uid) => Purchases.logIn(uid);

  Future<void> logOut() async {
    // RevenueCat throws an error if nobody is logged in.
    if (!await Purchases.isAnonymous) await Purchases.logOut();
  }

  bool _hasPro(CustomerInfo info) =>
      info.entitlements.active.containsKey(AppConfig.entitlementId);
}
