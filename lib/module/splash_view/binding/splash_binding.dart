import 'package:get/get.dart';
import 'package:gopal_interview_knovator/module/splash_view/controller/splash_controller.dart';

class SplashBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut<SplashController>(() => SplashController());
  }
}