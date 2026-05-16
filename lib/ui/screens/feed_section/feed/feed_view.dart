import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/repo/feed_repository/feed_repository.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/other/event_card.dart';
import 'package:noca/ui/custom_widgets/other/lottie_animate_widget.dart';
import 'package:noca/ui/custom_widgets/other/pop_up_menu.dart';
import 'package:noca/ui/custom_widgets/other/post_card.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/custom_widgets/other/clear_cache_button.dart';
import 'package:noca/ui/custom_widgets/other/section_no_internet_widget.dart';
import 'package:noca/ui/custom_widgets/shimmers/post_shimmer.dart';
import 'package:noca/ui/screens/feed_section/feed/feed_view_model.dart';
import 'package:noca/ui/screens/feed_section/feed/widget/feed_search_bar.dart';
import 'package:noca/ui/custom_widgets/other/top_status_widget.dart';
import 'package:noca/ui/screens/feed_section/feed/widget/hangout_widget.dart';
import 'package:provider/provider.dart';
import 'package:visibility_detector/visibility_detector.dart';

class FeedView extends StatefulWidget {
  const FeedView({super.key});

  @override
  State<FeedView> createState() => _FeedViewState();
}

class _FeedViewState extends State<FeedView>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ChangeNotifierProvider(
      create: (BuildContext context) => FeedViewModel(context),
      child: Consumer<FeedViewModel>(builder: (context, viewModel, child) {
        return CustomProgressIndicator(
          isLoading: viewModel.state == ViewState.busy,
          child: Scaffold(
            backgroundColor: kTransparentColor,
            body: Column(
              children: [
                // Main content
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => viewModel.refreshFeed(),
                    color: const Color(0x00000000),
                    backgroundColor: const Color(0x00000000),
                    strokeWidth: 0,
                    displacement: 0,
                    edgeOffset: 0,
                    child: ListView(
                      controller: viewModel.scrollController,
                      padding: EdgeInsets.zero,
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        /// search bar
                        FeedSearchBar(viewModel: viewModel),

                        /// refresh loader / connectivity status
                        TopStatusWidget(status: viewModel.topStatus),

                        /// create invite card
                        HangoutWidget(viewModel: viewModel),

                        /// posts cards
                        loading(viewModel)
                            ? shimmerList()
                            : hasNoData(viewModel)
                                ? noInternetNoDataWidget()
                                : emptyList(viewModel)
                                    ? emptyPostWidget()
                                    : postList(viewModel, context),

                        /// progress on more post load
                        if (viewModel.isLoadingMorePosts)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 25.h),
                            child: const SpinKitFadingCircle(
                                color: kPrimaryColor, size: 40),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Debug only button for clearing cache
            floatingActionButton: ClearCacheButton(
              onClear: () async {
                final feedRepo = locator<FeedRepository>();
                await feedRepo.clearCache();
                viewModel.init(forceReload: true);
              },
            ),
          ),
        );
      }),
    );
  }

  /// Check if we should show "no data" UI (offline + no cache)
  bool hasNoData(FeedViewModel viewModel) => viewModel.hasNoDataToShow;

  bool emptyList(FeedViewModel viewModel) => viewModel.feedList.isEmpty;

  bool loading(FeedViewModel viewModel) => !viewModel.isPostDataLoaded;

  Widget postList(FeedViewModel viewModel, BuildContext context) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: viewModel.feedList.length,
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      itemBuilder: (BuildContext context, int index) {
        bool isMe = viewModel.isCurrentUserPost(index);
        bool isEvent = viewModel.feedList[index].fkPostTypeId == 4;

        return Column(
          children: [
            isEvent
                ? EventCard(
                    post: viewModel.feedList[index],
                    onTapShowMore: () {
                      viewModel.toggleShowMore(index);
                    },
                    onToggleInterested: () {
                      viewModel.toggleInterested(index);
                    },
                    interestedFriends:
                        viewModel.feedList[index].interestedUsers,
                    onNotInterested: () {
                      viewModel.markEventAsNotInterested(
                        viewModel.feedList[index].id ?? 0,
                      );
                    },
                    onReport: () {
                      // Report
                      GoRouter.of(context)
                          .push("/reportUserPostDialog", extra: {
                        "id": viewModel.feedList[index].id,
                        'onReportPost': (int postId) {
                          viewModel.reportPost(postId);
                        },
                        'onSelectItem': (int index, String title) {
                          viewModel.selectReportItem(index, title);
                        },
                        'reportItemId': viewModel.reportItemId,
                        'userName': viewModel.feedList[index].user
                                .businessProfile?.businessName ??
                            '',
                        'type': 'Post',
                      });
                    },
                    eventReach: (VisibilityInfo info) async {
                      if (info.visibleFraction > 0 &&
                          ifEventNotReached(viewModel, index)) {
                        print("visible fraction is ${info.visibleFraction}");
                        eventReachFunctionality(viewModel, index);
                      }
                    },
                    onRefreshFeed: () {
                      viewModel.getPosts();
                    },
                  )
                : GestureDetector(
                    onTap: () => viewModel.navigateToPostDetails(
                        viewModel.feedList[index].id ?? 0),
                    child: PostCard(
                      isIncludeMessageButton: true,
                      post: viewModel.feedList[index],
                      isMe: isMe,
                      onDelete: () {},
                      onMessageButtonTap: () =>
                          viewModel.feedList[index].fkConversationId != null
                              ? viewModel.navigateToGroupChatScreen(
                                  viewModel.feedList[index].fkConversationId)
                              : viewModel.navigateToChatScreenIfPossible(index),
                      customMenu: postMenu(
                          viewModel, viewModel.feedList[index], context),
                      onJoinButtonTap: () async {
                        // Retrieve group info and navigate to group chat screen
                        await _joinGroupInfoAndNavigate(
                            viewModel, index, context);
                      },
                      onCreateButtonTap: () async {
                        // Prepare the list of users for the group chat
                        List<User> selectedUsers =
                            _getSelectedUsersForGroupChat(viewModel, index);
                        // Log relevant information about the users
                        _logUserRelations(selectedUsers, viewModel);
                        // Navigate to create group chat screen with selected users
                        await _navigateToCreateGroupChat(
                            viewModel, selectedUsers, index, context);
                      },
                    ),
                  ),
          ],
        );
      },
    );
  }

  void eventReachFunctionality(FeedViewModel viewModel, int index) {
    print("event reach event index is $index");
    if (viewModel.feedList.isNotEmpty && index < viewModel.feedList.length) {
      viewModel.eventReach(viewModel.feedList[index].id ?? 0);
      viewModel.feedList[index].isReached = true;
      viewModel.notifyListeners();
    }
  }

  bool ifEventNotReached(FeedViewModel viewModel, int index) =>
      viewModel.feedList.isNotEmpty &&
      index < viewModel.feedList.length &&
      !(viewModel.feedList[index].isReached);

  // Method to handle retrieving group info and navigating to chat screen
  Future<void> _joinGroupInfoAndNavigate(
      FeedViewModel viewModel, int index, BuildContext context) async {
    await viewModel.joinGroup(viewModel.feedList[index].fkConversationId ?? 0);
  }

  List<TargetUser> getInterestedFriends(
      PostModel post, FeedViewModel viewModel) {
    for (var response in post.postResponseList?.validateNull ?? []) {
      if (response.user != null) {
        viewModel.interestedUsers.add(response.user!);
      }
    }
    return viewModel.interestedUsers;
  }

  // Method to create the list of selected users for group chat
  List<User> _getSelectedUsersForGroupChat(FeedViewModel viewModel, int index) {
    return viewModel.feedList[index].postResponseList?.map((e) {
          if (e.user != null) {
            return User.fromTargetUser(e.user!);
          } else {
            return User.emptyObject();
          }
        }).toList() ??
        [];
  }

  // Method to log information about user relationships
  void _logUserRelations(List<User> users, FeedViewModel viewModel) {
    for (var user in users) {
      viewModel.log.w("User: ${user.firstName} ${user.lastName}");
      viewModel.log.w("isFriend: ${user.isFriend}");
      viewModel.log.w("isBestFriend: ${user.isbestFriend}");
      viewModel.log.w("Relation: ${user.relation}");
    }
  }

  // Method to navigate to create a group chat screen
  Future<void> _navigateToCreateGroupChat(FeedViewModel viewModel,
      List<User> selectedUsers, int index, BuildContext context) async {
    await GoRouter.of(context).push(
      AppRoutes.createGroupChatPath,
      extra: {
        "selectedUsers": selectedUsers,
        "postId": viewModel.feedList[index].id,
      },
    );
  }

  Widget postMenu(
      FeedViewModel viewModel, PostModel post, BuildContext context) {
    int userId = post.user.id ?? 0;
    int postId = post.id ?? 0;

    return CustomPopUpMenu(
      title: 'Actions',
      topics: isCurrentUser(userId)
          ? const ["Edit", "Delete", "Add to Archive"]
          : const ["Report", "Block"],
      icons: isCurrentUser(userId)
          ? const [kEditImage, kDeleteIcon, kArchivedIcon]
          : [kDangerImage, kCloseImage],
      action: (val) {
        if (isCurrentUser(userId)) {
          currentUserPopUpActions(val, viewModel, post, context);
        } else {
          otherUserPopUpActions(val, viewModel, postId, context,
              "${post.user.firstName ?? ""} ${post.user.lastName ?? ""}");
        }
      },
      menuIcon: Image.asset(
        kDotVertImage,
        height: 20.h,
        width: 20.w,
        color: kBlackColor,
      ),
    );
  }

  bool isCurrentUser(int userId) =>
      userId == locator<AuthService>().userProfile?.id;

  void otherUserPopUpActions(int val, FeedViewModel viewModel, int postId,
      BuildContext context, String name) {
    {
      if (val == 1) {
        // Report
        GoRouter.of(context).push("/reportUserPostDialog", extra: {
          "id": postId,
          'onReportPost': (int postId) {
            viewModel.reportPost(postId);
          },
          'onSelectItem': (int index, String title) {
            viewModel.selectReportItem(index, title);
          },
          'reportItemId': viewModel.reportItemId,
          'userName': name,
          'type': 'Post',
        });
      } else if (val == 2) {
        // Block
        viewModel.blockPost(postId);
      }
    }
  }

  Future<void> currentUserPopUpActions(int val, FeedViewModel viewModel,
      PostModel post, BuildContext context) async {
    if (val == 1) {
      await GoRouter.of(context)
          .push(AppRoutes.editPostPath, extra: {"post": post});
      viewModel.postLoadingIndex = 0;
      viewModel.getPosts();
    } else if (val == 2) {
      viewModel.deletePost(post.id ?? 0);
    } else {
      GoRouter.of(context).push("/error_dialog", extra: {
        "title": "Archive this Post?",
        "subTitle": archivePostConfirmationText,
        "icon": kArchiveImage,
        "okButtonText": "Archive",
        "cancelButtonText": "No",
        "isIncludeCancelButton": true,
        "onPressed": () {
          viewModel.archivePost(post.id ?? 0);
          GoRouter.of(context).pop();
        }
      });
    }
  }

  Widget emptyPostWidget() {
    return Container(
      height: 460.h,
      padding: EdgeInsets.all(50.h),
      color: kWhiteColor,
      margin: EdgeInsets.symmetric(horizontal: 14.w),
      child: Center(
        child: LottieAnimationWidget(
          file: kLottiePost,
          description: "Feed is empty",
          height: 200.h,
          width: 200.w,
        ),
      ),
    );
  }

  Widget noInternetNoDataWidget() {
    return const SectionNoInternetWidget(sectionName: "posts");
  }

  Widget shimmerList() {
    return Column(
      children: List.generate(4, (index) => const PostShimmer()),
    );
  }
}
