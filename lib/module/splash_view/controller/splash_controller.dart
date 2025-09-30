import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../portfolio_view/controller/coin_list_controller.dart';
import '../../portfolio_view/view/portfolio_screen.dart';

class SplashController extends GetxController with GetSingleTickerProviderStateMixin{
   late AnimationController animationController;
   late Animation<double> fade;

  @override
  void onInit() {
    super.onInit();
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    fade = CurvedAnimation(parent: animationController, curve: Curves.easeIn);
    animationController.forward();

    final coinCtl = Get.put(CoinListController());
    unawaited(coinCtl.fetchAndCacheCoins());

    Timer(const Duration(seconds: 2), () {
      Get.off(() => const PortfolioScreen());
    });
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }
}