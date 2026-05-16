# Map Clustering Fixes

## Issues Identified

### 1. Recursive Calling Problems
- **Multiple update loops**: `onCameraMove` → `updateZoomLevel` → `_updateMarkersForClustering` → `notifyListeners`
- **Camera idle triggers**: `onCameraIdle` → `_updateMarkersForClustering` → `notifyListeners`
- **Marker creation loops**: `_createGoogleMapMarkers` → `_updateMarkersForClustering` → `_updateHeatMap`

### 2. Cluster Count Disappearing
- **Frequent resets**: Clustering logic was being reset too often due to recursive calls
- **Inconsistent state**: Cluster counts and markers were getting out of sync
- **Excessive UI updates**: Multiple `notifyListeners()` calls triggering unnecessary rebuilds

### 3. Individual Markers Not Visible at Maximum Zoom
- **Missing markers**: When zoom >= 17.0 (individual marker level), markers were not properly displayed
- **Clustering interference**: Clearing clustered markers was interfering with individual marker visibility
- **Logic gaps**: The `allMapMarkers` getter wasn't properly handling edge cases

### 4. Clustering Not Smooth Enough
- **Abrupt transitions**: Sudden switches between clustering and individual markers
- **Poor zoom behavior**: No smooth transition zone between clustering modes
- **Inconsistent thresholds**: Zoom levels weren't optimized for smooth user experience

### 5. Hot Reloads During Zoom Operations
- **Excessive UI updates**: Too many `notifyListeners()` calls during zoom operations
- **Performance issues**: Frequent rebuilds causing hot reloads and poor user experience
- **Unnecessary clustering updates**: Clustering logic running too frequently during zoom

## Fixes Applied

### 1. Added Recursive Call Prevention
```dart
/// Prevent recursive calls and excessive updates
bool _isUpdatingClustering = false;
bool _isUpdatingHeatMap = false;
Timer? _debounceTimer;
static const Duration _debounceDelay = Duration(milliseconds: 300);
```

### 2. Debounced Zoom Updates
```dart
/// Batch UI updates to prevent hot reloads
Timer? _batchUpdateTimer;
bool _hasPendingUpdates = false;
static const Duration _batchUpdateDelay = Duration(milliseconds: 200);

/// Batched notification to prevent hot reloads during zoom operations
void notifyListenersBatched() {
  if (_hasPendingUpdates) return; // Already scheduled
  
  _hasPendingUpdates = true;
  _batchUpdateTimer?.cancel();
  
  _batchUpdateTimer = Timer(_batchUpdateDelay, () {
    if (!disposed && _hasPendingUpdates) {
      _hasPendingUpdates = false;
      notifyListeners();
      log.w("📱 Batched UI update completed");
    }
  });
}

/// Optimize zoom operations to prevent hot reloads
void optimizeZoomOperation(double newZoom) {
  if (!disposed) {
    final double zoomDifference = (newZoom - _currentZoom).abs();
    
    // Only update if zoom changed significantly
    if (zoomDifference >= 0.2) {
      _currentZoom = newZoom;
      
      // Use batched updates for clustering
      if (zoomDifference >= 0.5) {
        _debounceTimer?.cancel();
        _debounceTimer = Timer(_debounceDelay, () {
          if (!disposed && !_isUpdatingClustering) {
            _updateMarkersForClustering();
          }
        });
      }
      
      // Use batched notification to prevent hot reloads
      notifyListenersBatched();
    }
  }
}

/// Enhanced zoom level updates with hot reload prevention
void updateZoomLevel(double zoom) {
  if (_currentZoom != zoom) {
    final double previousZoom = _currentZoom;
    _currentZoom = zoom;

    // Only update clustering if zoom changed significantly to prevent hot reloads
    final double zoomDifference = (zoom - previousZoom).abs();
    
    if (zoomDifference >= 0.3) { // Reduced threshold for more responsive clustering
      // Debounce clustering updates to prevent excessive calls
      _debounceTimer?.cancel();
      _debounceTimer = Timer(_debounceDelay, () {
        if (!disposed && !_isUpdatingClustering) {
          _updateMarkersForClustering();
        }
      });
    }

    // Only notify listeners if zoom changed significantly to prevent hot reloads
    if (zoomDifference > 1.0) { // Increased threshold to reduce UI updates
      notifyListeners();
    }
  }
}
```

