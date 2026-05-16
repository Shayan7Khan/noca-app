import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/figma_dimension.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/custom_widgets/animation/animated_opacity_container.dart';
import 'package:noca/ui/screens/splash/splash_view_model.dart';
import 'package:provider/provider.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});
  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return ChangeNotifierProvider(
      create: (BuildContext context) => SplashViewModel(this, context),
      child: Consumer<SplashViewModel>(
        builder: (context, model, child) => Scaffold(
          key: model.scaffoldKey,
          body: Container(
            padding: EdgeInsets.only(bottom: 30.h),
            height: size.height,
            width: size.width,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  stops: [0.1, 0.9],
                  colors: [kSandyBrownColor, kPrimaryColor]),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                ///expand
                Expanded(flex: 1, child: Container()),

                ///animation
                OpacityAnimatedContainer(
                    animationDuration: model.animationDuration,
                    opacity: model.containerOpacity,
                    child:
                        Image.asset(kAppIconImage, height: 55.h, width: 52.w)),

                8.0.heightSizeBox,

                ///image
                Image.asset(kAppLogoImage, width: 204.w, height: 88.h),
                // .animate(delay: const Duration(milliseconds: 300))
                // .flip(delay: const Duration(milliseconds: 200)),

                ///expand
                Expanded(flex: 1, child: Container()),

                ///noca app ©
                Text(
                  'Noca app © ${DateTime.now().year}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: kWhiteColor,
                        fontWeight: FontWeight.w600,
                        height: 16.94.toFigmaHeight(14),
                      ),
                )
                // .animate(delay: const Duration(milliseconds: 200))
                // .flip(delay: const Duration(milliseconds: 100)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
