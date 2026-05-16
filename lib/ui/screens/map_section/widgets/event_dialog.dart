import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/buttons/filled_tonal_button.dart';
import 'package:noca/ui/custom_widgets/other/image_container.dart';
import 'package:noca/ui/screens/map_section/map_view_model.dart';
import 'package:provider/provider.dart';

class CustomEventDialogeWidget extends StatefulWidget {
  const CustomEventDialogeWidget({super.key, required this.post});
  final PostModel post;

  @override
  State<CustomEventDialogeWidget> createState() =>
      _CustomEventDialogeWidgetState();
}

class _CustomEventDialogeWidgetState extends State<CustomEventDialogeWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        print("onTap");
        context.pop();
      },
      child: Container(
        color: Colors.transparent,
        child: GestureDetector(
          onTap: () {
            // go to event preview
            GoRouter.of(context).push(AppRoutes.eventPreviewPath, extra: {
              "id": widget.post.id ?? 0,
              "onRefreshFeed": () {
                print("onRefreshFeed");
                print(widget.post.id);
                print("remove marker for event ${widget.post.id}");
                // remove the event from the map markers
                context
                    .read<MapViewModel>()
                    .removeEventFromMap(widget.post.id ?? 0);
              },
            });
          },
          child: Container(
            width: 185.w,
            height: (widget.post.image ?? "").isEmpty ? 46.h : 126.h,
            margin: EdgeInsets.only(
                right: 0.w,
                top: (widget.post.image ?? "").isEmpty ? 170 : 230.h),
            decoration: BoxDecoration(
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  offset: Offset(0, 2.18),
                  blurRadius: 21.82,
                ),
              ],
              borderRadius: BorderRadius.circular(6.17.r),
              color: Colors.white,
            ),
            child: Column(
              children: [
                // if (widget.post.image != null)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(6.17.r),
                        topRight: Radius.circular(6.17.r),
                      ),
                      child: ImageContainer(
                          url: widget.post.image ?? "",
                          // 'https://noca-production-lts.s3.amazonaws.com/files/1739265409Frame%201000004689.png',
                          height: 78.h,
                          width: double.infinity,
                          borderRadius: const BorderRadius.all(Radius.zero)),
                    ),

                    ///
                    Positioned(
                      right: 0.w,
                      top: 0.h,
                      child: IconButton(
                          icon: Container(
                            width: 20.w,
                            height: 20.h,
                            // backgroundColor: Colors.white,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.close_sharp,
                              color: Colors.black,
                              size: 14.sp,
                            ),
                          ),
                          onPressed: () {
                            GoRouter.of(context).pop();
                          }),
                    ),

                    //
                    Positioned(
                      top: 8.h,
                      left: 10.w,
                      child: ContactButton(
                        height: 16.5.h,
                        width: 60.w,
                        imageUrl: kcalenderOutlineImage,
                        title: 'Event',
                        titleFont: 7.sp,
                        iconHeight: 10.43.h,
                        iconWidth: 10.43.w,
                        radius: 4.7.r,
                        onTap: () {},
                      ),
                    ),
                  ],
                ),
                6.0.widthSizeBox,
                Padding(
                  padding: const EdgeInsets.all(8.73),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (widget.post.eventTitle ?? '').toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                            color: kNileBlueColor),
                      ),
                      3.0.heightSizeBox,
                      Row(
                        children: [
                          Image.asset(
                            kcalenderOutlineImage,
                            width: 9.w,
                            height: 9.h,
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
                            child: Text(
                              widget.post.expireAt ?? "",
                              style: GoogleFonts.inter(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w400,
                                  color: kNileBlueColor),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
