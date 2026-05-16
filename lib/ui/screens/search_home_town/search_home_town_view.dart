import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/other_models/user_place_model.dart';
import 'package:noca/ui/custom_widgets/other/input_text_field.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/screens/search_home_town/search_home_town_view_model.dart';
import 'package:provider/provider.dart';

// ignore: must_be_immutable
class SearchPlaceView extends StatefulWidget {
  const SearchPlaceView({
    super.key,
    this.listOfCities = const [],
    this.userPlace,
    this.isUpdate = false,
    this.isSignup = false,
    this.isLiveIn = false,
  });
  final List<UserPlace> listOfCities;
  final bool isUpdate;
  final bool isSignup;
  final bool isLiveIn;
  final UserPlace? userPlace;
  @override
  State<SearchPlaceView> createState() => _SearchPlaceViewState();
}

class _SearchPlaceViewState extends State<SearchPlaceView> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) =>
          SearchHomeTownViewModel(widget.listOfCities),
      child: Consumer<SearchHomeTownViewModel>(
        builder: (context, viewModel, child) => CustomProgressIndicator(
          isLoading: viewModel.state == ViewState.busy,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: kWhiteColor,
              // leadingWidth: 20.w,
              title: InputTextFormField(
                prefix: SizedBox(width: 0.w),
                autofocus: true,
                hintText: "Search Place",
                obscureText: false,
                includeBorders: false,
                controller: viewModel.searchController,
                onChanged: (val) async {
                  ///if lives in
                  if (widget.isLiveIn) {
                    ///if not empty
                    if (widget.listOfCities.isNotEmpty) {
                      viewModel.findLivesInLocally(val, widget.listOfCities);
                    } else {
                      viewModel.findPlace(val);
                    }
                  } else {
                    // print(result);
                    viewModel.findPlace(val);
                  }
                },
              ),
              leading: IconButton(
                onPressed: () async {
                  GoRouter.of(context).pop(null);
                },
                icon: const Icon(
                  Icons.arrow_back_ios,
                  size: 20,
                  color: kNileBlueColor,
                ),
              ),
            ),
            body: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(), // new
                  child: Column(
                    children: [
                      SizedBox(height: 20.h),

                      ///show add new city
                      if (viewModel.myCitiesSearchList.isEmpty &&
                          viewModel.option == Options.notFound &&
                          viewModel.searchController.text.isNotEmpty)
                        TextButton(
                            onPressed: () async {
                              // viewModel.addNewCity();
                              viewModel.setState(ViewState.busy);
                              await viewModel
                                  .findPlace(viewModel.searchController.text);
                              viewModel.setState(ViewState.idle);
                            },
                            child: Row(
                              children: [
                                const Icon(Icons.add, color: kNileBlueColor),
                                Text(
                                  "Add New City",
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(color: kNileBlueColor),
                                )
                              ],
                            )),

                      ////my cities
                      if (widget.listOfCities.isNotEmpty &&
                          // viewModel.option == Options.myCity &&
                          viewModel.searchController.text.isEmpty)
                        ListView.separated(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            itemBuilder: (context, index) => getMyCitiesTile(
                                context, viewModel, widget.listOfCities[index]),
                            separatorBuilder: (context, index) =>
                                const Divider(height: 0, color: kGreyColor),
                            itemCount: widget.listOfCities.length),

                      ///searched list
                      if (viewModel.myCitiesSearchList.isNotEmpty &&
                          viewModel.option == Options.localSearch)
                        ListView.separated(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            itemBuilder: (context, index) => getMyCitiesTile(
                                context,
                                viewModel,
                                viewModel.myCitiesSearchList[index]),
                            separatorBuilder: (context, index) =>
                                const Divider(height: 0, color: kGreyColor),
                            itemCount: viewModel.myCitiesSearchList.length),

                      // ...widget.listOfCities
                      //     .map((e) => getMyCitiesTile(
                      //         context, viewModel, e.placeName))
                      //     .toList(),

                      ///prediction list
                      if (viewModel.predictions.isNotEmpty &&
                          viewModel.option == Options.search)
                        SizedBox(
                          height: 700.h,
                          child: ListView.separated(
                            shrinkWrap: true,
                            controller: viewModel.scrollController,
                            physics: const BouncingScrollPhysics(), // new
                            itemBuilder: (context, index) {
                              viewModel.log
                                  .w(viewModel.predictions[index].countryName);

                              return getSearchPlaceTile(
                                  context,
                                  viewModel,
                                  viewModel.predictions[index].description ??
                                      "",
                                  viewModel.predictions[index].countryCode ??
                                      "");
                            },
                            separatorBuilder: (context, index) =>
                                const Divider(height: 0, color: kGreyColor),
                            itemCount: viewModel.predictions.length,
                          ),
                        ),
                      //if update then show delete button

                      if (widget.isUpdate &&
                          (viewModel.predictions.isNotEmpty ||
                              viewModel.myCitiesSearchList.isEmpty)) ...[
                        const Align(
                            alignment: Alignment.centerLeft,
                            child: Text("Current city name")),
                        SizedBox(height: 20.h),
                        ListTile(
                          tileColor: kWhiteColor,
                          title: Text("${widget.userPlace?.placeName}"),
                        ),
                        SizedBox(height: 40.h),
                        Center(
                          child: TextButton(
                            onPressed: () async {
                              bool? isDelete = await GoRouter.of(context)
                                  .push("/delete_confirmation_dialog", extra: {
                                "subString":
                                    "City ${widget.userPlace?.placeName}}"
                              }) as bool;

                              if (isDelete) {
                                await viewModel
                                    .deleteCity(widget.userPlace!.id!);

                                GoRouter.of(context).pop();
                              }
                            },
                            child: Text(
                              "Delete City",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                      color: const Color(0xff0D0F23)
                                          .withValues(alpha: .7),
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                      ]
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  ListTile getMyCitiesTile(
      context, SearchHomeTownViewModel viewModel, UserPlace? place) {
    return ListTile(
      onTap: () async {
        ///this is for update lives in
        if (place != null) {
          await viewModel.updateLivesIn(cityId: place.id);
          GoRouter.of(context).pop(place);
        }
      },
      leading: const Icon(Icons.location_on, color: kNileBlueColor),
      tileColor: kWhiteColor,
      minLeadingWidth: 0.w,
      title: Text(place?.placeName ?? "",
          style: Theme.of(context).textTheme.bodyMedium),
    );
  }

  ListTile getSearchPlaceTile(
      context, SearchHomeTownViewModel viewModel, String? title, String name) {
    return ListTile(
      onTap: () async {
        ///if update lives in
        if (widget.isSignup) {
          GoRouter.of(context).pop(title);
        }

        ///lives in
        else if (widget.isLiveIn) {
          ///if livesIn && update live in and city both
          if (widget.isUpdate) {
            await viewModel.updateCity(title ?? "", widget.userPlace!.id!);
          } else {
            //add live in and and city
            await viewModel.addNewCity(title ?? "", isLiveIn: true);
          }
        }

        //update current city (only city)
        else if (widget.isUpdate) {
          await viewModel.updateCity(title ?? "", widget.userPlace!.id!);
        }

        ///add new city
        else {
          await viewModel.addNewCity(title ?? "");
        }
        GoRouter.of(context).pop();
      },
      tileColor: kWhiteColor,
      // leading: CountryFlag.fromCountryCode(
      //   "Pk",
      //   height: 30.h,
      //   width: 30.w,
      //   borderRadius: 5.r,
      // ),
      title: Text(title ?? "", style: Theme.of(context).textTheme.bodyMedium),
    );
  }

  List<String> searchList = [
    "Boulder Clorida, BC , United State",
    "New Your, NY , United State",
    "Los Angeles, LA, United State",
    "Houston, TX, United State",
    "Chicago, IL, United State",
    "Miami, FL, United State",
    "Manhattam, NY, United State",
  ];
}
