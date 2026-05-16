import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/ui/screens/chat_section/conversation/conversation_view_model.dart';

class SearchBarWidget extends StatelessWidget implements PreferredSizeWidget {
  final ConversationViewModel viewModel;

  const SearchBarWidget({Key? key, required this.viewModel}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      scrolledUnderElevation: 0,
      backgroundColor: kWhiteColor,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      title: Container(
        // padding: EdgeInsets.only(left: 16.w),
        margin: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15.r), color: kCyanBlueColor),
        child: TextFormField(
          onFieldSubmitted: (value) => viewModel.onSearchTextChanged(value),
          // onChanged: (val) {
          //   viewModel.searchText = val;
          // },
          controller: viewModel.searchController,
          decoration: InputDecoration(
            fillColor: const Color(0xffF4F5F7),
            prefix: null,
            prefixIcon: Image.asset("$kStaticIconsUrl/search_icon.png",
                width: 18.w,
                height: 18.h,
                color: const Color(0xff7A869A).withValues(alpha: .5)),
            hintText: 'Search for a friend or group.',
            hintStyle: _inputBorder(context).hintStyle?.copyWith(
                height: 2,
                color: const Color(0xff7A869A).withValues(alpha: .5)),
            border: _inputBorder(context).border,
            focusedBorder: _inputBorder(context).border,
            enabledBorder: _inputBorder(context).border,
          ),
          style: subHeadingTextStyle.copyWith(color: kGreyTextColor),
        ),
      ),
      actions: [
        if (viewModel.isSearchStarted)
          IconButton(
            onPressed: () {
              viewModel.resetSearch();
              viewModel.searchconversationList.clear();
              viewModel.searchController.clear();
              viewModel.searchText = '';
              viewModel.handleOnRefresh(isRefresh: true);
            },
            icon: Image.asset(
              kCrossImage,
              width: 20.w,
              height: 20.h,
              color: kBlackColor,
            ),
          )
      ],
    );
  }

  InputDecorationTheme _inputBorder(BuildContext context) =>
      Theme.of(context).inputDecorationTheme.copyWith(
            border: InputBorder.none,
          );

  @override
  Size get preferredSize => const Size.fromHeight(56.0);
}
