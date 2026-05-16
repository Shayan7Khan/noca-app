import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';

class EventNotInterestedDialog extends StatefulWidget {
  final String eventTitle;
  final Function(String reason) onConfirm;

  const EventNotInterestedDialog({
    super.key,
    required this.eventTitle,
    required this.onConfirm,
  });

  @override
  State<EventNotInterestedDialog> createState() =>
      _EventNotInterestedDialogState();
}

class _EventNotInterestedDialogState extends State<EventNotInterestedDialog> {
  final TextEditingController _reasonController = TextEditingController();
  final List<String> _commonReasons = [
    "Not my type of event",
    "Too far away",
    "Wrong time",
    "Already have plans",
    "Not interested in the topic",
    "Too expensive",
    "Other"
  ];
  String _selectedReason = "Not my type of event";

  @override
  void initState() {
    super.initState();
    _reasonController.text = _selectedReason;
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 12.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
          maxWidth: MediaQuery.of(context).size.width * 0.85,
        ),
        padding: EdgeInsets.all(16.w),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(
                    Icons.event_busy,
                    color: kPrimaryColor,
                    size: 24.sp,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      "Mark as Not Interested",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: kSquidInkColor,
                          ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, color: kGreyTextColor),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),

              SizedBox(height: 10.h),

              // Event title
              Text(
                "Event: ${widget.eventTitle}",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: kNileBlueColor,
                      fontWeight: FontWeight.w500,
                    ),
              ),

              SizedBox(height: 14.h),

              // Reason selection
              Text(
                "Why are you not interested?",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: kSquidInkColor,
                    ),
              ),

              SizedBox(height: 10.h),

              // Common reasons
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: _commonReasons.map((reason) {
                  final isSelected = _selectedReason == reason;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedReason = reason;
                        if (reason != "Other") {
                          _reasonController.text = reason;
                        } else {
                          _reasonController.text = "";
                        }
                      });
                    },
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: isSelected ? kPrimaryColor : kBackgroundColor,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: isSelected ? kPrimaryColor : kGreyColor,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        reason,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isSelected ? kWhiteColor : kNileBlueColor,
                              fontWeight: isSelected
                                  ? FontWeight.w500
                                  : FontWeight.w400,
                            ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              SizedBox(height: 14.h),

              // Custom reason input
              if (_selectedReason == "Other") ...[
                Text(
                  "Please specify:",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: kGreyTextColor,
                      ),
                ),
                SizedBox(height: 6.h),
                TextField(
                  controller: _reasonController,
                  decoration: InputDecoration(
                    hintText: "Enter your reason...",
                    hintStyle:
                        TextStyle(color: kGreyTextColor, fontSize: 14.sp),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(color: kGreyColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(color: kPrimaryColor),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                  ),
                  maxLines: 2,
                  style: TextStyle(fontSize: 14.sp),
                ),
              ],

              SizedBox(height: 16.h),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        "Cancel",
                        style: TextStyle(
                          color: kGreyTextColor,
                          fontSize: 16.sp,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: CustomButton(
                      maximumSize: Size(double.infinity, 45.h),
                      onPressed: () {
                        final reason = _reasonController.text.trim().isNotEmpty
                            ? _reasonController.text.trim()
                            : _selectedReason;
                        widget.onConfirm(reason);
                        Navigator.of(context).pop();
                      },
                      text: "Confirm",
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
