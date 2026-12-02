import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/custom_widgets.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import 'sign_up_view.dart';

class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;

  @override
  Widget build(BuildContext context) {
    final authAction = ref.watch(authActionProvider);
    final authActionNotifier = ref.read(authActionProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Wavy Header
            SizedBox(
              height: 250,
              width: double.infinity,
              child: Stack(
                children: [
                  CustomPaint(
                    size: const Size(double.infinity, 250),
                    painter: AuthHeaderPainter(),
                  ),
                  Positioned(
                    top: 50,
                    left: 20,
                    child: CircleAvatar(
                      backgroundColor: Colors.white24,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () {
                          if (Navigator.canPop(context)) {
                            Navigator.of(context).pop();
                          }
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 60,
                    left: 40,
                    child: Text(
                      AppLocalizations.of(context)!.login,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: [
                  const SizedBox(height: 30),
                   CustomInputField(
                    label: AppLocalizations.of(context)!.email,
                    controller: _emailController,
                    icon: Icons.email_outlined,
                  ),
                  const SizedBox(height: 20),
                  CustomInputField(
                    label: AppLocalizations.of(context)!.password,
                    controller: _passwordController,
                    isPassword: true,
                    icon: Icons.lock_outline,
                  ),
                  
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/forgot-password');
                      },
                      child: Text(
                        AppLocalizations.of(context)!.forgotPassword,
                        style: const TextStyle(color: Color(0xFF4DB2A2)),
                      ),
                    ),
                  ),
                  
                  Row(
                    children: [
                      Checkbox(
                        value: _rememberMe,
                        onChanged: (val) => setState(() => _rememberMe = val!),
                        activeColor: const Color(0xFF4DB2A2),
                      ),
                      Text(AppLocalizations.of(context)!.keepMeSignedIn),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                  if (authAction.error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        authAction.error!,
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ),
                  PrimaryPillButton(
                    title: AppLocalizations.of(context)!.login,
                    isLoading: authAction.isLoading,
                    onPressed: () async {
                      await authActionNotifier.signIn(
                        _emailController.text,
                        _passwordController.text,
                      );
                    },
                  ),
                  
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(AppLocalizations.of(context)!.orSignInWith),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                   OutlinedButton.icon(
                    onPressed: authAction.isLoading 
                      ? null 
                      : () async {
                          await authActionNotifier.signInWithGoogle();
                          if (context.mounted && ref.read(authStateProvider).value != null) {
                            Navigator.pushNamed(context, '/personalize');
                          }
                        },
                    icon: const Icon(Icons.g_mobiledata, size: 30),
                    label: Text(AppLocalizations.of(context)!.signInWithGoogle),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("${AppLocalizations.of(context)!.dontHaveAccount} "),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const SignUpView()),
                          );
                        },
                        child: Text(
                          AppLocalizations.of(context)!.signUpHere,
                          style: const TextStyle(
                            color: Color(0xFF4DB2A2),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
