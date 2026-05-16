// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:provider/provider.dart';
// import 'package:noca/app.dart';
// import 'test_map_view_model.dart';

// class TestMapView extends StatelessWidget {
//   const TestMapView({super.key});

//   // 50 static sample locations around a center (mirrors ViewModel)
//   static const LatLng _center = LatLng(40.4406, -79.9959); // Pittsburgh
//   static const List<LatLng> _sampleLocations = <LatLng>[
//     // Row 1
//     LatLng(40.4450, -80.0050),
//     LatLng(40.4440, -80.0020),
//     LatLng(40.4430, -79.9990),
//     LatLng(40.4420, -79.9960),
//     LatLng(40.4410, -79.9930),
//     // Row 2
//     LatLng(40.4460, -80.0055),
//     LatLng(40.4450, -80.0025),
//     LatLng(40.4440, -79.9995),
//     LatLng(40.4430, -79.9965),
//     LatLng(40.4420, -79.9935),
//     // Row 3
//     LatLng(40.4470, -80.0060),
//     LatLng(40.4460, -80.0030),
//     LatLng(40.4450, -80.0000),
//     LatLng(40.4440, -79.9970),
//     LatLng(40.4430, -79.9940),
//     // Row 4
//     LatLng(40.4480, -80.0065),
//     LatLng(40.4470, -80.0035),
//     LatLng(40.4460, -80.0005),
//     LatLng(40.4450, -79.9975),
//     LatLng(40.4440, -79.9945),
//     // Row 5
//     LatLng(40.4490, -80.0070),
//     LatLng(40.4480, -80.0040),
//     LatLng(40.4470, -80.0010),
//     LatLng(40.4460, -79.9980),
//     LatLng(40.4450, -79.9950),
//     // Row 6
//     LatLng(40.4400, -79.9990),
//     LatLng(40.4410, -80.0020),
//     LatLng(40.4420, -80.0050),
//     LatLng(40.4430, -80.0080),
//     LatLng(40.4440, -80.0110),
//     // Row 7
//     LatLng(40.4390, -79.9985),
//     LatLng(40.4400, -80.0015),
//     LatLng(40.4410, -80.0045),
//     LatLng(40.4420, -80.0075),
//     LatLng(40.4430, -80.0105),
//     // Row 8
//     LatLng(40.4380, -79.9980),
//     LatLng(40.4390, -80.0010),
//     LatLng(40.4400, -80.0040),
//     LatLng(40.4410, -80.0070),
//     LatLng(40.4420, -80.0100),
//     // Row 9
//     LatLng(40.4370, -79.9975),
//     LatLng(40.4380, -80.0005),
//     LatLng(40.4390, -80.0035),
//     LatLng(40.4400, -80.0065),
//     LatLng(40.4410, -80.0095),
//     // Row 10
//     LatLng(40.4360, -79.9970),
//     LatLng(40.4370, -80.0000),
//     LatLng(40.4380, -80.0030),
//     LatLng(40.4390, -80.0060),
//     LatLng(40.4400, -80.0090),
//   ];

//   LatLngBounds _computeBounds(Iterable<LatLng> points) {
//     if (points.isEmpty) {
//       return LatLngBounds(southwest: _center, northeast: _center);
//     }
//     double minLat = double.infinity;
//     double maxLat = -double.infinity;
//     double minLng = double.infinity;
//     double maxLng = -double.infinity;
//     for (final p in points) {
//       if (p.latitude < minLat) minLat = p.latitude;
//       if (p.latitude > maxLat) maxLat = p.latitude;
//       if (p.latitude > maxLat) maxLat = p.latitude;
//       if (p.longitude < minLng) minLng = p.longitude;
//       if (p.longitude > maxLng) maxLng = p.longitude;
//     }
//     return LatLngBounds(
//       southwest: LatLng(minLat, minLng),
//       northeast: LatLng(maxLat, maxLng),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ChangeNotifierProvider.value(
//       value: TestMapViewModel(),
//       child: Consumer<TestMapViewModel>(
//         builder: (context, vm, _) {
//           return Scaffold(
//             appBar: AppBar(
//               title: const Text('Test Map View'),
//               actions: [
//                 IconButton(
//                   icon: const Icon(Icons.center_focus_strong),
//                   onPressed: vm.fitToMarkers,
//                   tooltip: 'Fit to markers',
//                 ),
//                 IconButton(
//                   icon: Icon(
//                     vm.isHeatmapVisible ? Icons.layers : Icons.layers_outlined,
//                   ),
//                   onPressed: vm.toggleHeatmap,
//                   tooltip: 'Toggle heatmap',
//                 ),
//               ],
//             ),
//             body: Stack(
//               children: [
//                 //map
//                 GoogleMap(
//                   onMapCreated: vm.onMapCreated,
//                   initialCameraPosition:
//                       const CameraPosition(target: _center, zoom: 3),
//                   markers: vm.markers,
//                   clusterManagers: vm.clusterManagers,
//                   heatmaps: vm.heatmapLayers,
//                   myLocationEnabled: false,
//                   myLocationButtonEnabled: false,
//                   zoomControlsEnabled: true,
//                   zoomGesturesEnabled: true,
//                   mapType: MapType.normal,
//                 ),

//                 ///zoom in and out button
//                 Positioned(
//                   top: 100,
//                   right: 100,
//                   child: Row(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.all(10),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         child: IconButton(
//                           onPressed: () {
//                             vm.zoomIn();
//                           },
//                           icon: const Icon(Icons.zoom_in),
//                         ),
//                       ),
//                       Container(
//                         padding: const EdgeInsets.all(10),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         child: IconButton(
//                           onPressed: () {
//                             vm.zoomOut();
//                           },
//                           icon: const Icon(Icons.zoom_out),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
