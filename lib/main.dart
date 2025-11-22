import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'cubits/favorite_cubit.dart';
import 'cubits/cart_cubit.dart';
import 'cubits/home_cubit.dart';
import 'api/product_repository.dart';
import 'l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'utils/language_manager.dart';
import 'models/product_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(ProductModelAdapter());

  final prefs = await SharedPreferences.getInstance();
  final seenOnBoarding = prefs.getBool('seenOnBoarding') ?? false;
  final langCode = prefs.getString('lang') ?? 'en';

  runApp(MyApp(seenOnBoarding: seenOnBoarding, langCode: langCode));
}

class MyApp extends StatefulWidget {
  final bool seenOnBoarding;
  final String langCode;

  const MyApp({super.key, required this.seenOnBoarding, required this.langCode});

  @override
  State<MyApp> createState() => _MyAppState();

  static _MyAppState? of(BuildContext context) {
    return context.findAncestorStateOfType<_MyAppState>();
  }
}

class _MyAppState extends State<MyApp> {
  late Locale _locale;
  bool _isDark = false;

  bool get isDark => _isDark;

  @override
  void initState() {
    _locale = Locale(widget.langCode);
    super.initState();
  }

  void changeLanguage(String langCode) async {
    setState(() {
      _locale = Locale(langCode);
    });
    await LanguageManager.setLanguage(langCode);
  }

  void toggleTheme() {
    setState(() {
      _isDark = !_isDark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => FavoriteCubit()),
        BlocProvider(create: (_) => CartCubit()),
        BlocProvider(
          create: (_) => HomeCubit(ProductRepository())..fetchProducts(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: _locale,
        supportedLocales: const [
          Locale('en'),
          Locale('ar'),
        ],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],

        // ===== Themes =====
        theme: ThemeData(
          brightness: Brightness.light,
          primaryColor: const Color(0xFF517371),
          scaffoldBackgroundColor: const Color(0xFFE8DCC8),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFE8DCC8),
            foregroundColor: Color(0xFF517371),
            elevation: 0,
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Color(0xFF517371),
          ),
          textTheme: const TextTheme(
            bodyMedium: TextStyle(color: Color(0xFF3B4A42)),
          ),
        ),
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          primaryColor: const Color(0xFF8AB9A9),
          scaffoldBackgroundColor: const Color(0xFF1C1C1C),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF1C1C1C),
            foregroundColor: Color(0xFF8AB9A9),
            elevation: 0,
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Color(0xFF8AB9A9),
          ),
          textTheme: const TextTheme(
            bodyMedium: TextStyle(color: Colors.white10),
          ),
        ),
        themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,

        home: widget.seenOnBoarding
            ? const SplashScreen()
            : const OnBoardingScreen(),
      ),
    );
  }
}
