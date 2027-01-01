import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'screens/modern_home_screen.dart';
import 'screens/profile_setup.dart';
import 'services/services.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController(database: SqliteDatabaseService());
  await controller.initialize();
  runApp(OfflineQuizApp(controller: controller));
}

/// Root widget for the Offline Quiz Application for University Students.
class OfflineQuizApp extends StatelessWidget {
  const OfflineQuizApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppController>.value(
      value: controller,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final baseLight = AppTheme.lightTheme;
          final baseDark = AppTheme.darkTheme;
          final lightTheme = controller.highContrast
              ? baseLight.copyWith(
                  colorScheme: baseLight.colorScheme.copyWith(
                    outline: AppTheme.navyBlue,
                    outlineVariant: AppTheme.navyBlue,
                  ),
                )
              : baseLight;
          final darkTheme = controller.highContrast
              ? baseDark.copyWith(
                  colorScheme: baseDark.colorScheme.copyWith(
                    outline: AppTheme.pureWhite,
                    outlineVariant: AppTheme.pureWhite,
                  ),
                )
              : baseDark;

          return MaterialApp(
            title: controller.tr('app_title'),
            debugShowCheckedModeBanner: false,
            themeMode: controller.themeMode,
            theme: lightTheme,
            darkTheme: darkTheme,
            builder: (context, child) {
              final mq = MediaQuery.of(context);
              return Directionality(
                textDirection: controller.language.direction,
                child: MediaQuery(
                  data: mq.copyWith(
                    textScaler: TextScaler.linear(controller.textScaleFactor),
                  ),
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
            home: _AppLockGate(
              controller: controller,
              child: controller.requiresProfileSetup
                  ? ProfileSetupScreen(controller: controller)
                  : ModernHomeScreen(controller: controller),
            ),
          );
        },
      ),
    );
  }
}

/// Optional offline PIN gate triggered only when the user enables App Lock.
class _AppLockGate extends StatefulWidget {
  const _AppLockGate({required this.controller, required this.child});

  final AppController controller;
  final Widget child;

  @override
  State<_AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<_AppLockGate> {
  final TextEditingController _pinController = TextEditingController();
  bool _checking = true;
  bool _locked = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkPin();
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _checkPin() async {
    try {
      final hasPin = await widget.controller.authService.hasAppLockPin();
      if (!mounted) return;
      setState(() {
        _locked = hasPin;
        _checking = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _locked = false;
        _checking = false;
      });
    }
  }

  Future<void> _unlock() async {
    final ok = await widget.controller.authService.verifyAppLockPin(
      _pinController.text,
    );
    if (!mounted) return;
    if (ok) {
      setState(() {
        _locked = false;
        _error = null;
      });
    } else {
      setState(() => _error = 'Incorrect PIN. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking || !_locked) return widget.child;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_rounded,
                    size: 42,
                    color: AppTheme.navyBlue,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'App Locked',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Enter your local security PIN to continue.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _pinController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'PIN',
                      errorText: _error,
                    ),
                    onSubmitted: (_) => _unlock(),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _unlock,
                      child: const Text('Unlock'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
