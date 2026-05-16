//T0d0: Fix linter issues (spelling & camelCase)
///camelCase issue solve
library;

class EndPoints {
  static const onBoardingData = 'onboarding_data';

  ///
  /////////////user
  ///user profile
  static const userProfile = 'v1/users/profile';

  static const homeTown = 'v1/users/homeTowns';
  static const work = 'v1/users/works';
  static const schools = 'v1/users/schools';
  static const updateCreate = 'v1/users/updateOrCreate';

  ///fcm
  static const fcmToken = 'v1/fcm';
  static const clearFcmToken = 'v1/fcm';

  //auth login sign up
  static const login = 'v1/users/signin';
  static const signUp = 'v1/users/signup';

  ///otp
  static const verifyOtp = 'v1/users/verify';
  static const verifyUpdatePhoneOtp = 'v1/users/number/verify';
  static const resendOtp = 'v1/users/otp/resend';
  static const pResendOtp = 'v1/users/password/otp/resend';

  //reset password
  static const resetPasswordVerify = 'v1/users/password/verify';
  static const resetPassword = 'v1/users/password/reset';
  static const changePassword = 'v1/users/password/change';

  ///user info
  static const userInfo = 'v1/users/info';
  static const userInterest = 'v1/users/interest';

  //interest
  static const interestData = 'v1/interests';
  static const genders = 'v1/users/genders';

  ///social auth
  static const loginWithGoogle = 'v1/users/login/google';
  static const loginWithApple = 'v1/users/login/apple';

  ///facebook not used
  static const loginWithFacebook = 'v1/login/facebook';

  ///post
  static const getPosts = 'v1/posts';
  static const createPost = 'v1/posts';
  static const updatePost = 'v1/posts';
  static const deletePost = 'v1/posts';
  static const getPost = 'v1/posts';
  static const reportPost = "v1/users/report/post";
  static const blockPost = "v1/users/block/post";
  static const postsResponse = "v1/posts/response";

  //post type
  static const postType = 'v1/posts/types';
  // Feed Post Types
  static const feedPostType = 'v1/posts/types/all';

  //post visibility option
  static const postVisibility = 'v1/posts/visibility';

  ///friends
  static const addFriend = 'v1/user/friends/add';
  static const acceptRequest = 'v1/user/friends/accept';
  static const rejectRequest = 'v1/user/friends/reject';
  static const cancelRequest = 'v1/user/friends/cancel';
  static const friendsData = 'v1/user/friends';
  static const unFriendUser = 'v1/user/friends';
  static const bestFriend = "v1/user/friends/best";

  ///search users
  static const searchData = 'v1/users/search';

  ///conversation
  static const conversation = 'v1/conversation';

  ///messages
  static const messages = "v1/messages";

  //upload file
  static const uploadFile = "v1/files/upload";
  //update profile image
  static const uploadProfileImage = "v1/user/update-profile";

  //report user
  static const reportUser = "v2/users/report";

  //feedback
  static const feedback = "v1/feedbacks";

  //change Password
  static const updatePassword = "v1/users/password/update";

  //get notifications
  static const notifications = "v1/notifications";

  //nearbyFriends
  static const nearbyFriends = "v1/location";
  //v2 nearby friends and events
  static const nearbyFriendsAndEvents = "v2/location/nearby";

  //register phone
  static const registerPhone = "v1/users/phone_number";

  //update profile
  static const updateProfile = "v1/users/profile";

  //update notification status
  static const notificationStatus = "v1/setting/notification_status";

  //update location statusR
  static const locationStatus = "v1/setting/geographic_location_status";

  //update profile visibility status
  static const profileVisibility = "v1/setting/profile_visibility";

  ///update profile visibility status
  static const messagePrivacy = "v1/setting/message_privacy";

  //get profile visibility status
  static const getNotificationStatus = "v1/setting/get_notification_status";

  //get user data
  static const otherUserProfile = "v1/users/profile";

  // get/update distance Unit
  static const distanceUnitSetting = "v1/setting/distance_unit";

  // get archive chats

  static const archivedConversations = "v2/conversations";

///////////////////////////////////////////////////
  ///
  ///V2
  ///
  static const hometown = 'v2/users/hometown';
  static const profileData = 'v2/users/profileData';
  static const bio = 'v2/users/bio';
  static const info = 'v2/users/info';
  static const mySchool = 'v2/users/schools';
  static const myWork = 'v2/users/works';
  static const interests = 'v2/users/interests';
  static const updateLivesIn = 'v2/users/livesIn';
  static const uploadFileV2 = "v2/files/upload";
  static const groupMessages = "v2/group/message";
  static const removeMember = "v2/group/remove";
  static const addMember = "v2/group/add";
  static const deleteGroup = "v2/group/delete";
  static const createGroup = "v2/group/create";
  static const updateGroup = "v2/group/update";
  static const groupInfo = "v2/group/groupInfo";
  // static const joinGroup = "v2/group/add";
  static const userGroups = "v2/group/userGroup";
  static const leaveGroup = "v2/group/leave";
  static const friendWithFof = "v2/users/friendWithFriendOfFriend";
  static const friendWithFofGroup = "v2/group/getAllUserForGroup";
  static const updateLocationSettings = "v2/setting/location/update";
  static const getLocationSettings = "v2/setting/location/get";
  static const archiveChat = "v2/conversations/archive";
  static const archivePost = "v2/posts/archive";
  static const settings = "v2/settings/get";
  static const toggleEvent = "v2/event/interest";
  static const eventReach = "v2/event/reach";
  static const usersAndGroups = "v2/event/usersAndGroups";

  // Event preferences
  static const markEventNotInterested = "v2/event-preferences/events";
  static const getEventPreferences = "v2/event-preferences/events/preferences";
}
