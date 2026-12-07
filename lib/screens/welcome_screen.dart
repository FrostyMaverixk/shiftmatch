import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shiftmatch/screens/main_shell_screen.dart';
import 'package:shiftmatch/state/app_state.dart';
import 'package:shiftmatch/theme/app_theme.dart';
import 'package:shiftmatch/widgets/shift_match_logo.dart';
import 'package:shiftmatch/widgets/welcome_wave_painter.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _goToMainApp(BuildContext context) {
    final state = AppStateScope.of(context);
    state.setTab(0);
    unawaited(state.refreshLocation());
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const MainShellScreen(),
      ),
    );
  }

  void _showLoginSheet(BuildContext context) {
    final defaultEmail = AppStateScope.of(context).profile.email;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return _StudentLoginSheet(
          initialEmail: defaultEmail,
          onSignedIn: () {
            Navigator.of(sheetContext).pop();
            _goToMainApp(context);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          const Expanded(
            child: SafeArea(
              bottom: false,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ShiftMatchLogo(iconSize: 88, fontSize: 38),
                      SizedBox(height: 18),
                      Text(
                        'Flexible gig work that fits\na student\u2019s real schedule',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 265,
            width: double.infinity,
            child: Stack(
              children: [
                const Positioned.fill(
                  child: CustomPaint(
                    painter: WelcomeWavePainter(),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ElevatedButton(
                            onPressed: () => _goToMainApp(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 4,
                              shadowColor: const Color(0x405B3DF5),
                            ),
                            child: const Text('Get Started'),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton(
                            onPressed: () => _showLoginSheet(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.surface,
                              foregroundColor: AppColors.primary,
                              elevation: 2,
                              shadowColor: const Color(0x1F1A1D2E),
                            ),
                            child: const Text('Log In'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentLoginSheet extends StatefulWidget {
  const _StudentLoginSheet({
    required this.initialEmail,
    required this.onSignedIn,
  });

  final String initialEmail;
  final VoidCallback onSignedIn;

  @override
  State<_StudentLoginSheet> createState() => _StudentLoginSheetState();
}

class _StudentLoginSheetState extends State<_StudentLoginSheet> {
  late final TextEditingController _emailController;
  final TextEditingController _passwordController =
      TextEditingController(text: 'wvsu-student-2025');
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Student Log In',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Sign in with your university email to sync your schedule.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'University Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordController,
            obscureText: _obscure,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: widget.onSignedIn,
            child: const Text('Log In to ShiftMatch'),
          ),
        ],
      ),
    );
  }
}
