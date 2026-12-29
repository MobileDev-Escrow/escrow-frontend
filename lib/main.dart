import 'package:flutter/material.dart';

import 'api.dart';
import 'deal_router.dart';
import 'session.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Session.instance.api.restoreToken();
  if (Session.instance.api.token != null) {
    await Session.instance.me();
  }
  runApp(const EscrowApp());
}

class EscrowApp extends StatelessWidget {
  const EscrowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SafeShip Escrow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: Session.instance.loggedIn ? '/home' : '/login',
      routes: {
        '/login': (_) => const RoutePlaceholder(
              title: 'Login',
              issue: 6,
            ),
        '/otp': (ctx) => const RoutePlaceholder(
              title: 'SMS verification',
              issue: 7,
            ),
        '/home': (_) => const RoutePlaceholder(
              title: 'Deals list',
              issue: 10,
            ),
        '/deals/new': (_) => const RoutePlaceholder(
              title: 'Create record',
              issue: 22,
            ),
        '/notifications': (_) => const RoutePlaceholder(
              title: 'Notifications',
              issue: 15,
            ),
        '/profile': (_) => const RoutePlaceholder(
              title: 'Profile',
              issue: 29,
            ),
      },
      onGenerateRoute: (settings) {
        final name = settings.name ?? '';
        if (name.startsWith('/deal/')) {
          final id = int.tryParse(name.substring('/deal/'.length));
          if (id != null) {
            return MaterialPageRoute(
              builder: (_) => DealRouter(dealId: id),
              settings: settings,
            );
          }
        }
        return null;
      },
    );
  }
}

/// Stand-in for a screen whose issue has not merged yet. Each one states
/// the issue that replaces it, so wiring up a screen is a one-line change.
class RoutePlaceholder extends StatelessWidget {
  final String title;
  final int issue;
  const RoutePlaceholder({super.key, required this.title, required this.issue});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'coming with issue #$issue',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Route helper - every screen navigates through these.
void openDeal(BuildContext context, int id) {
  Navigator.of(context).pushNamed('/deal/$id');
}

void goHome(BuildContext context) {
  Navigator.of(context).pushNamedAndRemoveUntil('/home', (r) => false);
}
