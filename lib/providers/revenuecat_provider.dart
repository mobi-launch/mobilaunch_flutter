import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../services/revenuecat_service.dart';
import 'auth_provider.dart';

final revenueCatServiceProvider = Provider((ref) => RevenueCatService());

/// Whether the person has paid, and what they can buy.
final revenueCatProvider =
    NotifierProvider<RevenueCatNotifier, RevenueCatState>(
      RevenueCatNotifier.new,
    );

class RevenueCatState {
  const RevenueCatState({
    this.isConnected = false,
    this.isProUser = false,
    this.currentOffering,
    this.isLoading = false,
  });

  /// False until `.env` has a RevenueCat key.
  final bool isConnected;
  final bool isProUser;
  final Offering? currentOffering;
  final bool isLoading;

  RevenueCatState copyWith({
    bool? isConnected,
    bool? isProUser,
    Offering? currentOffering,
    bool? isLoading,
  }) {
    return RevenueCatState(
      isConnected: isConnected ?? this.isConnected,
      isProUser: isProUser ?? this.isProUser,
      currentOffering: currentOffering ?? this.currentOffering,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class RevenueCatNotifier extends Notifier<RevenueCatState> {
  RevenueCatService get _service => ref.read(revenueCatServiceProvider);

  /// Done when we know if the person has paid.
  late Future<void> ready;

  @override
  RevenueCatState build() {
    final changes = _service.proChanges.listen(_setPro);
    ref.onDispose(changes.cancel);
    ready = _start();
    return const RevenueCatState(isLoading: true);
  }

  Future<void> _start() async {
    try {
      if (!await _service.start()) return;
      state = state.copyWith(isConnected: true);

      // Follow the account, one change at a time, so the last one always wins.
      final changes = ref
          .read(authServiceProvider)
          .userChanges
          .map((user) => user?.uid)
          .distinct()
          .asyncMap(_connectAccount)
          .asBroadcastStream();
      final firstChange = changes.first;
      ref.onDispose(changes.listen(null).cancel);
      await firstChange;

      state = state.copyWith(currentOffering: await _service.currentOffering());
    } catch (error) {
      debugPrint('RevenueCat could not start: $error');
    } finally {
      if (ref.mounted) state = state.copyWith(isLoading: false);
    }
  }

  Future<void> _connectAccount(String? uid) async {
    try {
      await (uid == null ? _service.logOut() : _service.logIn(uid));
      _setPro(await _service.isPro());
    } catch (error) {
      debugPrint('RevenueCat could not change account: $error');
    }
  }

  void _setPro(bool isPro) => state = state.copyWith(isProUser: isPro);

  /// Returns false if the person closed the payment sheet. Throws a
  /// [PlatformException] if the purchase failed.
  Future<bool> purchasePackage(Package package) async {
    try {
      _setPro(await _service.purchase(package));
      return state.isProUser;
    } on PlatformException catch (error) {
      final code = PurchasesErrorHelper.getErrorCode(error);
      if (code == PurchasesErrorCode.purchaseCancelledError) return false;
      rethrow;
    }
  }

  Future<void> restorePurchases() async {
    await _checkConnected();
    _setPro(await _service.restore());
  }

  /// Opens the paywall you designed in RevenueCat, unless they have paid.
  Future<void> showPaywall() async {
    await _checkConnected();
    await _service.showPaywall();
    _setPro(await _service.isPro());
  }

  Future<void> _checkConnected() async {
    await ready;
    if (!state.isConnected) throw const RevenueCatMissing();
  }
}

/// Thrown when `.env` has no RevenueCat key.
class RevenueCatMissing implements Exception {
  const RevenueCatMissing();
}
