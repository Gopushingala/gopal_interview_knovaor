import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gopal_interview_knovator/module/splash_view/controller/splash_controller.dart';

import '../../../utils/color.dart';
import '../../../utils/strings.dart';

class SplashScreen extends GetWidget<SplashController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: FadeTransition(
          opacity: controller.fade,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Hero(
                tag: AppStrings.splashTag,
                child: Icon(
                  Icons.currency_bitcoin,
                  size: 96,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.appName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
