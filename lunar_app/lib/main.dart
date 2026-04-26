// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'shared/services/fcm_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor:           Colors.transparent,
    statusBarIconBrightness:  Brightness.dark,
    statusBarBrightness:      Brightness.light,
  ));

  await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform);
  await FcmService.instance.init();

  runApp(const ProviderScope(child: LunarJewellersApp()));
}

class LunarJewellersApp extends ConsumerWidget {
  const LunarJewellersApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title:                      'Lunar Jewellers',
      debugShowCheckedModeBanner: false,
      theme:                      AppTheme.light,
      routerConfig:               router,
    );
  }
}
