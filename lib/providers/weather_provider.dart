import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();

  WeatherData? _weatherData;
  bool _isLoading = false;
  String? _error;
  bool _isFromCache = false;
  String? _cacheDate;
  int? _currentIpmaId;
  String? _lastFetchDate; // "yyyy-MM-dd" of last successful fetch for current ID

  WeatherData? get weatherData => _weatherData;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isFromCache => _isFromCache;
  String? get cacheDate => _cacheDate;

  /// Returns today's date as "yyyy-MM-dd"
  String _todayStr() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  /// Whether we already have fresh data for today for the given IPMA ID.
  bool _hasFreshDataForToday(int ipmaId) {
    return _weatherData != null &&
        _currentIpmaId == ipmaId &&
        _lastFetchDate == _todayStr() &&
        _error == null;
  }

  /// Fetch weather data for a given IPMA ID, with cache fallback.
  /// Skips the fetch entirely if we already have today's data for this ID.
  Future<void> fetchWeather(int ipmaId, {bool force = false}) async {
    // Skip if we already have fresh data for today (unless forced)
    if (!force && _hasFreshDataForToday(ipmaId)) {
      debugPrint('[Weather] Already have fresh data for today (id=$ipmaId). Skipping.');
      return;
    }

    // If IPMA ID changed or first load, try loading cache first (no flicker)
    if (_currentIpmaId != ipmaId || _weatherData == null) {
      final cached = await _loadFromCache(ipmaId);
      if (cached != null) {
        final cacheDay = (cached['date'] as String?)?.substring(0, 10);
        final isTodayCache = cacheDay == _todayStr();

        _weatherData = cached['data'];
        _currentIpmaId = ipmaId;

        if (isTodayCache) {
          // Cache is from today — valid data, NOT considered offline
          _isFromCache = false;
          _cacheDate = null;
          _lastFetchDate = _todayStr();
          _error = null;
          _isLoading = false;
          debugPrint('[Weather] Loaded today\'s cache for id=$ipmaId. No fetch needed.');
          notifyListeners();
          return;
        }
        // Cache is stale — show it while we try to fetch fresh data, mark as offline
        _isFromCache = true;
        _cacheDate = cached['date'];
        debugPrint('[Weather] Loaded stale cache for id=$ipmaId (from $cacheDay). Will try API.');
        notifyListeners();
      }
    }

    _currentIpmaId = ipmaId;

    // Don't set isLoading if we already have data to show (avoids flicker)
    if (_weatherData == null) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      // Attempt API call directly — this is the most reliable way to check
      // if we actually have internet (connectivity_plus only checks interface,
      // not real internet access).
      try {
        debugPrint('[Weather] Fetching from IPMA API for id=$ipmaId ...');
        final freshData = await _weatherService.getWeather(ipmaId);
        _weatherData = freshData;
        _isFromCache = false;
        _cacheDate = null;
        _lastFetchDate = _todayStr();
        _error = null;

        await _saveToCache(ipmaId, freshData);

        _isLoading = false;
        debugPrint('[Weather] API success for id=$ipmaId. Temperature: ${freshData.temperature}°C');
        notifyListeners();
        return;
      } catch (e) {
        debugPrint('[Weather] API failed for id=$ipmaId: $e');
      }

      // API failed (no internet, timeout, server error, etc.) — use cache
      if (_weatherData == null) {
        final cached = await _loadFromCache(ipmaId);
        if (cached != null) {
          _weatherData = cached['data'];
          _isFromCache = true;
          _cacheDate = cached['date'];
          _error = null;
          debugPrint('[Weather] Fallback to cache for id=$ipmaId.');
        } else {
          _error = 'no_internet_no_cache';
          debugPrint('[Weather] No cache available for id=$ipmaId. No internet, no data.');
        }
      } else {
        // We already had data loaded (stale cache) — keep showing it as offline
        _isFromCache = true;
        _error = null;
        debugPrint('[Weather] Keeping stale cache data for id=$ipmaId.');
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('[Weather] Unexpected error for id=$ipmaId: $e');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Called when user navigates back to Home.
  /// Only fetches if municipality changed or no data for today.
  Future<void> checkAndRefresh(int ipmaId) async {
    if (_hasFreshDataForToday(ipmaId)) {
      return; // Already have today's data for this location
    }
    await fetchWeather(ipmaId);
  }

  Future<void> _saveToCache(int ipmaId, WeatherData data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheData = {
        'temperature': data.temperature,
        'weatherCode': data.weatherCode,
        'date': DateTime.now().toIso8601String(),
      };
      await prefs.setString('weather_cache_$ipmaId', json.encode(cacheData));
    } catch (e) {
      debugPrint('Error saving weather cache: $e');
    }
  }

  Future<Map<String, dynamic>?> _loadFromCache(int ipmaId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString('weather_cache_$ipmaId');
      if (cached == null) return null;

      final data = json.decode(cached);
      return {
        'data': WeatherData(
          temperature: data['temperature'],
          weatherCode: data['weatherCode'],
        ),
        'date': data['date'],
      };
    } catch (e) {
      debugPrint('Error loading weather cache: $e');
      return null;
    }
  }
}

