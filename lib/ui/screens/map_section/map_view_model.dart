import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
// Removed unused assets import
import 'package:noca/core/constants/hive_boxes.dart';
import 'package:noca/core/enums/friend_relation.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/models/other_models/map_pop_up_info_model.dart';
import 'package:noca/core/models/other_models/nearby_friends_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/models/responses/maps_api_response/place_address.dart';
import 'package:noca/core/models/responses/maps_api_response/places_response.dart';
import 'package:noca/core/models/responses/nearby_friends_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/repo/map_repository/map_repository.dart';
import 'package:noca/core/repo/profile_repository/profile_repository.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/chat_services.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/core/services/hive_servies.dart';
import 'package:noca/core/services/location_service.dart';
import 'package:noca/core/services/connectivity_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/other/connectivity_snackbar.dart';
import 'package:noca/ui/custom_widgets/dialogs/auth_dialog.dart';
import 'package:noca/ui/screens/map_section/widgets/marker_widget.dart';
// Removed unused math import
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

enum MapState {
  initializing,
  creating,
  ready,
  error,
  disposed,
}

class MapViewModel extends BaseViewModel {
  GoogleMapController? googleMapController;

  ///
  bool friendsDataLoaded = false;

  ///controllers
  DraggableScrollableController draggableScrollableController =
      DraggableScrollableController();

  ///log
  final log = CustomLogger(className: "MapViewModel");

  ///services
  final LocationService _locationService = LocationService();
  final ChatService chatService = locator<ChatService>();
  final AuthService _authService = locator<AuthService>();
  final DatabaseService _dbService = locator<DatabaseService>();
  final ProfileRepository _profileRepo = locator<ProfileRepository>();
  final MapRepository _mapRepository = locator<MapRepository>();
  final ConnectivityService _connectivity = locator<ConnectivityService>();
  StreamSubscription<bool>? _connectivitySubscription;
  HiveServices hiveServices = HiveServices();

  bool isOffline = false;

  AuthService get authService => _authService;

  /// Animation settings
  bool _animationsEnabled = true;
  Duration _animationDuration = const Duration(milliseconds: 300);

  /// Current zoom level
  double _currentZoom = 13.0;

  /// Currently highlighted marker (if any)
  Marker? _currentlyHighlightedMarker;

  /// Original marker that was highlighted (to restore later)
  Marker? _originalHighlightedMarker;

  ///objects
  Timer? timer;
  User? userProfile;
  Position? currentPosition;
  late NearbyFriendsResponse nearbyFriendsResponse;

  // Google Maps markers
  List<Marker> googleMapMarkers = [];

  /// All markers to display on the map
  List<Marker> get allMapMarkers => googleMapMarkers;

  TextEditingController radiusTextController = TextEditingController();
  PlaceApiResponse? placeApiResponse;

  ///double
  double? selectedLocationLatitude;
  double? selectedLocationLongitude;
  String? searchLocationText;
  TextEditingController searchController = TextEditingController();
  bool isLocationSearched = false;

  List<NearbyFriend> users = [];
  List<NearbyFriend> friendList = [];
  List<PostModel> eventList = [];

  bool rippleAnimate = true;
  MapState _mapState = MapState.initializing;
  bool _isCreatingMarkers = false;
// all data + cache + markers prepared
  bool _contextBootstrapDone = false; // context-dependent bootstrap completed
  DateTime? _lastBootstrapAt;
  List<String> selectedFilters = [];
  // Clustering control
  static const int _disableClusterAtZoom = 17;
  bool _clusteringDisabledAtHighZoom = false;
  bool _setupScheduledDuringBuild = false;

  /// Gets the current map state
  MapState get mapState => _mapState;

  /// Checks if the map is ready and controller is available
  bool get isMapReady =>
      _mapState == MapState.ready && googleMapController != null && !disposed;

  /// Checks if we should show the map widget
  bool get shouldShowMap => !disposed;

  /// Checks if the map is ready (for backward compatibility)
  bool get mapReady => _mapState == MapState.ready;

  /// Checks if markers are currently being created
  bool get isCreatingMarkers => _isCreatingMarkers;

  /// Resets the map state to initializing
  void resetMapState() {
    if (!disposed) {
      _mapState = MapState.initializing;
      notifyListeners();
    }
  }

  /// Toggle animations on/off
  void toggleAnimations() {
    _animationsEnabled = !_animationsEnabled;
    log.w("🎬 Animations ${_animationsEnabled ? 'enabled' : 'disabled'}");
    notifyListeners();
  }

  /// Get animation status
  bool get areAnimationsEnabled => _animationsEnabled;

  /// Set animation duration
  void setAnimationDuration(Duration duration) {
    _animationDuration = duration;
    log.w("⏱️ Animation duration set to ${duration.inMilliseconds}ms");
    notifyListeners();
  }

  /// Get current animation duration
  Duration get animationDuration => _animationDuration;

  /// Navigate to user location on map
  void navigateToUser(int index) {
    if (index >= 0 &&
        index < friendList.length &&
        googleMapController != null) {
      final user = friendList[index];
      if (user.nearbyLocation?.latitude != null &&
          user.nearbyLocation?.longitude != null) {
        final latLng = LatLng(
          user.nearbyLocation!.latitude!,
          user.nearbyLocation!.longitude!,
        );
        // Use current zoom level instead of fixed zoom for better context
        final double targetZoom = _currentZoom;

        googleMapController!.animateCamera(
          CameraUpdate.newLatLngZoom(latLng, 21),
        );

        // Highlight the selected user marker
        _highlightSelectedMarker(
            latLng, 'user', user.id?.toString() ?? 'unknown');

        log.w(
            "🗺️ Navigating to user: ${user.firstName} at $latLng with zoom $targetZoom");
      }
    }
  }

  void openEventPopUp(int index) {
    if (index >= 0 && index < eventList.length) {
      final event = eventList[index];

      //open event pop up
      // show event details
      _context?.pushNamed("event_dialog_map", extra: {'post': event});
    }
  }

  /// Navigate to event location on map
  void navigateToEvent(int index) {
    if (index >= 0 && index < eventList.length && googleMapController != null) {
      final event = eventList[index];
      if (event.postLocation?.latitude != null &&
          event.postLocation?.longitude != null) {
        final latLng = LatLng(
          event.postLocation!.latitude!,
          event.postLocation!.longitude!,
        );

        // Use current zoom level instead of fixed zoom for better context
        final double targetZoom = _currentZoom;

        googleMapController!.animateCamera(
          CameraUpdate.newLatLngZoom(latLng, 21),
        );

        // Highlight the selected event marker
        _highlightSelectedMarker(
            latLng, 'event', event.id?.toString() ?? 'unknown');

        log.w(
            "🗺️ Navigating to event: ${event.eventTitle} at $latLng with zoom $targetZoom");
      }
    }
  }

  /// Force clear all marker highlights
  void forceClearMarkerHighlights() {
    if (!disposed) {
      log.w("🌟 Force clearing all marker highlights");

      // Remove current highlight if any
      if (_currentlyHighlightedMarker != null) {
        removeCurrentHighlight();
      }

      // Don't refresh all markers here to prevent loops
      // Just notify listeners to update the UI
      notifyListeners();

      log.w("🌟 Marker highlights cleared without full refresh");
    }
  }

  /// Handle map tap
  void onMapTap(LatLng location) {
    // Check if there's an existing highlight
    if (_currentlyHighlightedMarker != null) {
      log.w("🌟 Removing existing highlight before map tap");
      removeCurrentHighlight();
    }

    log.w(
        "🗺️ Map tapped at: ${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}");
  }

  /// Handle marker selection - zoom in to show individual marker clearly
  void onMarkerSelected(
      LatLng markerPosition, String markerType, String markerId) {
    if (googleMapController != null) {
      // Use current zoom level instead of fixed zoom for better context
      final double targetZoom = _currentZoom;

      googleMapController!.animateCamera(
        CameraUpdate.newLatLngZoom(markerPosition, targetZoom),
      );

      // Highlight the selected marker by making it larger
      _highlightSelectedMarker(markerPosition, markerType, markerId);

      log.w(
          "🗺️ Marker selected: $markerType ($markerId) at ${markerPosition.latitude.toStringAsFixed(4)}, ${markerPosition.longitude.toStringAsFixed(4)} with zoom $targetZoom");
    }
  }

  /// Highlight selected marker by making it more prominent
  Future<void> _highlightSelectedMarker(
      LatLng markerPosition, String markerType, String markerId) async {
    try {
      // If there's already a highlighted marker, remove its highlight first
      if (_currentlyHighlightedMarker != null &&
          _originalHighlightedMarker != null) {
        log.w(
            "🌟 Removing previous marker highlight before highlighting new one");
        removeCurrentHighlight();
      }

      // Find the marker in the current markers list
      final selectedMarker = googleMapMarkers.firstWhere(
        (marker) =>
            marker.position.latitude == markerPosition.latitude &&
            marker.position.longitude == markerPosition.longitude,
        orElse: () => throw Exception('Marker not found'),
      );

      // Create a highlighted version of the marker
      final highlightedMarker =
          await _createHighlightedMarker(selectedMarker, markerType, markerId);

      // Replace original marker in-place so the normal one is not rendered
      final int markerIndex = googleMapMarkers
          .indexWhere((m) => m.markerId.value == selectedMarker.markerId.value);
      if (markerIndex != -1) {
        googleMapMarkers[markerIndex] = highlightedMarker;
      }

      // Store references to currently highlighted marker
      _currentlyHighlightedMarker = highlightedMarker;
      _originalHighlightedMarker = selectedMarker;

      notifyListeners();

      log.w(
          "🌟 Marker highlighted: $markerType ($markerId) - enhanced visibility");

      // Auto-reset only for event selection after 2.5 seconds
      if (markerType.toLowerCase().contains('event')) {
        Timer(const Duration(milliseconds: 2500), () {
          // Ensure we are still highlighting the same marker before resetting
          if (_currentlyHighlightedMarker?.markerId.value ==
              'highlighted_${selectedMarker.markerId.value}') {
            removeCurrentHighlight();
          }
        });
      }
    } catch (e) {
      log.e("Error highlighting marker: $e");
    }
  }

  /// Create a highlighted version of a marker with larger size
  Future<Marker> _createHighlightedMarker(
      Marker originalMarker, String markerType, String markerId) async {
    // Create a larger version of the custom marker icon
    BitmapDescriptor? largerIcon;

    try {
      // Find the original data to recreate the marker with larger size
      if (markerType.toLowerCase().contains('user')) {
        // For user markers, find the friend and create larger icon
        final friend = _findFriendByMarkerId(originalMarker.markerId.value);
        if (friend != null) {
          log.w(
              "🌟 Creating larger custom marker icon for friend: ${friend.firstName}");
          largerIcon = await _createLargerCustomMarkerIcon(friend, true);
        }
      } else if (markerType.toLowerCase().contains('event')) {
        // For event markers, find the event and create larger icon
        final event = _findEventByMarkerId(originalMarker.markerId.value);
        if (event != null) {
          // largerIcon = await _createLargerEventMarkerIcon(event);
        }
      }

      // If we couldn't create a larger icon, use the original
      if (largerIcon == null) {
        largerIcon = originalMarker.icon;
        log.w(
            "🌟 Using original icon for highlighted marker: $markerType ($markerId)");
      } else {
        log.w(
            "🌟 Created larger custom icon for highlighted marker: $markerType ($markerId)");
      }
    } catch (e) {
      log.e("Error creating larger icon: $e");
      // Fallback to original icon
      largerIcon = originalMarker.icon;
    }

    // Keep the same markerId and other props; only override icon/anchor/zIndex
    return originalMarker.copyWith(
      iconParam: largerIcon,
      anchorParam: const Offset(0.5, 1.0),
      zIndexIntParam: 1000,
    );
  }

