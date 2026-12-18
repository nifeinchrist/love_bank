import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://fbjejeauzubddexeuxly.supabase.co',
    publishableKey: 'sb_publishable_9MWxOAoOiIxpfcVLS2vxUg_QwFc5usN',
  );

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
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F7FC),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7952B3)),
      ),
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
