import 'package:newsapp/core/app_imports.dart';
import 'package:newsapp/core/routes/app_routes.dart';
import 'package:newsapp/core/services/app_text.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [
    _OnboardingPage(
      icon: Icons.auto_awesome,
      titleEn: 'Your news, your way',
      titleAr: 'أخبارك على طريقتك',
      bodyEn:
          'Choose the topics you care about and find the stories that matter to you.',
      bodyAr: 'اختاري الموضوعات التي تهمك واكتشفي القصص التي تهمك.',
      badgeEn: 'Picked for you',
      badgeAr: 'اختيرت لأجلك',
    ),
    _OnboardingPage(
      icon: Icons.bookmark_added_outlined,
      titleEn: 'Save stories for later',
      titleAr: 'احفظي المقالات لوقت لاحق',
      bodyEn: 'Bookmark articles and find them anytime in your saved list.',
      bodyAr: 'احفظي المقالات وارجعي لها في أي وقت من قائمة المحفوظات.',
      badgeEn: 'Saved articles',
      badgeAr: 'مقالاتك المحفوظة',
    ),
    _OnboardingPage(
      icon: Icons.language,
      titleEn: 'Nexora, in your language',
      titleAr: 'Nexora بلغتك',
      bodyEn:
          'Read the app in Arabic or English, and adjust text size to your comfort.',
      bodyAr:
          'استخدمي التطبيق بالعربية أو الإنجليزية، واضبطي حجم النص كما يناسبك.',
      badgeEn: 'Arabic  •  English',
      badgeAr: 'العربية  •  الإنجليزية',
    ),
  ];

  final _pageController = PageController();
  int _currentPage = 0;
  bool _finishing = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish(String route) async {
    if (_finishing) return;
    setState(() => _finishing = true);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('hasSeenOnboarding', true);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, route);
  }

  Future<void> _skip() async {
    final user = FirebaseAuth.instance.currentUser;
    final route = user == null
        ? AppRoutes.login
        : user.emailVerified
        ? AppRoutes.home
        : AppRoutes.emailVerification;
    await _finish(route);
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _pages.length - 1;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: _finishing ? null : _skip,
                  child: Text(appText(context, 'Skip', 'تخطي')),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) =>
                    _buildPage(context, _pages[index]),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: index == _currentPage ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: index == _currentPage
                        ? AppColors.accent
                        : AppColors.border,
                    borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
              child: isLastPage
                  ? Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _finishing
                                ? null
                                : () => _finish(AppRoutes.signup),
                            child: Text(
                              appText(context, 'Create account', 'إنشاء حساب'),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSizes.spaceSm),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                            ),
                            onPressed: _finishing
                                ? null
                                : () => _finish(AppRoutes.login),
                            child: Text(
                              appText(context, 'Get started', 'ابدئي الآن'),
                            ),
                          ),
                        ),
                      ],
                    )
                  : SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSizes.spaceSm,
                          ),
                        ),
                        onPressed: () => _pageController.nextPage(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeInOut,
                        ),
                        child: Text(appText(context, 'Next', 'التالي')),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(BuildContext context, _OnboardingPage page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 290, maxWidth: 320),
              child: _illustration(context, page),
            ),
          ),
          const SizedBox(height: 30),
          Text(
            appText(context, page.titleEn, page.titleAr),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSizes.spaceSm),
          Text(
            appText(context, page.bodyEn, page.bodyAr),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 16,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSizes.spaceLg),
        ],
      ),
    );
  }

  Widget _illustration(BuildContext context, _OnboardingPage page) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 230,
          height: 230,
          decoration: const BoxDecoration(
            color: AppColors.softSurface,
            shape: BoxShape.circle,
          ),
          child: Icon(page.icon, size: 100, color: AppColors.primary),
        ),
        PositionedDirectional(
          bottom: 26,
          end: 0,
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.accent,
                    size: 20,
                  ),
                  const SizedBox(width: AppSizes.spaceXs),
                  Text(
                    appText(context, page.badgeEn, page.badgeAr),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OnboardingPage {
  const _OnboardingPage({
    required this.icon,
    required this.titleEn,
    required this.titleAr,
    required this.bodyEn,
    required this.bodyAr,
    required this.badgeEn,
    required this.badgeAr,
  });

  final IconData icon;
  final String titleEn;
  final String titleAr;
  final String bodyEn;
  final String bodyAr;
  final String badgeEn;
  final String badgeAr;
}
