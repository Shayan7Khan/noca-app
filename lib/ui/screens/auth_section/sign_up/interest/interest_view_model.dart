import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/others/functions/custom_functions.dart';
import 'package:noca/core/models/body/interest_body.dart';
import 'package:noca/core/models/responses/interest_response.dart';
import 'package:noca/core/models/responses/user_interest_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/core/extensions/list.extension.core.dart';

//T0d0: resolve linter issues (Spellings and camelCase)
//T0d0: make the variables more meaningfull (verb: variables, noun: functions)
class InterestViewModel extends BaseViewModel {
  ///log
  final _log = CustomLogger(className: 'InterestViewModel');

  ///services
  final DatabaseService _dbService = locator<DatabaseService>();
  final AuthService _authService = locator<AuthService>();

  ///lists
  List<int> selectedItems = [];

  ///obj
  UserInterestResponse? response;
  late InterestResponse _interests;
  InterestResponse get interests => _interests;
  InterestBody body = InterestBody();

  ///bool
  bool isInterestDataLoaded = false;
  bool itemSelect = false;
  late BuildContext context;

  ///constructor
  InterestViewModel(this.context) {
    fetchInterests();
  }

  ///get list of interests
  Future<void> fetchInterests() async {
    try {
      _interests = await _dbService.getUserInterest();
      isInterestDataLoaded = true;
    } catch (e, s) {
      _log.e('@InterestViewModel getInterest Exceptions : $e');
      _log.e(s);
    }
    notifyListeners();
  }

  ///updateUerInterest
  Future<void> updateUserInterests() async {
    body.interest = selectedItems;

    try {
      setState(ViewState.busy);
      if (body.interest.isNotEmpty) {
        final InterestResponse response =
            await _dbService.setUserInterest(body);
        if (response.success) {
          _authService;
          welcomeDialogue();
        }
      } else {
        showAuthDialog("Error",
            'No Item Selected or There are No items in the list', context);
      }
    } catch (e) {
      _log.e('@InterestViewModel SetInterest Exceptions : $e');
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  ///welcome dialog
  welcomeDialogue() {
    GoRouter.of(context).push("/responseDialog", extra: {
      'title': kWelcomeToApp,
      'subTitle': kWelcomeDescription,
      'imageUrl': kCompleteImage,
      'buttonText': kGetStarted,
      'onPressed': () {
        GoRouter.of(context).push("/location_dialog");
      },
      'isLottie': false
    });
  }

  ///add Interests In List
  addInterestsInList(int id) {
    itemSelect = !itemSelect;
    if (selectedItems.contains(id)) {
      selectedItems.remove(id);
      return;
    }
    selectedItems.add(id);
    notifyListeners();
  }

  ///toggle interest items
  toggleInterestItem(int index) {
    _interests.interestList[index].itemSelect =
        !_interests.interestList[index].itemSelect;
    notifyListeners();
  }
}