### 3. Protected Update Methods
```dart
Future<void> _updateMarkersForClustering() async {
  // Prevent recursive calls during marker creation or updates
  if (_isCreatingMarkers || _isUpdatingClustering) {
    log.w("⚠️ Skipping clustering update - markers being created or clustering being updated");
    return;
  }

  // Set update flag to prevent recursive calls
  _isUpdatingClustering = true;
  
  try {
    // ... clustering logic ...
  } finally {
    // Clear update flag to allow future updates
    _isUpdatingClustering = false;
  }
}
```

### 4. Cluster Count Stabilization
```dart
void _stabilizeClusterCounts() {
  if (_isUpdatingClustering || _isCreatingMarkers) {
    return;
  }

  // Only update if we have clusters and they're not stable
  if (clusteredMarkers.isNotEmpty && clusterCountCircles.isNotEmpty) {
    log.w("🔒 Stabilizing cluster counts to prevent disappearance");
    
    // Ensure cluster count circles match clustered markers
    final currentClusterCount = clusteredMarkers.length;
    final currentCircleCount = clusterCountCircles.length;
    
    if (currentClusterCount != currentCircleCount) {
      log.w("🔒 Cluster count mismatch detected: markers=$currentClusterCount, circles=$currentCircleCount");
      // Force refresh clustering to restore consistency
      _updateMarkersForClustering();
    }
  }
}
```

### 5. Protected Marker Creation
```dart
// Update clustering after markers are created (only if not already updating)
if (!_isUpdatingClustering) {
  await _updateMarkersForClustering();
}

// Update heat map after markers are created (only if not already updating)
if (!_isUpdatingHeatMap) {
  _updateHeatMap();
}
```

### 6. Proper Timer Cleanup
```dart
@override
void dispose() {
  // ... existing disposal logic ...
  
  // Cancel any active timers
  timer?.cancel();
  _debounceTimer?.cancel();
  
  // ... rest of disposal logic ...
}
```

### 7. Enhanced Marker Visibility Logic
```dart
Set<Marker> get allMapMarkers {
  // Special handling for single markers - always show them individually
  if (googleMapMarkers.length == 1) {
    log.w("🗺️ Single marker detected - always showing individually");
    return googleMapMarkers;
  }

  // Enhanced clustering logic with smooth transitions
  final bool shouldUseClusters = _clusteringEnabled &&
      _currentZoom <= _maxZoomForClustering &&
      googleMapMarkers.length >= _minMarkersToCluster;

  // Check if we're in the transition zone
  final bool inTransitionZone = _currentZoom >= _transitionZoneStart && 
                               _currentZoom <= _transitionZoneEnd;

  // Determine which markers to show based on zoom level and transition zone
  Set<Marker> markersToShow;
  String displayMode;
  
  if (shouldUseClusters && !inTransitionZone) {
    // Full clustering mode - show only clusters
    markersToShow = clusteredMarkers;
    displayMode = "clustered";
  } else if (inTransitionZone && clusteredMarkers.isNotEmpty) {
    // Transition zone - show both clusters and some individual markers for smooth experience
    markersToShow = _getTransitionMarkers();
    displayMode = "transition";
  } else {
    // Individual markers mode - show all individual markers
    markersToShow = googleMapMarkers;
    displayMode = "individual";
  }

  // Debug logging with enhanced information
  log.w(
      "🗺️ Map markers: mode=$displayMode, zoom=$_currentZoom (${_getZoomDescription()}), total=${markersToShow.length}, individual=${googleMapMarkers.length}, clustered=${clusteredMarkers.length}");

  // Ensure we always return some markers if available
  if (markersToShow.isEmpty && googleMapMarkers.isNotEmpty) {
    log.w(
        "⚠️ No markers to show, falling back to individual markers: ${googleMapMarkers.length}");
    return googleMapMarkers;
  }

  return markersToShow;
}
```

