import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/repo/conversation_repository/conversation_repository.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/other/clear_cache_button.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/custom_widgets/other/top_status_widget.dart';
import 'package:noca/ui/screens/chat_section/conversation/conversation_view_model.dart';
import 'package:noca/ui/screens/chat_section/conversation/widgets/archived_chat_tile.dart';
import 'package:noca/ui/screens/chat_section/conversation/widgets/conversation_section.dart';
import 'package:noca/ui/screens/chat_section/conversation/widgets/fab_button_widget.dart';
import 'package:noca/ui/screens/chat_section/conversation/widgets/search_bar.dart';
import 'package:noca/ui/screens/chat_section/group_chat/widgets/filter_chips.dart';
import 'package:provider/provider.dart';

class ConversationView extends StatefulWidget {
  const ConversationView({super.key});

  @override
  State<ConversationView> createState() => _ConversationViewState();
}

class _ConversationViewState extends State<ConversationView> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => ConversationViewModel(context),
      child: Consumer<ConversationViewModel>(
        builder: (context, model, child) {
          /// Check if there's archived data
          bool hasArchieveData = model.archivedCount > 0;

          return CustomProgressIndicator(
            isLoading: _isLoading(model),
            child: Scaffold(
              backgroundColor: kBackgroundColor,
              appBar: SearchBarWidget(viewModel: model),
              body: Stack(
                children: [
                  Column(
                    children: [
                      const Divider(
                          height: 1, thickness: 2, color: kCyanBlueColor),
                      TopStatusWidget(status: model.topStatus),
                      ConversationFilterChips(conversationViewModel: model),
                      SizedBox(height: 10.h),
                      if (hasArchieveData) ArchivedChatTileWidget(model: model),
                      Expanded(
                        child: RefreshIndicator(
                          key: model.refreshIndicatorKey,
                          onRefresh: () async {
                            await model.handleOnRefresh();
                          },
                          child: ConversationSection(model: model),
                        ),
                      ),
                      if (model.isLoadingMoreChats) const ProgressIndicator(),
                      // Add minimum height to ensure refresh indicator works
                      if (model.isLoadingMoreChats)
                        SizedBox(
                            height: MediaQuery.of(context).size.height * 0.02),

                      /// Bottom spacing
                      SizedBox(
                          height: MediaQuery.of(context).size.height * 0.01),
                    ],
                  ),
                  // Clear Cache Button (debug only)
                  Positioned(
                    bottom: 16,
                    left: 16,
                    child: ClearCacheButton(
                      onClear: () async {
                        final conversationRepo =
                            locator<ConversationRepository>();
                        await conversationRepo.clearCache();
                        model.clearLocalData();
                        model.init(forceReload: true);
                      },
                    ),
                  ),
                ],
              ),
              // FAB for new conversation
              floatingActionButton: FabWithOptions(viewModel: model),
            ),
          );
        },
      ),
    );
  }

  bool _isLoading(ConversationViewModel model) =>
      !(model.isConversationLoaded && model.isGroupDataGet) &&
      model.state == ViewState.busy;
}

class ProgressIndicator extends StatelessWidget {
  const ProgressIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 20.h),
      child: const SpinKitFadingCircle(color: kPrimaryColor, size: 50),
    );
  }
}
