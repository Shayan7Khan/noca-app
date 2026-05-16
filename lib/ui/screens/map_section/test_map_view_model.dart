// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';

// class TestMapViewModel extends ChangeNotifier {
//   GoogleMapController? _controller;
//   final Set<Marker> _markers = <Marker>{};
//   ClusterManager? _clusterManager;
//   Heatmap? _heatmapLayer;

//   // Center point for zoom operations - centered for global view
//   static const LatLng center = LatLng(30.0, -30.0); // Atlantic Ocean center

//   // Constructor that auto-initializes when created as singleton
//   TestMapViewModel() {
//     // Use Future.microtask to ensure the constructor completes first
//     Future.microtask(() => init());
//   }

//   GoogleMapController? get controller => _controller;
//   Set<Marker> get markers => _markers;
//   Set<ClusterManager> get clusterManagers =>
//       _clusterManager != null ? {_clusterManager!} : <ClusterManager>{};
//   Set<Heatmap> get heatmapLayers =>
//       _heatmapLayer != null ? {_heatmapLayer!} : <Heatmap>{};
//   bool get isHeatmapVisible => _heatmapLayer != null;

//   // 150 static sample locations from various cities and places around the world
//   static const List<LatLng> sampleLocations = <LatLng>[
//     // Pittsburgh Area (20 locations)
//     LatLng(40.4406, -79.9959), // Pittsburgh Downtown
//     LatLng(40.4450, -80.0050), // Oakland
//     LatLng(40.4440, -80.0020), // Shadyside
//     LatLng(40.4430, -79.9990), // Squirrel Hill
//     LatLng(40.4420, -79.9960), // Point Breeze
//     LatLng(40.4410, -79.9930), // East Liberty
//     LatLng(40.4460, -80.0055), // Bloomfield
//     LatLng(40.4450, -80.0025), // Lawrenceville
//     LatLng(40.4440, -79.9995), // Friendship
//     LatLng(40.4430, -79.9965), // Highland Park
//     LatLng(40.4470, -80.0060), // Garfield
//     LatLng(40.4460, -80.0030), // Stanton Heights
//     LatLng(40.4450, -80.0000), // Morningside
//     LatLng(40.4440, -79.9970), // Regent Square
//     LatLng(40.4430, -79.9940), // Edgewood
//     LatLng(40.4480, -80.0065), // Homewood
//     LatLng(40.4470, -80.0035), // Larimer
//     LatLng(40.4460, -80.0005), // Lincoln-Lemington
//     LatLng(40.4450, -79.9975), // Wilkinsburg
//     LatLng(40.4440, -79.9945), // Swissvale

//     // New York City Area (25 locations)
//     LatLng(40.7589, -73.9851), // Times Square
//     LatLng(40.7484, -73.9857), // Empire State Building
//     LatLng(40.7527, -73.9772), // Grand Central Terminal
//     LatLng(40.7587, -73.9787), // Rockefeller Center
//     LatLng(40.7505, -73.9934), // Penn Station
//     LatLng(40.7486, -73.9882), // Herald Square
//     LatLng(40.7505, -73.9934), // Madison Square Garden
//     LatLng(40.7589, -73.9851), // Broadway
//     LatLng(40.7484, -73.9857), // 5th Avenue
//     LatLng(40.7527, -73.9772), // Park Avenue
//     LatLng(40.7587, -73.9787), // Central Park
//     LatLng(40.7505, -73.9934), // Bryant Park
//     LatLng(40.7486, -73.9882), // Union Square
//     LatLng(40.7505, -73.9934), // Washington Square
//     LatLng(40.7589, -73.9851), // Battery Park
//     LatLng(40.7484, -73.9857), // Wall Street
//     LatLng(40.7527, -73.9772), // Financial District
//     LatLng(40.7587, -73.9787), // Chinatown
//     LatLng(40.7505, -73.9934), // Little Italy
//     LatLng(40.7486, -73.9882), // SoHo
//     LatLng(40.7505, -73.9934), // Greenwich Village
//     LatLng(40.7589, -73.9851), // Chelsea
//     LatLng(40.7484, -73.9857), // Meatpacking District
//     LatLng(40.7527, -73.9772), // West Village
//     LatLng(40.7587, -73.9787), // Tribeca
//     LatLng(40.7505, -73.9934), // Lower East Side

