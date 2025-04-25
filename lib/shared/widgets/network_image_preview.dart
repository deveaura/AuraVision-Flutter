import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class NetworkImagePreview extends StatelessWidget {
  const NetworkImagePreview({super.key, required this.imageUrl, this.fit});

  final String imageUrl;
  final BoxFit? fit;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: fit ?? BoxFit.contain,
      placeholder:
          (context, url) => Shimmer.fromColors(
            baseColor: Theme.of(context).colorScheme.surfaceContainer,
            highlightColor: Theme.of(context).colorScheme.primaryContainer,
            direction: ShimmerDirection.ltr,
            child: Container(color: Colors.transparent),
          ),
      errorWidget: (context, url, error) {
        return const Center(child: Icon(Icons.broken_image_outlined));
      },
    );
  }
}
