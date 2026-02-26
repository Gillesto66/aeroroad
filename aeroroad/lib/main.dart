import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'screens/landing_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/comparison_screen.dart';
import 'screens/history_screen.dart';
import 'screens/share_screen.dart';
import 'screens/received_shares_screen.dart';
import 'services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Logs de démarrage en français pour aider lors du debug
  print('═══════════════════════════════════════════════════');
  print('AeroRoad: démarrage de l\'application...');
  print('═══════════════════════════════════════════════════');

  try {
    print('️ Chargement de la configuration (.env)...');
    await dotenv.load(fileName: '.env');
    print('✓ Fichier .env chargé.');
  } catch (e) {
    print(
        '⚠ Avertissement: .env non trouvé. Utilisation des valeurs par défaut. Error: $e');
  }

  try {
    print('Initialisation des services Supabase...');
    await SupabaseService().init();
    print('✓ Services Supabase initialisés.');
  } catch (e) {
    print(
        '⚠ Avertissement: erreur lors de l\'initialisation Supabase (fallback local activé). Error: $e');
  }

  print('═══════════════════════════════════════════════════');
  print('Lancement de l\'interface...');
  print('═══════════════════════════════════════════════════');
  runApp(AeroRoadApp());
}

class LoggingNavigatorObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    final rName = route.settings.name ?? route.runtimeType.toString();
    final pName =
        previousRoute?.settings.name ?? previousRoute?.runtimeType.toString();
    print('Navigation: push $rName from $pName');
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    final rName = route.settings.name ?? route.runtimeType.toString();
    final pName =
        previousRoute?.settings.name ?? previousRoute?.runtimeType.toString();
    print('Navigation: pop $rName to $pName');
    super.didPop(route, previousRoute);
  }
}

class AeroRoadApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AeroRoad',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      navigatorObservers: [LoggingNavigatorObserver()],
      initialRoute: '/landing',
      routes: {
        '/landing': (context) => LandingScreen(),
        '/auth': (context) {
          final args = ModalRoute.of(context)!.settings.arguments
              as Map<String, dynamic>?;
          return AuthScreen(
              initialMode: args != null && args['mode'] == 'signup'
                  ? AuthMode.signUp
                  : AuthMode.signIn);
        },
        '/': (context) => HomeScreen(),
        '/compare': (context) => ComparisonScreen(),
        '/history': (context) => HistoryScreen(),
        '/share': (context) => ShareScreen(),
        '/received-shares': (context) => ReceivedSharesScreen(),
      },
    );
  }
}
