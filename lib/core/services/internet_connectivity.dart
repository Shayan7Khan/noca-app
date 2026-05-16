import 'dart:async';
// import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

class InternetConnectivity {
  late StreamSubscription subscription;
  bool isDeviceConnected = false;

  // checkInternetConnection(BuildContext context) async {
  //   final connectivityResult = await Connectivity().checkConnectivity();
  //   if (connectivityResult == ConnectivityResult.none) {
  //     GoRouter.of(context).push(AppRoutes.noInternetPath);
  //     // Get.to(const NoInternet());
  //   }
  // _listenInternetConnectivity(context);
  // }

  // _listenInternetConnectivity(BuildContext context) {
  //   //subscribe ,listen to a topic when connectivity changed
  //   subscription = Connectivity().onConnectivityChanged.listen(
  //     (ConnectivityResult result) async {
  //       //check device connection
  //       isDeviceConnected = await checkDeviceConnection();
  //       if (!isDeviceConnected) {
  //         // Get.offAll(const NoInternet());
  //         GoRouter.of(context).go(AppRoutes.noInternetPath);
  //       } else {
  //         // Get.offAll(() => const RootScreen());
  //       }
  //     },
  //   );
  // }

  checkDeviceConnection() async {
    return await InternetConnectionChecker.createInstance().hasConnection;
  }
}
