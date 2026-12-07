import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shiftmatch/screens/welcome_screen.dart';
import 'package:shiftmatch/state/app_state.dart';
import 'package:shiftmatch/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  runApp(const ShiftMatchApp());
}

class ShiftMatchApp extends StatefulWidget {
  const ShiftMatchApp({super.key, this.appState});

  final AppState? appState;

  @override
  State<ShiftMatchApp> createState() => _ShiftMatchAppState();
}

class _ShiftMatchAppState extends State<ShiftMatchApp> {
  late final AppState _appState = widget.appState ?? AppState();

  @override
  void dispose() {
    if (widget.appState == null) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: _appState,
      child: MaterialApp(
        title: 'ShiftMatch',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const WelcomeScreen(),
      ),
    );
  }
}
