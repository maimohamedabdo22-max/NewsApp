import 'package:newsapp/core/app_imports.dart';
import 'package:newsapp/core/services/app_preferences.dart';
import 'package:newsapp/core/routes/app_routes.dart';
import 'package:newsapp/features/onboarding/screens/splash_screen.dart';
import 'package:newsapp/navigation/nav_bar.dart';
import 'package:newsapp/features/auth/screens/login_screen.dart';
import 'package:newsapp/features/auth/screens/signup_screen.dart';
import 'package:newsapp/features/auth/screens/email_verification_screen.dart';
import 'package:newsapp/features/profile/screens/settings_screen.dart';
import 'package:newsapp/features/profile/screens/account_details_screen.dart';
import 'package:newsapp/features/profile/screens/profile_screen.dart';
import 'package:newsapp/features/news/screens/favorites_screen.dart';
import 'package:newsapp/features/news/data/models/article_model.dart';
import 'package:newsapp/features/news/screens/article_details_screen.dart';
import 'package:newsapp/features/news/screens/search_results_screen.dart';
import 'package:newsapp/features/onboarding/screens/onboarding_screen.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppPreferences.instance.language,
      builder: (context, language, _) => ValueListenableBuilder<double>(
        valueListenable: AppPreferences.instance.textScale,
        builder: (context, textScale, _) => MaterialApp(
          locale: Locale(language),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              surface: AppColors.background,
            ),
            scaffoldBackgroundColor: AppColors.background,
            appBarTheme: const AppBarTheme(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              scrolledUnderElevation: 0,
              elevation: 0,
            ),
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          debugShowCheckedModeBanner: false,
          initialRoute: AppRoutes.splash,
          routes: {
            AppRoutes.splash: (_) => const SplashScreen(),
            AppRoutes.onboarding: (_) => const OnboardingScreen(),
            AppRoutes.home: (_) => const NavBar(),
            AppRoutes.login: (_) => const LoginScreen(),
            AppRoutes.signup: (_) => const SignupScreen(),
            AppRoutes.emailVerification: (_) => const EmailVerificationScreen(),
            AppRoutes.settings: (_) => const SettingsScreen(),
            AppRoutes.accountDetails: (_) => const AccountDetailsScreen(),
            AppRoutes.profile: (_) => const ProfileScreen(),
            AppRoutes.favorites: (_) => const FavoritesScreen(),
          },
          onGenerateRoute: (settings) {
            if (settings.name == AppRoutes.articleDetails &&
                settings.arguments is ArticleModel) {
              return MaterialPageRoute(
                builder: (_) => ArticleDetailsScreen(
                  model: settings.arguments! as ArticleModel,
                ),
                settings: settings,
              );
            }
            if (settings.name == AppRoutes.searchResults &&
                settings.arguments is String) {
              return MaterialPageRoute(
                builder: (_) =>
                    SearchResultsScreen(query: settings.arguments! as String),
                settings: settings,
              );
            }
            return MaterialPageRoute(
              builder: (_) =>
                  const Scaffold(body: Center(child: Text('Page not found'))),
              settings: settings,
            );
          },
        ),
      ),
    );
  }
}
