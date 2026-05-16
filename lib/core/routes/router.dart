import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/models/other_models/chat_user_model.dart';
import 'package:noca/core/models/other_models/friends_profile_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/other_models/user_place_model.dart';
import 'package:noca/core/models/responses/create_group_response.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/navigation_observer.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/dialogs/add_update_bio_dialog.dart';
import 'package:noca/ui/custom_widgets/dialogs/add_update_education_dialog.dart';
import 'package:noca/ui/custom_widgets/dialogs/add_update_experience_dialog.dart';
import 'package:noca/ui/custom_widgets/dialogs/confirmation_dialog.dart';
import 'package:noca/ui/custom_widgets/dialogs/delete_confirmation_dialog.dart';
import 'package:noca/ui/custom_widgets/dialogs/friend_request_validation_dialog.dart';
import 'package:noca/ui/custom_widgets/dialogs/general_dialog.dart';
import 'package:noca/ui/custom_widgets/dialogs/interest_dialogue.dart';
import 'package:noca/ui/custom_widgets/dialogs/location_permission_dialog.dart';
import 'package:noca/ui/custom_widgets/dialogs/response_dialogue.dart';
import 'package:noca/ui/custom_widgets/dialogs/update_group_info_dialog.dart';
import 'package:noca/ui/screens/app_updates/update_view.dart';
// import 'package:noca/ui/screens/app_updates/updates.dart';

import 'package:noca/ui/screens/auth_section/forget_password/forgot_pass/forget_password_view.dart';
import 'package:noca/ui/screens/auth_section/forget_password/otp/otp_verification_view.dart';
import 'package:noca/ui/screens/auth_section/login/complete_profile/complete_profile_view.dart';
import 'package:noca/ui/screens/auth_section/login/login_view.dart';
import 'package:noca/ui/screens/auth_section/sign_up/interest/interest_view.dart';
import 'package:noca/ui/screens/auth_section/sign_up/otp/otp_view.dart';
import 'package:noca/ui/screens/auth_section/sign_up/sign_up/sign_up_view.dart';
import 'package:noca/ui/screens/auth_section/sign_up/user_info/user_information_view.dart';
import 'package:noca/ui/screens/chat_section/archiveChat/archive_chats.dart';
import 'package:noca/ui/screens/chat_section/chat/chat_view.dart';
import 'package:noca/ui/screens/chat_section/contacts/contacts_view.dart';
import 'package:noca/ui/screens/chat_section/contacts/share_events/contacts_list_view.dart';
import 'package:noca/ui/screens/chat_section/conversation/conversation_view.dart';
import 'package:noca/ui/screens/chat_section/create_group_chat/create_group_chat_view.dart';
import 'package:noca/ui/screens/chat_section/group_chat/group_chat_view.dart';
import 'package:noca/ui/screens/chat_section/group_chat_detail/group_chat_detail_view.dart';
import 'package:noca/ui/screens/chat_section/new_message/new_message_view.dart';
import 'package:noca/ui/screens/exception_section/errors/custom_error.view.dart';
import 'package:noca/ui/screens/exception_section/errors/error_view.dart';
import 'package:noca/ui/screens/exception_section/no_internet/no_internet_view.dart';
import 'package:noca/ui/screens/feed_section/create_post/create_post_view.dart';
import 'package:noca/ui/screens/feed_section/edit_post/edit_post_view.dart';
import 'package:noca/ui/screens/feed_section/event_preview/event_preview_view.dart';
import 'package:noca/ui/screens/feed_section/feed/feed_view.dart';
import 'package:noca/ui/screens/feed_section/feed/widget/report_dialog.dart';
import 'package:noca/ui/screens/feed_section/pin_location/pin_location_view.dart';
import 'package:noca/ui/screens/feed_section/post_preview/post_preview.dart';
import 'package:noca/ui/screens/friends_section/friends/friends_view.dart';
import 'package:noca/ui/screens/friends_section/friends_profile/friends_profile_view.dart';
import 'package:noca/ui/screens/friends_section/mutual_friend/mutual_friend_screen.dart';
import 'package:noca/ui/screens/map_section/map_view.dart';
import 'package:noca/ui/screens/map_section/widgets/event_dialog.dart';
import 'package:noca/ui/screens/map_section/widgets/mutual_friends_dialog.dart';
import 'package:noca/ui/screens/map_section/widgets/user_info_pop.dart';
import 'package:noca/ui/screens/profile_section/archive_posts/archive_post_screen.dart';
import 'package:noca/ui/screens/profile_section/change_password/change_password_screen.dart';
import 'package:noca/ui/screens/profile_section/edit_profile/edit_profile_view.dart';
import 'package:noca/ui/screens/profile_section/feed_back/feed_back_view.dart';
import 'package:noca/ui/screens/profile_section/notifications/notification_view.dart';
import 'package:noca/ui/screens/profile_section/privacy_policy/privacy_policy_view.dart';
import 'package:noca/ui/screens/profile_section/privacy_policy/terms_and_policy/data_usage.dart';
import 'package:noca/ui/screens/profile_section/privacy_policy/terms_and_policy/terms_condition.dart';
import 'package:noca/ui/screens/profile_section/profile/profile_view.dart';
import 'package:noca/ui/screens/profile_section/profile_setting/profile_setting_view.dart';
import 'package:noca/ui/screens/profile_section/settings/setting_view.dart';
import 'package:noca/ui/screens/root/root_view.dart';
import 'package:noca/ui/screens/search_home_town/search_home_town_view.dart';
import 'package:noca/ui/screens/search_section/search_view.dart';
import 'package:noca/ui/screens/splash/splash_view.dart';
import 'package:noca/ui/screens/welcome/welcome_screen.dart';

