import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/auth_provider.dart';
import '../providers/lang_provider.dart';
import '../screens/login_screen.dart';
import '../screens/shell_screen.dart';
import '../screens/welcome_screen.dart';
import '../utils/server_text.dart';
import '../widgets/my_error.dart';
import '../widgets/my_loading.dart';

/// RTR Room blue (the web buttons)
const _seed = Color(0xFF0D6EFD);

ThemeData _theme(Brightness brightness) {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
      primary: brightness == Brightness.light ? _seed : null,
    ),
    cardTheme: const CardThemeData(
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      isDense: true,
    ),
  );
  // Kantumruy Pro: Khmer and Latin in one font, like the web
  return base.copyWith(
    textTheme: GoogleFonts.getTextTheme('Kantumruy Pro', base.textTheme),
  );
}

class RtrApp extends ConsumerWidget {
  const RtrApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(trProvider);
    final auth = ref.watch(authProvider);

    return MaterialApp(
      title: 'RTR Room Demo',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: auth.when(
        // Logged out: the welcome screen, or straight to login when the server ended the session
        data: (user) => user != null
            ? const ShellScreen()
            : ref.read(authProvider.notifier).sessionEnded
            ? const LoginScreen()
            : const WelcomeScreen(),
        loading: () => const Scaffold(body: MyLoading()),
        error: (e, _) => Scaffold(
          body: MyError(
            message: serverText(t, e),
            retryLabel: t('app.retry'),
            onRetry: () => ref.invalidate(authProvider),
          ),
        ),
      ),
    );
  }
}
