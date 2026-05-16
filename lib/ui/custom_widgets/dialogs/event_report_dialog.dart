import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';

class EventReportDialog extends StatefulWidget {
  const EventReportDialog({
    super.key,
    required this.eventId,
    required this.eventTitle,
    required this.onSubmit,
  });

  final int eventId;
  final String eventTitle;
  final Function(String reason) onSubmit;

  @override
  State<EventReportDialog> createState() => _EventReportDialogState();
}

class _EventReportDialogState extends State<EventReportDialog> {
  String? selectedReason;
  final List<String> reportReasons = [
    'Inappropriate content',
    'Spam or misleading',
    'Violence or harassment',
    'False information',
    'Copyright violation',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Container(
        padding: EdgeInsets.zero,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header section with grey background
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                // ignore: deprecated_member_use
                color: kGrayColor.withOpacity(0.1),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16.r),
                  topRight: Radius.circular(16.r),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.report_outlined,
                    color: kRedColor,
                    size: 24.sp,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      'Report Event',
                      style: titleTextStyle.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: kGrayColor,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close,
                      size: 20.sp,
                      color: kGrayColor,
                    ),
                  ),
                ],
              ),
            ),
            // Content section with white background
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: kWhiteColor,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16.r),
                  bottomRight: Radius.circular(16.r),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Event: ${widget.eventTitle}',
                    style: bodyTextStyle1.copyWith(
                      fontSize: 14.sp,
                      color: kGrayColor,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    'Please select a reason for reporting this event:',
                    style: bodyTextStyle1.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: kBlackColor,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  ...reportReasons.map((reason) => _buildReasonOption(reason)),
                  SizedBox(height: 24.h),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            side: BorderSide(color: kGrayColor),
                          ),
                          child: Text(
                            'Cancel',
                            style: bodyTextStyle1.copyWith(
                              fontSize: 14.sp,
                              color: kGrayColor,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: selectedReason != null
                              ? () {
                                  widget.onSubmit(selectedReason!);
                                  Navigator.of(context).pop();
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimaryColor,
                            foregroundColor: kWhiteColor,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                          ),
                          child: Text(
                            'Submit Report',
                            style: bodyTextStyle1.copyWith(
                              fontSize: 14.sp,
                              color: kWhiteColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReasonOption(String reason) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: RadioListTile<String>(
        value: reason,
        groupValue: selectedReason,
        onChanged: (value) {
          setState(() {
            selectedReason = value;
          });
        },
        title: Text(
          reason,
          style: bodyTextStyle1.copyWith(
            fontSize: 14.sp,
            color: kBlackColor,
          ),
        ),
        activeColor: kPrimaryColor,
        contentPadding: EdgeInsets.zero,
        dense: true,
      ),
    );
  }
}
