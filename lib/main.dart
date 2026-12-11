import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_provider.dart';

void main() {
  runApp(const SmartStepStaffApp());
}

class SmartStepStaffApp extends StatefulWidget {
  const SmartStepStaffApp({super.key});

  @override
  State<SmartStepStaffApp> createState() => _SmartStepStaffAppState();
}

class _SmartStepStaffAppState extends State<SmartStepStaffApp> {
  late final AuthProvider _authProvider;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authProvider = AuthProvider();
    _router = buildRouter(_authProvider);
    _authProvider.bootstrap();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _authProvider,
      child: Builder(
        builder: (context) {
          // لو حالة الجلسة لسه مش معروفة، اعرض شاشة تحميل بسيطة لحد ما bootstrap() يخلص.
          final status = context.watch<AuthProvider>().status;
          if (status == AuthStatus.unknown) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(),
              locale: const Locale('ar'),
              home: const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              ),
            );
          }

          return MaterialApp.router(
            title: 'SmartStep للموظفين',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) => Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            ),
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
