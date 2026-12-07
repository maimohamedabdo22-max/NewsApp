import 'package:newsapp/core/app_imports.dart';
import 'package:newsapp/core/services/auth_service.dart';
import 'package:newsapp/core/services/app_text.dart';
import 'package:newsapp/core/routes/app_routes.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final AuthService _authService = AuthService();

  bool _isLoading = false;

  Future<void> _checkVerification() async {
    setState(() => _isLoading = true);

    try {
      await FirebaseAuth.instance.currentUser?.reload();

      final user = FirebaseAuth.instance.currentUser;

      if (!mounted) return;

      if (user != null && user.emailVerified) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.home,
          (route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              appText(
                context,
                'Your email is not verified yet',
                'لم يتم تأكيد بريدك الإلكتروني بعد',
              ),
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resendEmail() async {
    try {
      await _authService.resendVerificationEmail();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            appText(
              context,
              'Verification email sent successfully',
              'تم إرسال رسالة التأكيد بنجاح',
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.mark_email_read_outlined,
                size: 80,
                color: AppColors.blue,
              ),
              const SizedBox(height: AppSizes.spaceLg),
              Text(
                appText(context, 'Verify Your Email', 'أكد بريدك الإلكتروني'),
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSizes.spaceSm),
              Text(
                appText(
                  context,
                  'We sent you a verification link. Please check your email and verify your account.',
                  'أرسلنا إليك رابط التأكيد. افتح بريدك الإلكتروني وأكد حسابك.',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _isLoading ? null : _checkVerification,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        appText(
                          context,
                          "I've Verified My Email",
                          'تم تأكيد البريد الإلكتروني',
                        ),
                        style: TextStyle(color: Colors.white),
                      ),
              ),
              const SizedBox(height: AppSizes.spaceMd),
              TextButton(
                onPressed: _resendEmail,
                child: Text(
                  appText(
                    context,
                    'Resend Verification Email',
                    'إعادة إرسال رسالة التأكيد',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
