import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/utils/routers/routers.dart';
import 'package:whatsapp/core/utils/routers/routes_name.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

String? globalToken;

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();

  // Static method to change locale from anywhere in the app
  static void setLocale(BuildContext context, Locale newLocale) {
    final state = context.findAncestorStateOfType<_MyAppState>();
    state?.setLocale(newLocale);
  }
}

class _MyAppState extends State<MyApp> {
  Locale _locale = const Locale('en'); // Default English
  bool _localizationsReady = false;

  void setLocale(Locale locale) {
    debugPrint('Changing locale to: $locale');
    setState(() {
      _locale = locale;
    });
  }

  @override
  void initState() {
    super.initState();
    // Mark localizations as ready after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _localizationsReady = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(1440, 1024),
      builder: (_, __) {
        return MaterialApp(
          // Use a fallback title until localizations are ready
          title:
              _localizationsReady
                  ? AppLocalizations.of(context)?.universityHallSystem ??
                      'University Hall System'
                  : 'University Hall System',
          theme: ThemeData(
            primarySwatch: Colors.blue,
            useMaterial3: true,
            fontFamily: _locale.languageCode == 'ar' ? 'Cairo' : 'Poppins',
          ),
          locale: _locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          initialRoute: _getInitialRoute(),
          onGenerateRoute: Routers.generateRoute,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }

  String _getInitialRoute() {
    return Routes.mainLayoutFacultyAdmin;
    // if (globalToken == null || globalToken!.isEmpty) {
    //   return Routes.login;
    // }
    // final role = GetStoragePrefs.getRole();
    // log('role is = $role');

    // if (role == 'UniversityAdmin') {
    //   return Routes.mainLayoutUniversityAdmin;
    // } else {
    //   return Routes.mainLayoutFacultyAdmin;
    // }
  }
}
