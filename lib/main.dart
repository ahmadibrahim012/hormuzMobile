import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:secondapp/provider/registration_provider.dart';
import 'package:secondapp/provider/login_provider.dart';
import 'package:secondapp/provider/product_provider.dart';
import 'pages/splashPage.dart';
import 'package:secondapp/pages/login.dart';
import 'pages/products_page.dart';
import 'pages/favorite_page.dart';
import 'pages/amazing_videos_screen.dart';
import 'pages/live_channels_screen.dart';
import 'package:secondapp/provider/favorite_provider.dart';
import 'package:secondapp/provider/theme_provider.dart';
import 'package:secondapp/manual_products/arabic_products.dart';
import 'package:secondapp/manual_products/french_products.dart';
import 'package:secondapp/pages/language_dialog.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LoginProvider()),
        ChangeNotifierProvider(create: (_) => RegistrationProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: themeProvider.themeMode,
      home: const SplashPage(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  String _currentLang = 'en';

  Map<String, String> get currentLabels {
    switch (_currentLang) {
      case 'ar':
        return arabicLabels;
      case 'fr':
        return frenchLabels;
      default:
        return {
          'products': 'Products',
          'favorites': 'Favorites',
          'videos': 'Videos',
          'live': 'Live TV',
          'logout': 'Logout',
        };
    }
  }

  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const ProductsPage(),
    const FavoritePage(),
    const AmazingVideosScreen(),
    const LiveChannelsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrentLang();
  }

  ///its run when the widgets are created

  Future<void> _loadCurrentLang() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentLang = prefs.getString('language') ?? 'en';
    });
  }

  void _onItemTapped(int index) async {
    if (index == 4) {
      final shouldLogout = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(currentLabels['logout'] ?? 'Logout'),
          content: Text(
            currentLabels['logout_confirm'] ??
                'Are you sure you want to logout?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(currentLabels['cancel'] ?? 'Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(currentLabels['logout'] ?? 'Logout'),
            ),
          ],
        ),
      );

      if (shouldLogout == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrangeAccent,
        centerTitle: true,
        leading: Consumer<ThemeProvider>(
          builder: (context, themeProvider, _) => IconButton(
            icon: Icon(
              themeProvider.themeMode == ThemeMode.dark
                  ? Icons.dark_mode
                  : Icons.light_mode,
              color: Colors.white,
            ),
            tooltip: 'Toggle Theme',
            onPressed: () {
              themeProvider.toggleThemeMode(
                themeProvider.themeMode == ThemeMode.dark
                    ? ThemeMode.light
                    : ThemeMode.dark,
              );
            },
          ),
        ),
        title: Text(
          currentLabels['hormuz'] ?? 'Hormuz',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          Consumer<ProductProvider>(
            builder: (context, provider, _) {
              return FutureBuilder<SharedPreferences>(
                future: SharedPreferences.getInstance(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox.shrink();

                  final prefs = snapshot.data!;
                  final currentLang = prefs.getString('language') ?? 'en';

                  return IconButton(
                    icon: const Icon(Icons.language, color: Colors.white),
                    onPressed: () async {
                      final selectedLang = await showLanguageDialog(context);
                      if (selectedLang != null) {
                        await prefs.setString('language', selectedLang);
                        Provider.of<ProductProvider>(
                          context,
                          listen: false,
                        ).fetchProducts();
                        setState(() {
                          _currentLang = selectedLang;
                        });
                      }
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
      body: _selectedIndex < _pages.length
          ? _pages[_selectedIndex]
          : const SizedBox.shrink(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.deepOrangeAccent,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.category),
            label: currentLabels['products'],
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.favorite),
            label: currentLabels['favorites'],
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.video_library),
            label: currentLabels['videos'],
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.tv),
            label: currentLabels['live'],
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.logout),
            label: currentLabels['logout'],
          ),
        ],
      ),
    );
  }
}
