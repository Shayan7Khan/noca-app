import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/routes/router.dart';
import 'package:noca/core/settings/settings.meta.dart';
import 'package:noca/core/theme/themes.dart';
import 'package:noca/ui/screens/map_section/map_view_model.dart';
import 'package:provider/provider.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  // global view model for map section
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
        useInheritedMediaQuery: true,
        minTextAdapt: true, // Enables text scaling
        designSize:
            const Size(AppSettings.designWidth, AppSettings.designHeight),
        builder: (context, widget) {
          return MultiProvider(
            providers: [
              ///
              ChangeNotifierProvider(create: (context) => MapViewModel()),

              /// splash view model
            ],
            child:
                Consumer<MapViewModel>(builder: (context, mapViewModel, child) {
              return MaterialApp.router(
                debugShowCheckedModeBanner: AppSettings.debugMood,
                routerConfig: router,
                themeMode: ThemeMode.system,
                title: AppSettings.appName,
                theme: AppThemes().lightTheme(),
              );
            }),
          );
        });
  }
}
