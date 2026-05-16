import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/extensions/figma_dimension.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';

// ignore: must_be_immutable
class ReportUserPostDialogue extends StatefulWidget {
  ReportUserPostDialogue({
    super.key,
    required this.id,
    required this.reportItemId,
    required this.onSelectItem,
    required this.onReportPost,
    required this.userName,
    required this.type,
  });
  final int id;
  int reportItemId;
  String userName;
  String type;
  final void Function(int index, String title) onSelectItem;
  final void Function(int postId) onReportPost;

  @override
  State<ReportUserPostDialogue> createState() => _ReportUserPostDialogueState();
}

class _ReportUserPostDialogueState extends State<ReportUserPostDialogue> {
  @override
  Widget build(BuildContext context) {
    return Container(
      // height: MediaQuery.of(context).size.height * 0.56,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.r), color: kWhiteColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          buildHeader(context),
          buildSubHeadingWidget(context, widget.userName),
          SizedBox(height: 20.h),
          Wrap(
            spacing: 10.w,
            runSpacing: 10.h,
            children: [
              buildReportElementWidget(context, "Fake Account", 1),
              buildReportElementWidget(context, "Hate Speech", 2),
              buildReportElementWidget(context, "Violence", 3),
              buildReportElementWidget(context, "Spam", 4),
              // buildReportElementWidget(context, "Violence", 5),
              // repeated chip removed
              buildReportElementWidget(context, "Scammer", 5),
              buildReportElementWidget(context, "Intellectual Property", 6),
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: kTransparentColor,
                radius: 8.r,
                foregroundColor: kPrimaryColor,
                child: const Icon(Icons.info),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  "If someone is in danger, call emergency, please do not wait.",
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(height: 1.4, color: kSlateGrayColor),
                ),
              )
            ],
          ),
          SizedBox(height: 20.h),
          CustomButton(
              onPressed: widget.reportItemId != invalidReportItemId
                  ? () {
                      GoRouter.of(context).pop();
                      widget.onReportPost(widget.id);
                    }
                  : null,
              text: "Report"),
        ],
      ),
    );
  }

  Widget buildReportElementWidget(
      BuildContext context, String title, int index) {
    return GestureDetector(
      onTap: () {
        setState(() {
          widget.onSelectItem(index, title);
          widget.reportItemId = index;
          // widget.viewModel.selectReportItem(index, title);
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 21.w, vertical: 10.h),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50.r),
            color: widget.reportItemId == index
                ? kPrimaryColor
                : kBackgroundColor),
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w400,
                color:
                    widget.reportItemId == index ? kWhiteColor : subtitleColor,
              ),
        ),
      ),
    );
  }

  buildSubHeadingWidget(BuildContext context, String userName) {
    // print(userName);
    return Text(
      userName,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: kGreyTextColor,
            letterSpacing: -0.28,
          ),
    );
  }

  Row buildHeader(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(
        "Report a ${widget.type}",
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontSize: 18.sp,
            color: kSquidInkColor,
            height: 21.78.toFigmaHeight(18)),
      ),
      Expanded(child: Container()),
      IconButton(
        icon: const Icon(Icons.close),
        onPressed: () => GoRouter.of(context).pop(),
      ),
    ]);
  }
}
