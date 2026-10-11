import 'package:flutter/material.dart';

/// Picture of a dive, loaded from assets/images/.
class DiveImage extends StatelessWidget {
  final String image;
  final double height;

  const DiveImage({super.key, required this.image, required this.height});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Image.asset(
      'assets/images/$image',
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      // Safety net: if the file is missing, show an icon instead of an error
      errorBuilder: (context, error, stackTrace) => Container(
        height: height,
        color: colors.primaryContainer,
        child: Icon(
          Icons.scuba_diving,
          size: 48,
          color: colors.onPrimaryContainer,
        ),
      ),
    );
  }
}
