import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class NetworkImagePreview extends StatelessWidget {
  const NetworkImagePreview({
    super.key,
    required this.imageUrl,
    this.width,
    this.fit = BoxFit.contain,
  });

  final double? width;
  final String imageUrl;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: fit,
      width: width,
      placeholder:
          (context, url) => Shimmer.fromColors(
            baseColor: Theme.of(context).colorScheme.surfaceContainer,
            highlightColor: Theme.of(context).colorScheme.primaryContainer,
            direction: ShimmerDirection.ltr,
            child: Container(color: Colors.transparent),
          ),
      errorWidget: (context, url, error) {
        return Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: Theme.of(context).colorScheme.onSurface,
            size: 40.sp,
          ),
        );
      },
    );
  }
}
