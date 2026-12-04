import 'package:flutter/material.dart';

import '../services.dart';

class DiveImage extends StatelessWidget {
  final String image;
  final double height;

  const DiveImage({super.key, required this.image, required this.height});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl(image),
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return _placeholder(context, const CircularProgressIndicator());
      },
      errorBuilder: (context, error, stackTrace) => _placeholder(
        context,
        Icon(
          Icons.scuba_diving,
          size: 48,
          color: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }

  Widget _placeholder(BuildContext context, Widget child) {
    return Container(
      height: height,
      width: double.infinity,
      color: Theme.of(context).colorScheme.primaryContainer,
      alignment: Alignment.center,
      child: child,
    );
  }
}