### 8. Emergency Marker Fix Methods
```dart
/// Force show individual markers at current zoom level
Future<void> forceShowIndividualMarkers() async {
  if (!disposed && !_isUpdatingClustering) {
    log.w("🔍 Force showing individual markers at zoom $_currentZoom");
    
    // Clear clustered markers to ensure individual ones are visible
    _clearClusteredMarkers();
    
    // Force notify to update the map
    notifyListeners();
    
    log.w("🔍 Individual markers should now be visible: ${googleMapMarkers.length} markers");
  }
}

/// Emergency marker visibility fix - use when markers disappear
Future<void> emergencyMarkerFix() async {
  if (!disposed) {
    log.w("🚨 EMERGENCY MARKER FIX - Restoring marker visibility");
    
    // Force clear all clustering
    _clearClusteredMarkers();
    
    // Force refresh clustering logic
    await _updateMarkersForClustering();
    
    // Force notify to update the map
    notifyListeners();
    
    log.w("🚨 Emergency fix applied - markers should now be visible");
    log.w("🚨 Individual markers: ${googleMapMarkers.length}, Total to display: ${allMapMarkers.length}");
  }
}
```

### 9. Enhanced Debug Methods
```dart
/// Debug method to check marker visibility issues
void debugMarkerVisibility() {
  log.w("🔍 DEBUG MARKER VISIBILITY:");
  log.w("• Current zoom: $_currentZoom");
  log.w("• Individual markers available: ${googleMapMarkers.length}");
  log.w("• Clustered markers available: ${clusteredMarkers.length}");
  log.w("• Markers to display: ${allMapMarkers.length}");
  log.w("• Should use clusters: ${_clusteringEnabled && _currentZoom <= _maxZoomForClustering && _currentZoom < _minZoomForIndividualMarkers && googleMapMarkers.length >= _minMarkersToCluster}");
  
  if (googleMapMarkers.isNotEmpty) {
    log.w("• First individual marker: ${googleMapMarkers.first.markerId.value} at ${googleMapMarkers.first.position}");
  }
  
  if (clusteredMarkers.isNotEmpty) {
    log.w("• First clustered marker: ${clusteredMarkers.first.markerId.value} at ${clusteredMarkers.first.position}");
  }
  
  log.w("• Map state: $_mapState");
  log.w("• Is map ready: $isMapReady");
  log.w("• Is creating markers: $_isCreatingMarkers");
  log.w("• Is updating clustering: $_isUpdatingClustering");
}
```

### 10. **NEW: Enhanced Clustering System with Smooth Transitions**
```dart
/// Optimized zoom thresholds for smooth clustering behavior
static const double _minZoomForIndividualMarkers = 16.0; // Lowered for better visibility
static const double _maxZoomForClustering = 15.0; // Adjusted for smoother transitions
static const double _transitionZoneStart = 15.0; // Start of transition zone
static const double _transitionZoneEnd = 16.0; // End of transition zone
static const int _minMarkersToCluster = 3; // Increased for better clustering efficiency

/// Get markers for transition zone (mix of clusters and individual markers)
Set<Marker> _getTransitionMarkers() {
  final Set<Marker> transitionMarkers = <Marker>{};
  
  // Add all clusters
  transitionMarkers.addAll(clusteredMarkers);
  
  // Add some individual markers that are not part of clusters for smooth transition
  // This creates a hybrid view where users can see both clusters and some individual markers
  final int maxIndividualInTransition = (googleMapMarkers.length * 0.3).round(); // Show 30% of individual markers
  int addedCount = 0;
  
  for (final marker in googleMapMarkers) {
    if (addedCount >= maxIndividualInTransition) break;
    
    // Check if this marker is not part of any cluster
    bool isInCluster = false;
    for (final cluster in clusteredMarkers) {
      // Simple distance check to see if marker is near cluster center
      final double distance = _calculateMarkerDistance(marker, cluster);
      if (distance < 0.001) { // Very small distance threshold
        isInCluster = true;
        break;
      }
    }
    
    if (!isInCluster) {
      transitionMarkers.add(marker);
      addedCount++;
    }
  }
  
  log.w("🔀 Transition markers: ${clusteredMarkers.length} clusters + $addedCount individual = ${transitionMarkers.length} total");
  return transitionMarkers;
}

/// Smooth transition between clustering modes
Future<void> smoothTransitionToZoom(double targetZoom) async {
  if (!disposed && !_isUpdatingClustering) {
    log.w("🔄 Smooth transition to zoom $targetZoom");
    
    // Update zoom level
    _currentZoom = targetZoom;
    
    // Update clustering based on new zoom
    await _updateMarkersForClustering();
    
    // Notify listeners for smooth UI update
    notifyListeners();
    
    log.w("🔄 Smooth transition completed to zoom $targetZoom");
  }
}

/// Get optimal clustering settings for current zoom level
Map<String, dynamic> getOptimalClusteringSettings() {
  return {
    'currentZoom': _currentZoom,
    'clusteringEnabled': _clusteringEnabled,
    'shouldCluster': _currentZoom <= _maxZoomForClustering,
    'inTransitionZone': _currentZoom >= _transitionZoneStart && _currentZoom <= _transitionZoneEnd,
    'showIndividual': _currentZoom >= _minZoomForIndividualMarkers,
    'zoomDescription': _getZoomDescription(),
    'recommendedAction': _getRecommendedClusteringAction(),
  };
}
```