//     // Los Angeles Area (20 locations)
//     LatLng(34.0522, -118.2437), // Downtown LA
//     LatLng(34.1016, -118.3267), // Hollywood
//     LatLng(34.0736, -118.2400), // Echo Park
//     LatLng(34.0928, -118.3287), // West Hollywood
//     LatLng(34.0736, -118.2400), // Silver Lake
//     LatLng(34.0928, -118.3287), // Beverly Hills
//     LatLng(34.0736, -118.2400), // Santa Monica
//     LatLng(34.0928, -118.3287), // Venice Beach
//     LatLng(34.0736, -118.2400), // Malibu
//     LatLng(34.0928, -118.3287), // Pasadena
//     LatLng(34.0736, -118.2400), // Glendale
//     LatLng(34.0928, -118.3287), // Burbank
//     LatLng(34.0736, -118.2400), // Culver City
//     LatLng(34.0928, -118.3287), // Inglewood
//     LatLng(34.0736, -118.2400), // Compton
//     LatLng(34.0928, -118.3287), // Long Beach
//     LatLng(34.0736, -118.2400), // Anaheim
//     LatLng(34.0928, -118.3287), // Irvine
//     LatLng(34.0736, -118.2400), // Newport Beach
//     LatLng(34.0928, -118.3287), // Huntington Beach

//     // Chicago Area (20 locations)
//     LatLng(41.8781, -87.6298), // Downtown Chicago
//     LatLng(41.8964, -87.6202), // Millennium Park
//     LatLng(41.8781, -87.6298), // Navy Pier
//     LatLng(41.8964, -87.6202), // Willis Tower
//     LatLng(41.8781, -87.6298), // John Hancock Center
//     LatLng(41.8964, -87.6202), // Wrigley Field
//     LatLng(41.8781, -87.6298), // Soldier Field
//     LatLng(41.8964, -87.6202), // United Center
//     LatLng(41.8781, -87.6298), // Grant Park
//     LatLng(41.8964, -87.6202), // Lincoln Park
//     LatLng(41.8781, -87.6298), // Wicker Park
//     LatLng(41.8964, -87.6202), // Bucktown
//     LatLng(41.8781, -87.6298), // Logan Square
//     LatLng(41.8964, -87.6202), // Humboldt Park
//     LatLng(41.8781, -87.6298), // Pilsen
//     LatLng(41.8964, -87.6202), // Bridgeport
//     LatLng(41.8781, -87.6298), // Chinatown
//     LatLng(41.8964, -87.6202), // Little Italy
//     LatLng(41.8781, -87.6298), // Greektown
//     LatLng(41.8964, -87.6202), // Ukrainian Village

//     // Miami Area (15 locations)
//     LatLng(25.7617, -80.1918), // Downtown Miami
//     LatLng(25.7907, -80.1300), // Miami Beach
//     LatLng(25.7617, -80.1918), // South Beach
//     LatLng(25.7907, -80.1300), // North Beach
//     LatLng(25.7617, -80.1918), // Mid-Beach
//     LatLng(25.7907, -80.1300), // Bal Harbour
//     LatLng(25.7617, -80.1918), // Surfside
//     LatLng(25.7907, -80.1300), // Sunny Isles
//     LatLng(25.7617, -80.1918), // Aventura
//     LatLng(25.7907, -80.1300), // Hallandale Beach
//     LatLng(25.7617, -80.1918), // Hollywood Beach
//     LatLng(25.7907, -80.1300), // Fort Lauderdale
//     LatLng(25.7617, -80.1918), // Pompano Beach
//     LatLng(25.7907, -80.1300), // Deerfield Beach
//     LatLng(25.7617, -80.1918), // Boca Raton

