import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'products_page.dart';
import 'package:secondapp/provider/favorite_provider.dart';
import 'package:secondapp/dialog_helper.dart'; // contains showAppDialog()

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  @override
  Widget build(BuildContext context) {
    final favoriteProvider = Provider.of<FavoriteProvider>(
      context,
      listen: false,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Favorite Products')),
      body: favoriteItems.isEmpty
          ? const Center(child: Text('No favorite products yet.'))
          : ListView.builder(
              itemCount: favoriteItems.length,
              itemBuilder: (context, index) {
                final item = favoriteItems[index];
                final imagePath = item['image'] ?? 'assets/images/Media.jpg';
                final title = item['title'] ?? 'Untitled';
                final id = item['id'] ?? '';

                Widget imageWidget;
                if (imagePath.startsWith('http')) {
                  imageWidget = CachedNetworkImage(
                    imageUrl: imagePath,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const SizedBox(
                      width: 60,
                      height: 60,
                      child: Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (context, url, error) => Image.asset(
                      'assets/images/Media.jpg',
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  );
                } else {
                  imageWidget = Image.asset(
                    imagePath,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                  );
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 16.0),
                          child: imageWidget,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          final result = await favoriteProvider.removeFavorite(
                            id,
                          );

                          await showAppDialog(
                            context: context,
                            title: result?.contains("error") == true
                                ? "Error"
                                : "Success",
                            message: result ?? "Unknown response",
                          );

                          setState(() {
                            favoriteItems.removeAt(index);
                          });
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
