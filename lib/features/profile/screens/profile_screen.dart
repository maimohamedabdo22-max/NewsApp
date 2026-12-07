import 'package:newsapp/core/app_imports.dart';
import 'package:newsapp/core/services/app_text.dart';
import 'package:newsapp/core/routes/app_routes.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!
        : appText(context, 'News Reader', 'قارئ أخبار');
    final email = user?.email ?? appText(context, 'Your account', 'حسابك');
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(appText(context, 'Profile', 'الملف الشخصي')),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.screenPaddingMedium),
        children: [
          const SizedBox(height: 18),
          Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: AppColors.primary,
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : 'N',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: AppSizes.space2xs),
          Center(
            child: Text(email, style: const TextStyle(color: Colors.black54)),
          ),
          const SizedBox(height: 30),
          _ProfileRow(
            icon: Icons.person_outline,
            title: appText(context, 'Account details', 'بيانات الحساب'),
            subtitle: appText(
              context,
              'Your personal information',
              'معلوماتك الشخصية',
            ),
            onTap: () async {
              await Navigator.pushNamed(context, AppRoutes.accountDetails);
              if (mounted) setState(() {});
            },
          ),
          _ProfileRow(
            icon: Icons.settings_outlined,
            title: appText(context, 'Settings', 'الإعدادات'),
            subtitle: appText(
              context,
              'Appearance and your interests',
              'المظهر واهتماماتك',
            ),
            onTap: () => Navigator.pushNamed(context, AppRoutes.settings),
          ),
          _ProfileRow(
            icon: Icons.help_outline,
            title: appText(context, 'About Nexora', 'عن Nexora'),
            subtitle: appText(
              context,
              'Your daily news in one place',
              'أخبارك اليومية في مكان واحد',
            ),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Nexora',
              applicationVersion: '1.0.0',
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            icon: const Icon(Icons.logout),
            label: Text(appText(context, 'Sign out', 'تسجيل الخروج')),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: AppSizes.spaceSm),
              side: const BorderSide(color: AppColors.primary),
            ),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
                (_) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(vertical: 4),
    leading: CircleAvatar(
      backgroundColor: AppColors.softSurface,
      child: Icon(icon, color: AppColors.primary),
    ),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Text(subtitle),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}
