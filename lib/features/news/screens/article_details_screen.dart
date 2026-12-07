import 'package:newsapp/core/app_imports.dart';
import 'package:newsapp/features/news/data/models/article_model.dart';

import 'package:newsapp/features/news/widgets/article_details_app_bar.dart';
import 'package:newsapp/core/services/app_text.dart';

class ArticleDetailsScreen extends StatelessWidget {
  const ArticleDetailsScreen({super.key, required this.model});

  final ArticleModel model;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: ArticleDetailsAppBar(article: model),
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadiusGeometry.circular(20),
              child: Hero(
                tag: model.heroTag,
                child: Image.network(
                  model.image ??
                      "https://th.bing.com/th/id/OIP.Cbepn0SAKri0wBo1AqAoUwHaHa?w=138&h=180&c=7&r=0&o=7&dpr=1.3&pid=1.7&rm=3",
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(Icons.image, color: Colors.red);
                  },
                ),
              ),
            ),
            SizedBox(height: AppSizes.space2xs),
            Text(
              model.auther ?? appText(context, 'News source', 'مصدر الخبر'),
              style: TextStyle(fontSize: 14, fontWeight: FontWeight(600)),
            ),
            SizedBox(height: AppSizes.spaceXxs),

            Text(
              model.data ?? appText(context, 'Date', 'التاريخ'),
              style: TextStyle(fontSize: 14, fontWeight: FontWeight(600)),
            ),
            SizedBox(height: 10),
            Text(
              model.description ?? appText(context, 'Description', 'الوصف'),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight(600)),
            ),
            SizedBox(height: 35),
            Text(
              model.con ?? appText(context, 'Content', 'المحتوى'),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight(500)),
            ),
          ],
        ),
      ),
    );
  }
}
