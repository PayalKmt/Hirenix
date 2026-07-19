import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/cubit/analysis/analysis_cubit.dart';
import 'package:hirenix/cubit/auth/auth_cubit.dart';
import 'package:hirenix/cubit/jobs/jobs_cubit.dart';
import 'package:hirenix/cubit/upload/upload_cubit.dart';
import 'package:hirenix/theme/custom_theme.dart';
import 'package:hirenix/view/auth/login_screen.dart';
import 'package:hirenix/view/auth/signup_screen.dart';
import 'package:hirenix/view/onBoarding/on_boarding_screen.dart';
import 'package:hirenix/view/onBoarding/splash_screen.dart';
import 'package:hirenix/view/widget/custom_bottom_bar.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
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
      designSize: const Size(360, 960),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider<AuthCubit>(create: (_) => AuthCubit()),
            BlocProvider<AnalysisCubit>(create: (_) => AnalysisCubit()),
            BlocProvider<UploadCubit>(create: (_) => UploadCubit()),
            BlocProvider<JobsCubit>(create: (_) => JobsCubit()),
          ],
          child: MaterialApp(
            title: 'Hirenix',
            debugShowCheckedModeBanner: false,
            theme: CustomTheme.light,
            darkTheme: CustomTheme.dark,
            themeMode: ThemeMode.system,
            initialRoute: '/splash',
            routes: {
              '/splash': (context) => const SplashScreen(),
              '/onboarding': (context) => const OnBoardingScreen(),
              '/login': (context) => const LoginScreen(),
              '/signup': (context) => const SignUpScreen(),
              '/bottom_bar': (context) => const CustomBottomBar(),
            },
          ),
        );
      },
    );
  }
}
