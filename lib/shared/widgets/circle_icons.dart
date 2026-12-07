import 'package:newsapp/core/app_imports.dart';

class CircleIcons extends StatelessWidget {
  const CircleIcons({
    super.key,
    required this.icon,
    this.iconColor = Colors.white,
  });
  final IconData? icon;
  final Color iconColor;
  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: AppColors.primary,
      radius: 18,
      child: Icon(icon, color: iconColor),
    );
  }
}
