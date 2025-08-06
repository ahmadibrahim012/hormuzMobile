import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProductDetailsPage extends StatelessWidget {
  final String imagePath;
  final String title;
  final String description;

  const ProductDetailsPage({
    super.key,
    required this.imagePath,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    Widget imageWidget;
    final TextEditingController _inputController = TextEditingController();

    if (imagePath.startsWith('http')) {
      imageWidget = CachedNetworkImage(
        imageUrl: imagePath,
        fit: BoxFit.cover,
        width: double.maxFinite,
        height: 500,
        placeholder: (context, url) => const SizedBox(
          height: 500,
          child: Center(child: CircularProgressIndicator()),
        ),
        errorWidget: (context, url, error) => Image.asset(
          'assets/images/Media.jpg',
          fit: BoxFit.cover,
          width: double.maxFinite,
          height: 200,
        ),
      );
    } else {
      imageWidget = Image.asset(
        imagePath,
        fit: BoxFit.cover,
        width: double.maxFinite,
        height: 500,
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      resizeToAvoidBottomInset: true, // Important for keyboard handling
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            imageWidget,
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(description, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
