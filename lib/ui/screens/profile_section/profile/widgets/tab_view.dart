import 'package:flutter/material.dart';
import 'package:noca/ui/screens/profile_section/profile/profile_view_model.dart';
import 'package:noca/ui/screens/profile_section/profile/widgets/about.dart';
import 'package:noca/ui/screens/profile_section/profile/widgets/post_section.dart';
import 'package:provider/provider.dart';

class ProfileTabViewWidget extends StatelessWidget {
  const ProfileTabViewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileViewModel>(
      builder: (context, model, child) => TabBarView(
        controller: model.tabController,
        children: [
          UserPostsSection(viewModel: model),
          ProfileAboutSection(viewModel: model),
        ],
      ),
    );
  }
}
