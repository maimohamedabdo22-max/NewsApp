import 'package:newsapp/core/app_imports.dart';
import 'package:newsapp/shared/widgets/circle_icons.dart';
import 'package:newsapp/features/news/data/models/article_model.dart';
import 'package:newsapp/features/news/data/services/favorites_store.dart';
import 'package:newsapp/core/services/app_text.dart';

class ArticleDetailsAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const ArticleDetailsAppBar({super.key, required this.article});
  final ArticleModel article;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leadingWidth: 50,
      leading: GestureDetector(
        onTap: () {
          Navigator.pop(context);
        },
        child: CircleIcons(icon: Icons.arrow_back_ios_new_rounded),
      ),
      title: Text(
        appText(context, 'News Details', 'تفاصيل الخبر'),
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      centerTitle: true,
      actions: [
        ValueListenableBuilder(
          valueListenable: FavoritesStore.instance.articles,
          builder: (context, saved, _) => IconButton(
            tooltip: saved.contains(article)
                ? 'Remove saved article'
                : 'Save article',
            onPressed: () => FavoritesStore.instance.toggle(article),
            icon: Icon(
              saved.contains(article)
                  ? Icons.bookmark
                  : Icons.bookmark_border_rounded,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(56);
}
