import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:secondapp/pages/videos.dart';
import 'package:secondapp/pages/baner.dart';
import 'package:secondapp/pages/product_page_details.dart';
import 'package:secondapp/provider/product_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:secondapp/manual_products/arabic_products.dart';
import 'package:secondapp/manual_products/french_products.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<Map<String, String>> favoriteItems = [];

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  String currentLang = 'en';

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false).fetchProducts();
    });
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      currentLang = prefs.getString('language') ?? 'en';
    });
  }

  final List<String> slideshowImages = [
    'assets/images/p1.jpg',
    'assets/images/p2.jpg',
    'assets/images/p3.jpg',
  ];

  Widget productCard(
    BuildContext context,
    String imagePath,
    String title,
    String description,
    String id,
  ) {
    final bool isFavorite = favoriteItems.any((item) => item['id'] == id);

    Widget imageWidget;

    if (imagePath.startsWith('http')) {
      imageWidget = CachedNetworkImage(
        imageUrl: imagePath,
        width: 100,
        height: 100,
        fit: BoxFit.cover,
        placeholder: (context, url) => const SizedBox(
          width: 100,
          height: 100,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
        errorWidget: (context, url, error) => Image.asset(
          'assets/images/Media.jpg',
          width: 100,
          height: 100,
          fit: BoxFit.cover,
        ),
      );
    } else {
      imageWidget = Image.asset(
        imagePath,
        width: 100,
        height: 100,
        fit: BoxFit.cover,
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProductDetailsPage(
                  imagePath: imagePath,
                  title: title,
                  description: description,
                ),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: imageWidget,
          ),
        ),
        const SizedBox(height: 6),
        Text(title, style: const TextStyle(fontSize: 10)),
        const SizedBox(height: 6),
        OutlinedButton(
          onPressed: () {
            setState(() {
              if (!isFavorite) {
                favoriteItems.add({
                  'title': title,
                  'image': imagePath,
                  'id': id,
                });
              } else {
                favoriteItems.removeWhere((item) => item['id'] == id);
              }
            });
          },
          style: OutlinedButton.styleFrom(
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(8),
          ),
          child: Icon(
            Icons.favorite,
            size: 16,
            color: isFavorite ? Colors.red : Colors.grey,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            SizedBox(
              height: 250,
              width: double.infinity,
              child: PageView.builder(
                itemCount: slideshowImages.length,
                itemBuilder: (context, index) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      slideshowImages[index],
                      fit: BoxFit.fill,
                      width: double.infinity,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.7,
              children: productProvider.products.map((product) {
                return productCard(
                  context,
                  product['image']!,
                  product['title']!,
                  product['description']!,
                  product['id']!,
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const AdBanner(),
          ],
        ),
      ),
    );
  }
}
