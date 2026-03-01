import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../data/municipality_centroids.dart';
import '../data/ipma_mapping.dart';

class LocationProvider extends ChangeNotifier {
  String? _detectedMunicipality;
  String? _detectedDistrict;
  int? _detectedIpmaId;
  bool _isLoading = false;
  String? _error;
  Position? _position;

  String? get detectedMunicipality => _detectedMunicipality;
  String? get detectedDistrict => _detectedDistrict;
  int? get detectedIpmaId => _detectedIpmaId;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Position? get position => _position;

  Future<void> detectLocation() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _error = 'location_service_disabled';
        _isLoading = false;
        notifyListeners();
        return;
      }

      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _error = 'location_permission_denied';
          _isLoading = false;
          notifyListeners();
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _error = 'location_permission_denied';
        _isLoading = false;
        notifyListeners();
        return;
      }

      // Get position
      _position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low, // Approximate is enough
          timeLimit: Duration(seconds: 10),
        ),
      );

      // Find nearest municipality
      final result = MunicipalityCentroids.findNearest(
        _position!.latitude,
        _position!.longitude,
      );

      _detectedMunicipality = result['municipality'];
      _detectedDistrict = result['district'];
      _detectedIpmaId = IpmaMapping.getIpmaId(_detectedDistrict!);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Manually set the district (when GPS is unavailable or user wants to change)
  void setManualDistrict(String districtName) {
    _detectedDistrict = districtName;
    _detectedMunicipality = districtName; // Use district capital as default
    _detectedIpmaId = IpmaMapping.getIpmaId(districtName);
    _error = null;
    notifyListeners();
  }
}

