import 'package:newsapp/core/app_imports.dart';
import 'dart:async';
import 'dart:convert';

import 'package:newsapp/features/news/data/models/article_model.dart';

class FavoritesStore {
  FavoritesStore._();

  static final FavoritesStore instance = FavoritesStore._();
  final ValueNotifier<List<ArticleModel>> articles = ValueNotifier([]);
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  CollectionReference<Map<String, dynamic>>? get _collection {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('favorites');
  }

  Future<void> loadForCurrentUser() async {
    await _subscription?.cancel();
    final collection = _collection;
    if (collection == null) {
      articles.value = [];
      return;
    }
    _subscription = collection.snapshots().listen((snapshot) {
      articles.value = snapshot.docs
          .map((doc) => ArticleModel.fromMap(doc.data()))
          .toList();
    }, onError: (_) {});
  }

  bool contains(ArticleModel article) =>
      articles.value.any((saved) => _documentId(saved) == _documentId(article));

  Future<void> toggle(ArticleModel article) async {
    final collection = _collection;
    if (collection == null) return;
    final ref = collection.doc(_documentId(article));
    final exists = contains(article);
    final updated = List<ArticleModel>.from(articles.value);
    if (exists) {
      updated.removeWhere(
        (saved) => _documentId(saved) == _documentId(article),
      );
    } else {
      updated.insert(0, article);
    }
    articles.value = updated;
    try {
      if (exists) {
        await ref.delete();
      } else {
        await ref.set({
          ...article.toMap(),
          'savedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (_) {
      await loadForCurrentUser();
    }
  }

  String _documentId(ArticleModel article) {
    final identity = article.url?.isNotEmpty == true
        ? article.url!
        : '${article.titel ?? ''}|${article.auther ?? ''}|${article.data ?? ''}';
    return base64Url.encode(utf8.encode(identity)).replaceAll('=', '');
  }
}
