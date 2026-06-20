import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/service_model.dart';

/// OpenStreetMap widget showing nearby service providers.
/// Tapping a marker triggers [onMarkerTap] with the selected service.
class MapWidget extends StatefulWidget {
  final List<ServiceModel> services;
  final Function(ServiceModel) onMarkerTap;
  final LatLng? initialPosition;

  const MapWidget({
    super.key,
    required this.services,
    required this.onMarkerTap,
    this.initialPosition,
  });

  @override
  State<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  final MapController _mapController = MapController();

  /// Default center: San Francisco
  static const LatLng _defaultCenter = LatLng(37.7749, -122.4194);

  /// Get marker color based on service category
  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'plumbing':
        return Colors.blue;
      case 'cleaning':
        return Colors.green;
      case 'electrical':
        return Colors.amber;
      case 'renovation':
        return Colors.orange;
      case 'gardening':
        return Colors.teal;
      case 'tech repair':
        return Colors.purple;
      case 'painting':
        return Colors.pink;
      default:
        return Colors.red;
    }
  }

  /// Build marker widgets from the services list
  List<Marker> _buildMarkers() {
    return widget.services.map((service) {
      return Marker(
        point: LatLng(service.latitude, service.longitude),
        width: 40,
        height: 40,
        child: GestureDetector(
          onTap: () => _showServiceInfo(service),
          child: Icon(
            Icons.location_pin,
            color: _getCategoryColor(service.category),
            size: 40,
          ),
        ),
      );
    }).toList();
  }

  /// Show a bottom sheet with service info when marker is tapped
  void _showServiceInfo(ServiceModel service) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              service.name,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              '${service.category} • ${service.providerName}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Text(
              '\$${service.price.toStringAsFixed(0)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.green[700],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  widget.onMarkerTap(service);
                },
                child: const Text('View Details'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: widget.initialPosition ?? _defaultCenter,
        initialZoom: 13.0,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.nearhelp.app',
        ),
        MarkerLayer(markers: _buildMarkers()),
      ],
    );
  }
}