  /// Remove the currently highlighted marker and restore original
  void removeCurrentHighlight() {
    if (_currentlyHighlightedMarker != null &&
        _originalHighlightedMarker != null) {
      try {
        // Replace highlighted marker with the original using the same markerId
        final int markerIndex = googleMapMarkers.indexWhere((m) =>
            m.markerId.value == _currentlyHighlightedMarker!.markerId.value);
        if (markerIndex != -1) {
          googleMapMarkers[markerIndex] = _originalHighlightedMarker!;
        }

        // Clear the references
        _currentlyHighlightedMarker = null;
        _originalHighlightedMarker = null;

        notifyListeners();

        log.w("🌟 Current marker highlight removed: restored original state");
      } catch (e) {
        log.e("Error removing current marker highlight: $e");
      }
    }
  }

  /// Find friend by marker ID
  NearbyFriend? _findFriendByMarkerId(String markerId) {
    try {
      final friendId = markerId.replaceFirst('friend_', '');
      return friendList.firstWhere(
        (friend) => friend.id?.toString() == friendId,
        orElse: () => throw Exception('Friend not found'),
      );
    } catch (e) {
      log.e("Error finding friend by marker ID: $e");
      return null;
    }
  }

  /// Find event by marker ID
  PostModel? _findEventByMarkerId(String markerId) {
    try {
      final eventId = markerId.replaceFirst('event_', '');
      return eventList.firstWhere(
        (event) => event.id?.toString() == eventId,
        orElse: () => throw Exception('Event not found'),
      );
    } catch (e) {
      log.e("Error finding event by marker ID: $e");
      return null;
    }
  }

  /// Create larger custom marker icon for friends
  Future<BitmapDescriptor> _createLargerCustomMarkerIcon(
      NearbyFriend friend, bool isSelected) async {
    try {
      // Create the widget with larger size and convert to image
      final markerWidget = _buildLargerFriendMarkerWidget(friend, isSelected);
      final imageBytes =
          await _convertWidgetToImage(markerWidget, isSelected: true);

      if (imageBytes != null) {
        return BitmapDescriptor.bytes(imageBytes);
      }
    } catch (e) {
      log.e(
          "Error creating larger custom marker icon for ${friend.firstName}: $e");
    }

    // Fallback to original method
    return _createCustomMarkerIcon(friend, isSelected);
  }

  /// Create larger event marker icon
  Future<BitmapDescriptor> createLargerEventMarkerIcon(PostModel event) async {
    try {
      // Create the widget with larger size and convert to image
      final markerWidget = _buildLargerEventMarkerWidget(event);
      final imageBytes =
          await _convertWidgetToImage(markerWidget, isEventMarker: true);

      if (imageBytes != null) {
        return BitmapDescriptor.bytes(imageBytes);
      }
    } catch (e) {
      log.e(
          "Error creating larger event marker icon for event ${event.id}: $e");
    }

    // Fallback to original method
    return _createEventMarkerIcon(event);
  }

  /// Builds a larger friend marker widget
  Widget _buildLargerFriendMarkerWidget(NearbyFriend friend, bool isSelected) {
    // Use your existing custom marker widgets but with larger size
    return RepaintBoundary(
      // width: isSelected ? 60 : 30, // Larger size for highlighted marker
      // height: isSelected ? 60 : 30,
      // color: Colors.red,
      child: WidgetMarker(
        isMe: friend.id == locator<AuthService>().userProfile?.id,
        isLive: friend.isOnline ?? false,
        timeAgo: friend.timeAgo ?? "0",
        relation: getFriendsType(friend),
        imageUrl: friend.imageUrl ?? "",
        isSelected: isSelected,
      ),
    );
  }

  /// Builds a larger event marker widget
  Widget _buildLargerEventMarkerWidget(PostModel event) {
    // Create a larger event marker widget
    return SizedBox(
      width: 25, // Larger size for highlighted marker
      height: 25,
      child: Image.asset(
        "assets/images/static_icons/map/event_map_icon.png",
        width: 25,
        height: 25,
      ),
    );
  }

  /// Updates the current zoom level
  void updateZoomLevel(double zoom) {
    if (_currentZoom != zoom) {
      _currentZoom = zoom;
      notifyListeners();
    }
  }

  /// Gets the current zoom level
  double get currentZoom => _currentZoom;

  /// Handles map creation errors
  void handleMapError(String error) {
    if (!disposed) {
      log.e("Map error: $error");
      _mapState = MapState.error;
      notifyListeners();
    }
  }

  /// Attempts to recover from map errors
  void recoverFromError() {
    if (!disposed && _mapState == MapState.error) {
      _mapState = MapState.initializing;
      notifyListeners();
    }
  }

  /// Handles camera movement
  void onCameraMove(CameraPosition position) {
    if (!disposed) {
      final double newZoom = position.zoom;

      // Only update if zoom actually changed significantly
      if ((newZoom - _currentZoom).abs() > 0.5) {
        _currentZoom = newZoom;
        log.w("🔍 Zoom changed to: ${_currentZoom.toStringAsFixed(1)}");

        // Update clustering based on zoom level
        _applyClusteringForZoom(_currentZoom);

        // Force cluster recalculation when zoom changes significantly
        if (_clusterManager != null && !_clusteringDisabledAtHighZoom) {
          _forceClusterRecalculation();
        }
      }

      updateZoomLevel(position.zoom);
    }
  }

  /// Handles camera idle
  void onCameraIdle() {
    if (!disposed) {
      // Apply clustering rules based on current zoom when camera stops
      _applyClusteringForZoom(_currentZoom);

      // Ensure clusters are properly updated when camera stops moving
      if (_clusterManager != null && !_clusteringDisabledAtHighZoom) {
        _forceClusterRecalculation();
      }

      notifyListeners();
    }
  }

  /// Starts the ripple animation
  void startRippleAnimation() {
    if (!disposed) {
      rippleAnimate = true;
      notifyListeners();
    }
  }

  /// Stops the ripple animation
  void stopRippleAnimation() {
    if (!disposed) {
      rippleAnimate = false;
      notifyListeners();
    }
  }

  List<Map<String, dynamic>> filterItems = [
    {'label': 'Best Friends', 'relation': "bestFriends"},
    {'label': 'Friends', 'relation': "friends"},
    {'label': 'Friends of Friends', 'relation': "friendsOfFriends"},
  ];

  List<bool> isSelected = [false, false, false];

  ///constructor
  MapViewModel() {
    // doSetup();
  }

  /// Determines the type of relationship with a nearby friend.
  ///
  /// Returns [FriendsRelation.bestFriend] if [friend.isBestFriend] is true,
  /// [FriendsRelation.friend] if [friend.isFriend] is true,
  /// and [FriendsRelation.friendOfFriend] otherwise.
  FriendsRelation getFriendsType(NearbyFriend friend) {
    return friend.isBestFriend == "true"
        ? FriendsRelation.bestFriend
        : friend.isFriend == "true"
            ? FriendsRelation.friend
            : FriendsRelation.friendOfFriend;
  }

  /// Determines the type of relationship with a nearby friend.
  ///
  /// Returns a string representing the relationship type:
  /// - "Best Friend" if the friend is marked as a best friend.
  /// - "Friend" if the friend is marked as a friend.
  /// - "Friend of Friend" if neither of the above conditions is met.
  ///
  /// Takes a [NearbyFriend] object as input.
  String getRelationType(NearbyFriend friend) {
    return friend.isBestFriend == "true"
        ? "Best Friend"
        : friend.isFriend == "true"
            ? "Friend"
            : "Friend of Friend";
  }

  /// Checks if the friend at the specified index is currently online.
  ///
  /// [index] The index of the friend in the `friendList`.
  ///
  /// Returns `true` if the friend is online, otherwise `false`.
  bool isActive(int index) {
    return friendList[index].isOnline == true;
  }

  ///get save location from hive box
  Future<void> setCurrentLocationSearchFromHive() async {
    postsBox = await hiveServices.openBox(HiveBoxes.postModelBox);
    var searchLocation = postsBox.get(HiveBoxes.feedSearch);

    if (searchLocation != null) {
      log.w("searchLocation: $searchLocation");
      searchLocationText = searchLocation['search'];
      selectedLocationLatitude =
          double.parse(searchLocation['latitude'].toString());
      selectedLocationLongitude =
          double.parse(searchLocation['longitude'].toString());

      currentPosition = Position(
          latitude: selectedLocationLatitude!,
          longitude: selectedLocationLongitude!,
          timestamp: DateTime.now(),
          accuracy: 1,
          altitude: 1,
          altitudeAccuracy: 1,
          heading: 1,
          headingAccuracy: 1,
          speed: 1,
          speedAccuracy: 1);
    }

    notifyListeners();
  }

  /// Sets current location search from user's current position
  void setCurrentLocationSearch() async {
    // Check if user profile is available before proceeding with location services
    if (_authService.userProfile == null ||
        _authService.userProfile?.id == null ||
        _authService.userProfile?.id == 0) {
      log.w("Cannot get current location: User profile not available");
      setState(ViewState.idle);
      notifyListeners();
      return;
    }

    setState(ViewState.busy);
    try {
      Position? currentPosition = _locationService.currentLocation ??
          await _locationService.getCurrentLocation(_context!);
      _locationService.currentLocation = currentPosition;

      selectedLocationLatitude = currentPosition?.latitude;
      selectedLocationLongitude = currentPosition?.longitude;

      searchLocationText = await _locationService.getAddressFromLatLng(LatLng(
          currentPosition?.latitude ?? 0, currentPosition?.longitude ?? 0));
      setState(ViewState.idle);
      if (currentPosition != null) {
        flyToCurrentPosition(
            position:
                LatLng(currentPosition.latitude, currentPosition.longitude));
      }
      getNearbyFriends(
          LatLng(
              currentPosition?.latitude ?? 0, currentPosition?.longitude ?? 0),
          isForceUpdate: true);
    } catch (e) {
      log.e(e);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  /// Sets up the view model.
  ///
  /// This method is called when the view model is created.
  /// It checks if the user profile is available and if not, calls the
  /// `getUserProfile` method of the `AuthService`.
  /// It sets the user profile and calls the `getAllData` method
  /// which fetches all data without location filtering.
  /// Finally, it notifies the listeners that the view model has changed.
  Future<void> doSetup() async {
    // If invoked during build, reschedule to next frame to avoid setState/notify during build
    if (SchedulerBinding.instance.schedulerPhase != SchedulerPhase.idle) {
      if (!_setupScheduledDuringBuild) {
        _setupScheduledDuringBuild = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _setupScheduledDuringBuild = false;
          doSetup();
        });
      }
      return;
    }
    log.w("@doSetup");
    _setupConnectivityListener();

    // Check initial connection
    final isConnected = await _connectivity.checkConnection();
    isOffline = !isConnected;

    if (_authService.userProfile?.id == 0) {
      await _profileRepo.getProfile();
    }

    userProfile = _authService.userProfile;
    radiusTextController.text = "";

    // Load cached data synchronously for instant display
    final cachedResult = _mapRepository.getCachedMapDataSync();
    if (cachedResult != null &&
        (cachedResult.friends.isNotEmpty || cachedResult.events.isNotEmpty)) {
      log.w(
          "📦 Loaded ${cachedResult.friends.length} friends and ${cachedResult.events.length} events from SYNC cache");

      friendList = cachedResult.friends;
      eventList = cachedResult.events;

      // Restore cached location if available
      if (cachedResult.userLocation != null) {
        currentPosition = cachedResult.userLocation;
        selectedLocationLatitude = cachedResult.userLocation!.latitude;
        selectedLocationLongitude = cachedResult.userLocation!.longitude;
      }

      friendsDataLoaded = true;
      notifyListeners();
    }

    // Always ensure data is loaded once during bootstrap
    await getAllData();

    // Mark data bootstrap time; context-dependent work will finish later
    _lastBootstrapAt = DateTime.now();
    // notifyListeners();ƒ
  }

