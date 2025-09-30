import 'package:get/get.dart';
import 'package:gopal_interview_knovator/module/portfolio_view/controller/portfolio_controller.dart';

class PortfolioBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut<PortfolioController>(() => PortfolioController());
  }
}