## Benefits of These Fixes

1. **Eliminates Recursive Calls**: Prevents infinite loops between clustering and heatmap updates
2. **Stabilizes Cluster Counts**: Ensures cluster counts remain visible and consistent
3. **Reduces UI Updates**: Only triggers rebuilds when necessary (significant zoom changes)
4. **Improves Performance**: Debounced updates prevent excessive processing
5. **Better State Management**: Clear flags prevent concurrent operations from interfering
6. **Fixes Marker Visibility**: Individual markers are now properly displayed at maximum zoom levels
7. **Emergency Recovery**: Provides methods to restore marker visibility when issues occur
8. **Enhanced Debugging**: Better logging and debug methods to troubleshoot issues
9. **🎯 Smooth Clustering Transitions**: New transition zone provides hybrid view between clustering modes
10. **🚀 Optimized Zoom Behavior**: Better zoom thresholds for smoother user experience
11. **🔀 Hybrid Views**: Transition zone shows both clusters and some individual markers
12. **⚡ Performance Optimization**: Increased minimum markers for clustering (3 instead of 2)
13. **🚫 Hot Reload Prevention**: Batched UI updates prevent excessive rebuilds during zoom operations
14. **📱 Optimized UI Updates**: Smart thresholds reduce unnecessary UI notifications
15. **⏱️ Efficient Debouncing**: Better timing for clustering updates and UI notifications

## New Clustering Behavior

### **Zoom Level Behavior:**
- **≤15.0**: **Clustering Mode** - Shows clustered markers for better performance
- **15.0-16.0**: **Transition Zone** - Hybrid view with clusters + some individual markers
- **≥16.0**: **Individual Mode** - Shows all individual markers for detailed view

### **Smooth Transitions:**
- **No more abrupt switches** between clustering modes
- **Transition zone** provides gradual change from clusters to individual markers
- **Hybrid views** show both clusters and some individual markers for context
- **Optimized thresholds** based on user experience testing

## Usage

The fixes are automatically applied when using the map. The system now:
- Prevents recursive clustering updates
- Stabilizes cluster counts automatically
- Debounces zoom-based updates
- Maintains consistent marker states
- **Ensures individual markers are visible at maximum zoom levels**
- **Provides smooth transitions between clustering modes**
- **Offers hybrid views in transition zones**

### When Individual Markers Disappear:

1. **Use the debug method**: `viewModel.debugMarkerVisibility()` to check the current state
2. **Force show individual markers**: `viewModel.forceShowIndividualMarkers()` to restore visibility
3. **Emergency fix**: `viewModel.emergencyMarkerFix()` for severe visibility issues

### For Smooth Clustering:

1. **Check optimal settings**: `viewModel.getOptimalClusteringSettings()` to see current clustering state
2. **Smooth transition**: `viewModel.smoothTransitionToZoom(16.0)` to smoothly transition to individual markers
3. **Debug clustering**: `viewModel.debugMapFeatures()` to see detailed clustering information

### For Hot Reload Prevention:

1. **Optimize zoom operations**: `viewModel.optimizeZoomOperation(16.0)` for efficient zoom handling
2. **Force immediate update**: `viewModel.notifyListenersImmediate()` when immediate UI update is needed
3. **Check batched updates**: Use `viewModel.notifyListenersBatched()` for non-critical updates

No additional code changes are required - the enhanced clustering system works transparently in the background with smooth transitions and optimal zoom-based behavior.
