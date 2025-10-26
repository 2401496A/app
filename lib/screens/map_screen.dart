import 'package:SusTrack/widgets/bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  // main controller for handling map view
  final MapController _mapController = MapController();

  // starting point where the map will load (Singapore)
  final LatLng _initialCenter = LatLng(1.3521, 103.8198);

  // default zoom level for the map
  final double _initialZoom = 11.0;

  // list to store map markers
  final List<Marker> _markers = [];

  // list to store messages for each marker
  final List<String> _markerMessages = [];

  @override
  void initState() {
    super.initState();
    // load all markers when the screen starts
    _loadInitialMarkers();
  }

  void _loadInitialMarkers() {
    // clear old markers and messages
    _markers.clear();
    _markerMessages.clear();

    // generate coordinates for multiple markers around Singapore
    final List<LatLng> coords = List.generate(60, (i) {
      final baseLat = 1.3521;
      final baseLng = 103.8198;
      final latOffset = (i % 10 - 5) * 0.01 + (i / 1000);
      final lngOffset = ((i ~/ 10) - 3) * 0.015 + ((i % 3) / 1000);
      return LatLng(baseLat + latOffset, baseLng + lngOffset);
    });

    // create markers and assign messages
    for (var i = 0; i < coords.length; i++) {
      String message = 'Sustainability Event Live: ';
      if (i % 3 == 0) {
        message += 'Community Clean-Up';
      } else if (i % 3 == 1) {
        message += 'Tree Planting Activity';
      } else {
        message += 'Sustainability Workshop';
      }

      _markerMessages.add(message);

      _markers.add(
        Marker(
          point: coords[i],
          width: 40,
          height: 40,
          child: GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(_markerMessages[i])),
              );
            },
            child: const Icon(Icons.location_on, color: Colors.red, size: 36),
          ),
        ),
      );
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // hides the back button
        title: const Text(
          'Map Screen — All Active Community Sustainability Events',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadInitialMarkers,
          ),
        ],
      ),
      body: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: _initialCenter,
          initialZoom: _initialZoom,
        ),
        children: [
          // ✅ FIXED: Use MapTiler tile provider (fully compliant)
          TileLayer(
            urlTemplate:
                'https://api.maptiler.com/maps/streets/{z}/{x}/{y}.png?key=ygmj2JR3qd8SndR37zN5',
            userAgentPackageName: 'com.example.sustrack', // your real package name
            maxZoom: 18,
            tileSize: 512,
            zoomOffset: -1, // improves sharpness
          ),

          // add all generated markers
          MarkerLayer(markers: _markers),
        ],
      ),
      // bottom navigation bar with the map tab active
      bottomNavigationBar: BottomNavigationBarWidget(
        activeTab: BottomNavTab.map,
      ),
    );
  }
}
