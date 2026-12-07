import 'package:newsapp/core/app_imports.dart';
import 'package:newsapp/features/news/data/models/article_model.dart';
import 'package:newsapp/features/news/data/services/favorites_store.dart';
import 'package:newsapp/core/services/app_text.dart';
import 'package:newsapp/core/routes/app_routes.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(appText(context, 'Saved Articles', 'المقالات المحفوظة')),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<List<ArticleModel>>(
        valueListenable: FavoritesStore.instance.articles,
        builder: (context, articles, _) {
          if (articles.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bookmark_outline,
                      size: 64,
                      color: AppColors.primary,
                    ),
                    SizedBox(height: AppSizes.spaceMd),
                    Text(
                      appText(
                        context,
                        'No saved articles yet',
                        'لا توجد مقالات محفوظة بعد',
                      ),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: AppSizes.spaceXs),
                    Text(
                      appText(
                        context,
                        'Tap the bookmark on a story to keep it here.',
                        'اضغط على علامة الحفظ في أي مقال ليظهر هنا.',
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            itemCount: articles.length,
            separatorBuilder: (_, _) => const Divider(height: 24),
            itemBuilder: (context, index) {
              final article = articles[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                  child: SizedBox(
                    width: 76,
                    height: 76,
                    child: Image.network(
                      article.image ?? '',
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const ColoredBox(
                        color: AppColors.imagePlaceholder,
                        child: Icon(Icons.newspaper, color: AppColors.primary),
                      ),
                    ),
                  ),
                ),
                title: Text(
                  article.titel ?? article.description ?? 'News article',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(article.auther ?? 'News', maxLines: 1),
                trailing: IconButton(
                  icon: const Icon(Icons.bookmark, color: AppColors.accent),
                  onPressed: () => FavoritesStore.instance.toggle(article),
                ),
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.articleDetails,
                  arguments: article,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