  /// Finalize bootstrap that requires a BuildContext (image and widget rendering)
  Future<void> _ensureContextBootstrap() async {
    if (_contextBootstrapDone) return;
    if (_context == null) return;

    _contextBootstrapDone = true;
    try {
      log.w(
          "🚀 Context bootstrap started (preload avatars → precache markers → create markers → heatmap)");
      log.w(
          " Current status: ${friendList.length} friends, ${eventList.length} events in memory");

      // 1) Preload avatar images to avoid empty marker widgets
      await _preloadAvatarsWithFallback(maxConcurrent: 8);

      // 2) Precache all marker bitmaps
      await precacheAllMarkers();

      // 3) Build markers from cache for immediate render
      await createMarkersFromPrecache();

      // 4) Prepare heatmap layer once markers exist
      _createHeatmap();

      // Safety: if no markers yet, create simple default markers so map isn't empty
      if (googleMapMarkers.isEmpty &&
          (friendList.isNotEmpty || eventList.isNotEmpty)) {
        log.w(
            "⚠️ Marker list empty but data lists have items. Running fallback creator.");
        await _createSimpleMarkersFallback();
      }

      _lastBootstrapAt ??= DateTime.now();
      log.w(
          "✅ Context bootstrap completed. Markers visible: ${googleMapMarkers.length}");
    } catch (e) {
      log.e("Context bootstrap error: $e");
    } finally {
      notifyListeners();
    }
  }

  /// Preload avatar images into the image cache so widget→image capture never stalls
  Future<void> _preloadAvatarsWithFallback({int maxConcurrent = 8}) async {
    if (_context == null) return;
    final BuildContext ctx = _context!;

    // ignore: no_leading_underscores_for_local_identifiers
    Future<void> _precacheOne(NearbyFriend f) async {
      if ((f.imageUrl ?? '').isEmpty) return;
      final image = NetworkImage(f.imageUrl!);
      try {
        final Completer<void> c = Completer<void>();
        // Timeout to avoid hanging on slow hosts
        precacheImage(image, ctx)
            .timeout(const Duration(milliseconds: 600))
            .then((_) {
          if (!c.isCompleted) c.complete();
        }).catchError((_) {
          if (!c.isCompleted) c.complete();
        });
        await c.future;
      } catch (_) {
        // ignore; widget will draw placeholder via NetworkImageWidget internals
      }
    }

    // Throttle concurrently for smoother startup
    final List<List<NearbyFriend>> chunks = [];
    for (int i = 0; i < friendList.length; i += maxConcurrent) {
      chunks.add(friendList.sublist(
          i,
          i + maxConcurrent > friendList.length
              ? friendList.length
              : i + maxConcurrent));
    }
    for (final chunk in chunks) {
      await Future.wait(chunk.map(_precacheOne));
    }
  }

  /// Fetches all data without location filtering.
  ///
  /// This method fetches all friends and events data without applying
  /// any location-based filters. It's used to show all data on the map
  /// when the user first visits the map view.
  Future<void> getAllData() async {
    // Start ripple immediately for visual feedback
    rippleAnimate = true;
    notifyListeners();
    log.w("🔴 Ripple animation STARTED in getAllData");

    // Check connectivity
    final isConnected = await _connectivity.checkConnection();
    if (!isConnected) {
      log.d("getAllData() - No internet connection, using cache only");
      isOffline = true;
      if (_context != null && _context!.mounted) {
        ConnectivitySnackbar.showOffline(_context!);
      }

      // Keep ripple for a short duration to show "processing" before displaying cache
      await Future.delayed(const Duration(seconds: 2));
      rippleAnimate = false;
      notifyListeners();
      return;
    }

    setState(ViewState.busy);
    friendsDataLoaded = false;
    notifyListeners();

    try {
      // Fetch all data by using a very large radius to get all data
      nearbyFriendsResponse = await _dbService.getNearbyFriends(
        null, // No position - will use default coordinates
        "999999", // Very large radius to get all data
        getFilterParams(),
        null, // No location search
      );

      if (nearbyFriendsResponse.success) {
        await _handleNearbyFriendsResponse();

        // Cache the data
        await _mapRepository.updateCachedMapData(
          friends: friendList,
          events: eventList,
        );

        ///save network images to cache
        // for (var friend in friendList) {
        //   if (friend.imageUrl != null) {
        //     await saveImage(friend.imageUrl!);
        //   }
        // }

        // for (var event in eventList) {
        //   if (event.image != null) {
        //     await saveImage(event.image!);
        //   }
        // }
      } else {
        _handleEmptyResponse();
      }
    } catch (e, s) {
      _handleError(e, s);
      setState(ViewState.error);
    } finally {
      if (rippleAnimate) {
        rippleAnimate = false;
        log.w("🔴 Ripple animation STOPPED by safety timer in getAllData");
        notifyListeners();
      }
    }

    // Final state update
    _finalizeDataLoading(false);
  }

  late Box postsBox;

  //get my current location
  /// Retrieves the current location of the user.
  ///
  /// This method attempts to obtain the user's current position using the
  /// location service. If the current position is successfully retrieved,
  /// it triggers actions to adjust the map view to the user's location
  /// and fetch nearby friends. In case of an exception, it logs the error
  /// and shows a dialog prompting the user to enable location services
  /// while continuing to execute the fallback actions.
  void getCurrentLocation() async {
    // Check if user profile is available before proceeding with location services
    if (_authService.userProfile == null ||
        _authService.userProfile?.id == null ||
        _authService.userProfile?.id == 0) {
      log.w("Cannot get current location: User profile not available");
      notifyListeners();
      return;
    }

    try {
      currentPosition = _locationService.currentLocation ??
          await _locationService.getCurrentLocation(_context!,
              showDialog: false);
      if (currentPosition != null) {
        flyToCurrentPosition(zoom: 14.0);
        setCurrentLocationSearch();
      }
    } catch (e) {
      log.e("Exception MyMapViewModel/getCurrentLocation");
      log.e(e);
      flyToCurrentPosition(zoom: 14.0);
      getNearbyFriends(
          LatLng(
              currentPosition?.latitude ?? 0, currentPosition?.longitude ?? 0),
          isForceUpdate: true);
      rippleAnimate = false;
      notifyListeners();
      showDialog(
          context: _context!,
          builder: (context) => AuthDialog(
              title: "Location Disabled!",
              message:
                  "$e Enable location access to discover friends nearby and unlock exclusive features tailored to your surroundings.",
              onTap: () {}),
          barrierDismissible: false);
      // loadData();
    }
    notifyListeners();
  }

