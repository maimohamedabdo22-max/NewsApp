import 'package:newsapp/core/app_imports.dart';
import 'package:newsapp/shared/widgets/custom_app_button.dart';
import 'package:newsapp/shared/widgets/custom_app_field.dart';
import 'package:newsapp/core/services/auth_service.dart';
import 'package:newsapp/core/services/app_text.dart';
import 'package:newsapp/core/routes/app_routes.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _authService.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            appText(context, 'Login successful', 'تم تسجيل الدخول'),
          ),
        ),
      );
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } on Exception catch (e) {
      if (!mounted) return;

      final message = e.toString().contains('EMAIL_NOT_VERIFIED')
          ? appText(
              context,
              'Please verify your email first',
              'يرجى تأكيد بريدك الإلكتروني أولًا',
            )
          : appText(
              context,
              'Login failed. Check your email and password',
              'تعذر تسجيل الدخول. تحققي من البريد وكلمة المرور',
            );

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 100),
                Text(
                  appText(
                    context,
                    'Login to your account',
                    'سجّلي الدخول إلى حسابك',
                  ),
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSizes.spaceXs),
                Text(
                  appText(
                    context,
                    'It’s great to see you again.',
                    'سعداء بعودتك.',
                  ),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                ),
                const SizedBox(height: AppSizes.spaceLg),
                CustomAppField(
                  hintText: appText(
                    context,
                    'Enter your Email Address',
                    'أدخلي بريدك الإلكتروني',
                  ),
                  text: appText(context, 'Email address', 'البريد الإلكتروني'),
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
                    'Enter your Password',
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
                    if (value == null || value.isEmpty) {
                      return appText(
                        context,
                        'Password is required',
                        'كلمة المرور مطلوبة',
                      );
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 55),
                CustomAppButton(
                  text: appText(context, 'Sign In', 'تسجيل الدخول'),
                  onPressed: _login,
                  isLoading: _isLoading,
                ),
                const SizedBox(height: 190),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      appText(
                        context,
                        'Don’t have an account?',
                        'ليس لديك حساب؟',
                      ),
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(width: AppSizes.spaceXs),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.signup);
                      },
                      child: Text(
                        appText(context, 'Join', 'إنشاء حساب'),
                        style: TextStyle(
                          fontSize: 16,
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
