import 'package:newsapp/core/app_imports.dart';
import 'package:newsapp/shared/widgets/custom_app_button.dart';
import 'package:newsapp/shared/widgets/custom_app_field.dart';
import 'package:newsapp/core/services/auth_service.dart';
import 'package:newsapp/core/services/app_text.dart';
import 'package:newsapp/core/routes/app_routes.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _authService = AuthService();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _authService.signUp(
        fullName: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            appText(
              context,
              'Account created. Please verify your email.',
              'تم إنشاء الحساب. يرجى تأكيد بريدك الإلكتروني.',
            ),
          ),
        ),
      );

      Navigator.pushReplacementNamed(context, AppRoutes.emailVerification);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message;
      switch (e.code) {
        case 'email-already-in-use':
          message = 'This email is already registered';
          break;
        case 'weak-password':
          message = 'Password is too weak';
          break;
        case 'invalid-email':
          message = 'Invalid email address';
          break;
        default:
          message = e.message ?? 'Could not create account';
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 50),
                Text(
                  appText(context, 'Create an account', 'إنشاء حساب'),
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: AppSizes.spaceXs),
                Text(
                  appText(
                    context,
                    'Let’s create your account.',
                    'لنبدأ بإنشاء حسابك.',
                  ),
                  style: TextStyle(fontSize: 16, color: AppColors.mutedText),
                ),
                const SizedBox(height: AppSizes.spaceLg),
                CustomAppField(
                  hintText: appText(
                    context,
                    'Enter your full name',
                    'أدخلي اسمك الكامل',
                  ),
                  text: appText(context, 'Full Name', 'الاسم الكامل'),
                  controller: _nameController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return appText(
                        context,
                        'Full name is required',
                        'الاسم الكامل مطلوب',
                      );
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSizes.spaceMd),
                CustomAppField(
                  hintText: appText(
                    context,
                    'Enter your Email address',
                    'أدخلي بريدك الإلكتروني',
                  ),
                  text: appText(context, 'Email', 'البريد الإلكتروني'),
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return appText(
                        context,
                        'Email is required',
                        'البريد الإلكتروني مطلوب',
                      );
                    }
                    if (!value.contains('@') || !value.contains('.')) {
                      return appText(
                        context,
                        'Enter a valid email',
                        'أدخلي بريدًا إلكترونيًا صحيحًا',
                      );
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSizes.spaceMd),
                CustomAppField(
                  hintText: appText(
                    context,
                    'Enter your password',
                    'أدخلي كلمة المرور',
                  ),
                  text: appText(context, 'Password', 'كلمة المرور'),
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: AppColors.disabledText,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return appText(
                        context,
                        'Password must be at least 6 characters',
                        'يجب ألا تقل كلمة المرور عن ٦ أحرف',
                      );
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSizes.spaceMd),
                CustomAppField(
                  hintText: appText(
                    context,
                    'Confirm your password',
                    'أعيدي كتابة كلمة المرور',
                  ),
                  text: appText(
                    context,
                    'Confirm Password',
                    'تأكيد كلمة المرور',
                  ),
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: AppColors.disabledText,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      });
                    },
                  ),
                  validator: (value) {
                    if (value != _passwordController.text) {
                      return appText(
                        context,
                        'Passwords do not match',
                        'كلمتا المرور غير متطابقتين',
                      );
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 42),
                CustomAppButton(
                  text: appText(context, 'Create Account', 'إنشاء الحساب'),
                  onPressed: _signup,
                  isLoading: _isLoading,
                ),
                const SizedBox(height: 60),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      appText(
                        context,
                        'Already have an account?',
                        'لديك حساب بالفعل؟',
                      ),
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(width: AppSizes.space2xs),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacementNamed(
                          context,
                          AppRoutes.login,
                        );
                      },
                      child: Text(
                        appText(context, 'Log In', 'تسجيل الدخول'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryText,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
