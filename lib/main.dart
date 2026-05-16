import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/theme/custom_theme.dart';
import 'package:hirenix/view/auth/login_screen.dart';
import 'package:hirenix/view/onBoarding/on_boarding_screen.dart';
import 'package:hirenix/view/onBoarding/splash_screen.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: Size(360, 960),
      minTextAdapt: true,
      splitScreenMode: true,
      child: MaterialApp(
        title: 'Hirenix',
        debugShowCheckedModeBanner: false,
        theme: CustomTheme.lightTheme,
        home: LoginScreen(),
        // initialRoute: '/',
        // routes: {
        //   '/': (context) => const SplashScreen(),
        //   '/onboarding': (context) => const OnBoardingScreen(),
        //   '/login': (context) => const LoginScreen(),
        // },
      ),
    );
  }
}
