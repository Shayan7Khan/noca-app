import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/extensions/int.extension.core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/other_models/chat_user_model.dart';
import 'package:noca/core/models/other_models/nearby_friends_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/shimmers/list_shimmer.dart';
import 'package:noca/ui/screens/map_section/map_view_model.dart';

class MapBottomSheet extends StatefulWidget {
  const MapBottomSheet({super.key, required this.viewModel});
  final MapViewModel viewModel;

  @override
  State<MapBottomSheet> createState() => _MapBottomSheetState();
}

class _MapBottomSheetState extends State<MapBottomSheet>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  late ScrollController friendsScrollController;
  late ScrollController eventsScrollController;

  @override
  initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
    friendsScrollController = ScrollController();
    eventsScrollController = ScrollController();
    tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    tabController.dispose();
    friendsScrollController.dispose();
    eventsScrollController.dispose();
    super.dispose();
  }

  DraggableScrollableController bottomSheetScrollController =
      DraggableScrollableController();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      maxChildSize: 0.75,
      initialChildSize: 0.10,
      minChildSize: 0.08,
      expand: false,
      controller: bottomSheetScrollController,
      builder: (BuildContext context, ScrollController scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          child: Container(
            width: MediaQuery.of(context).size.width,
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            decoration: BoxDecoration(
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(25.r))),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Draggable sheet handle
                SizedBox(
                  height: 61.h,
                  child: Center(
                    child: Container(
                      height: 5.h,
                      width: 74.w,
                      decoration: const BoxDecoration(color: kGainsColor),
                    ),
                  ),
                ),

                /// TabBar
                PreferredSize(
                  preferredSize: Size.fromHeight(50.h),
                  child: TabBar(
                    tabs: [
                      Tab(
                        child: Text(
                          'Friends',
                          style: headingTextStyle.copyWith(
                            fontSize: 18.sp,
                            color: tabController.index == 0
                                ? kPrimaryColor
                                : kNileBlueColor,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          'Events',
                          style: headingTextStyle.copyWith(
                            fontSize: 18.sp,
                            color: tabController.index == 1
                                ? kPrimaryColor
                                : kNileBlueColor,
                          ),
                        ),
                      ),
                    ],
                    controller: tabController,
                    indicatorColor: kPrimaryColor,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicatorWeight: 3.h,
                    labelColor: kPrimaryColor,
                    dividerColor: kAntiFlashWhite,
                    unselectedLabelColor: kNileBlueColor,
                  ),
                ),

                tabController.index == 0
                    ? _buildUserList() // Use dedicated scroll controller
                    : _buildEventList(),

                // SizedBox(height: 10.h),

                /// TabBarView
                // SizedBox(
                //   height: 1.sh,
                //   width: 335.w,
                //   child: TabBarView(
                //     controller: tabController,
                //     physics: NeverScrollableScrollPhysics(),
                //     children: [
                //       _buildUserList(), // Make sure this is a scrollable widget
                //       _buildEventList(scrollController),
                //     ],
                //   ),
                // ),
              ],
            ),
          ),
        );
      },
    );
  }

  _buildUserList() {
    return !widget.viewModel.friendsDataLoaded
        ? const ListShimmer()
        // as one user in the list is current user
        : widget.viewModel.friendList.length == 1
            ? buildEmptyFriendsTextWidget(context)
            : buildFriendsListViewWidget();
  }

  /// A widget that builds a list of events.
  ///
  /// This widget is used in the [MapScreen] to display a list of events. It
  /// uses a [SingleChildScrollView] to ensure that the list is scrollable.
  /// The list is built using a [ListView.separated] and the items are separated
  /// by a [Divider] with a height of 0.
  ///
  /// The list items are built using a [ListTile] and contain the following:
  ///
  /// * A [NetworkImageWidget] with the event image.
  /// * A [Text] widget with the event title, which is truncated to 2 lines.
  /// * A [Row] widget with an [SvgPicture] of a calender and a [Text] widget
  ///   with the event date.
  ///
  /// The widget takes no arguments and returns a [Widget].
  Widget _buildEventList() {
    return widget.viewModel.eventList.isEmpty
        ? buildEmptyEventsTextWidget(context)
        : ListView.separated(
            controller: eventsScrollController,
            physics: NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: widget.viewModel.eventList.length,
            separatorBuilder: (BuildContext context, int index) {
              return Divider(height: 0);
            },
            itemBuilder: (BuildContext context, int index) => ListTile(
              onTap: () {
                // reset bottom sheet to initial size
                bottomSheetScrollController.animateTo(
                  0.1,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
                // First navigate to event location on map (zoom in to show individual marker)
                widget.viewModel.navigateToEvent(index);
                //open event pop up
                widget.viewModel.openEventPopUp(index);
              },
              horizontalTitleGap: 25.w,
              contentPadding: EdgeInsets.zero,
              // contentPadding: EdgeInsets.only(bottom: 8.0), // Adds space below the title
              leading: NetworkImageWidget(
                isGroup: true,
                url: widget.viewModel.eventList[index].image ?? "",
                height: 45.h,
                width: 45.w,
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    // "AWS - Conferences",
                    widget.viewModel.eventList[index].eventTitle ?? "",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  SizedBox(height: 8.h),
                ],
              ),

              subtitle: Row(
                children: [
                  SvgPicture.asset(kCalenderSvg,
                      height: 13.45.h, width: 13.45.w),
                  SizedBox(width: 3.36.w),
                  Text(widget.viewModel.eventList[index].createdAt ?? "",
                      // "24 Dec 2024, 2:30 PM",
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontSize: 10.sp)),
                ],
              ),
            ),
          );
  }

  ///Returns a [Padding] with a centered [Text] widget, used to indicate
  ///that there are no friends nearby when the [widget.viewModel.friendList] is empty.
  Padding buildEmptyFriendsTextWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(15.w),
      child: Center(
          child: Text("No friends nearby",
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center)),
    );
  }

  Padding buildEmptyEventsTextWidget(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(15.w),
      child: Center(
          child: Text("No events nearby",
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center)),
    );
  }

  ///friends list
  Widget buildFriendsListViewWidget() {
    return ListView.builder(
        padding: EdgeInsets.zero,
        controller: friendsScrollController,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: widget.viewModel.friendList.length,
        shrinkWrap: true,
        itemBuilder: (BuildContext context, int index) {
          return widget.viewModel.friendList[index].id ==
                  locator<AuthService>().userProfile?.id.validateNull
              ? emptyBox()
              : buildUserTileWidget(index, context);
        });
  }

  Container emptyBox() => Container();

  Widget buildUserTileWidget(int index, BuildContext context) {
    return Column(
      children: [
        ListTile(
          tileColor: kWhiteColor,
          contentPadding: EdgeInsets.zero,
          title: buildTitleWidget(index),
          subtitle: buildSubTitleWidget(index, context),
          leading: buildLeadingWidget(index, context),
          trailing: buildTrailingWidget(index, context),
          horizontalTitleGap: 20.w,
          onTap: () {
            // reset bottom sheet to initial size
            bottomSheetScrollController.animateTo(
              0.1,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );

            /// map navigate to this user
            widget.viewModel.navigateToUser(index);

            //open user info pop up
            widget.viewModel
                .openUserInfoPopUp(widget.viewModel.friendList[index]);

            // GoRouter.of(context).push(
            //     AppRoutes.friendsPath + AppRoutes.friendsProfilePath,
            //     extra: {
            //       "userId": widget.viewModel.friendList[index].id.validateNull,
            //     });
          },
        ),
        const Divider(height: 0),
      ],
    );
  }

  /// Builds a trailing widget for a list tile, which is a gesture detector
  /// containing a circle avatar with a send icon. When tapped, it navigates
  /// to the chat screen for the selected friend, passing the friend's data
  /// to the chat view.
  ///
  /// The widget uses the `NearbyFriend` object from the `model.friendList`
  /// at the specified `index` to construct a `ChatUser` object, which is then
  /// used to navigate to the chat screen using `GoRouter`.
  ///
  /// - Parameters:
  ///   - index: The index of the friend in the `friendList`.
  ///   - context: The build context in which the widget is built.
  Widget buildTrailingWidget(int index, BuildContext context) {
    return GestureDetector(
      onTap: () {
        ///user object
        NearbyFriend user = widget.viewModel.friendList[index];

        ///chat user obj
        ChatUser chatUser = ChatUser(
            id: user.id.validateNull,
            firstName: user.firstName.validateNull,
            imageUrl: user.imageUrl.validateNull,
            lastName: user.lastName.validateNull);

        ///go to chat screen
        // Get.to(ChatView(user: chatUser));
        GoRouter.of(context).push(
            "${AppRoutes.conversationPath}${AppRoutes.chatPath}",
            extra: {"user": chatUser});
      },
      child: CircleAvatar(
        backgroundColor: kSecondaryColor,
        foregroundColor: kTransparentColor,
        radius: 17.r,
        child: Center(
          child: Image.asset(kSendImage,
              color: kWhiteColor, width: 13.w, height: 13.h),
        ),
      ),
    );
  }

  GestureDetector buildLeadingWidget(int index, BuildContext context) {
    return GestureDetector(
      onTap: () {
        GoRouter.of(context)
            .push(AppRoutes.friendsPath + AppRoutes.friendsProfilePath, extra: {
          "userId": widget.viewModel.friendList[index].id.validateNull
        });
      },
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              NetworkImageWidget(
                url: widget.viewModel.friendList[index].imageUrl.validateNull,
                height: 30.h,
                width: 30.w,
              ),
              Positioned(
                top: -8,
                right: -8,
                child: Image.asset(
                    widget.viewModel.friendList[index].isBestFriend == "true"
                        ? kBestFriendImage
                        : widget.viewModel.friendList[index].isFriend == "true"
                            ? kFriendImage
                            : kFofImage,
                    width: 20.w,
                    height: 20.h),
              ),
            ],
          ),
          SizedBox(height: 5),
          Text(
            widget.viewModel.isActive(index)
                ? "Live"
                : "${widget.viewModel.friendList[index].timeAgo ?? "Live"}",
            style: bodyTextStyle1.copyWith(
              fontSize: 8.sp,
              color: widget.viewModel.isActive(index)
                  ? kLightOrangeColor
                  : kGreyTextColor,
            ),
          )
        ],
      ),
    );
  }

  RichText buildSubTitleWidget(int index, BuildContext context) {
    return RichText(
      text: TextSpan(
        text:
            '${widget.viewModel.friendList[index].nearbyLocation?.distance?.toStringAsFixed(2)} ${widget.viewModel.friendList[index].nearbyLocation?.unit} ',
        style: bodyTextStyle1.copyWith(fontSize: 10.sp, color: kGreyTextColor),
        children: <TextSpan>[
          TextSpan(
            text: "away",
            style: bodyTextStyle1.copyWith(
              fontSize: 10.sp,
              color: kGreyTextColor,
            ),
          ),
          TextSpan(
            text: " . ",
            style: bodyTextStyle1.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
              color: kGreyTextColor,
            ),
          ),
          TextSpan(
            text: widget.viewModel
                .getRelationType(widget.viewModel.friendList[index]),
            style:
                bodyTextStyle1.copyWith(fontSize: 10.sp, color: kGreyTextColor),
          ),
        ],
      ),

      //
    );
  }

  Text buildTitleWidget(int index) {
    return Text(
      "${widget.viewModel.friendList[index].firstName?.trim()} ${widget.viewModel.friendList[index].lastName?.trim()}"
          .validateNull,
      maxLines: 1,
      style: bodyTextStyle1.copyWith(
        color: kNileBlueColor,
        overflow: TextOverflow.ellipsis,
        fontSize: 14.sp,
        letterSpacing: -0.2,
        height: 1.3.h,
      ),
    );
  }
}