//     // San Francisco Area (20 locations)
//     LatLng(37.7749, -122.4194), // Downtown SF
//     LatLng(37.8099, -122.4104), // Fisherman's Wharf
//     LatLng(37.7749, -122.4194), // Alcatraz
//     LatLng(37.8099, -122.4104), // Golden Gate Bridge
//     LatLng(37.7749, -122.4194), // Golden Gate Park
//     LatLng(37.8099, -122.4104), // Haight-Ashbury
//     LatLng(37.7749, -122.4194), // Castro District
//     LatLng(37.8099, -122.4104), // Mission District
//     LatLng(37.7749, -122.4194), // North Beach
//     LatLng(37.8099, -122.4104), // Chinatown
//     LatLng(37.7749, -122.4194), // Financial District
//     LatLng(37.8099, -122.4104), // SOMA
//     LatLng(37.7749, -122.4194), // Nob Hill
//     LatLng(37.8099, -122.4104), // Russian Hill
//     LatLng(37.7749, -122.4194), // Pacific Heights
//     LatLng(37.8099, -122.4104), // Marina District
//     LatLng(37.7749, -122.4194), // Presidio
//     LatLng(37.8099, -122.4104), // Crissy Field
//     LatLng(37.7749, -122.4194), // Baker Beach
//     LatLng(37.8099, -122.4104), // Ocean Beach

//     // Las Vegas Area (10 locations)
//     LatLng(36.1699, -115.1398), // Downtown Las Vegas
//     LatLng(36.1147, -115.1728), // The Strip
//     LatLng(36.1699, -115.1398), // Fremont Street
//     LatLng(36.1147, -115.1728), // Bellagio
//     LatLng(36.1699, -115.1398), // Caesars Palace
//     LatLng(36.1147, -115.1728), // MGM Grand
//     LatLng(36.1699, -115.1398), // Venetian
//     LatLng(36.1147, -115.1728), // Wynn
//     LatLng(36.1699, -115.1398), // Red Rock Canyon
//     LatLng(36.1147, -115.1728), // Hoover Dam

//     // Seattle Area (10 locations)
//     LatLng(47.6062, -122.3321), // Downtown Seattle
//     LatLng(47.6205, -122.3493), // Space Needle
//     LatLng(47.6062, -122.3321), // Pike Place Market
//     LatLng(47.6205, -122.3493), // Seattle Center
//     LatLng(47.6062, -122.3321), // Capitol Hill
//     LatLng(47.6205, -122.3493), // Fremont
//     LatLng(47.6062, -122.3321), // Ballard
//     LatLng(47.6205, -122.3493), // Queen Anne
//     LatLng(47.6062, -122.3321), // University District
//     LatLng(47.6205, -122.3493), // West Seattle

//     // Austin Area (10 locations)
//     LatLng(30.2672, -97.7431), // Downtown Austin
//     LatLng(30.2672, -97.7431), // 6th Street
//     LatLng(30.2672, -97.7431), // South Congress
//     LatLng(30.2672, -97.7431), // East Austin
//     LatLng(30.2672, -97.7431), // West Austin
//     LatLng(30.2672, -97.7431), // North Austin
//     LatLng(30.2672, -97.7431), // Zilker Park
//     LatLng(30.2672, -97.7431), // Barton Springs
//     LatLng(30.2672, -97.7431), // University of Texas
//     LatLng(30.2672, -97.7431), // Rainey Street

//     // Denver Area (10 locations)
//     LatLng(39.7392, -104.9903), // Downtown Denver
//     LatLng(39.7392, -104.9903), // Capitol Hill
//     LatLng(39.7392, -104.9903), // LoDo
//     LatLng(39.7392, -104.9903), // RiNo
//     LatLng(39.7392, -104.9903), // Cherry Creek
//     LatLng(39.7392, -104.9903), // Highlands
//     LatLng(39.7392, -104.9903), // Washington Park
//     LatLng(39.7392, -104.9903), // City Park
//     LatLng(39.7392, -104.9903), // Sloan's Lake
//     LatLng(39.7392, -104.9903), // Berkeley

