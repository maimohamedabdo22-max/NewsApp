import 'package:newsapp/core/app_imports.dart';

class AppPreferences {
  AppPreferences._();
  static final AppPreferences instance = AppPreferences._();

  final ValueNotifier<double> textScale = ValueNotifier(1.0);
  final ValueNotifier<String> language = ValueNotifier('en');
  final ValueNotifier<Set<String>> preferredTopics = ValueNotifier({});
  DocumentReference<Map<String, dynamic>>? get _document {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('settings')
        .doc('preferences');
  }

  Future<void> load() async {
    final document = _document;
    if (document == null) return;
    try {
      final snapshot = await document.get();
      final data = snapshot.data();
      final savedTextScale = (data?['textScale'] as num?)?.toDouble();
      textScale.value = savedTextScale?.clamp(0.85, 1.3).toDouble() ?? 1.0;
      language.value = data?['language'] == 'ar' ? 'ar' : 'en';
      preferredTopics.value = Set<String>.from(
        data?['preferredTopics'] ?? const [],
      );
    } catch (_) {
      // Use the current session defaults if cloud storage is unavailable.
    }
  }

  Future<void> setTextScale(double value) async {
    textScale.value = value.clamp(0.85, 1.3).toDouble();
    await _save({'textScale': textScale.value});
  }

  Future<void> setLanguage(String value) async {
    language.value = value == 'ar' ? 'ar' : 'en';
    await _save({'language': language.value});
  }

  Future<void> setPreferredTopics(Set<String> topics) async {
    preferredTopics.value = topics;
    await _save({'preferredTopics': topics.toList()});
  }

  Future<void> _save(Map<String, dynamic> values) async {
    final document = _document;
    if (document == null) return;
    try {
      await document.set(values, SetOptions(merge: true));
    } catch (_) {
      // Keep the current session preference if cloud storage is unavailable.
    }
  }
}
