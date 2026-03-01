import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/location_provider.dart';
import '../providers/weather_provider.dart';
import '../providers/data_provider.dart';
import '../data/ipma_mapping.dart';
import '../services/weather_service.dart';
import 'about_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onVerCategorias;

  const HomeScreen({super.key, required this.onVerCategorias});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _initialized = false;
  Timer? _locationCheckTimer;
  String? _lastMunicipality;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initLocation();
      // Check every 30 minutes if municipality changed
      _locationCheckTimer = Timer.periodic(
        const Duration(minutes: 30),
        (_) => _checkMunicipalityChange(),
      );
    });
  }

  @override
  void dispose() {
    _locationCheckTimer?.cancel();
    super.dispose();
  }

  Future<void> _initLocation() async {
    if (_initialized) return;
    _initialized = true;

    try {
      final locationProvider = context.read<LocationProvider>();
      await locationProvider.detectLocation();

      if (mounted) {
        final ipmaId = locationProvider.detectedIpmaId;
        _lastMunicipality = locationProvider.detectedMunicipality;
        if (ipmaId != null) {
          context.read<WeatherProvider>().fetchWeather(ipmaId);
        } else {
          context.read<WeatherProvider>().fetchWeather(1060300);
          locationProvider.setManualDistrict('Coimbra');
          _lastMunicipality = 'Coimbra';
        }
      }
    } catch (e) {
      debugPrint('Error initializing location: $e');
      if (mounted) {
        context.read<WeatherProvider>().fetchWeather(1060300);
        context.read<LocationProvider>().setManualDistrict('Coimbra');
        _lastMunicipality = 'Coimbra';
      }
    }
  }

  /// Periodically re-detect location. If the municipality changed, refresh weather.
  Future<void> _checkMunicipalityChange() async {
    if (!mounted) return;
    try {
      final locationProvider = context.read<LocationProvider>();
      await locationProvider.detectLocation();

      if (!mounted) return;

      final newMunicipality = locationProvider.detectedMunicipality;
      if (newMunicipality != null && newMunicipality != _lastMunicipality) {
        _lastMunicipality = newMunicipality;
        final ipmaId = locationProvider.detectedIpmaId;
        if (ipmaId != null) {
          // Municipality changed → force a new fetch even if we had today's data
          context.read<WeatherProvider>().fetchWeather(ipmaId, force: true);
        }
      }
    } catch (e) {
      debugPrint('Error checking municipality change: $e');
    }
  }

  void _showDistrictSelector() {
    final dataProvider = context.read<DataProvider>();
    final districts = IpmaMapping.districtToIpmaId.keys.toList()..sort();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx)!;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.selectDistrictManually,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: districts.length,
                itemBuilder: (ctx, i) {
                  return ListTile(
                    title: Text(districts[i]),
                    onTap: () {
                      final locationProvider = context.read<LocationProvider>();
                      locationProvider.setManualDistrict(districts[i]);
                      final ipmaId = IpmaMapping.getIpmaId(districts[i]);
                      if (ipmaId != null) {
                        context.read<WeatherProvider>().fetchWeather(ipmaId);
                      }
                      // Also update data provider if districts are loaded
                      final matchingDistricts = dataProvider.districts
                          .where((d) => d.name == districts[i]);
                      if (matchingDistricts.isNotEmpty) {
                        dataProvider.setSelectedDistrict(matchingDistricts.first);
                      }
                      Navigator.pop(ctx);
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final locationProvider = context.watch<LocationProvider>();
    final weatherProvider = context.watch<WeatherProvider>();
    final l10n = AppLocalizations.of(context)!;

    final districtName = locationProvider.detectedDistrict ?? 'Portugal';

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isLandscape = constraints.maxWidth > constraints.maxHeight;
          return Stack(
            key: ValueKey(isLandscape),
            fit: StackFit.expand,
            children: [
              // Background image
              Image.asset(
                isLandscape
                    ? 'assets/imagens/${districtName}_landscape.jpg'
                    // ignore: unnecessary_brace_in_string_interps
                    : 'assets/imagens/${districtName}.jpg',
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback to Coimbra images then plain color
                  return Image.asset(
                    isLandscape
                        ? 'assets/imagens/Coimbra_landscape.jpg'
                        : 'assets/imagens/Coimbra.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Container(
                      color: Colors.blueGrey[800],
                    ),
                  );
                },
              ),

              // About button (subtle, top right)
              Positioned(
                top: isLandscape ? 12 : 40,
                right: 12,
                child: SafeArea(
                  child: IconButton(
                    icon: const Icon(Icons.info_outline, color: Colors.white, size: 26),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AboutScreen()),
                      );
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black38,
                      shape: const CircleBorder(),
                    ),
                  ),
                ),
              ),

              // Title
              Positioned(
                top: isLandscape ? 20 : 60,
                left: isLandscape ? 30 : 0,
                right: isLandscape ? null : 0,
                child: Text(
                  l10n.guideOf(districtName),
                  style: TextStyle(
                    fontSize: isLandscape ? 28 : 42,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: const [
                      Shadow(
                        blurRadius: 10.0,
                        color: Colors.black87,
                        offset: Offset(2, 2),
                      ),
                    ],
                  ),
                  textAlign: isLandscape ? TextAlign.left : TextAlign.center,
                ),
              ),

              // Change district chip
              Positioned(
                top: isLandscape ? 60 : 115,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: _showDistrictSelector,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on, color: Colors.white70, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            locationProvider.detectedMunicipality ?? districtName,
                            style: const TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_drop_down, color: Colors.white70, size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Weather card
              Positioned(
                bottom: isLandscape ? 20 : null,
                top: isLandscape ? null : MediaQuery.of(context).size.height * 0.33,
                left: isLandscape ? MediaQuery.of(context).size.width * 0.35 : 30,
                right: isLandscape ? MediaQuery.of(context).size.width * 0.35 : 30,
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(isLandscape ? 15 : 32),
                    child: weatherProvider.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : weatherProvider.error != null
                            ? Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(l10n.errorLoadingWeather),
                                    const SizedBox(height: 8),
                                    if (weatherProvider.error == 'no_internet_no_cache')
                                      Text(l10n.noInternetNoCache,
                                          style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                  ],
                                ),
                              )
                            : weatherProvider.weatherData == null
                                ? Center(child: Text(l10n.errorLoadingWeather))
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        districtName,
                                        style: TextStyle(
                                          fontSize: isLandscape ? 20 : 28,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: isLandscape ? 8 : 16),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            WeatherService.getWeatherIcon(
                                              weatherProvider.weatherData!.weatherCode,
                                            ),
                                            size: isLandscape ? 35 : 48,
                                            color: WeatherService.getWeatherColor(
                                              weatherProvider.weatherData!.weatherCode,
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Text(
                                            '${weatherProvider.weatherData!.temperature}°C',
                                            style: TextStyle(
                                              fontSize: isLandscape ? 28 : 40,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (!isLandscape) const SizedBox(height: 8),
                                      Text(
                                        WeatherService.getWeatherDescription(
                                          weatherProvider.weatherData!.weatherCode,
                                        ),
                                        style: TextStyle(
                                          fontSize: isLandscape ? 14 : 18,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      if (weatherProvider.isFromCache) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          '(offline)',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.orange[700],
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