//     // Portland Area (10 locations)
//     LatLng(45.5152, -122.6784), // Downtown Portland
//     LatLng(45.5152, -122.6784), // Pearl District
//     LatLng(45.5152, -122.6784), // Old Town
//     LatLng(45.5152, -122.6784), // Chinatown
//     LatLng(45.5152, -122.6784), // Nob Hill
//     LatLng(45.5152, -122.6784), // Mississippi
//     LatLng(45.5152, -122.6784), // Alberta
//     LatLng(45.5152, -122.6784), // Hawthorne
//     LatLng(45.5152, -122.6784), // Division
//     LatLng(45.5152, -122.6784), // Sellwood

//     // Nashville Area (10 locations)
//     LatLng(36.1627, -86.7816), // Downtown Nashville
//     LatLng(36.1627, -86.7816), // Broadway
//     LatLng(36.1627, -86.7816), // Music Row
//     LatLng(36.1627, -86.7816), // The Gulch
//     LatLng(36.1627, -86.7816), // Germantown
//     LatLng(36.1627, -86.7816), // East Nashville
//     LatLng(36.1627, -86.7816), // 12 South
//     LatLng(36.1627, -86.7816), // Hillsboro Village
//     LatLng(36.1627, -86.7816), // West End
//     LatLng(36.1627, -86.7816), // Sylvan Park

//     // New Orleans Area (10 locations)
//     LatLng(29.9511, -90.0715), // French Quarter
//     LatLng(29.9511, -90.0715), // Bourbon Street
//     LatLng(29.9511, -90.0715), // Jackson Square
//     LatLng(29.9511, -90.0715), // Garden District
//     LatLng(29.9511, -90.0715), // Uptown
//     LatLng(29.9511, -90.0715), // Marigny
//     LatLng(29.9511, -90.0715), // Bywater
//     LatLng(29.9511, -90.0715), // Mid-City
//     LatLng(29.9511, -90.0715), // Treme
//     LatLng(29.9511, -90.0715), // Algiers

//     // International Cities (25 locations)
//     LatLng(51.5074, -0.1278), // London, UK
//     LatLng(48.8566, 2.3522), // Paris, France
//     LatLng(40.4168, -3.7038), // Madrid, Spain
//     LatLng(41.9028, 12.4964), // Rome, Italy
//     LatLng(52.5200, 13.4050), // Berlin, Germany
//     LatLng(52.3676, 4.9041), // Amsterdam, Netherlands
//     LatLng(55.7558, 37.6176), // Moscow, Russia
//     LatLng(59.3293, 18.0686), // Stockholm, Sweden
//     LatLng(59.9139, 10.7522), // Oslo, Norway
//     LatLng(60.1699, 24.9384), // Helsinki, Finland
//     LatLng(55.6761, 12.5683), // Copenhagen, Denmark
//     LatLng(50.8503, 4.3517), // Brussels, Belgium
//     LatLng(47.3769, 8.5417), // Zurich, Switzerland
//     LatLng(48.2082, 16.3738), // Vienna, Austria
//     LatLng(50.0755, 14.4378), // Prague, Czech Republic
//     LatLng(47.4979, 19.0402), // Budapest, Hungary
//     LatLng(44.4268, 26.1025), // Bucharest, Romania
//     LatLng(42.6977, 23.3219), // Sofia, Bulgaria
//     LatLng(41.0082, 28.9784), // Istanbul, Turkey
//     LatLng(31.7683, 35.2137), // Jerusalem, Israel
//     LatLng(25.2048, 55.2708), // Dubai, UAE
//     LatLng(19.0760, 72.8777), // Mumbai, India
//     LatLng(28.6139, 77.2090), // New Delhi, India
//     LatLng(22.3193, 114.1694), // Hong Kong
//     LatLng(35.6762, 139.6503), // Tokyo, Japan
//     LatLng(37.5665, 126.9780), // Seoul, South Korea
//     LatLng(-33.8688, 151.2093), // Sydney, Australia
//     LatLng(-41.2866, 174.7756), // Wellington, New Zealand
//   ];

