import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class LocationProvider extends ChangeNotifier {
  String _currentAddress = 'F-10, Islamabad';
  String _currentPlaceName = 'Islamabad';
  LatLng _currentPosition = const LatLng(33.6844, 73.0479);
  bool _isLoading = false;
  bool _locationSelected = false;
  List<dynamic> _searchResults = [];

  String get currentAddress => _currentAddress;
  String get currentPlaceName => _currentPlaceName;
  LatLng get currentPosition => _currentPosition;
  bool get isLoading => _isLoading;
  bool get locationSelected => _locationSelected;
  List<dynamic> get searchResults => _searchResults;

  // ── SEARCH PLACES (Worldwide with Pakistan Priority) ──
  Future<void> searchPlaces(String query) async {
    if (query.length < 3) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    try {
      debugPrint("🔍 Searching for: $query");
      final uri = Uri.parse('https://nominatim.openstreetmap.org/search'
          '?q=$query'
          '&format=json'
          '&limit=10'
          '&addressdetails=1'
          '&viewbox=60.87,37.08,77.83,23.63' // Pakistan focus
          '&bounded=0');

      final response = await http.get(uri, headers: {
        'User-Agent': 'Cravify_Soban_App_Final_v3', // Unique User-Agent
        'Accept-Language': 'en'
      });

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        debugPrint("✅ Results found: ${data.length}");
        _searchResults = data;
        notifyListeners();
      } else {
        debugPrint("❌ API Error: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("🚨 Network Error: $e");
      _searchResults = [];
      notifyListeners();
    }
  }

  void selectSuggestion(dynamic suggestion) {
    final lat = double.parse(suggestion['lat']);
    final lon = double.parse(suggestion['lon']);
    _currentPosition = LatLng(lat, lon);

    // Jagah ka naam (Place Name) aur Pura Address alag karna
    _currentPlaceName = suggestion['display_name'].split(',')[0];
    _currentAddress = suggestion['display_name'];

    _searchResults = [];
    _locationSelected = true;
    notifyListeners();
  }

  Future<void> setPosition(LatLng position) async {
    _currentPosition = position;
    _isLoading = true;
    notifyListeners();
    await _reverseGeocode(position.latitude, position.longitude);
    _isLoading = false;
    _locationSelected = true;
    notifyListeners();
  }

  Future<void> _reverseGeocode(double lat, double lng) async {
    try {
      final uri = Uri.parse(
          'https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lng&zoom=18&addressdetails=1');
      final response = await http
          .get(uri, headers: {'User-Agent': 'Cravify_Soban_App_Final_v3'});
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _currentPlaceName = data['display_name'].split(',')[0];
        _currentAddress = data['display_name'] ?? 'Address mil gaya';
      }
    } catch (_) {}
  }

  Future<void> fetchLocation() async {
    _isLoading = true;
    _currentAddress = 'Dhoond rahe hain...';
    notifyListeners();
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      _currentPosition = LatLng(position.latitude, position.longitude);
      await _reverseGeocode(position.latitude, position.longitude);
      _locationSelected = true;
    } catch (e) {
      _currentAddress = 'Location nahi mili. Settings check karein.';
    }
    _isLoading = false;
    notifyListeners();
  }
}
