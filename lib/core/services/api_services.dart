import 'package:dio/dio.dart';
import 'package:noca/core/config/config.dart';
import 'package:noca/core/models/responses/base_responses/request_response.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/services/interceptor.dart';
import 'package:noca/core/services/local_storage_service.dart';
import 'package:noca/locator.dart';

class ApiServices {
  final log = CustomLogger(className: 'ApiServices');
  final _config = locator<Config>();

  ///launchDio
  Future<Dio> launchDio() async {
    String? accessToken = locator<LocalStorageService>().accessToken;
    log.d(accessToken);
    Dio dio = Dio();

    ///
    ///interceptors for log and api response , request and error
    dio.interceptors.add(LogInterceptor(responseBody: true, requestBody: true));
    dio.interceptors.add(TokenInterceptor(dio));
    dio.options.baseUrl = _config.baseUrl;
    dio.options.headers['Content-Type'] = 'application/json';
    dio.options.headers['accept'] = 'application/json';
    dio.options.headers['Authorization'] = 'Bearer $accessToken';
    dio.options.followRedirects = false;
    dio.options.validateStatus = (s) {
      if (s != null) {
        return s < 500;
      } else {
        return false;
      }
    };
    return dio;
  }

  get({required String endPoint, params}) async {
    Dio dio = await launchDio();
    try {
      final response = await dio.get(
        '${"${_config.baseUrl}/api"}/$endPoint',
        queryParameters: params,
      );

      if (response.statusCode == 200) {
        return RequestResponse.fromJson(response.data);
      } else if (response.statusCode.toString().contains("4")) {
        return RequestResponse(false, {}, error: response.data);
      } else if (response.statusCode == 500) {
        return RequestResponse(false, {}, error: 'Server Error');
      } else {
        return RequestResponse(false, {}, error: response.data);
      }
    } catch (e) {
      return RequestResponse(false, {}, error: 'Error');
    }
  }

  post({required String endPoint, data}) async {
    Dio dio = await launchDio();
    try {
      final response =
          await dio.post('${"${_config.baseUrl}/api"}/$endPoint', data: data);

      if (response.statusCode == 200) {
        return RequestResponse.fromJson(response.data);
      } else if (response.statusCode.toString().contains("4")) {
        return RequestResponse(false, {}, error: response.data);
      } else if (response.statusCode == 500) {
        return RequestResponse(false, {}, error: 'Server Error');
      } else {
        return RequestResponse(false, {}, error: 'Network Error');
      }
    } catch (e) {
      return RequestResponse(false, {}, error: 'Error');
    }
  }

  put({required String endPoint, data, params}) async {
    Dio dio = await launchDio();
    try {
      final response = await dio.put('${"${_config.baseUrl}/api"}/$endPoint',
          data: data, queryParameters: params);
      log.w("api services response ${response.data}");
      if (response.statusCode == 200) {
        return RequestResponse.fromJson(response.data);
      } else if (response.statusCode.toString().contains("4")) {
        log.w("status code is api services ${response.data['error']}");

        return RequestResponse(
          false,
          response.data,
          error: response.data['error'],
        );
      } else if (response.statusCode == 500) {
        return RequestResponse(false, {}, error: 'Server Error');
      } else {
        return RequestResponse(false, {}, error: 'Network Error');
      }
    } catch (e) {
      log.w("catch error ");
      return RequestResponse(false, {}, error: 'Error');
    }
  }

  delete({required String endPoint, params, data}) async {
    Dio dio = await launchDio();
    try {
      final response = await dio.delete('${"${_config.baseUrl}/api"}/$endPoint',
          data: data, queryParameters: params);

      if (response.statusCode == 200) {
        return RequestResponse.fromJson(response.data);
      } else if (response.statusCode.toString().contains("4")) {
        return RequestResponse(false, {}, error: response.statusMessage);
      } else if (response.statusCode == 500) {
        return RequestResponse(false, {}, error: 'Server Error');
      } else {
        return RequestResponse(false, {}, error: 'Network Error');
      }
    } catch (e) {
      return RequestResponse(false, {}, error: 'Error');
    }
  }
}
