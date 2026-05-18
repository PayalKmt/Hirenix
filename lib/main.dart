import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hirenix/cubit/auth/auth_cubit.dart';
import 'package:hirenix/firebase_options.dart';
import 'package:hirenix/theme/custom_theme.dart';
import 'package:hirenix/view/auth/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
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
      child: BlocProvider(
        create: (_) => AuthCubit(),
        child: MaterialApp(
          title: 'Hirenix',
          debugShowCheckedModeBanner: false,
          theme: CustomTheme.lightTheme,
          home: const LoginScreen(),
        ),
      ),
    );
  }
}
