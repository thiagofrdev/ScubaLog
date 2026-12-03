import 'package:flutter/material.dart';

import '../services.dart';

/// Picture of a dive, downloaded from the file server (nginx container).
class DiveImage extends StatelessWidget {
  final String image; // file name, e.g. "dive_1.jpg"
  final double height;

  const DiveImage({super.key, required this.image, required this.height});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl(image),
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      // While the photo is downloading
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child; // finished
        return _placeholder(context, const CircularProgressIndicator());
      },
      // Safety net: without the photo (or the server), show an icon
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
