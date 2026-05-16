import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:noca/ui/custom_widgets/other/default_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NetworkImageWidget extends StatelessWidget {
  const NetworkImageWidget({
    super.key,
    required this.url,
    required this.height,
    required this.width,
    this.isGroup = false,
  });
  final String url;
  final double height, width;
  final bool isGroup;

  @override
  Widget build(BuildContext context) {
    return url.isEmpty
        ? DefaultImageContainer(
            isGroup: isGroup,
            height: height,
            width: width,
            iconSize: height < 48.h ? 22.h : 28.h,
          )
        : CircleAvatar(
            radius: (height) / 1.9,
            foregroundColor: Colors.transparent,
            backgroundColor: Colors.transparent,
            backgroundImage: CachedNetworkImageProvider(url),
          );
  }
}
