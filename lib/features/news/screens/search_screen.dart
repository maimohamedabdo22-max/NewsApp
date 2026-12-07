import 'package:newsapp/core/app_imports.dart';

import 'package:newsapp/core/services/app_text.dart';
import 'package:newsapp/core/routes/app_routes.dart';

class SearchScreen extends StatelessWidget {
  SearchScreen({super.key});
  final TextEditingController controller = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: EdgeInsets.symmetric(vertical: 56, horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: controller,
                onFieldSubmitted: (value) {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.searchResults,
                    arguments: value,
                  );
                },
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  suffixIcon: GestureDetector(
                    onTap: () {
                      controller.clear();
                    },

                    child: Icon(Icons.cancel),
                  ),
                  filled: true,
                  fillColor: AppColors.inputFill,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                    borderSide: BorderSide(color: AppColors.inputOutline),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                    borderSide: BorderSide(color: AppColors.focusBlue),
                  ),
                  hintText: appText(context, 'Search news', 'ابحث عن الأخبار'),
                ),
              ),
            ),

            TextButton(
              onPressed: () {
                controller.clear();
              },
              child: Text(appText(context, 'Cancel', 'إلغاء')),
            ),
          ],
        ),
      ),
    );
  }
}
