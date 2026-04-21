import 'package:geolocator/geolocator.dart';

class LocationState {
  final double lat;
  final double lng;
  final bool fromGps;
  const LocationState({
    required this.lat,
    required this.lng,
    required this.fromGps,
  });
}

class LocationService {
  Future<LocationState> detectOrFallback() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        return const LocationState(lat: 30.0444, lng: 31.2357, fromGps: false);
      }
      final pos = await Geolocator.getCurrentPosition();
      return LocationState(
        lat: pos.latitude,
        lng: pos.longitude,
        fromGps: true,
      );
    } catch (_) {
      return const LocationState(lat: 30.0444, lng: 31.2357, fromGps: false);
    }
  }
}