import '../../ui/custom_widgets/dialogs/update_personal_info_dialog.dart';
import '../../ui/screens/auth_section/forget_password/new_pass/new_password_view.dart';
import '../models/other_models/user_profile_model.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey =
    GlobalKey<NavigatorState>();

// @immutable
// class AppRouter {
/// GoRouter configuration
final GoRouter _router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  errorBuilder: (context, state) =>
      CustomErrorView(errorDetails: state.error.toString()),
  initialLocation: AppRoutes.splashPath,
  observers: [GoNavigationObserver()],
  routes: [
    ////////////
    ///dialog for add update education
    GoRoute(
        name: 'add_update_education_dialog',
        path: '/add_update_education_dialog',
        pageBuilder: (context, state) {
          Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
          return DialogPage(
            builder: (_) => AddUpdateEducationDialog(
              schoolCtrl: arg['schoolCtrl'],
              degreeCtrl: arg['degreeCtrl'],
              subString: arg['subString'],
              isUpdate: arg['isUpdate'],
              onAdd: arg['onAdd'],
              onDelete: arg['onDelete'],
              onUpdate: arg['onUpdate'],
            ),
          );
        }),

    ///dialog for add update experience
    GoRoute(
        name: 'add_update_experience_dialog',
        path: '/add_update_experience_dialog',
        pageBuilder: (context, state) {
          Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
          return DialogPage(
            builder: (_) => AddUpdateWorkDialog(
              companyCtrl: arg['companyCtrl'],
              jobCtrl: arg['jobCtrl'],
              subString: arg['subString'],
              isUpdate: arg['isUpdate'],
              onAdd: arg['onAdd'],
              onDelete: arg['onDelete'],
              onUpdate: arg['onUpdate'],
            ),
          );
        }),

    ///dialog for add update bio
    GoRoute(
      name: 'add_update_bio_dialog',
      path: '/add_update_bio_dialog',
      pageBuilder: (context, state) {
        Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
        return DialogPage(
          builder: (_) => EditProfileBioDialog(
            viewModel: arg['viewModel'],
          ),
        );
      },
    ),

    ///delete confirmation dialog
    GoRoute(
      name: 'delete_confirmation_dialog',
      path: '/delete_confirmation_dialog',
      pageBuilder: (context, state) {
        Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
        return DialogPage(
          builder: (_) => DeleteConfirmationDialog(
            subString: arg['subString'],
          ),
        );
      },
    ),

    ///update group details
    GoRoute(
        name: 'update_group_details_dialog',
        path: '/update_group_details_dialog',
        pageBuilder: (context, state) {
          Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
          return DialogPage(
            barrierDismissible: false,
            builder: (_) => UpdateGroupInfoDialog(
              viewModel: arg['viewModel'],
            ),
          );
        }),

    ///map info user dialog
    GoRoute(
        name: 'map_info_user_dialog',
        path: '/map_info_user_dialog',
        pageBuilder: (context, state) {
          Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
          return DialogPage(
            barrierDismissible: false,
            isMap: true,
            builder: (_) =>
                MapUserInfoPop(info: arg['info'], onPop: arg['onPop'] ?? () {}),
            useSafeArea: false,
          );
        }),

    ///event dialog map
    GoRoute(
        name: 'event_dialog_map',
        path: '/event_dialog_map',
        pageBuilder: (context, state) {
          Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
          return DialogPage(
            isMap: true,
            barrierDismissible: true,
            builder: (_) => CustomEventDialogeWidget(
              post: arg['post'],
            ),
            useSafeArea: false,
          );
        }),

    ///map info user dialog
    GoRoute(
        name: 'profile_info_dialog',
        path: '/profile_info_dialog',
        pageBuilder: (context, state) {
          Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
          return DialogPage(
            barrierDismissible: false,
            builder: (_) =>
                UpdatePersonalInfoDialog(viewModel: arg['viewModel']),
          );
        }),

    ///map info user dialog
    GoRoute(
        name: 'location_dialog',
        path: '/location_dialog',
        pageBuilder: (context, state) {
          return DialogPage(
            builder: (_) => const LocationDialogue(),
          );
        }),

    ///map info user dialog
    GoRoute(
        name: 'interest_dialog',
        path: '/interest_dialog',
        pageBuilder: (context, state) {
          Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
          return DialogPage(
            builder: (_) => InterestsDialog(
              viewModel: arg['viewModel'],
              interestListItemsLocally: arg['interestList'] ?? [],
              selectedInterestsListFromList: arg['selectedInterestsList'] ?? [],
            ),
          );
        }),

    ///error dialog
    GoRoute(
        name: 'error_dialog',
        path: '/error_dialog',
        pageBuilder: (context, state) {
          Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
          return DialogPage(
            // anchorPoint: Offset(0.5, 0.5),
            builder: (_) => ConfirmationDialog(
              title: arg['title'] ?? '',
              subTitle: arg['subTitle'] ?? '',
              icon: arg['icon'] ?? '',
              okButtonText: arg['okButtonText'] ?? '',
              cancelButtonText: arg['cancelButtonText'] ?? '',
              onPressed: arg['onPressed'] ?? '',
              isIncludeCancelButton: arg['isIncludeCancelButton'] ?? true,
              normalPadding: arg['normalPadding'] ?? false,
            ),
            useSafeArea: false,
          );
        }),

    ///map info user dialog
    GoRoute(
        name: 'nearbyMutualFriendsDialog',
        path: '/nearbyMutualFriendsDialog',
        pageBuilder: (context, state) {
          Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
          return DialogPage(
              builder: (_) => NearbyMutualFriendsDialog(
                    subTitle: arg['subTitle'],
                    title: arg['title'],
                    listOfMutualFriends: arg['listOfMutualFriends'],
                    currentUserId: arg['id'],
                  ));
        }),

    ///response dialog
    GoRoute(
        name: 'responseDialog',
        path: '/responseDialog',
        pageBuilder: (context, state) {
          Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
          return DialogPage(
            barrierDismissible: false,
            builder: (_) => ResponseDialogue(
              title: arg['title'] ?? '',
              subTitle: arg['subTitle'] ?? '',
              imageUrl: arg['imageUrl'] ?? '',
              buttonText: arg['buttonText'] ?? '',
              onPressed: arg['onPressed'] ?? () {},
              isLottie: arg['isLottie'] ?? false,
            ),
          );
        }),

    ///report user/post dialog
    GoRoute(
        name: 'reportUserPostDialog',
        path: '/reportUserPostDialog',
        pageBuilder: (context, state) {
          Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
          return DialogPage(
            builder: (_) => ReportUserPostDialogue(
              id: arg['id'],
              onReportPost: arg['onReportPost'] ?? () {},
              onSelectItem: arg['onSelectItem'] ?? () {},
              reportItemId: arg['reportItemId'] ?? 0,
              userName: arg['userName'] ?? '',
              type: arg['type'] ?? 'User',
            ),
          );
        }),

    ///friend request accept/reject dialogue
    GoRoute(
        name: 'friendRequestAcceptRejectDialog',
        path: '/friendRequestAcceptRejectDialog',
        pageBuilder: (context, state) {
          Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
          return DialogPage(
            barrierDismissible: false,
            builder: (_) => AnimatedContainer(
              duration: const Duration(milliseconds: 700),
              curve: Curves.bounceIn,
              child: RequestValidationDialogue(
                friendImageUrl: arg['friendImageUrl'] ?? '',
                friendName: arg['friendName'] ?? '',
                note: arg['note'] ?? "No notes attached",
                onAccept: arg['onAccept'],
                onReject: arg['onReject'],
                onCodeChange: (arg['onCodeChange'] ?? () {}),
                onPhoneNumberChanged: (arg['onPhoneNumberChanged'] ?? () {}),
                numberDoesntMatch: arg['numberDoesntMatch'] ?? false,
                phoneController:
                    arg['phoneController'] ?? TextEditingController(),
              ),
            ),
          );
        }),

    //////////////////////////////////////////////////////////////////////////////
    /////////////////////////////////////////////////////////////////////////////////
    /////////////////////////////////////////////////////////////////////////////////
    /////÷÷÷/////÷÷÷/////÷÷÷/////÷÷÷/////÷÷÷/////÷÷÷/////÷÷÷/////÷÷÷/////÷÷÷/////÷÷÷
    ///SCREENS WITHOUT NAVIGATION BAR
    ////////÷÷÷/////÷÷÷/////÷÷÷/////÷÷÷/////÷÷÷/////÷÷÷/////÷÷÷/////÷÷÷/////÷÷÷/////÷÷÷
    ///SPLASH WELCOME
    //splash
    GoRoute(
      path: AppRoutes.splashPath,
      builder: (context, state) => const SplashView(),
    ),
    //welcome
    GoRoute(
      path: AppRoutes.welcomePath,
      builder: (context, state) => const WelcomeView(),
    ),

    ///create post view
    GoRoute(
      path: AppRoutes.createPostPath,
      builder: (BuildContext context, GoRouterState state) {
        return CreatePostView();
      },
    ),

    ///edit post view
    GoRoute(
      path: AppRoutes.editPostPath,
      builder: (BuildContext context, GoRouterState state) {
        Map<String, PostModel> args = state.extra as Map<String, PostModel>;
        return EditPostView(post: args['post']!);
      },
    ),

    ///pin location view
    GoRoute(
      path: AppRoutes.pinLocPath,
      builder: (BuildContext context, GoRouterState state) {
        return PinLocationView();
      },
    ),

    ///////""""///////""""///////""""///////""""///////""""
    ///SIGN UP VIEWS
    //////////""""///////""""///////""""///////""""///////""""
    //sign up
    GoRoute(
      path: AppRoutes.signupPath,
      builder: (context, state) => const SignUpView(),
    ),
    //otp
    GoRoute(
        path: AppRoutes.otpPath,
        builder: (context, state) {
          Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
          return VerifySignupOtp(
            id: arg['id'] ?? 0,
            phone: arg['phone'] ?? "",
            isPhoneUpdate: arg['isPhoneUpdate'] ?? false,
            phoneId: arg['phone_id'] ?? 0,
          );
        }),
    //user info
    GoRoute(
      path: AppRoutes.userInfoPath,
      builder: (context, state) => const UserInformationView(),
    ),
    //interest
    GoRoute(
      path: AppRoutes.interestPath,
      builder: (context, state) => const InterestView(),
    ),

    ///////""""///////""""///////""""///////""""
    ///LOGIN VIEWS
    //////////""""///////""""///////""""///////""""
    //login
    GoRoute(
      path: AppRoutes.loginPath,
      builder: (context, state) => const LoginView(),
    ),
    //register phone
    GoRoute(
        path: AppRoutes.regPhonePath,
        builder: (context, state) {
          Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
          return RegisterPhoneView(userId: arg["userId"] ?? 0);
        }),

    ///////""""///////""""///////""""///////""""
    ///FORGOT PASSWORD
    //////////""""///////""""///////""""
    //forgot pass
    GoRoute(
      path: AppRoutes.forgetPassPath,
      builder: (context, state) => const ForgotPasswordView(),
    ),
    //otp verify
    GoRoute(
      path: AppRoutes.otpForgotPath,
      builder: (context, state) {
        Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
        return OtpVerificationView(id: arg['id']);
      },
    ),

    GoRoute(
      path: AppRoutes.newPasswordPath,
      builder: (context, state) {
        Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
        return NewPasswordView(userId: arg['userId']);
      },
    ),

    ///////""""///////""""///////""""///////""""
    ///SEARCH VIEW
    //////////""""///////""""///////""""///////""""
    //search
    GoRoute(
      path: AppRoutes.searchPath,
      builder: (context, state) => const SearchView(),
    ),

    ///////""""///////""""///////""""///////""""
    ///Error Views
    //////////""""///////""""///////""""///////""""
    //custom error
    GoRoute(
        path: AppRoutes.customErrorPath,
        builder: (context, state) {
          Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
          return CustomErrorView(
            errorDetails: arg['errorDetails'],
          );
        }),
    //handle error
    GoRoute(
        path: AppRoutes.errorHandlePath,
        builder: (context, state) {
          Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
          return CustomErrorHandler(
            lottie: arg['lottie'] ?? "",
            subtitle: arg['subtitle'] ?? "",
            title: arg['title'] ?? "",
          );
        }),
    //no Internet
    GoRoute(
      path: AppRoutes.noInternetPath,
      builder: (context, state) => const NoInternet(),
    ),

    // update Page
    GoRoute(
        path: AppRoutes.updateViewDialoguePath,
        builder: (context, state) {
          Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
          return UpdateView(
            onUpdate: arg['onUpdate'] ?? () {},
            onCancel: arg['onCancel'] ??
                () async {
                  await Future.delayed(
                      const Duration(seconds: 2)); // Simulate delay
                  return true; // Return `true` to allow app to continue
                },
          );
        }),

    ///Contacts
    GoRoute(
      path: AppRoutes.contactsPath,
      // parentNavigatorKey: _shellNavigatorKey,
      builder: (BuildContext context, GoRouterState state) {
        return const ContactsView();
      },
    ),

    ///create group chat
    GoRoute(
      path: AppRoutes.createGroupChatPath,
      // parentNavigatorKey: _shellNavigatorKey,
      builder: (BuildContext context, GoRouterState state) {
        Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
        return CreateGroupChatView(
          selectedUsers: arg["selectedUsers"] ?? [],
          postId: arg["postId"],
        );
      },
    ),

    ///group chat
    GoRoute(
      path: AppRoutes.groupChatPath,
      builder: (BuildContext context, GoRouterState state) {
        Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
        return GroupChatView(
          group: arg['group'] as GroupModel?,
          groupId: arg['groupId'] as int?,
        );
      },
    ),

    ///Search HomeTown
    GoRoute(
      path: AppRoutes.searchHomeTownPath,
      builder: (BuildContext context, GoRouterState state) {
        Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
        return SearchPlaceView(
          userPlace: arg['userPlace'] ?? UserPlace.dummyPlace(),
          isUpdate: arg['isUpdate'] ?? false,
          isSignup: arg['isSignup'] ?? false,
          isLiveIn: arg['isLiveIn'] ?? false,
          listOfCities: arg['listOfCities'] ?? [],
        );
      },
    ),

    //share event
    GoRoute(
      path: AppRoutes.shareListPath,
      // parentNavigatorKey: _shellNavigatorKey,
      builder: (BuildContext context, GoRouterState state) {
        Map<String, dynamic> args = state.extra as Map<String, dynamic>;
        return EventShareList(
          addNewMembers: args['addNewMembers'] ?? false,
          isPostGroup: args['isPostGroup'] ?? false,
          post: args['post'],
        );
      },
    ),

    ///event preview
    GoRoute(
      path: AppRoutes.eventPreviewPath,
      builder: (BuildContext context, GoRouterState state) {
        Map<String, dynamic> args = state.extra as Map<String, dynamic>;
        return EventPreview(id: args['id'] ?? 0);
      },
    ),

    ///post preview
    GoRoute(
      path: AppRoutes.postPreviewPath,
      builder: (BuildContext context, GoRouterState state) {
        Map<String, dynamic> args = state.extra as Map<String, dynamic>;
        return PostPreview(id: args['id'] ?? 0);
      },
    ),

    ///mutual friends view
    GoRoute(
      path: AppRoutes.mutualFriendsPath,
      builder: (BuildContext context, GoRouterState state) {
        Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
        return MutualFriendView(
          friend: arg['friends'] ?? FriendsUserDataModel.emptyObject(),
          mutualList: arg['mutualList'] ?? [],
        );
      },
    ),

    ///////""""///////""""///////""""///////""""///////""""///////""""///////""""
    ///SCREENS WITH NAVIGATION BAR
    //////////""""///////""""///////""""///////""""///////""""///////""""///////""""
    ///SHELL ROUTE
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (BuildContext context, GoRouterState state, Widget child) {
        CustomLogger(className: "RouterClass").w(state.fullPath);
        return RootView(state: state, widget: child);
      },
      routes: [
        ///
        ///feed (create post, pin location,edit post,post preview)
        ///
        GoRoute(
          path: AppRoutes.feedPath,
          parentNavigatorKey: _shellNavigatorKey,
          builder: (BuildContext context, GoRouterState state) {
            return const FeedView();
          },
          routes: [
            GoRoute(
              path: AppRoutes.createPostName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (BuildContext context, GoRouterState state) {
                return CreatePostView();
              },
            ),
            GoRoute(
              path: AppRoutes.pinLocName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (BuildContext context, GoRouterState state) {
                return PinLocationView();
              },
            ),
            GoRoute(
              path: AppRoutes.editPostName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (BuildContext context, GoRouterState state) {
                Map<String, PostModel> args =
                    state.extra as Map<String, PostModel>;
                return EditPostView(post: args['post']!);
              },
            ),
            GoRoute(
              path: AppRoutes.postPreviewName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (BuildContext context, GoRouterState state) {
                Map<String, dynamic> args = state.extra as Map<String, dynamic>;
                return PostPreview(id: args['id'] ?? 0);
              },
            ),
            // //share event
            // GoRoute(
            //   path: AppRoutes.shareListName,
            //   parentNavigatorKey: _shellNavigatorKey,
            //   builder: (BuildContext context, GoRouterState state) {
            //     Map<String, dynamic> args = state.extra as Map<String, dynamic>;
            //     return EventShareList(
            //       addNewMembers: args['addNewMembers'] ?? false,
            //       isPostGroup: args['isPostGroup'] ?? false,
            //       post: args['post'],
            //     );
            //   },
            // ),
            //event Preview
            GoRoute(
              path: AppRoutes.eventPreviewName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (BuildContext context, GoRouterState state) {
                Map<String, dynamic> args = state.extra as Map<String, dynamic>;
                return EventPreview(id: args['id'] ?? 0);
              },
            ),
          ],
        ),

        ///
        ///frinds (friends profile, mutual friends)
        ///
        GoRoute(
          parentNavigatorKey: _shellNavigatorKey,
          path: AppRoutes.friendsPath,
          builder: (BuildContext context, GoRouterState state) {
            Map<String, int?>? args = state.extra as Map<String, int?>;
            return FriendsView(tabIndex: args['tabIndex'] ?? 0);
          },
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.friendsProfileName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (BuildContext context, GoRouterState state) {
                Map<String, dynamic> arg = state.extra as Map<String, dynamic>;

                return FriendsProfileView(
                  userId: arg['userId'],
                  isRequestReceived: arg["isRequestReceived"] ?? "false",
                  isRequested: arg['isRequested'] ?? "false",
                );
              },
            ),
            GoRoute(
              path: AppRoutes.mutualFriendsName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (BuildContext context, GoRouterState state) {
                Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
                return MutualFriendView(
                  friend: arg['friends'] ?? FriendsUserDataModel.emptyObject(),
                  mutualList: arg['mutualList'] ?? [],
                );
              },
            ),
          ],
        ),

        ///
        ///map
        ///
        GoRoute(
          path: AppRoutes.mapPath,
          parentNavigatorKey: _shellNavigatorKey,
          builder: (BuildContext context, GoRouterState state) {
            return const MapView();
            // return const TestMapView();
          },
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.eventPreviewName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (BuildContext context, GoRouterState state) {
                Map<String, dynamic> args = state.extra as Map<String, dynamic>;
                return EventPreview(id: args['id'] ?? 0);
              },
            ),
          ],
        ),

        ///
        ///conversation (chat)
        ///
        GoRoute(
          path: AppRoutes.conversationPath,
          parentNavigatorKey: _shellNavigatorKey,
          builder: (BuildContext context, GoRouterState state) {
            return const ConversationView();
          },
          routes: <RouteBase>[
            ///chat
            GoRoute(
              path: AppRoutes.chatName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (BuildContext context, GoRouterState state) {
                Map<String, ChatUser> args =
                    state.extra as Map<String, ChatUser>;
                return ChatView(user: args['user']!);
              },
            ),

            //archive chat
            GoRoute(
              path: AppRoutes.archiveChatName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (context, state) {
                Map<String, dynamic> args = state.extra as Map<String, dynamic>;
                return ArchieveChatView(
                  model: args['viewModel'],
                );
              },
            ),

            ///new message
            GoRoute(
              path: AppRoutes.newMessageName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (BuildContext context, GoRouterState state) {
                return const NewMessageView();
              },
            ),

            ///Contacts
            GoRoute(
              path: AppRoutes.contactsName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (BuildContext context, GoRouterState state) {
                Map<String, dynamic> args = state.extra as Map<String, dynamic>;
                return ContactsView(
                  addNewMembers: args['addNewMembers'] ?? false,
                  alreadyMembers: args['alreadyMembers'] ?? <User>[],
                  isPostGroup: args['isPostGroup'] ?? false,
                  postRespondants: args['postRespondants'] ?? <TargetUser>[],
                );
              },
            ),

            //post Respondents

            ///create group chat
            GoRoute(
              path: AppRoutes.createGroupChatName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (BuildContext context, GoRouterState state) {
                Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
                return CreateGroupChatView(
                  selectedUsers: arg["selectedUsers"] ?? [],
                  postId: arg["postId"],
                );
              },
            ),

            ///group chat
            GoRoute(
              path: AppRoutes.groupChatName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (BuildContext context, GoRouterState state) {
                Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
                return GroupChatView(
                  group: arg['group'] as GroupModel?,
                  groupId: arg['groupId'] as int?,
                );
              },
            ),

            ///group detail
            GoRoute(
              path: AppRoutes.groupDetailName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (BuildContext context, GoRouterState state) {
                Map<String, dynamic> arg = state.extra as Map<String, dynamic>;
                return GroupChatDetailView(
                  group: arg['group'],
                  editGroup: arg['editGroup'] ?? false,
                  addNewMembers: arg['addNewMembers'] ?? false,
                );
              },
            ),
          ],
        ),

        ///
        ///profile (change-Password,profile-Setting,feedback,notification,privacy-policy,settings,search place)
        ///
        GoRoute(
          path: AppRoutes.profilePath,
          parentNavigatorKey: _shellNavigatorKey,
          builder: (BuildContext context, GoRouterState state) {
            return const ProfileView();
          },
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.changePassName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (context, state) {
                return const ChangePasswordView();
              },
            ),
            GoRoute(
              parentNavigatorKey: _shellNavigatorKey,
              path: AppRoutes.profileSettingName,
              builder: (context, state) {
                return const ProfileSettingView();
              },
            ),
            GoRoute(
              path: AppRoutes.archivedPostName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (context, state) {
                return const ArchivedPostsScreen();
              },
            ),
            GoRoute(
              path: AppRoutes.feedbackName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (context, state) {
                return const FeedBackView();
              },
            ),
            GoRoute(
              path: AppRoutes.notificationName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (context, state) {
                return const NotificationView();
              },
            ),
            GoRoute(
              path: AppRoutes.editProfileName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (context, state) {
                return const EditProfileView();
              },
            ),
            GoRoute(
              path: AppRoutes.privacyName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (context, state) {
                return const PrivacyPolicyView();
              },
            ),
            GoRoute(
              path: AppRoutes.settingName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (context, state) {
                return const SettingsView();
              },
            ),
            GoRoute(
              path: AppRoutes.policyName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (context, state) {
                return const PrivacyPolicyView();
              },
            ),
            GoRoute(
              path: AppRoutes.termAndConditionName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (context, state) {
                return const TermConditionsScreen();
              },
            ),
            GoRoute(
              path: AppRoutes.dataUsageName,
              parentNavigatorKey: _shellNavigatorKey,
              builder: (context, state) {
                return const DataUsageScreen();
              },
            ),
          ],
        ),
      ],
    ),
  ],
);

GoRouter get router => _router;
// }
BuildContext? get getContext {
  final context = router.routerDelegate.navigatorKey.currentContext;
  print(
      '🔍 Router - getContext called, returning: ${context != null ? 'valid context' : 'null context'}');
  return context;
}
