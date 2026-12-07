import 'package:newsapp/core/app_imports.dart';
import 'package:newsapp/core/services/app_preferences.dart';
import 'package:newsapp/core/services/app_text.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const topics = [
    'Politics',
    'Sports',
    'Education',
    'Technology',
    'Health',
  ];
  @override
  void initState() {
    super.initState();
    AppPreferences.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    final preferences = AppPreferences.instance;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(appText(context, 'Settings', 'الإعدادات')),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        children: [
          Text(
            appText(context, 'Reading', 'القراءة'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          ValueListenableBuilder<double>(
            valueListenable: preferences.textScale,
            builder: (context, scale, _) => Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.text_fields,
                    color: AppColors.primary,
                  ),
                  title: Text(appText(context, 'Text size', 'حجم النص')),
                  subtitle: Text('${(scale * 100).round()}%'),
                ),
                Slider(
                  value: scale,
                  min: 0.85,
                  max: 1.3,
                  divisions: 9,
                  activeColor: AppColors.accent,
                  label: '${(scale * 100).round()}%',
                  onChanged: preferences.setTextScale,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(appText(context, 'Smaller', 'أصغر')),
                    Text(appText(context, 'Larger', 'أكبر')),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 32),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.language, color: AppColors.primary),
            title: Text(appText(context, 'Language', 'اللغة')),
            subtitle: Text(
              appText(context, 'Choose the app language', 'اختار لغة التطبيق'),
            ),
            trailing: ValueListenableBuilder<String>(
              valueListenable: preferences.language,
              builder: (context, language, _) => DropdownButton<String>(
                value: language,
                items: [
                  DropdownMenuItem(
                    value: 'en',
                    child: Text(appText(context, 'English', 'الإنجليزية')),
                  ),
                  DropdownMenuItem(
                    value: 'ar',
                    child: Text(appText(context, 'Arabic', 'العربية')),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) preferences.setLanguage(value);
                },
              ),
            ),
          ),
          const Divider(height: 32),
          Text(
            appText(context, 'Your interests', 'اهتماماتك'),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 10),
            child: Text(
              appText(
                context,
                'Choose topics you want to follow.',
                'اختار الموضوعات التي تود متابعتها.',
              ),
              style: TextStyle(color: Colors.black54),
            ),
          ),
          ValueListenableBuilder<Set<String>>(
            valueListenable: preferences.preferredTopics,
            builder: (context, selected, _) => Wrap(
              spacing: 8,
              runSpacing: 4,
              children: topics
                  .map(
                    (topic) => FilterChip(
                      label: Text(_topicName(context, topic)),
                      selected: selected.contains(topic),
                      selectedColor: AppColors.accentSoft,
                      onSelected: (checked) {
                        final updated = Set<String>.from(selected);
                        checked ? updated.add(topic) : updated.remove(topic);
                        preferences.setPreferredTopics(updated);
                      },
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: AppSizes.spaceLg),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.info_outline, color: AppColors.primary),
            title: Text(appText(context, 'About Nexora', 'عن Nexora')),
            subtitle: Text(
              appText(
                context,
                'News that matters, in one place.',
                'الأخبار المهمة في مكان واحد.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _topicName(BuildContext context, String topic) {
  const arabic = {
    'Politics': 'سياسة',
    'Sports': 'رياضة',
    'Education': 'تعليم',
    'Technology': 'تكنولوجيا',
    'Health': 'صحة',
  };
  return appText(context, topic, arabic[topic] ?? topic);
}
