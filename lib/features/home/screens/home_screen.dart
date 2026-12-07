import 'package:newsapp/core/app_imports.dart';
import 'package:newsapp/features/home/cubit/home_cubit.dart';
import 'package:newsapp/shared/widgets/circle_icons.dart';
import 'package:newsapp/features/news/data/services/favorites_store.dart';
import 'package:newsapp/core/services/auth_service.dart';
import 'package:newsapp/core/services/app_preferences.dart';
import 'package:newsapp/core/services/app_text.dart';
import 'package:newsapp/core/routes/app_routes.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onNavigate});
  final ValueChanged<int>? onNavigate;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<String> categrios = ["All", "Politic", "Sport", "Education", "Egypt"];
  int curindex = 0;

  @override
  void initState() {
    super.initState();
    AppPreferences.instance.preferredTopics.addListener(_updatePreferredTopics);
    _updatePreferredTopics();
  }

  void _updatePreferredTopics() {
    final defaults = ["All", "Politic", "Sport", "Education", "Egypt"];
    final topics = AppPreferences.instance.preferredTopics.value;
    final updated = [
      ...defaults,
      ...topics.where((topic) => !defaults.contains(topic)),
    ];
    if (mounted) {
      setState(() {
        categrios = updated;
        if (curindex >= categrios.length) curindex = 0;
      });
    } else {
      categrios = updated;
    }
  }

  @override
  void dispose() {
    AppPreferences.instance.preferredTopics.removeListener(
      _updatePreferredTopics,
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeCubit()..gethomeData(),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        drawer: _buildDrawer(context),
        appBar: AppBar(
          leading: Builder(
            builder: (context) => IconButton(
              tooltip: appText(context, 'Open menu', 'فتح القائمة'),
              icon: CircleIcons(icon: Icons.menu, iconColor: Colors.white),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          actions: [
            CircleIcons(icon: Icons.search, iconColor: Colors.white),
            CircleIcons(icon: Icons.notifications, iconColor: Colors.white),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                appText(context, 'Home', 'الرئيسية'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: AppSizes.spaceSm),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    bool isSelected = curindex == index;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          curindex = index;
                        });

                        if (categrios[index] == "All") {
                          context.read<HomeCubit>().gethomeData();
                        } else {
                          context.read<HomeCubit>().getSearchData(
                            query: categrios[index],
                          );
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        padding: EdgeInsets.symmetric(
                          vertical: 5,
                          horizontal: 20,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusPill,
                          ),
                          //...........................color
                          color: isSelected
                              ? AppColors.accent
                              : Theme.of(context).colorScheme.surface,
                          border: Border.all(
                            color: isSelected ? AppColors.accent : Colors.black,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            _categoryName(context, categrios[index]),
                            style: TextStyle(
                              fontSize: 16,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (BuildContext context, int index) {
                    return SizedBox(width: AppSizes.spaceSm);
                  },
                  itemCount: categrios.length,
                ),
              ),
              SizedBox(height: AppSizes.spaceMd),
              Row(
                children: [
                  Text(
                    appText(context, 'News for you', 'أخبار تهمك'),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight(600)),
                  ),
                  Spacer(),
                  Text(
                    appText(context, 'Show more', 'عرض المزيد'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight(600),
                      color: AppColors.linkBlue,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              Expanded(
                child: BlocBuilder<HomeCubit, HomeState>(
                  builder: (context, state) {
                    if (state is HomeLoading) {
                      return Center(child: CircularProgressIndicator());
                    }
                    if (state is HomeFailure) {
                      return Center(child: Text(state.msg));
                    }
                    if (state is HomeSucces) {
                      return ListView.separated(
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.articleDetails,
                                arguments: state.data[index],
                              );
                            },
                            child: Row(
                              children: [
                                Expanded(
                                  child: Hero(
                                    tag: state.data[index].heroTag,
                                    child: Image.network(
                                      state.data[index].image ??
                                          "https://th.bing.com/th/id/OIP.Cbepn0SAKri0wBo1AqAoUwHaHa?w=138&h=180&c=7&r=0&o=7&dpr=1.3&pid=1.7&rm=3",
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return Icon(
                                              Icons.image,
                                              color: Colors.red,
                                            );
                                          },
                                    ),
                                  ),
                                ),
                                SizedBox(width: AppSizes.spaceSm),
                                Expanded(
                                  flex: 2,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        state.data[index].auther ??
                                            "News source",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight(600),
                                        ),
                                      ),
                                      SizedBox(height: AppSizes.spaceXxs),
                                      Text(
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        state.data[index].titel ??
                                            state.data[index].description ??
                                            "Description",
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight(600),
                                        ),
                                      ),
                                      SizedBox(height: AppSizes.space2xs),
                                      Align(
                                        alignment: AlignmentGeometry.centerEnd,
                                        child: Text(
                                          state.data[index].data ?? "Date",
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight(600),
                                            color: AppColors.date,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ValueListenableBuilder(
                                  valueListenable:
                                      FavoritesStore.instance.articles,
                                  builder: (context, _, _) {
                                    final isSaved = FavoritesStore.instance
                                        .contains(state.data[index]);
                                    return IconButton(
                                      tooltip: appText(
                                        context,
                                        isSaved
                                            ? 'Remove saved article'
                                            : 'Save article',
                                        isSaved
                                            ? 'إزالة من المحفوظات'
                                            : 'حفظ المقال',
                                      ),
                                      icon: AnimatedSwitcher(
                                        duration: const Duration(
                                          milliseconds: 220,
                                        ),
                                        transitionBuilder: (child, animation) =>
                                            ScaleTransition(
                                              scale: animation,
                                              child: child,
                                            ),
                                        child: Icon(
                                          isSaved
                                              ? Icons.bookmark
                                              : Icons.bookmark_border,
                                          key: ValueKey(isSaved),
                                          color: AppColors.accent,
                                        ),
                                      ),
                                      onPressed: () => FavoritesStore.instance
                                          .toggle(state.data[index]),
                                    );
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                        separatorBuilder: (context, index) => Divider(),
                        itemCount: state.data.length,
                      );
                    }
                    return SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final user = AuthService().currentUser;
    final name = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!
        : appText(context, 'News Reader', 'قارئ أخبار');
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: AppColors.primary),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                name[0].toUpperCase(),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            accountName: Text(name),
            accountEmail: Text(
              user?.email ??
                  appText(
                    context,
                    'Stay informed every day',
                    'تابع الأخبار أولًا بأول',
                  ),
            ),
          ),
          _drawerItem(
            context,
            Icons.home_outlined,
            appText(context, 'Home', 'الرئيسية'),
            null,
          ),
          _drawerItem(
            context,
            Icons.search,
            appText(context, 'Search news', 'ابحث عن الأخبار'),
            1,
          ),
          _drawerItem(
            context,
            Icons.bookmark_outline,
            appText(context, 'Saved articles', 'المقالات المحفوظة'),
            2,
          ),
          _drawerItem(
            context,
            Icons.person_outline,
            appText(context, 'My profile', 'ملفي الشخصي'),
            3,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline, color: AppColors.primary),
            title: Text(appText(context, 'About Nexora', 'عن Nexora')),
            subtitle: Text(
              appText(
                context,
                'Your daily news in one place',
                'أخبارك اليومية في مكان واحد',
              ),
            ),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Nexora',
              applicationVersion: '1.0.0',
              children: [
                Text(
                  appText(
                    context,
                    'Stay up to date with the stories that matter to you.',
                    'تابع القصص والأخبار المهمة لك.',
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.primary),
            title: Text(appText(context, 'Sign out', 'تسجيل الخروج')),
            onTap: () async {
              await AuthService().signOut();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
                (_) => false,
              );
            },
          ),
          const SizedBox(height: AppSizes.spaceSm),
        ],
      ),
    );
  }

  Widget _drawerItem(
    BuildContext context,
    IconData icon,
    String title,
    int? index,
  ) => ListTile(
    leading: Icon(icon, color: AppColors.primary),
    title: Text(title),
    onTap: () {
      Navigator.pop(context);
      if (index != null) widget.onNavigate?.call(index);
    },
  );
}

String _categoryName(BuildContext context, String category) {
  const arabic = {
    'All': 'الكل',
    'Politic': 'سياسة',
    'Sport': 'رياضة',
    'Education': 'تعليم',
    'Egypt': 'مصر',
    'Politics': 'سياسة',
    'Sports': 'رياضة',
    'Technology': 'تكنولوجيا',
    'Health': 'صحة',
  };
  return appText(context, category, arabic[category] ?? category);
}
