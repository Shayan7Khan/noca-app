import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class AnimationList extends StatelessWidget {
  const AnimationList({super.key, required this.child, required this.index});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimationConfiguration.staggeredList(
      position: index,
      delay: kDelay,
      child: SlideAnimation(
        duration: kDelay,
        curve: Curves.linear,
        child: ScaleAnimation(
            duration: kDelay,
            curve: Curves.fastLinearToSlowEaseIn,
            child: child),
      ),
    );
  }
}

const kDelay = Duration(milliseconds: 50);
