// ignore_for_file: curly_braces_in_flow_control_structures

import 'package:flutter/material.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/other_models/user_place_model.dart';
import 'package:noca/core/models/responses/maps_api_response/places_response.dart';
import 'package:noca/core/models/responses/user_profile_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/repo/profile_repository/profile_repository.dart';
import 'package:noca/core/services/location_service.dart';
import 'package:noca/locator.dart';

import '../../../core/services/database_service.dart';

class SearchHomeTownViewModel extends BaseViewModel {
  final log = CustomLogger(className: 'SearchHomeTownViewModel');
  final _dbService = locator<DatabaseService>();
  final _profileRepo = locator<ProfileRepository>();

  Options option = Options.myCity;

  ScrollController scrollController = ScrollController();

  PlaceApiResponse? placeApiResponse;
  List<Predictions> predictions = [];
  List<TextEditingController> listOfHomeControllers = [];
  TextEditingController searchController = TextEditingController();
  final locationService = LocationService();
  final List<UserPlace> listOfCities;

  SearchHomeTownViewModel(this.listOfCities) {
    log.w("@SearchHomeTownViewModel constructor");
    if (listOfCities.isNotEmpty) {
      updateOption(Options.search);
    }
    searchPlace();
  }

  searchPlace() async {
    log.w("@searchPlace");
    if (listOfHomeControllers.isNotEmpty)
      for (var index = 0; index < listOfHomeControllers.length; index++) {
        setState(ViewState.busy);
        placeApiResponse = await findPlace(listOfHomeControllers[index].text);
        predictions.addAll(placeApiResponse?.predictions ?? []);
      }

    // ///
    // if (listOfHomeControllers.isNotEmpty) {
    //   placeApiResponse = await findPlace(listOfHomeControllers[0].text);
    // }
    // predictions = placeApiResponse?.predictions ?? [];
    // ///
    // if (listOfHomeControllers.length > 1) {
    //   placeApiResponse = await findPlace(listOfHomeControllers[1].text);
    // }

    notifyListeners();
  }

  updateOption(Options option) {
    this.option = option;
    notifyListeners();
  }

  ///FIND HOMETOWN
  findPlace(String placeName) async {
    updateOption(Options.search);

    log.w("@findPlace");
    try {
      placeApiResponse = await locationService.placeAutoComplete(placeName);
      if (placeApiResponse == null) return null;

      if (placeApiResponse?.status == "OK") {
        predictions = placeApiResponse?.predictions ?? [];
      }
    } catch (e) {
      log.e("exception findPlace $e");
    }
    // log.w(predictions.first.toJson());
    setState(ViewState.idle);
    notifyListeners();
  }

  Future<NewCityModel?> updateHomeTown(String title) async {
    // assignUserInfoIntoUpdateBody();
    final body = {
      "home_towns": [
        {
          'id': null,
          "name": [title],
        }
      ]
    };
    setState(ViewState.busy);
    final res = await _dbService.updatePlace(body);
    if (res['success']) {
      final homeTown = res['body']['home_towns'] != null
          ? HomeTowns.fromJson(res['body']['home_towns'])
          : null;

      return homeTown!.created![0];
    }
    log.w(res);
    setState(ViewState.idle);
    return null;
  }

  // Future<Created?>
  Future<void> updateLivesIn({int? cityId, String? newCity}) async {
    log.d(cityId);
    // assignUserInfoIntoUpdateBody();
    final body = {
      "place_id": cityId,
      "place_name": newCity,
    };
    setState(ViewState.busy);
    UserProfileResponse res = await _dbService.updateLivesIn(body);
    if (res.success) {
      if (res.profile != null) {
        _profileRepo.updateCachedProfile(res.profile!);
      }
    }
    log.w(res);
    setState(ViewState.idle);
  }

  void findLivesInLocally(String val, List<UserPlace> places) {
    log.w("@findLivesInLocally");
    List<UserPlace> searchList = [];
    if (val.isNotEmpty) {
      for (var index = 0; index < places.length; index++) {
        if (places[index].placeName.contains(val)) {
          searchList.add(places[index]);
        }
      }
    }
    myCitiesSearchList = searchList;
    if (myCitiesSearchList.isEmpty) {
      option = Options.notFound;
    } else {
      option = Options.localSearch;
    }
    notifyListeners();
  }

  List<UserPlace> myCitiesSearchList = [];

  //////////////////
  ///Version 2.0
  Future<void> addNewCity(String title, {bool? isLiveIn}) async {
    setState(ViewState.busy);
    final res = await _dbService.addNewCity(title, isLiveIn: isLiveIn);
    if (res.success) {
      ///
      if (res.profile != null) {
        _profileRepo.updateCachedProfile(res.profile!);
      }
    }
    setState(ViewState.idle);
  }

  Future<void> updateCity(String title, int id) async {
    setState(ViewState.busy);
    final res = await _dbService.updateCity(title, id);
    if (res.success) {
      ///
      if (res.profile != null) {
        _profileRepo.updateCachedProfile(res.profile!);
      }
    }
    setState(ViewState.idle);
  }

  Future<void> deleteCity(int id) async {
    setState(ViewState.busy);
    UserProfileResponse res = await _dbService.deleteHomeTown(id);
    if (res.success) {
      log.d("deleted");
      if (res.profile != null) {
        _profileRepo.updateCachedProfile(res.profile!);
      }
    }
    setState(ViewState.idle);
    notifyListeners();
  }
}

class HomeTowns {
  List<NewCityModel>? created;

  HomeTowns({this.created});

  HomeTowns.fromJson(Map<String, dynamic> json) {
    if (json['created'] != null) {
      created = <NewCityModel>[];
      json['created'].forEach((v) {
        created!.add(NewCityModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (created != null) {
      data['created'] = created!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class NewCityModel {
  int? id;
  int? fkUserId;
  List<String>? placeName;
  String? job;
  String? company;
  String? createdAt;
  String? updatedAt;

  NewCityModel(
      {this.id,
      this.fkUserId,
      this.placeName,
      this.job,
      this.company,
      this.createdAt,
      this.updatedAt});

  NewCityModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['fk_user_id'];
    placeName = json['place_name'].cast<String>();
    job = json['job'].cast<String>();
    company = json['company'].cast<String>();
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['place_name'] = placeName;
    data['job'] = job;
    data['company'] = company;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}

enum Options {
  addNew,
  search,
  myCity,
  notFound,
  localSearch,
  nothing,
}
