import 'dart:developer';

import 'package:get/get.dart';
import 'package:motherly/core/utils/app_consts.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

class SubscriptionService extends GetxController {
  RxBool isPro = false.obs;
  Rxn<EntitlementInfo?> subscription = Rxn<EntitlementInfo?>();

  void checkUserSubscription() async {
    Purchases.addCustomerInfoUpdateListener((customerInfo) async {
      final entitlement = customerInfo.entitlements.all[AppConst.entitlementId];
      isPro.value = entitlement?.isActive ?? false;
      subscription.value = entitlement;
    });
  }

  void getSubscriptionDetails() async {}

  void showPaywall() async {
    final result = await RevenueCatUI.presentPaywallIfNeeded(
      AppConst.entitlementId,
      displayCloseButton: true,
    );
    if (result == PaywallResult.purchased || result == PaywallResult.restored) {
      isPro.value = true;
    }
    log('Paywall Results: $result');
  }

  @override
  void onInit() {
    super.onInit();
    checkUserSubscription();
  }
}
