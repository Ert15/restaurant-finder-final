import 'package:flutter/material.dart';

/// A network picture that never crashes on a missing / broken url.
class RestaurantImage extends StatelessWidget {
  const RestaurantImage({
    super.key,
    required this.url,
    this.width,
    this.height,
  });

  final String? url;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final address = url;
    final placeholder = Container(
      width: width,
      height: height,
      color: Colors.grey.shade300,
      child: const Icon(Icons.restaurant, size: 48, color: Colors.grey),
    );
    if (address == null || address.isEmpty) return placeholder;
    return Image.network(
      address,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => placeholder,
    );
  }
}
