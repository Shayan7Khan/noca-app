import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/ui/custom_widgets/shimmers/shimmer.dart';

class ImageContainer extends StatelessWidget {
  final double? height;
  final double? width;
  final double radius;
  final String assets;
  final Color? color;
  final BorderRadiusGeometry? borderRadius;

  /// This is for  local Asset
  final String? url;

  /// This one is for Network Image,
  final BoxFit fit;
//  final

  const ImageContainer(
      {Key? key,
      this.height,
      this.width,
      this.assets = kEventPlaceholder,
      this.radius = 0,
      this.url,
      this.fit = BoxFit.cover,
      this.borderRadius,
      this.color = Colors.transparent})
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    return url.validateNull.isEmpty
        ? SizedBox()
        : ClipRRect(
            borderRadius: borderRadius ?? BorderRadius.zero,
            child: CachedNetworkImage(
              imageUrl: url.validateNull,
              placeholder: (context, url) => MyShimmerEffectUI.rectangular(
                  width: width ?? double.infinity, height: height ?? 150),
              errorWidget: (context, url, error) =>
                  MyShimmerEffectUI.rectangular(
                width: width ?? double.infinity,
                height: height ?? 150,
              ),
              height: height,
              width: width,
              fadeInDuration: const Duration(milliseconds: 100),
              fit: fit,
            ),
          );
  }
}
