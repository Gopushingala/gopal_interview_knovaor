import 'package:get/get.dart';
import 'package:gopal_interview_knovator/module/portfolio_view/binding/portfolio_binding.dart';
import 'package:gopal_interview_knovator/module/portfolio_view/view/portfolio_screen.dart';
import 'package:gopal_interview_knovator/module/splash_view/binding/splash_binding.dart';
import 'package:gopal_interview_knovator/module/splash_view/view/splash_screen.dart';

class Routes {
  static const splashScreen = "/splashScreen";
  static const portfolioScreen = "/portfolioScreen";
}

class Pages {
  static final initialRoute = Routes.splashScreen;

  static final pages = [
    GetPage(name: Routes.splashScreen, page: () => SplashScreen(),binding: SplashBinding(),),
    GetPage(name: Routes.portfolioScreen, page: () => PortfolioScreen(),binding: PortfolioBinding(),),
  ];
}