//   void init() {
//     _createClusterManager();
//     _createHeatmap();
//     _buildMarkers();
//   }

//   void _buildMarkers() {
//     _markers.clear();
//     for (int i = 0; i < sampleLocations.length; i++) {
//       final LatLng p = sampleLocations[i];
//       _markers.add(Marker(
//         markerId: MarkerId('test_$i'),
//         position: p,
//         // Attach to cluster manager if available
//         clusterManagerId: _clusterManager?.clusterManagerId,
//       ));
//     }
//     notifyListeners();
//   }

//   void _createClusterManager() {
//     final ClusterManagerId id = ClusterManagerId('test_cluster_manager');
//     _clusterManager = ClusterManager(
//       clusterManagerId: id,
//       onClusterTap: (Cluster cluster) {
//         // Simple zoom into the cluster
//         if (_controller != null) {
//           _controller!.animateCamera(
//             CameraUpdate.newLatLngZoom(cluster.position, 15),
//           );
//         }
//       },
//     );
//   }

//   void toggleHeatmap() {
//     if (_heatmapLayer != null) {
//       _heatmapLayer = null;
//     } else {
//       _createHeatmap();
//     }
//     notifyListeners();
//   }

//   void _createHeatmap() {
//     // Create heatmap data from sample locations
//     final List<WeightedLatLng> heatmapData = sampleLocations
//         .map((location) => WeightedLatLng(
//               location,
//               weight: 1.0,
//             ))
//         .toList();

//     // Create heatmap layer
//     _heatmapLayer = Heatmap(
//       heatmapId: const HeatmapId('test_heatmap'),
//       data: heatmapData,
//       radius: const HeatmapRadius.fromPixels(50),
//       opacity: 0.8,
//       dissipating: true,
//     );
//   }

//   void onMapCreated(GoogleMapController controller) {
//     _controller = controller;
//     WidgetsBinding.instance.addPostFrameCallback(
//       (_) {
//         fitToMarkers();
//         toggleHeatmap();
//       },
//     );
//   }

//   void fitToMarkers() {
//     if (_controller != null && sampleLocations.isNotEmpty) {
//       final bounds = _computeBounds(sampleLocations);
//       _controller!.animateCamera(
//         CameraUpdate.newLatLngBounds(bounds, 50),
//       );
//     }
//   }

//   LatLngBounds _computeBounds(Iterable<LatLng> points) {
//     if (points.isEmpty) {
//       return LatLngBounds(southwest: center, northeast: center);
//     }
//     double minLat = double.infinity;
//     double maxLat = -double.infinity;
//     double minLng = double.infinity;
//     double maxLng = -double.infinity;
//     for (final p in points) {
//       if (p.latitude < minLat) minLat = p.latitude;
//       if (p.latitude > maxLat) maxLat = p.latitude;
//       if (p.longitude < minLng) minLng = p.longitude;
//       if (p.longitude > maxLng) maxLng = p.longitude;
//     }
//     return LatLngBounds(
//       southwest: LatLng(minLat, minLng),
//       northeast: LatLng(maxLat, maxLng),
//     );
//   }

//   void zoomIn() async {
//     //current zoom
//     final currentZoom = await _controller?.getZoomLevel();
//     if (_controller != null && currentZoom != null) {
//       _controller!.animateCamera(
//         CameraUpdate.newLatLngZoom(center, currentZoom + 1),
//       );
//     }
//   }

//   void zoomOut() async {
//     //current zoom
//     final currentZoom = await _controller?.getZoomLevel();
//     if (_controller != null && currentZoom != null) {
//       _controller!.animateCamera(
//         CameraUpdate.newLatLngZoom(center, currentZoom - 1),
//       );
//     }
//   }
// }