  flyToCurrentPosition({LatLng? position, double? zoom}) async {
    log.w("position: $position, target zoom: $zoom");

    // Google Maps implementation - only proceed if map is fully ready
    if (googleMapController != null && isMapReady && !disposed) {
      try {
        final lat =
            position?.latitude ?? (currentPosition?.latitude ?? 38.904214);
        final lng =
            position?.longitude ?? (currentPosition?.longitude ?? -77.015926);
        final currentMapZoom = await googleMapController?.getZoomLevel();

        // Use provided zoom, or stay at current zoom, but ensure we are zoomed in at least to 14.0
        double targetZoom = zoom ?? (currentMapZoom?.toDouble() ?? 14.0);
        if (targetZoom < 5.0) targetZoom = 14.0;

        await googleMapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: LatLng(lat, lng), zoom: targetZoom),
          ),
        );
        log.w(
            "✅ Successfully flew to position: $lat, $lng with zoom $targetZoom");
      } catch (e) {
        log.w("Error flying to position: $e");
      }
    } else {
      log.w(
          "⚠️ Map not ready for camera animation - controller: ${googleMapController != null}, isMapReady: $isMapReady, disposed: $disposed");
    }
  }

  /// Adds or removes a relation from the list of selected filters.

  void updateFilters(String relation, bool isSelected) {
    if (isSelected) {
      selectedFilters.add(relation);
      log.w("SelectedFilters: $selectedFilters");
    } else {
      selectedFilters.remove(relation);
    }
  }

  /// Clears all currently selected filters and notifies listeners of the change.
  void clearFilters() {
    filterItems.map((e) => e['isSelected'] = false);
    isSelected = [false, false, false];
    selectedFilters.clear();
    radiusTextController.text = "";
    searchLocationText = '';
    selectedLocationLatitude = null;
    selectedLocationLongitude = null;
    getAllData();
    notifyListeners();
  }

  // //get friends from api
  /// Fetches a list of nearby friends based on the provided [position].
  ///
  /// [isForceUpdate] is an optional parameter to force update the data. If set to true,
  /// the method will reset the state and fetch the data again, ignoring any cached data.
  ///
  /// The method sets the state to [ViewState.busy] during the data loading process.
  /// If the data is loaded successfully, it will be stored in the [nearbyFriendsResponse]
  /// and the state will be set to [ViewState.idle].
  ///
  /// If an error occurs during the data loading process, the method will catch the error
  /// and set the state to [ViewState.error]. The error will be stored in the [error] field.
  ///
  /// The method will also notify the listeners of the state changes.
  Future<void> getNearbyFriends(LatLng? position,
      {bool isForceUpdate = false}) async {
    setState(ViewState.busy);
    log.w("position: $position");
    // Reset state for force update
    friendsDataLoaded = false;
    if (isForceUpdate) {
      rippleAnimate = true;
      log.w("🔴 Ripple animation STARTED in getNearbyFriends (force update)");

      // Auto-stop ripple animation after 5 seconds as a safety measure
      Timer(const Duration(seconds: 5), () {
        if (rippleAnimate) {
          rippleAnimate = false;
          log.w(
              "🔴 Ripple animation STOPPED by safety timer in getNearbyFriends");
          notifyListeners();
        }
      });
    }

    try {
      // Fetch nearby friends data
      nearbyFriendsResponse = await _dbService.getNearbyFriends(
        position,
        radiusTextController.text,
        getFilterParams(),
        getLocationSearch(),
      );

      if (nearbyFriendsResponse.success) {
        await _handleNearbyFriendsResponse();

        // Cache the data and location
        if (position != null) {
          await _mapRepository.updateCachedMapData(
            friends: friendList,
            events: eventList,
            location: {
              'latitude': position.latitude,
              'longitude': position.longitude,
              'zoom': _currentZoom,
            },
          );
        }
      } else {
        _handleEmptyResponse();
      }
    } catch (e, s) {
      _handleError(e, s);
      setState(ViewState.error);
    }

    // Final state update
    _finalizeDataLoading(isForceUpdate);
  }

  getLocationSearch() {
    if (searchLocationText == null) return null;
    return {
      'search': searchLocationText,
      'latitude': selectedLocationLatitude.toString(),
      'longitude': selectedLocationLongitude.toString(),
    };
  }

  /// Handles the response from the nearby friends API call.
  ///
  /// This method first clears the old data in [friendList] and updates the list with the new data from the response.
  /// It then sets [friendsDataLoaded] to true, indicating that the data has been loaded successfully.
  ///
  /// After a short delay to allow for the previous layers and sources to be removed, this method then re-initializes the
  /// markers and adds the layers and sources back to the map.
  ///
  /// Finally, it notifies the listeners of the state change.
  Future<void> _handleNearbyFriendsResponse() async {
    log.w("🗄️ _handleNearbyFriendsResponse called");

    // Clear old data and update the list
    // friendList.clear();
    friendList = nearbyFriendsResponse.nearbyUsersList.validateNull;
    eventList = nearbyFriendsResponse.nearbyEventsList.validateNull;
    notifyListeners();

    // Defer precache/marker building to when a BuildContext is available.
    // Map creation will invoke _ensureContextBootstrap() which does:
    // preload avatars → precacheAllMarkers() → createMarkersFromPrecache() → _createHeatmap().
    if (_context == null) {
      log.w(
          "⚠️ Context not available yet. Marker precache will run after map is created.");
    } else {
      log.w("🔄 Context available, refreshing markers for new data...");

      _preloadAvatarsWithFallback();
      precacheAllMarkers()
          .then((_) => createMarkersFromPrecache())
          .then((_) => _createHeatmap());
    }
  }

  /// Handles an empty response from the nearby friends API call.
  ///
  /// This method is called when the API call returns an empty response, indicating that there are no nearby friends.
  /// In this case, it sets [rippleAnimate] to false, since there are no friends to animate to.
  /// Finally, it notifies the listeners of the state change.
  void _handleEmptyResponse() {
    // Don't stop ripple animation immediately on empty response
    // Let it continue for a bit to show the loading state
    log.w(
        "🔴 Empty response received, ripple animation continues for user experience");
    notifyListeners();

    // Stop ripple animation after a delay to let user see the empty state
    Timer(const Duration(milliseconds: 2000), () {
      if (rippleAnimate) {
        rippleAnimate = false;
        log.w("🔴 Ripple animation STOPPED after empty response delay");
        notifyListeners();
      }
    });
  }

  void _setupConnectivityListener() {
    if (_connectivitySubscription != null) return;

    _connectivitySubscription = _connectivity.connectionStream.listen(
      (isConnected) {
        log.d('Connectivity changed: ${isConnected ? "ONLINE" : "OFFLINE"}');

        final wasOffline = isOffline;
        isOffline = !isConnected;

        if (_context != null && _context!.mounted) {
          if (!isConnected) {
            // Just went offline
            ConnectivitySnackbar.showOffline(_context!);
          } else if (wasOffline && isConnected) {
            // Back online! Show simple message and trigger refresh
            ConnectivitySnackbar.showOnline(_context!, message: 'Back online');

            // Navigate to current location on restore
            getCurrentLocation();

            // Refresh data
            getAllData();
          }
        }

        notifyListeners();
      },
    );
  }

  /// Handles errors that occur during the process of fetching nearby friends.
  ///
  /// This method logs the exception [e] and its corresponding stack trace [s].
  /// It is called within a try-catch block whenever an error is encountered,
  /// providing a mechanism for debugging and tracing issues in the data-fetching
  /// process.
  void _handleError(dynamic e, StackTrace s) {
    log.e("Exception caught in getNearbyFriends: $e");
    log.e(s);

    // Stop ripple animation on error to prevent infinite loading
    if (rippleAnimate) {
      rippleAnimate = false;
      log.w("🔴 Ripple animation STOPPED due to error");
      notifyListeners();
    }
  }

  /// Finalizes the data loading process.
  ///
  /// This method sets [friendsDataLoaded] to true, indicating that the friends data
  /// has been successfully loaded. It also sets [rippleAnimate] to false, stopping
  /// any ongoing ripple animations since data loading is complete.
  /// Finally, it notifies listeners of the state change.
  void _finalizeDataLoading(bool isForceUpdate) {
    friendsDataLoaded = true;
    // Don't stop ripple animation here - let it continue until markers are created
    // or the safety timer expires
    log.w("🔴 Data loading finalized, ripple animation continues");
    notifyListeners();
  }

  getFilterParams() {
    String filters = selectedFilters.join(',');
    return filters;
  }

  //
  BuildContext? _context;

  /// Called when the Google Map is created.
  ///
  /// This method initializes the [googleMapController] with the provided instance
  /// and performs initial setup tasks. It notifies listeners of the change.
  ///
  /// This method is typically invoked as a callback when the map is fully loaded.
  Future<void> onGoogleMapCreated(
      GoogleMapController controller, BuildContext context) async {
    _context = context;
    rippleAnimate = true;
    notifyListeners();
    // Check if the view model is being disposed
    if (disposed) {
      log.w("View model is being disposed, skipping map creation");
      return;
    }

    try {
      // Simply set the controller - no network/data work here
      googleMapController = controller;
      _mapState = MapState.ready;
      log.w("🔴 Map created and ready");
      notifyListeners();

      Future.delayed(const Duration(seconds: 2), () async {
        // Create cluster manager first (before markers)
        _createClusterManager();

        // Finalize bootstrap that needs context (preload → precache → markers → heatmap)
        await _ensureContextBootstrap();

        // Move camera to current location (if available) or first marker
        await _animateToInitialView();
        rippleAnimate = false;
        notifyListeners();
      });
    } catch (e) {
      log.e("Error in onGoogleMapCreated: $e");
      _mapState = MapState.error;
      notifyListeners();
    }
  }

  /// Animate initial camera when map gets ready
  Future<void> _animateToInitialView() async {
    if (googleMapController == null) return;
    try {
      final isFirstTime = await _mapRepository.isFirstTimeLaunch();

      // Prefer cached current location
      final Position? pos = _locationService.currentLocation ?? currentPosition;
      if (pos != null) {
        log.w("🧭 Initializing view at: ${pos.latitude}, ${pos.longitude}");

        await flyToCurrentPosition(
            position: LatLng(pos.latitude, pos.longitude), zoom: 14.0);

        if (isFirstTime) {
          log.w("🌍 First time launch - marking as launched");
          await _mapRepository.markLaunched();
        }
        return;
      }

      // Otherwise navigate to first available marker
      if (googleMapMarkers.isNotEmpty) {
        final LatLng p = googleMapMarkers.first.position;
        await googleMapController!.animateCamera(
          CameraUpdate.newLatLngZoom(p, currentZoom),
        );
        log.w("🧭 Animated to first marker: ${p.latitude}, ${p.longitude}");
      }
    } catch (e) {
      log.w("Error animating to initial view: $e");
    }
  }

  //open user info pop up
  void openUserInfoPopUp(NearbyFriend friend) {
    _context?.pushNamed("map_info_user_dialog", extra: {
      'info': MapPopUpInfoData(
        id: friend.id,
        firstName: friend.firstName,
        lastName: friend.lastName,
        relation: getFriendsType(friend),
        listOfMutualFriends: friend.listOfMutualFriends,
      ),
      'onPop': () {
        removeCurrentHighlight();
        notifyListeners();
      },
    });
  }

  /// Creates a custom marker icon for a friend
  Future<BitmapDescriptor> _createCustomMarkerIcon(
      NearbyFriend friend, bool isSelected) async {
    try {
      // Create the widget and convert to image
      final markerWidget = _buildFriendMarkerWidget(friend, isSelected);
      final imageBytes = await _convertWidgetToImage(markerWidget);

      if (imageBytes != null && imageBytes.isNotEmpty) {
        return BitmapDescriptor.bytes(imageBytes);
      }
    } catch (e) {
      log.e("Error creating custom marker icon for ${friend.firstName}: $e");
    }

    // Fallback to default marker
    return BitmapDescriptor.defaultMarkerWithHue(
      friend.isBestFriend == "true"
          ? BitmapDescriptor.hueRed
          : friend.isFriend == "true"
              ? BitmapDescriptor.hueBlue
              : BitmapDescriptor.hueGreen,
    );
  }

  /// Creates a custom marker icon for an event
  Future<BitmapDescriptor> _createEventMarkerIcon(PostModel event) async {
    try {
      // Create the widget and convert to image
      final markerWidget = _buildEventMarkerWidget(event);
      final imageBytes =
          await _convertWidgetToImage(markerWidget, isEventMarker: true);

      if (imageBytes != null && imageBytes.isNotEmpty) {
        log.w("✅ Successfully created custom icon for event ${event.id}");
        return BitmapDescriptor.bytes(imageBytes);
      }
    } catch (e) {
      log.e("Error creating custom marker icon for event ${event.id}: $e");
    }

    // Fallback to default marker
    log.w("⚠️ Using fallback marker for event ${event.id}");
    return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
  }

  /// Builds a friend marker widget
  Widget _buildFriendMarkerWidget(NearbyFriend friend, bool isSelected) {
    // Use your existing custom marker widgets
    return RepaintBoundary(
      // width: 16,
      // height: 16,
      // color: Colors.red,
      child: WidgetMarker(
        isMe: friend.id == locator<AuthService>().userProfile?.id,
        isLive: friend.isOnline ?? false,
        timeAgo: friend.timeAgo ?? "0",
        relation: getFriendsType(friend),
        imageUrl: friend.imageUrl ?? "",
      ),
    );
  }

  /// Builds an event marker widget
  Widget _buildEventMarkerWidget(PostModel event) {
    // Create a simple event marker widget with proper size
    return SizedBox(
      width: 25,
      height: 25,
      child: Image.asset(
        "assets/images/static_icons/map/event_map_icon.png",
        width: 25,
        height: 25,
      ),
    );
  }

  /// Converts a widget to an image using RepaintBoundary
  Future<Uint8List?> _convertWidgetToImage(Widget widget,
      {bool isEventMarker = false, bool isSelected = false}) async {
    try {
      // Validate context availability
      if (_context == null) {
        log.w("⚠️ Context not available for image conversion");
        return null;
      }

      // Create a temporary overlay entry to render the widget
      final GlobalKey captureKey = GlobalKey();

      // Create the widget with RepaintBoundary and consistent sizing
      final widgetWithBoundary = RepaintBoundary(
        key: captureKey,
        child: Material(
          color: Colors.transparent,
          child: SizedBox(
            // Balanced sizes controlled centrally
            // user normal: 44, user selected: 56 (clearly larger),
            // event normal: 28, event selected: 30
            width:
                isEventMarker ? (isSelected ? 30 : 28) : (isSelected ? 56 : 44),
            height:
                isEventMarker ? (isSelected ? 30 : 28) : (isSelected ? 56 : 44),
            child: widget,
          ),
        ),
      );

      // Create overlay entry
      final overlayEntry = OverlayEntry(
        builder: (context) => Positioned(
          top: -1000, // Position off-screen
          left: -1000,
          child: widgetWithBoundary,
        ),
      );

      // Insert overlay (prefer root navigator overlay to avoid null)
      final OverlayState overlayState =
          Navigator.of(_context!, rootNavigator: true).overlay ??
              Overlay.of(_context!, rootOverlay: true);
      overlayState.insert(overlayEntry);

      // Wait for rendering with longer delay for better quality
      await Future.delayed(const Duration(milliseconds: 250));
      // Increased delay for better rendering

      // Capture the image with higher pixel ratio for better quality
      final RenderRepaintBoundary? boundary = captureKey.currentContext
          ?.findRenderObject() as RenderRepaintBoundary?;

      Uint8List? imageBytes;
      if (boundary != null) {
        try {
          // Increased from 2.0
          final ui.Image image =
              await boundary.toImage(pixelRatio: isSelected ? 2.0 : 4.0);
          final ByteData? byteData =
              await image.toByteData(format: ui.ImageByteFormat.png);
          imageBytes = byteData?.buffer.asUint8List();

          // Validate image data
          if (imageBytes != null && imageBytes.isNotEmpty) {
            log.w("✅ Successfully created image: ${imageBytes.length} bytes");
          } else {
            log.w("⚠️ Image created but no bytes generated");
          }
        } catch (imageError) {
          log.e("Error capturing image: $imageError");
          return null;
        }
      } else {
        log.w("⚠️ RenderRepaintBoundary not found");
      }

      // Remove overlay
      overlayEntry.remove();

      return imageBytes;
    } catch (e) {
      log.e("Error converting widget to image: $e");
      return null;
    }
  }

  /// Updates marker selection (for interactive features)
  Future<void> updateMarkerSelection(String markerId, bool isSelected) async {
    try {
      // Find the marker and update its icon
      final Set<Marker> updatedMarkers = {};

      for (final marker in googleMapMarkers) {
        if (marker.markerId.value == markerId) {
          // Update this marker's icon
          final newIcon = await _getSelectedMarkerIcon(markerId, isSelected);
          updatedMarkers.add(marker.copyWith(iconParam: newIcon));
        } else {
          // Reset other markers to normal state
          final newIcon = await _getNormalMarkerIcon(markerId);
          updatedMarkers.add(marker.copyWith(iconParam: newIcon));
        }
      }

      googleMapMarkers = updatedMarkers.toList();
      notifyListeners();

      log.w("🔴 Marker selection updated: $markerId (selected: $isSelected)");
    } catch (e) {
      log.e("Error updating marker selection: $e");
    }
  }

  /// Gets the selected marker icon
  Future<BitmapDescriptor> _getSelectedMarkerIcon(
      String markerId, bool isSelected) async {
    // Implementation depends on your marker ID structure
    // This is a placeholder - you'll need to implement based on your needs
    return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
  }

  /// Gets the normal marker icon
  Future<BitmapDescriptor> _getNormalMarkerIcon(String markerId) async {
    // Implementation depends on your marker ID structure
    // This is a placeholder - you'll need to implement based on your needs
    return BitmapDescriptor.defaultMarker;
  }

  /// Checks if ripple animation should continue based on map state
  bool shouldContinueRippleAnimation() {
    // Continue if map is not ready or if we're still loading data
    return !mapReady || !friendsDataLoaded;
  }

  ///get images bytes
  Future<Uint8List> getImageBytes(String imageUrl) async {
    // Create HttpClient.
    HttpClient httpClient = HttpClient();
    // Open URL.
    Uri url = Uri.parse(imageUrl);
    HttpClientRequest request = await httpClient.getUrl(url);
    // Close the request, and get the response.
    HttpClientResponse response = await request.close();
    // Read the response into a List<int>.
    List<int> bytesList = await response
        .fold<List<int>>(<int>[], (prev, chunk) => prev..addAll(chunk));
    // Close the HttpClient.
    httpClient.close();
    // Convert List<int> to Uint8List.
    Uint8List bytes = Uint8List.fromList(bytesList);
    return bytes;
  }

  Future<void> setSelectedAddress(Predictions? prediction) async {
    setState(ViewState.busy);
    searchLocationText = prediction?.structuredFormatting?.mainText ?? '';
    searchController.text = '';
    placeApiResponse = null;
    LocationSearch? location =
        await getPlaceAddressDetails(prediction?.placeId ?? "");
    if (location == null) return;
    selectedLocationLatitude = location.lat;
    selectedLocationLongitude = location.lng;
    notifyListeners();
    setState(ViewState.idle);
    // postLoadingIndex = 0;
    (isLoad: true);

    LatLng? newPosition = LatLng(
        location.lat ?? _locationService.currentLocation?.latitude ?? 0,
        location.lng ?? _locationService.currentLocation?.longitude ?? 0);

    log.w("newPosition $newPosition");
    flyToCurrentPosition(position: newPosition);
    getNearbyFriends(newPosition, isForceUpdate: true);
  }

  Future<LocationSearch?> getPlaceAddressDetails(String address) async {
    PlaceAddressResponse response =
        await _locationService.getPlaceAddressDetails(address);
    if (response.status == "OK") {
      return response.result?.geometry?.location;
    }
    return null;
  }

  Future<void> findPlace(String placeName) async {
    try {
      placeApiResponse = await _locationService.placeAutoComplete(placeName);
      if (placeApiResponse == null) return;
      if (placeApiResponse!.status == "OK") {
        isLocationSearched = true;
      }
    } catch (e) {
      log.e("exception findPlace $e");
    }
    notifyListeners();
  }

  // removeEventFromMap
  void removeEventFromMap(int eventId) {
    googleMapMarkers
        .removeWhere((marker) => marker.markerId.value == 'event_$eventId');
    notifyListeners();
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
    // Prevent multiple disposals
    if (disposed) return;

    // Set map state to disposed
    _mapState = MapState.disposed;

    // Dispose of the Google Maps controller to prevent view recreation errors
    if (googleMapController != null) {
      try {
        googleMapController?.dispose();
      } catch (e) {
        log.w("Error disposing Google Maps controller: $e");
      }
      googleMapController = null;
    }

    // Dispose of other controllers
    try {
      draggableScrollableController.dispose();
      radiusTextController.dispose();
      searchController.dispose();
    } catch (e) {
      log.w("Error disposing controllers: $e");
    }

    // Cancel any active timers
    timer?.cancel();

    // Clear markers to prevent memory leaks
    googleMapMarkers.clear();
  }

  //
  ClusterManager? _clusterManager;
  Heatmap? _heatmapLayer;
  List<ClusterManager> get clusterManagers =>
      _clusterManager != null ? [_clusterManager!] : [];
  List<Heatmap> get heatmaps => _heatmapLayer != null ? [_heatmapLayer!] : [];

  ///
  // 150 static sample locations from various cities and places around the world
  static const List<LatLng> sampleLocations = <LatLng>[
    // Pittsburgh Area (20 locations)
    LatLng(40.4406, -79.9959), // Pittsburgh Downtown
    LatLng(40.4450, -80.0050), // Oakland
    LatLng(40.4440, -80.0020), // Shadyside
    LatLng(40.4430, -79.9990), // Squirrel Hill
    LatLng(40.4420, -79.9960), // Point Breeze
    LatLng(40.4410, -79.9930), // East Liberty
    LatLng(40.4460, -80.0055), // Bloomfield
    LatLng(40.4450, -80.0025), // Lawrenceville
    LatLng(40.4440, -79.9995), // Friendship
    LatLng(40.4430, -79.9965), // Highland Park
    LatLng(40.4470, -80.0060), // Garfield
    LatLng(40.4460, -80.0030), // Stanton Heights
    LatLng(40.4450, -80.0000), // Morningside
    LatLng(40.4440, -79.9970), // Regent Square
    LatLng(40.4430, -79.9940), // Edgewood
    LatLng(40.4480, -80.0065), // Homewood
    LatLng(40.4470, -80.0035), // Larimer
    LatLng(40.4460, -80.0005), // Lincoln-Lemington
    LatLng(40.4450, -79.9975), // Wilkinsburg
    LatLng(40.4440, -79.9945), // Swissvale

    // New York City Area (25 locations)
    LatLng(40.7589, -73.9851), // Times Square
    LatLng(40.7484, -73.9857), // Empire State Building
    LatLng(40.7527, -73.9772), // Grand Central Terminal
    LatLng(40.7587, -73.9787), // Rockefeller Center
    LatLng(40.7505, -73.9934), // Penn Station
    LatLng(40.7486, -73.9882), // Herald Square
    LatLng(40.7505, -73.9934), // Madison Square Garden
    LatLng(40.7589, -73.9851), // Broadway
    LatLng(40.7484, -73.9857), // 5th Avenue
    LatLng(40.7527, -73.9772), // Park Avenue
    LatLng(40.7587, -73.9787), // Central Park
    LatLng(40.7505, -73.9934), // Bryant Park
    LatLng(40.7486, -73.9882), // Union Square
    LatLng(40.7505, -73.9934), // Washington Square
    LatLng(40.7589, -73.9851), // Battery Park
    LatLng(40.7484, -73.9857), // Wall Street
    LatLng(40.7527, -73.9772), // Financial District
    LatLng(40.7587, -73.9787), // Chinatown
    LatLng(40.7505, -73.9934), // Little Italy
    LatLng(40.7486, -73.9882), // SoHo
    LatLng(40.7505, -73.9934), // Greenwich Village
    LatLng(40.7589, -73.9851), // Chelsea
    LatLng(40.7484, -73.9857), // Meatpacking District
    LatLng(40.7527, -73.9772), // West Village
    LatLng(40.7587, -73.9787), // Tribeca
    LatLng(40.7505, -73.9934), // Lower East Side

    // Los Angeles Area (20 locations)
    LatLng(34.0522, -118.2437), // Downtown LA
    LatLng(34.1016, -118.3267), // Hollywood
    LatLng(34.0736, -118.2400), // Echo Park
    LatLng(34.0928, -118.3287), // West Hollywood
    LatLng(34.0736, -118.2400), // Silver Lake
    LatLng(34.0928, -118.3287), // Beverly Hills
    LatLng(34.0736, -118.2400), // Santa Monica
    LatLng(34.0928, -118.3287), // Venice Beach
    LatLng(34.0736, -118.2400), // Malibu
    LatLng(34.0928, -118.3287), // Pasadena
    LatLng(34.0736, -118.2400), // Glendale
    LatLng(34.0928, -118.3287), // Burbank
    LatLng(34.0736, -118.2400), // Culver City
    LatLng(34.0928, -118.3287), // Inglewood
    LatLng(34.0736, -118.2400), // Compton
    LatLng(34.0928, -118.3287), // Long Beach
    LatLng(34.0736, -118.2400), // Anaheim
    LatLng(34.0928, -118.3287), // Irvine
    LatLng(34.0736, -118.2400), // Newport Beach
    LatLng(34.0928, -118.3287), // Huntington Beach

    // Chicago Area (20 locations)
    LatLng(41.8781, -87.6298), // Downtown Chicago
    LatLng(41.8964, -87.6202), // Millennium Park
    LatLng(41.8781, -87.6298), // Navy Pier
    LatLng(41.8964, -87.6202), // Willis Tower
    LatLng(41.8781, -87.6298), // John Hancock Center
    LatLng(41.8964, -87.6202), // Wrigley Field
    LatLng(41.8781, -87.6298), // Soldier Field
    LatLng(41.8964, -87.6202), // United Center
    LatLng(41.8781, -87.6298), // Grant Park
    LatLng(41.8964, -87.6202), // Lincoln Park
    LatLng(41.8781, -87.6298), // Wicker Park
    LatLng(41.8964, -87.6202), // Bucktown
    LatLng(41.8781, -87.6298), // Logan Square
    LatLng(41.8964, -87.6202), // Humboldt Park
    LatLng(41.8781, -87.6298), // Pilsen
    LatLng(41.8964, -87.6202), // Bridgeport
    LatLng(41.8781, -87.6298), // Chinatown
    LatLng(41.8964, -87.6202), // Little Italy
    LatLng(41.8781, -87.6298), // Greektown
    LatLng(41.8964, -87.6202), // Ukrainian Village

    // Miami Area (15 locations)
    LatLng(25.7617, -80.1918), // Downtown Miami
    LatLng(25.7907, -80.1300), // Miami Beach
    LatLng(25.7617, -80.1918), // South Beach
    LatLng(25.7907, -80.1300), // North Beach
    LatLng(25.7617, -80.1918), // Mid-Beach
    LatLng(25.7907, -80.1300), // Bal Harbour
    LatLng(25.7617, -80.1918), // Surfside
    LatLng(25.7907, -80.1300), // Sunny Isles
    LatLng(25.7617, -80.1918), // Aventura
    LatLng(25.7907, -80.1300), // Hallandale Beach
    LatLng(25.7617, -80.1918), // Hollywood Beach
    LatLng(25.7907, -80.1300), // Fort Lauderdale
    LatLng(25.7617, -80.1918), // Pompano Beach
    LatLng(25.7907, -80.1300), // Deerfield Beach
    LatLng(25.7617, -80.1918), // Boca Raton

    // San Francisco Area (20 locations)
    LatLng(37.7749, -122.4194), // Downtown SF
    LatLng(37.8099, -122.4104), // Fisherman's Wharf
    LatLng(37.7749, -122.4194), // Alcatraz
    LatLng(37.8099, -122.4104), // Golden Gate Bridge
    LatLng(37.7749, -122.4194), // Golden Gate Park
    LatLng(37.8099, -122.4104), // Haight-Ashbury
    LatLng(37.7749, -122.4194), // Castro District
    LatLng(37.8099, -122.4104), // Mission District
    LatLng(37.7749, -122.4194), // North Beach
    LatLng(37.8099, -122.4104), // Chinatown
    LatLng(37.7749, -122.4194), // Financial District
    LatLng(37.8099, -122.4104), // SOMA
    LatLng(37.7749, -122.4194), // Nob Hill
    LatLng(37.8099, -122.4104), // Russian Hill
    LatLng(37.7749, -122.4194), // Pacific Heights
    LatLng(37.8099, -122.4104), // Marina District
    LatLng(37.7749, -122.4194), // Presidio
    LatLng(37.8099, -122.4104), // Crissy Field
    LatLng(37.7749, -122.4194), // Baker Beach
    LatLng(37.8099, -122.4104), // Ocean Beach

    // Las Vegas Area (10 locations)
    LatLng(36.1699, -115.1398), // Downtown Las Vegas
    LatLng(36.1147, -115.1728), // The Strip
    LatLng(36.1699, -115.1398), // Fremont Street
    LatLng(36.1147, -115.1728), // Bellagio
    LatLng(36.1699, -115.1398), // Caesars Palace
    LatLng(36.1147, -115.1728), // MGM Grand
    LatLng(36.1699, -115.1398), // Venetian
    LatLng(36.1147, -115.1728), // Wynn
    LatLng(36.1699, -115.1398), // Red Rock Canyon
    LatLng(36.1147, -115.1728), // Hoover Dam

    // Seattle Area (10 locations)
    LatLng(47.6062, -122.3321), // Downtown Seattle
    LatLng(47.6205, -122.3493), // Space Needle
    LatLng(47.6062, -122.3321), // Pike Place Market
    LatLng(47.6205, -122.3493), // Seattle Center
    LatLng(47.6062, -122.3321), // Capitol Hill
    LatLng(47.6205, -122.3493), // Fremont
    LatLng(47.6062, -122.3321), // Ballard
    LatLng(47.6205, -122.3493), // Queen Anne
    LatLng(47.6062, -122.3321), // University District
    LatLng(47.6205, -122.3493), // West Seattle

    // Austin Area (10 locations)
    LatLng(30.2672, -97.7431), // Downtown Austin
    LatLng(30.2672, -97.7431), // 6th Street
    LatLng(30.2672, -97.7431), // South Congress
    LatLng(30.2672, -97.7431), // East Austin
    LatLng(30.2672, -97.7431), // West Austin
    LatLng(30.2672, -97.7431), // North Austin
    LatLng(30.2672, -97.7431), // Zilker Park
    LatLng(30.2672, -97.7431), // Barton Springs
    LatLng(30.2672, -97.7431), // University of Texas
    LatLng(30.2672, -97.7431), // Rainey Street

    // Denver Area (10 locations)
    LatLng(39.7392, -104.9903), // Downtown Denver
    LatLng(39.7392, -104.9903), // Capitol Hill
    LatLng(39.7392, -104.9903), // LoDo
    LatLng(39.7392, -104.9903), // RiNo
    LatLng(39.7392, -104.9903), // Cherry Creek
    LatLng(39.7392, -104.9903), // Highlands
    LatLng(39.7392, -104.9903), // Washington Park
    LatLng(39.7392, -104.9903), // City Park
    LatLng(39.7392, -104.9903), // Sloan's Lake
    LatLng(39.7392, -104.9903), // Berkeley

    // Portland Area (10 locations)
    LatLng(45.5152, -122.6784), // Downtown Portland
    LatLng(45.5152, -122.6784), // Pearl District
    LatLng(45.5152, -122.6784), // Old Town
    LatLng(45.5152, -122.6784), // Chinatown
    LatLng(45.5152, -122.6784), // Nob Hill
    LatLng(45.5152, -122.6784), // Mississippi
    LatLng(45.5152, -122.6784), // Alberta
    LatLng(45.5152, -122.6784), // Hawthorne
    LatLng(45.5152, -122.6784), // Division
    LatLng(45.5152, -122.6784), // Sellwood

    // Nashville Area (10 locations)
    LatLng(36.1627, -86.7816), // Downtown Nashville
    LatLng(36.1627, -86.7816), // Broadway
    LatLng(36.1627, -86.7816), // Music Row
    LatLng(36.1627, -86.7816), // The Gulch
    LatLng(36.1627, -86.7816), // Germantown
    LatLng(36.1627, -86.7816), // East Nashville
    LatLng(36.1627, -86.7816), // 12 South
    LatLng(36.1627, -86.7816), // Hillsboro Village
    LatLng(36.1627, -86.7816), // West End
    LatLng(36.1627, -86.7816), // Sylvan Park

    // New Orleans Area (10 locations)
    LatLng(29.9511, -90.0715), // French Quarter
    LatLng(29.9511, -90.0715), // Bourbon Street
    LatLng(29.9511, -90.0715), // Jackson Square
    LatLng(29.9511, -90.0715), // Garden District
    LatLng(29.9511, -90.0715), // Uptown
    LatLng(29.9511, -90.0715), // Marigny
    LatLng(29.9511, -90.0715), // Bywater
    LatLng(29.9511, -90.0715), // Mid-City
    LatLng(29.9511, -90.0715), // Treme
    LatLng(29.9511, -90.0715), // Algiers

    // International Cities (25 locations)
    LatLng(51.5074, -0.1278), // London, UK
    LatLng(48.8566, 2.3522), // Paris, France
    LatLng(40.4168, -3.7038), // Madrid, Spain
    LatLng(41.9028, 12.4964), // Rome, Italy
    LatLng(52.5200, 13.4050), // Berlin, Germany
    LatLng(52.3676, 4.9041), // Amsterdam, Netherlands
    LatLng(55.7558, 37.6176), // Moscow, Russia
    LatLng(59.3293, 18.0686), // Stockholm, Sweden
    LatLng(59.9139, 10.7522), // Oslo, Norway
    LatLng(60.1699, 24.9384), // Helsinki, Finland
    LatLng(55.6761, 12.5683), // Copenhagen, Denmark
    LatLng(50.8503, 4.3517), // Brussels, Belgium
    LatLng(47.3769, 8.5417), // Zurich, Switzerland
    LatLng(48.2082, 16.3738), // Vienna, Austria
    LatLng(50.0755, 14.4378), // Prague, Czech Republic
    LatLng(47.4979, 19.0402), // Budapest, Hungary
    LatLng(44.4268, 26.1025), // Bucharest, Romania
    LatLng(42.6977, 23.3219), // Sofia, Bulgaria
    LatLng(41.0082, 28.9784), // Istanbul, Turkey
    LatLng(31.7683, 35.2137), // Jerusalem, Israel
    LatLng(25.2048, 55.2708), // Dubai, UAE
    LatLng(19.0760, 72.8777), // Mumbai, India
    LatLng(28.6139, 77.2090), // New Delhi, India
    LatLng(22.3193, 114.1694), // Hong Kong
    LatLng(35.6762, 139.6503), // Tokyo, Japan
    LatLng(37.5665, 126.9780), // Seoul, South Korea
    LatLng(-33.8688, 151.2093), // Sydney, Australia
    LatLng(-41.2866, 174.7756), // Wellington, New Zealand
  ];

  //
  void _createClusterManager() {
    final ClusterManagerId id = ClusterManagerId('test_cluster_manager');
    _clusterManager = ClusterManager(
      clusterManagerId: id,
      onClusterTap: (Cluster cluster) {
        _handleClusterTap(cluster);
      },
    );

    // Attach manager to existing markers (if any)
    if (googleMapMarkers.isNotEmpty) {
      // Recreate markers with clusterManagerId attached
      googleMapMarkers = googleMapMarkers
          .map((m) => m.copyWith(clusterManagerIdParam: id))
          .toList();
      notifyListeners();
    }

    // Ensure initial clustering state respects current zoom
    _applyClusteringForZoom(_currentZoom);
  }

  /// Enable/disable clustering based on zoom level
  void _applyClusteringForZoom(double zoom) {
    if (_clusterManager == null) return;

    // Disable clustering at or above target zoom
    if (zoom >= _disableClusterAtZoom && !_clusteringDisabledAtHighZoom) {
      googleMapMarkers = googleMapMarkers
          .map((m) => m.copyWith(clusterManagerIdParam: null))
          .toList();
      _clusteringDisabledAtHighZoom = true;
      log.w(
          "🔍 Clustering disabled at zoom ${zoom.toStringAsFixed(1)} (>= $_disableClusterAtZoom)");
      notifyListeners();
      return;
    }

    // Re-enable clustering below target zoom
    if (zoom < _disableClusterAtZoom && _clusteringDisabledAtHighZoom) {
      final ClusterManagerId? id = _clusterManager?.clusterManagerId;
      if (id != null) {
        googleMapMarkers = googleMapMarkers
            .map((m) => m.copyWith(clusterManagerIdParam: id))
            .toList();
        _clusteringDisabledAtHighZoom = false;
        log.w(
            "🔍 Clustering enabled at zoom ${zoom.toStringAsFixed(1)} (< $_disableClusterAtZoom)");

        // Force cluster manager to recalculate with new markers
        _forceClusterRecalculation();
        notifyListeners();
      }
    }
  }

  /// Force cluster manager to recalculate clusters
  void _forceClusterRecalculation() {
    if (_clusterManager == null) return;

    try {
      log.w("🔄 Forcing cluster recalculation...");

      // Temporarily remove and re-add cluster manager ID to force recalculation
      final ClusterManagerId? id = _clusterManager?.clusterManagerId;
      if (id != null) {
        // Remove clustering temporarily
        googleMapMarkers = googleMapMarkers
            .map((m) => m.copyWith(clusterManagerIdParam: null))
            .toList();

        // Re-add clustering
        googleMapMarkers = googleMapMarkers
            .map((m) => m.copyWith(clusterManagerIdParam: id))
            .toList();

        log.w("✅ Cluster recalculation completed");

        // Ensure all markers have the cluster manager ID
        _ensureAllMarkersHaveClusterId(id);
      }
    } catch (e) {
      log.e("Error forcing cluster recalculation: $e");
    }
  }

  /// Ensure all markers have the cluster manager ID for proper clustering
  void _ensureAllMarkersHaveClusterId(ClusterManagerId id) {
    try {
      int updatedCount = 0;
      for (int i = 0; i < googleMapMarkers.length; i++) {
        if (googleMapMarkers[i].clusterManagerId != id) {
          googleMapMarkers[i] =
              googleMapMarkers[i].copyWith(clusterManagerIdParam: id);
          updatedCount++;
        }
      }

      if (updatedCount > 0) {
        log.w("🔧 Updated $updatedCount markers with cluster manager ID");
        notifyListeners();
      }
    } catch (e) {
      log.e("Error ensuring cluster manager ID: $e");
    }
  }

  /// Handle cluster tap with intelligent zoom and positioning
  void _handleClusterTap(Cluster cluster) {
    try {
      log.w(
          "🎯 Cluster tapped: ${cluster.markerIds.length} markers at zoom $_currentZoom");

      // Calculate the center of the cluster
      double totalLat = 0;
      double totalLng = 0;
      int validMarkers = 0;
      List<LatLng> markerPositions = [];

      for (final markerId in cluster.markerIds) {
        final marker = googleMapMarkers.firstWhere(
          (m) => m.markerId == markerId,
          orElse: () => googleMapMarkers.first,
        );
        if (marker.position.latitude != 0 && marker.position.longitude != 0) {
          totalLat += marker.position.latitude;
          totalLng += marker.position.longitude;
          validMarkers++;
          markerPositions.add(marker.position);
        }
      }

      if (validMarkers > 0) {
        final clusterCenter = LatLng(
          totalLat / validMarkers,
          totalLng / validMarkers,
        );

        // Calculate appropriate zoom level based on cluster size and spread
        double targetZoom = _calculateOptimalZoomForCluster(
            markerPositions, cluster.markerIds.length);

        log.w(
            "🎯 Animating to cluster center: $clusterCenter at zoom $targetZoom");

        // Animate to the cluster with a smooth transition
        googleMapController?.animateCamera(
          CameraUpdate.newLatLngZoom(clusterCenter, targetZoom),
        );
      }
    } catch (e) {
      log.e("Error handling cluster tap: $e");
    }
  }

  /// Calculate optimal zoom level for a cluster based on marker spread and count
  double _calculateOptimalZoomForCluster(
      List<LatLng> positions, int markerCount) {
    if (positions.isEmpty) return 16.0;

    // Calculate the spread of markers in the cluster
    double minLat =
        positions.map((p) => p.latitude).reduce((a, b) => a < b ? a : b);
    double maxLat =
        positions.map((p) => p.latitude).reduce((a, b) => a > b ? a : b);
    double minLng =
        positions.map((p) => p.longitude).reduce((a, b) => a < b ? a : b);
    double maxLng =
        positions.map((p) => p.longitude).reduce((a, b) => a > b ? a : b);

    double latSpread = (maxLat - minLat).abs();
    double lngSpread = (maxLng - minLng).abs();
    double maxSpread = latSpread > lngSpread ? latSpread : lngSpread;

    // Base zoom on marker count and spread
    double baseZoom;
    if (markerCount <= 3) {
      baseZoom = 18.0; // Close zoom for small clusters
    } else if (markerCount <= 10) {
      baseZoom = 17.0; // Medium zoom for medium clusters
    } else {
      baseZoom = 16.0; // Far zoom for large clusters
    }

    // Adjust zoom based on spread (wider spread = lower zoom)
    if (maxSpread > 0.01) {
      // More than ~1km spread
      baseZoom -= 1.0;
    } else if (maxSpread < 0.001) {
      // Less than ~100m spread
      baseZoom += 1.0;
    }

    // Ensure zoom is within reasonable bounds
    return baseZoom.clamp(10.0, 20.0);
  }

  ///
  void toggleHeatmap() {
    if (_heatmapLayer != null) {
      _heatmapLayer = null;
      log.w("🔥 Heatmap toggled OFF");
    } else {
      _createHeatmap();
      log.w("🔥 Heatmap toggled ON");
    }
    notifyListeners();
  }

  /// Update heatmap radius dynamically
  void updateHeatmapRadius(int newRadius) {
    if (_heatmapLayer != null) {
      _createHeatmap(); // Recreate with new radius
      log.w("🔥 Heatmap radius updated to: ${newRadius}px");
    }
  }

  /// Get current heatmap radius (platform-specific default)
  int get currentHeatmapRadius => Platform.isAndroid ? 50 : 120;

  void _createHeatmap() {
    if (googleMapMarkers.isEmpty) {
      _heatmapLayer = null;
      log.w("🔥 Heatmap skipped: no marker points yet");
      return;
    }

    final List<WeightedLatLng> heatmapData = googleMapMarkers
        .map((m) => WeightedLatLng(
              LatLng(m.position.latitude, m.position.longitude),
              weight: 1.0,
            ))
        .toList();

    // Android radius must be within ~10..50px (Google Maps Utils); use max 50
    // iOS can go larger; use 120 for a stronger visual effect
    final int radiusPx = Platform.isAndroid ? 50 : 120;

    _heatmapLayer = Heatmap(
      heatmapId: const HeatmapId('test_heatmap'),
      data: heatmapData,
      radius: HeatmapRadius.fromPixels(radiusPx),
      opacity: 0.9,
      dissipating: true,
    );

    log.w(
        "🔥 Heatmap created (points: ${heatmapData.length}, radius: ${radiusPx}px, opacity: 0.9)");
  }

  final Map<String, Uint8List> _markerImageCache = {};

  /// Precache all marker icons for better performance
  Future<void> precacheAllMarkers() async {
    if (_isCreatingMarkers) {
      log.w("⚠️ Already creating markers, skipping precaching");
      return;
    }

    // Check if context is available for rendering
    if (_context == null) {
      log.w("⚠️ Context not available for precaching, skipping");
      return;
    }

    try {
      log.w("🚀 Starting marker precaching...");
      _isCreatingMarkers = true;
      notifyListeners();

      int successfulPrecaches = 0;
      int failedPrecaches = 0;

      // Precache friend markers
      final List<Future<void>> friendPrecacheFutures = friendList
          .where((friend) =>
              friend.location.latitude != 0 && friend.location.longitude != 0)
          .map((friend) async {
        try {
          // Version cache by avatar URL hash to avoid stale icons
          final String cacheKey =
              'friend_${friend.id}_${(friend.imageUrl ?? '').hashCode}_normal';
          if (!_markerImageCache.containsKey(cacheKey)) {
            // Convert to bytes for caching
            final Uint8List? imageBytes = await _convertWidgetToImage(
              _buildFriendMarkerWidget(friend, false),
            );
            if (imageBytes != null && imageBytes.isNotEmpty) {
              _markerImageCache[cacheKey] = imageBytes;
              successfulPrecaches++;
              log.w(
                  "✅ Cached friend marker: ${friend.id} (${imageBytes.length} bytes)");
            } else {
              failedPrecaches++;
              log.w(
                  "⚠️ Failed to create image for friend marker: ${friend.id}");
            }
          }

          // Cache highlighted version
          final String highlightedCacheKey =
              'friend_${friend.id}_${(friend.imageUrl ?? '').hashCode}_highlighted';
          if (!_markerImageCache.containsKey(highlightedCacheKey)) {
            final Uint8List? imageBytes = await _convertWidgetToImage(
              _buildFriendMarkerWidget(friend, true),
            );
            if (imageBytes != null && imageBytes.isNotEmpty) {
              _markerImageCache[highlightedCacheKey] = imageBytes;
              successfulPrecaches++;
              log.w(
                  "✅ Cached highlighted friend marker: ${friend.id} (${imageBytes.length} bytes)");
            } else {
              failedPrecaches++;
              log.w(
                  "⚠️ Failed to create highlighted image for friend marker: ${friend.id}");
            }
          }
        } catch (e) {
          failedPrecaches++;
          log.e("Error precaching friend marker ${friend.id}: $e");
        }
      }).toList();

      // Precache event markers
      final List<Future<void>> eventPrecacheFutures = eventList
          .where((event) =>
              event.postLocation?.latitude != null &&
              event.postLocation?.longitude != null)
          .map((event) async {
        try {
          // Version event cache by id + possible updatedAt/description hash for future changes
          final String cacheKey =
              'event_${event.id}_${(event.description ?? '').hashCode}_normal';
          if (!_markerImageCache.containsKey(cacheKey)) {
            final Uint8List? imageBytes = await _convertWidgetToImage(
              _buildEventMarkerWidget(event),
              isEventMarker: true,
            );
            if (imageBytes != null && imageBytes.isNotEmpty) {
              _markerImageCache[cacheKey] = imageBytes;
              successfulPrecaches++;
              log.w(
                  "✅ Cached event marker: ${event.id} (${imageBytes.length} bytes)");
            } else {
              failedPrecaches++;
              log.w("⚠️ Failed to create image for event marker: ${event.id}");
            }
          }

          // Cache highlighted version (use normal for now since event markers don't have highlighted version)
          final String highlightedCacheKey =
              'event_${event.id}_${(event.description ?? '').hashCode}_highlighted';
          if (!_markerImageCache.containsKey(highlightedCacheKey)) {
            final Uint8List? imageBytes = await _convertWidgetToImage(
              _buildEventMarkerWidget(event),
              isEventMarker: true,
            );
            if (imageBytes != null && imageBytes.isNotEmpty) {
              _markerImageCache[highlightedCacheKey] = imageBytes;
              successfulPrecaches++;
              log.w(
                  "✅ Cached highlighted event marker: ${event.id} (${imageBytes.length} bytes)");
            } else {
              failedPrecaches++;
              log.w(
                  "⚠️ Failed to create highlighted image for event marker: ${event.id}");
            }
          }
        } catch (e) {
          failedPrecaches++;
          log.e("Error precaching event marker ${event.id}: $e");
        }
      }).toList();

      // Precache cluster markers (create simple cluster widgets)
      final List<Future<void>> clusterPrecacheFutures = [];
      for (int count = 2; count <= 100; count++) {
        clusterPrecacheFutures.add(() async {
          try {
            final String cacheKey = 'cluster_$count';
            if (!_markerImageCache.containsKey(cacheKey)) {
              // Create a simple cluster widget
              final Widget clusterWidget = Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: _getClusterCircleColor(count),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      // ignore: deprecated_member_use
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    count > 99 ? '99+' : count.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );

              final Uint8List? imageBytes =
                  await _convertWidgetToImage(clusterWidget);
              if (imageBytes != null && imageBytes.isNotEmpty) {
                _markerImageCache[cacheKey] = imageBytes;
                successfulPrecaches++;
                log.w(
                    "✅ Cached cluster marker: $count (${imageBytes.length} bytes)");
              } else {
                failedPrecaches++;
                log.w("⚠️ Failed to create image for cluster marker: $count");
              }
            }
          } catch (e) {
            failedPrecaches++;
            log.e("Error precaching cluster marker for count $count: $e");
          }
        }());
      }

      // Wait for all precaching to complete
      await Future.wait([
        ...friendPrecacheFutures,
        ...eventPrecacheFutures,
        ...clusterPrecacheFutures,
      ]);

      log.w(
          "✅ Marker precaching completed. Successfully cached: $successfulPrecaches, Failed: $failedPrecaches, Total cache size: ${_markerImageCache.length}");

      // Update UI to show precaching is complete
      notifyListeners();
    } catch (e) {
      log.e("Error during marker precaching: $e");
    } finally {
      _isCreatingMarkers = false;
      notifyListeners();
    }
  }

  /// Clear marker cache to free memory
  void clearMarkerCache() {
    _markerImageCache.clear();
    log.w("🗑️ Marker cache cleared");
    notifyListeners();
  }

  /// Get circle color based on cluster size
  Color _getClusterCircleColor(int count) {
    if (count < 5) {
      return Colors.blue;
    } else if (count < 10) {
      return Colors.green;
    } else if (count < 20) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  /// Create markers from precached data for better performance
  Future<void> createMarkersFromPrecache() async {
    if (_isCreatingMarkers) {
      log.w("⚠️ Already creating markers, skipping");
      return;
    }

    try {
      log.w("🚀 Creating markers from precached data...");
      _isCreatingMarkers = true;
      notifyListeners();

      // Create friend markers from cache
      final List<Future<Marker?>> friendMarkerFutures = friendList
          .where((friend) =>
              friend.location.latitude != 0 && friend.location.longitude != 0)
          .map((friend) async {
        try {
          // Get cached marker icon
          final String cacheKey =
              'friend_${friend.id}_${(friend.imageUrl ?? '').hashCode}_normal';
          BitmapDescriptor markerIcon;

          if (_markerImageCache.containsKey(cacheKey)) {
            markerIcon =
                // ignore: deprecated_member_use
                BitmapDescriptor.fromBytes(_markerImageCache[cacheKey]!);
            log.w("✅ Using cached icon for friend ${friend.id}");
          } else {
            // Fallback to default marker if not cached
            log.w(
                "⚠️ No cached icon for friend ${friend.id}, creating custom icon...");
            markerIcon = await _createCustomMarkerIcon(friend, false);
          }

          return Marker(
            markerId: MarkerId('friend_${friend.id}'),
            position: LatLng(
              friend.location.latitude,
              friend.location.longitude,
            ),
            clusterManagerId: _clusterManager?.clusterManagerId,
            icon: markerIcon,
            onTap: () {
              // Highlight the selected marker by making it larger
              _highlightSelectedMarker(
                LatLng(friend.location.latitude, friend.location.longitude),
                'user',
                friend.id?.toString() ?? 'unknown',
              );

              // Animate to the friend location
              flyToCurrentPosition(
                position: LatLng(
                  friend.location.latitude,
                  friend.location.longitude,
                ),
              );

              // Open user info popup
              openUserInfoPopUp(friend);
            },
          );
        } catch (e) {
          log.e("Error creating friend marker ${friend.id}: $e");
          return null;
        }
      }).toList();

      // Create event markers from cache
      final List<Future<Marker?>> eventMarkerFutures = eventList
          .where((event) =>
              event.postLocation?.latitude != null &&
              event.postLocation?.longitude != null)
          .map((event) async {
        try {
          // Get cached marker icon
          final String cacheKey =
              'event_${event.id}_${(event.description ?? '').hashCode}_normal';
          BitmapDescriptor markerIcon;

          if (_markerImageCache.containsKey(cacheKey)) {
            markerIcon =
                // ignore: deprecated_member_use
                BitmapDescriptor.fromBytes(_markerImageCache[cacheKey]!);
            log.w("✅ Using cached icon for event ${event.id}");
          } else {
            // Fallback to default marker if not cached
            log.w(
                "⚠️ No cached icon for event ${event.id}, creating custom icon...");
            markerIcon = await _createEventMarkerIcon(event);
          }

          return Marker(
            markerId: MarkerId('event_${event.id}'),
            position: LatLng(
              event.postLocation?.latitude ?? 0,
              event.postLocation?.longitude ?? 0,
            ),
            clusterManagerId: _clusterManager?.clusterManagerId,
            icon: markerIcon,
            anchor: const Offset(0.5, 0.5),
            onTap: () {
              // Do not create a selected/large icon for events.
              // Only animate and open details.
              flyToCurrentPosition(
                position: LatLng(event.postLocation!.latitude!,
                    event.postLocation!.longitude!),
              );

              _context?.pushNamed("event_dialog_map", extra: {'post': event});
            },
          );
        } catch (e) {
          log.e("Error creating event marker ${event.id}: $e");
          return null;
        }
      }).toList();

      // Wait for all markers to be created in parallel
      log.w("⏳ Waiting for all markers to be created from cache...");
      final List<Marker?> allFriendMarkers =
          await Future.wait(friendMarkerFutures);
      final List<Marker?> allEventMarkers =
          await Future.wait(eventMarkerFutures);

      // Clear existing markers and add new ones
      googleMapMarkers.clear();

      // Add friend markers
      for (final marker in allFriendMarkers) {
        if (marker != null) {
          googleMapMarkers.add(marker);
        }
      }

      // Add event markers
      for (final marker in allEventMarkers) {
        if (marker != null) {
          googleMapMarkers.add(marker);
        }
      }

      // Add current user marker explicitly if we have their position and they aren't in friendList
      if (currentPosition != null &&
          !friendList
              .any((f) => f.id == locator<AuthService>().userProfile?.id)) {
        log.w("Adding explicit marker for current user");
        final user = locator<AuthService>().userProfile;
        if (user != null) {
          final nearbyFriend = NearbyFriend.fromUserObject(user);
          nearbyFriend.nearbyLocation = Location(
            latitude: currentPosition!.latitude,
            longitude: currentPosition!.longitude,
          );
          nearbyFriend.isOnline = true;
          nearbyFriend.timeAgo = "Live";

          final userMarker = await _createCustomMarkerIcon(nearbyFriend, false);
          googleMapMarkers.add(Marker(
            markerId: const MarkerId('current_user'),
            position:
                LatLng(currentPosition!.latitude, currentPosition!.longitude),
            icon: userMarker,
            onTap: () {
              flyToCurrentPosition(
                position: LatLng(
                    currentPosition!.latitude, currentPosition!.longitude),
              );
              openUserInfoPopUp(nearbyFriend);
            },
          ));
        }
      }

      // Clear marker creation flag
      _isCreatingMarkers = false;

      log.w(
          "✅ Successfully created ${allFriendMarkers.length} friend markers and ${allEventMarkers.length} event markers from cache");

      // Ensure UI is updated with new markers
      notifyListeners();

      // Small delay to ensure markers are rendered, then notify again
      Future.delayed(const Duration(milliseconds: 100), () {
        if (!disposed) {
          log.w("📊 Final notification - markers should now be visible");
          log.w("📊 Total markers available: ${googleMapMarkers.length}");
          notifyListeners();
        }
      });

      // Now that markers are created, update clustering and heatmap
      _updateClusteringAndHeatmap();

      // If still no markers, log and bail early
      if (googleMapMarkers.isEmpty) {
        log.w("⚠️ No markers created from cache. Check cache keys and data.");
      }
    } catch (e) {
      log.e("Error creating markers from cache: $e");
      _isCreatingMarkers = false;
      notifyListeners();
    }
  }

  /// Simple markers fallback in case cached/custom icons fail
  Future<void> _createSimpleMarkersFallback() async {
    try {
      log.w("🧭 Creating simple fallback markers...");
      final List<Marker> fallback = [];

      for (final friend in friendList) {
        final double hue = friend.isBestFriend == "true"
            ? BitmapDescriptor.hueRed
            : friend.isFriend == "true"
                ? BitmapDescriptor.hueBlue
                : BitmapDescriptor.hueGreen;
        fallback.add(Marker(
          markerId: MarkerId('friend_${friend.id}'),
          position: LatLng(friend.location.latitude, friend.location.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(hue),
          clusterManagerId: _clusterManager?.clusterManagerId,
        ));
      }

      for (final event in eventList) {
        final lat = event.postLocation?.latitude;
        final lng = event.postLocation?.longitude;
        if (lat != null && lng != null) {
          fallback.add(Marker(
            markerId: MarkerId('event_${event.id}'),
            position: LatLng(lat, lng),
            icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueOrange),
            clusterManagerId: _clusterManager?.clusterManagerId,
          ));
        }
      }

      if (fallback.isNotEmpty) {
        googleMapMarkers.addAll(fallback);
        notifyListeners();
        log.w("✅ Fallback markers added: ${fallback.length}");
      }
    } catch (e) {
      log.e("Error in _createSimpleMarkersFallback: $e");
    }
  }

  /// Update clustering and heatmap after markers are created
  void _updateClusteringAndHeatmap() {
    try {
      log.w("🔄 Updating clustering and heatmap...");

      // Update cluster manager with new markers
      if (_clusterManager != null) {
        // Force cluster manager to recalculate with new markers
        // Note: ClusterManager doesn't have updateMarkers method,
        // it automatically handles marker updates through the markers parameter
        log.w(
            "✅ Cluster manager ready with ${googleMapMarkers.length} markers");

        // Force a cluster recalculation to ensure all clusters are properly created
        _forceClusterRecalculation();
      }

      // Update heatmap with new marker positions
      if (_heatmapLayer != null) {
        _createHeatmap(); // Recreate heatmap with new data
        log.w("✅ Heatmap updated with new marker positions");
      }

      notifyListeners();
    } catch (e) {
      log.e("Error updating clustering and heatmap: $e");
    }
  }

  /// Refresh markers from cache (useful after data updates)
  Future<void> refreshMarkersFromCache() async {
    log.w("🔄 Refreshing markers from cache...");
    await createMarkersFromPrecache();
  }

  /// Check if markers are ready from cache
  bool get areMarkersReadyFromCache {
    return googleMapMarkers.isNotEmpty && !_isCreatingMarkers;
  }

  /// Get cache statistics
  Map<String, dynamic> getMarkerCacheStats() {
    final int totalCached = _markerImageCache.length;
    final int friendMarkers =
        _markerImageCache.keys.where((key) => key.startsWith('friend_')).length;
    final int eventMarkers =
        _markerImageCache.keys.where((key) => key.startsWith('event_')).length;
    final int clusterMarkers = _markerImageCache.keys
        .where((key) => key.startsWith('cluster_'))
        .length;

    // Calculate cache health
    final int validImages =
        _markerImageCache.values.where((bytes) => bytes.isNotEmpty).length;
    final int emptyImages = totalCached - validImages;

    return {
      'total_cached': totalCached,
      'valid_images': validImages,
      'empty_images': emptyImages,
      'friend_markers': friendMarkers,
      'event_markers': eventMarkers,
      'cluster_markers': clusterMarkers,
      'cache_health': emptyImages == 0 ? 'healthy' : 'needs_repair',
      'cache_keys': _markerImageCache.keys.toList(),
    };
  }

  /// Validate and repair marker cache
  Future<void> validateAndRepairCache() async {
    log.w("🔧 Starting cache validation and repair...");

    final Map<String, Uint8List> validCache = {};
    int repairedCount = 0;
    int removedCount = 0;

    for (final entry in _markerImageCache.entries) {
      final String key = entry.key;
      final Uint8List bytes = entry.value;

      if (bytes.isNotEmpty) {
        validCache[key] = bytes;
      } else {
        removedCount++;
        log.w("🗑️ Removing empty image from cache: $key");

        // Try to recreate the image
        try {
          Uint8List? newImageBytes;

          if (key.startsWith('friend_')) {
            final friendId = key.split('_')[1];
            final isHighlighted = key.contains('highlighted');
            final friend = friendList.firstWhere(
              (f) => f.id.toString() == friendId,
              orElse: () => friendList.first,
            );

            newImageBytes = await _convertWidgetToImage(
              _buildFriendMarkerWidget(friend, isHighlighted),
            );
          } else if (key.startsWith('event_')) {
            final eventId = key.split('_')[1];
            final event = eventList.firstWhere(
              (e) => e.id.toString() == eventId,
              orElse: () => eventList.first,
            );

            newImageBytes = await _convertWidgetToImage(
              _buildEventMarkerWidget(event),
              isEventMarker: true,
            );
          } else if (key.startsWith('cluster_')) {
            final count = int.tryParse(key.split('_')[1]) ?? 2;
            final clusterWidget = Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: _getClusterCircleColor(count),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    // ignore: deprecated_member_use
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  count > 99 ? '99+' : count.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );

            newImageBytes = await _convertWidgetToImage(clusterWidget);
          }

          if (newImageBytes != null && newImageBytes.isNotEmpty) {
            validCache[key] = newImageBytes;
            repairedCount++;
            log.w("🔧 Repaired image in cache: $key");
          }
        } catch (e) {
          log.e("Error repairing image for key $key: $e");
        }
      }
    }

    // Update cache with valid images
    _markerImageCache.clear();
    _markerImageCache.addAll(validCache);

    log.w(
        "🔧 Cache repair completed. Repaired: $repairedCount, Removed: $removedCount, Final size: ${_markerImageCache.length}");
    notifyListeners();
  }

  ///save network images to cache
  Future<String> saveImage(String url) async {
    print("save image called");

    // Get image data
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      // Get app's documents directory
      final directory = await getApplicationDocumentsDirectory();

      // Extract file name from URL
      final fileName = path.basename(url);

      // Create full file path
      final filePath = path.join(directory.path, fileName);

      // Save image to file
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      log.w("🔧 Image saved to: $filePath");

      return filePath;
    } else {
      throw Exception('Failed to download image');
    }
  }
}
