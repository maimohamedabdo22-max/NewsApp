import 'package:newsapp/core/app_imports.dart';
import 'package:newsapp/features/home/screens/home_screen.dart';
import 'package:newsapp/features/news/screens/search_screen.dart';
import 'package:newsapp/features/news/screens/favorites_screen.dart';
import 'package:newsapp/features/profile/screens/profile_screen.dart';
import 'package:newsapp/features/news/data/services/favorites_store.dart';
import 'package:newsapp/core/services/app_preferences.dart';

class NavBar extends StatefulWidget {
  const NavBar({super.key});

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  @override
  void initState() {
    super.initState();
    FavoritesStore.instance.loadForCurrentUser();
    AppPreferences.instance.load();
  }

  List<Widget> get screens => [
    HomeScreen(onNavigate: (index) => setState(() => currentIndex = index)),
    SearchScreen(),
    FavoritesScreen(),
    ProfileScreen(),
  ];
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[currentIndex],
      bottomNavigationBar: CurvedNavigationBar(
        backgroundColor: Colors.white,
        buttonBackgroundColor: AppColors.accent,
        color: AppColors.primary,
        items: <Widget>[
          Icon(Icons.home, size: 30, color: Colors.white),
          Icon(Icons.search, size: 30, color: Colors.white),
          Icon(Icons.bookmark, size: 28, color: Colors.white),
          Icon(Icons.person, size: 28, color: Colors.white),
        ],
        index: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),
    );
  }
}
