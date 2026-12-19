import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/supabase_client.dart';
import '../dashboard/models/hive_data.dart';

class MapTrackingScreen extends StatefulWidget {
  final HiveData hive;
  const MapTrackingScreen({super.key, required this.hive});

  @override
  State<MapTrackingScreen> createState() => _MapTrackingScreenState();
}

class _MapTrackingScreenState extends State<MapTrackingScreen> {
  late List<LatLng> _path;
  bool _isRefreshing = false;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _path = widget.hive.recentPath.isNotEmpty
        ? List<LatLng>.from(widget.hive.recentPath)
        : [LatLng(widget.hive.latitude, widget.hive.longitude)];
  }

  Future<void> _refreshLocation() async {
    setState(() => _isRefreshing = true);
    try {
      final res = await supabase
          .from('telemetry')
          .select()
          .eq('hive_id', widget.hive.id)
          .order('created_at', ascending: false)
          .limit(48);

      final List<dynamic> data = res as List<dynamic>;
      if (data.isNotEmpty) {
        List<LatLng> newPath = [];
        for (var r in data.reversed) {
          final row = r as Map<String, dynamic>;
          if (row['latitude'] != null && row['longitude'] != null) {
            newPath.add(
              LatLng(
                (row['latitude'] as num).toDouble(),
                (row['longitude'] as num).toDouble(),
              ),
            );
          }
        }
        if (newPath.isNotEmpty) {
          setState(() => _path = newPath);
          _mapController.move(_path.last, 16.0);

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Τοποθεσία ανανεώθηκε επιτυχώς!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
      }
    } catch (e) {
      debugPrint("Map Refresh Error: $e");
    }
    setState(() => _isRefreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final lastPos = _path.last;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '📍 Εντοπισμός Ζυγαριάς',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF7F1D1D),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FlutterMap(
        mapController: _mapController,
        options: MapOptions(initialCenter: lastPos, initialZoom: 16.0),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.beehive_app',
          ),
          PolylineLayer(
            polylines: [
              Polyline(
                points: _path,
                color: Colors.redAccent,
                strokeWidth: 4.0,
              ),
            ],
          ),
          MarkerLayer(
            markers: [
              ..._path.map(
                (pos) => Marker(
                  point: pos,
                  width: 14,
                  height: 14,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ),
              Marker(
                point: lastPos,
                width: 60,
                height: 60,
                alignment: Alignment.topCenter,
                child: const Icon(
                  Icons.location_on,
                  color: Colors.red,
                  size: 55,
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF7F1D1D),
        foregroundColor: Colors.white,
        icon: _isRefreshing
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.refresh),
        label: const Text('Ανανέωση Θέσης'),
        onPressed: _isRefreshing ? null : _refreshLocation,
      ),
    );
  }
}
