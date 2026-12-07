import 'package:newsapp/core/app_imports.dart';

String appText(BuildContext context, String english, String arabic) {
  return Localizations.localeOf(context).languageCode == 'ar'
      ? arabic
      : english;
}
