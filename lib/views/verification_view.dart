import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/custom_widgets.dart';
import '../providers/auth_provider.dart';
import 'personalization_view.dart';

class VerificationView extends ConsumerStatefulWidget {
  const VerificationView({super.key});

  @override
  ConsumerState<VerificationView> createState() => _VerificationViewState();
}

class _VerificationViewState extends ConsumerState<VerificationView> {
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final authAction = ref.watch(authActionProvider);
    final authActionNotifier = ref.read(authActionProvider.notifier);

    final userEmail = authState.value?.email ?? 'your email';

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
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Icon(
                    Icons.mark_email_read_outlined,
                    size: 100,
                    color: Color(0xFF4DB2A2),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'Verify your email',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4DB2A2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'We have sent a verification link to:\n$userEmail',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Please click the link in your email to continue. If you don\'t see it, check your spam folder.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.5),
                  ),
                  
                  const SizedBox(height: 50),
                  if (authAction.error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Text(
                        authAction.error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ),
                  
                  PrimaryPillButton(
                    title: 'I have verified my email',
                    isLoading: authAction.isLoading,
                    onPressed: () async {
                      final isVerified = await authActionNotifier.checkVerificationStatus();
                      if (isVerified) {
                        if (context.mounted) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const PersonalizationView()),
                          );
                        }
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Email not verified yet. Please check your inbox.'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                        }
                      }
                    },
                  ),
                  
                  const SizedBox(height: 20),
                  OutlinedButton(
                    onPressed: authAction.isLoading 
                      ? null 
                      : () async {
                          await authActionNotifier.sendVerification();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Verification link resent!')),
                            );
                          }
                        },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 55),
                      side: const BorderSide(color: Color(0xFF4DB2A2)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      'Resend Verification Link',
                      style: TextStyle(color: Color(0xFF4DB2A2), fontWeight: FontWeight.bold),
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  TextButton(
                    onPressed: () {
                      authActionNotifier.signOut();
                      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                    },
                    child: const Text(
                      'Back to Login',
                      style: TextStyle(color: Colors.grey, decoration: TextDecoration.underline),
                    ),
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
