import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app_theme.dart';
import 'navigation/app_routes.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';

const _defaultSupabaseUrl = 'https://fbjejeauzubddexeuxly.supabase.co';
const _defaultSupabasePublishableKey =
    'sb_publishable_9MWxOAoOiIxpfcVLS2vxUg_QwFc5usN';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: _defaultSupabaseUrl,
  );
  const supabaseKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: _defaultSupabasePublishableKey,
  );

  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);

  runApp(const LoveBank());
}

class LoveBank extends StatelessWidget {
  const LoveBank({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Love Bank',
      theme: AppTheme.light,
      routes: AppRoutes.routes,
      home: StreamBuilder<AuthState>(
        stream: supabase.auth.onAuthStateChange,
        builder: (context, snapshot) {
          final session =
              snapshot.data?.session ?? supabase.auth.currentSession;

          return session == null ? const LoginScreen() : const MainShell();
        },
      ),
    );
  }
}
