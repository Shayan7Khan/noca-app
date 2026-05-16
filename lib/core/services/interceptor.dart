import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/router.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/extensions/int.extension.core.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/local_storage_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/dialogs/auth_dialog.dart';

class TokenInterceptor extends Interceptor {
  final log = CustomLogger(className: 'TokenInterceptor');
  final _localStorageService = locator<LocalStorageService>();
  // ignore: unused_field
  final Dio _dio;
  TokenInterceptor(this._dio);
  late final RequestOptions requestOptions;

  @override
  Future onRequest(RequestOptions? options, handler) async {
    log.d('@Interceptor.onRequest: Dio Request $options');
    if (options != null) requestOptions = options;
    return handler.next(options!);
  }

  @override
  Future onResponse(Response response, handler) async {
    try {
      if (response.data['error'].toString().contains("Unauthorized!")) {
        locator<AuthService>().isLogin = false;
        _localStorageService.accessToken = null;
        // HiveBoxes().deleteAllBoxes();
        GoRouter.of(getContext!).go(AppRoutes.loginPath);
      }
      if (response.statusCode != 200) {
        int statusCode = response.statusCode.validateNull;
        //handle error type
        if (response.data['error'] is String) {
          log.w("on Response");
          await _handleErrorType(
              statusCode, response.data['error'], handler, response);
          handler.resolve(response);
        } else {
          handler.resolve(response);
        }
      } else {
        handler.resolve(response);
      }
    } catch (e) {
      log.e(e);
    }
  }

  @override
  void onError(DioException err, handler) {
    // if (err.response?.statusCode == 401) {
    //   // Log or handle the error (e.g., refresh token logic)
    //   // Optionally, pass a custom error message
    //   err.error = 'Unauthorized access. Please check your credentials.';
    // }
    // handler.next(err);

    log.d('@Interceptor.onError: Dio Error ${err.response}');
    // get_x.Get.snackbar('Request Failed', err.message);
    log.w("OnError");
    log.w(err.response?.data['error']);

    int statusCode = err.response?.statusCode ?? 500;

    ///
    ///handle error type
    _handleErrorType(statusCode, err.response?.data['error'], handler, null);

    ///resolve
    super.onError(err, handler);
    handler.resolve(
      Response(
          requestOptions: requestOptions,
          data: {'error': err.message},
          statusCode: statusCode),
    );
  }

  _handleErrorType(int statusCode, String msg, handler, response) async {
    ///
    log.e(
        "@handleErrorType \n statusCode  ==========> $statusCode \n message     ==========> $msg");

    if (msg.contains("timed out")) {
      GoRouter.of(getContext!).go(AppRoutes.noInternetPath);
    } else if (statusCode == 500 || statusCode == 502) {
      // GoRouter.of(getContext!).replace( AppRoutes.noInternetPath);
      GoRouter.of(getContext!).go(AppRoutes.errorHandlePath, extra: {
        "lottie": kLottieServerError,
        "title": "Server Error",
        "subtitle":
            "Server failed to complete the request because server encountered an error...",
      });
    } else if (statusCode == 401) {
      // GoRouter.of(getContext!)
      //     .push(AppRoutes.customErrorPath, extra: {"errorDetails": msg});
      locator<AuthService>().isLogin = false;
      _localStorageService.accessToken = null;

      // handler.resolve(
      //   Response(
      //       requestOptions: requestOptions,
      //       data: {
      //         'error': msg,
      //         'success': false,
      //       },
      //       statusCode: statusCode),
      // );
    } else if (statusCode == 403) {
      if (msg.contains("locked") || msg.contains("blocked")) {
        locator<AuthService>().isLogin = false;
        _localStorageService.accessToken = null;
        // handler.resolve(
        //   Response(
        //       requestOptions: requestOptions,
        //       data: {
        //         'error': msg,
        //         'success': false,
        //       },
        //       statusCode: statusCode),
        // );
        // await GoRouter.of(getContext!).push("/error_dialog", extra: {
        //   "title": "Account Blocked",
        //   "subTitle": msg,
        //   "icon": "$kFriendsUrl/warning1.png",
        //   "okButtonText": "Ok",
        //   "cancelButtonText": "No",
        //   "isIncludeCancelButton": false,
        //   "onPressed": () {
        //     // GoRouter.of(getContext!).pop();
        //     GoRouter.of(getContext!).go(AppRoutes.loginPath);
        //   }
        // });
        // GoRouter.of(getContext!).go(AppRoutes.loginPath);
      }

      if (msg.contains("deleting group")) {
        showDialog(
            context: getContext!,
            builder: (context) => AuthDialog(
                title: 'Error',
                message: msg,
                onTap: () {
                  // getContext!.pop();
                }));
        // GoRouter.of(getContext!)
        //     .push(AppRoutes.customErrorPath, extra: {"errorDetails": msg});
      }

      // showDialog(
      //     context: getContext!,
      //     builder: (context) => AuthDialog(
      //         title: 'Error',
      //         message: msg,
      //         onTap: () {
      //           // getContext!.pop();
      //         }));
      // GoRouter.of(getContext!)
      //     .push(AppRoutes.customErrorPath, extra: {"errorDetails": msg});
    } else if (statusCode == 404) {
      if (msg.contains("User doesn't exist")) {
        ///
        // HiveBoxes().deleteAllBoxes();
        locator<AuthService>().isLogin = false;
        _localStorageService.accessToken = null;

        ///going to login
        // HiveBoxes().deleteAllBoxes();
        GoRouter.of(getContext!).go(AppRoutes.loginPath);
      } else {
        handler.resolve(response);
      }

      // GoRouter.of(getContext!)
      //     .push(AppRoutes.customErrorPath, extra: {"errorDetails": msg});
    } else if (statusCode == 409) {
      log.w("msg is $msg");
      //show dialog for conflicts
      // GoRouter.of(getContext!).push("/error_dialog", extra: {
      //   "title": "Error",
      //   "subTitle": msg,
      //   "icon": "$kLoginUrl/incorrect_credentials.png",
      //   "okButtonText": "Ok",
      //   "cancelButtonText": "No",
      //   "isIncludeCancelButton": false,
      //   "onPressed": () {
      //     if (GoRouter.of(getContext!).canPop()) {
      //       GoRouter.of(getContext!).pop();
      //     }
      //   }
      // });
      handler.resolve(response);
    }
  }
}
