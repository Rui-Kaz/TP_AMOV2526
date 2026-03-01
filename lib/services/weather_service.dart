import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;


class WeatherService {
  // Metodo para obter os dados meteorológicos do IPMA
  Future<WeatherData> getWeather(int cityId) async {
    final String url = 'https://api.ipma.pt/open-data/forecast/meteorology/cities/daily/$cityId.json';

    try {
      final http.Response response = await http.get(
        Uri.parse(url),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> forecasts = data['data'];

        if (forecasts.isEmpty) {
          throw Exception('Sem previsões disponíveis');
        }

        // Find today's forecast (or use the first one if today is not present)
        final todayStr = _todayStr();
        final previsaoHoje = forecasts.firstWhere(
          (f) => f['forecastDate'] == todayStr,
          orElse: () => forecasts[0],
        );

        return WeatherData(
          temperature: previsaoHoje['tMax']?.toString() ?? '--',
          weatherCode: previsaoHoje['idWeatherType'] ?? 0,
        );
      } else {
        throw Exception('Erro no servidor: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro ao obter meteorologia: $e');
    }
  }

  static String _todayStr() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  // Metodo auxiliar para obter o ícone do tempo
  static IconData getWeatherIcon(int code) {
    if (code == 1) return Icons.wb_sunny;
    if (code >= 2 && code <= 5) return Icons.cloud_outlined;
    if (code >= 6 && code <= 15) return Icons.water_drop;
    if (code >= 19 && code <= 23) return Icons.ac_unit;
    if (code >= 24 && code <= 27) return Icons.flash_on;
    return Icons.help_outline;
  }

  static String getWeatherDescriptionKey(int code) {
    if (code == 1) return 'clearSky';
    if (code >= 2 && code <= 5) return 'cloudy';
    if (code >= 6 && code <= 15) return 'rain';
    if (code >= 19 && code <= 23) return 'snow';
    if (code >= 24 && code <= 27) return 'thunder';
    return 'unavailable';
  }

  /// Fallback non-localized description
  static String getWeatherDescription(int code) {
    if (code == 1) return 'Céu limpo';
    if (code >= 2 && code <= 5) return 'Nublado';
    if (code >= 6 && code <= 15) return 'Chuva';
    if (code >= 19 && code <= 23) return 'Neve';
    if (code >= 24 && code <= 27) return 'Trovoada';
    return 'Indisponível';
  }

  // Para as cores dos icones
  static Color getWeatherColor(int code) {
    if (code == 1) return Colors.amber; // Céu limpo - Amarelo
    if (code >= 2 && code <= 5) return Colors.grey; // Nublado - Cinza
    if (code >= 6 && code <= 15) return Colors.blue; // Chuva - Azul
    if (code >= 19 && code <= 23) return Colors.lightBlueAccent; // Neve - Azul claro
    if (code >= 24 && code <= 27) return Colors.deepPurple; // Trovoada - Roxo
    return Colors.grey; // Padrão
  }

}

// Classe modelo para encapsular os dados do clima
class WeatherData {
  final String _temperature;
  final int _weatherCode;

  WeatherData({
    required String temperature,
    required int weatherCode,
  })  : _temperature = temperature,
        _weatherCode = weatherCode;

  // Getters para acesso controlado
  String get temperature => _temperature;
  int get weatherCode => _weatherCode;
}
