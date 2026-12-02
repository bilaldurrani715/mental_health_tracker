import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/custom_widgets.dart';
import '../providers/auth_provider.dart';

class SignUpView extends ConsumerStatefulWidget {
  const SignUpView({super.key});

  @override
  ConsumerState<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends ConsumerState<SignUpView> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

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
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ),
                  const Positioned(
                    bottom: 60,
                    left: 40,
                    child: Text(
                      'Sign Up',
                      style: TextStyle(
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
                    label: 'Full Name',
                    controller: _nameController,
                    icon: Icons.person_outline,
                  ),
                  const SizedBox(height: 20),
                  CustomInputField(
                    label: 'Email Address',
                    controller: _emailController,
                    icon: Icons.email_outlined,
                  ),
                  const SizedBox(height: 20),
                  CustomInputField(
                    label: 'Password',
                    controller: _passwordController,
                    isPassword: true,
                    icon: Icons.lock_outline,
                  ),
                  
                  const SizedBox(height: 40),
                  if (authAction.error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: Text(
                        authAction.error!,
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ),
                  PrimaryPillButton(
                    title: 'Signup',
                    isLoading: authAction.isLoading,
                    onPressed: () async {
                      await authActionNotifier.signUp(
                        _emailController.text,
                        _passwordController.text,
                      );
                      
                      // Check if signup was successful by checking if user is logged in
                      final authState = ref.read(authStateProvider);
                      if (context.mounted && authState.hasValue && authState.value != null) {
                        // Send verification email
                        await authActionNotifier.sendVerification();
                        
                        if (context.mounted) {
                          Navigator.pushNamed(context, '/verify');
                        }
                      }
                    },
                  ),
                  
                  const SizedBox(height: 30),
                  Row(
                    children: const [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text('or sign up with'),
                      ),
                      Expanded(child: Divider()),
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
                    label: const Text('Sign up with Google'),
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
                      const Text("Have an Account? "),
                      GestureDetector(
                        onTap: () {
                           Navigator.of(context).pop();
                        },
                        child: const Text(
                          'Sign in here',
                          style: TextStyle(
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
