import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/top_status.dart';

class TopStatusWidget extends StatelessWidget {
  final TopStatus status;

  const TopStatusWidget({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    switch (status) {
      case TopStatus.loading:
        return _StatusContainer(
          key: const ValueKey('loading'),
          backgroundColor: Colors.transparent,
          child: _LoadingRow(
            text: "Loading...",
            color: kGreyTextColor,
          ),
        );

      case TopStatus.backOnline:
        return _StatusContainer(
          key: const ValueKey('backOnline'),
          backgroundColor: Colors.transparent,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle_rounded,
                size: 16.sp,
                color: Colors.green[600],
              ),
              SizedBox(width: 8.w),
              Text(
                "Online",
                style: _statusTextStyle(Colors.green[600]!),
              ),
            ],
          ),
        );

      case TopStatus.offline:
        return _StatusContainer(
          key: const ValueKey('offline'),
          backgroundColor: Colors.transparent,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.wifi_off_rounded,
                size: 16.sp,
                color: kGreyTextColor,
              ),
              8.horizontalSpace,
              Text(
                "Offline",
                style: _statusTextStyle(kGreyTextColor),
              ),
            ],
          ),
        );

      case TopStatus.hidden:
        return SizedBox(
          key: const ValueKey('hidden'),
          width: double.infinity,
          height: 4.h,
        );
    }
  }

  TextStyle _statusTextStyle(Color color) {
    return TextStyle(
      fontSize: 13.sp,
      fontWeight: FontWeight.w600,
      color: color,
      letterSpacing: 0.1,
    );
  }
}

class _StatusContainer extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;

  const _StatusContainer({
    super.key,
    required this.child,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 24.h,
      color: backgroundColor,
      alignment: Alignment.center,
      child: child,
    );
  }
}

class _LoadingRow extends StatelessWidget {
  final String text;
  final Color color;

  const _LoadingRow({
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 14.sp,
          width: 14.sp,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        SizedBox(width: 10.w),
        Text(
          text,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: color,
            letterSpacing: 0.1,
          ),
        ),
      ],
    );
  }
}
