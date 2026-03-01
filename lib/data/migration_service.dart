import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database_helper.dart';
import 'ipma_mapping.dart';
import '../models/district.dart';
import '../models/category.dart';
import '../models/point_interess.dart';

class MigrationService {
  static const String _migrationKey = 'migration_done_v3';

  static const List<String> _districtFiles = [
    'aveiro', 'beja', 'braga', 'braganca', 'castelo_branco',
    'coimbra', 'faro', 'guarda', 'leiria', 'lisboa',
    'portalegre', 'porto', 'santarem', 'setubal',
    'viana_castelo', 'vila_real', 'viseu',
  ];

  /// File name to proper district name mapping (for files that don't match exactly)
  static const Map<String, String> _fileToDistrictName = {
    'aveiro': 'Aveiro',
    'beja': 'Beja',
    'braga': 'Braga',
    'braganca': 'Bragança',
    'castelo_branco': 'Castelo Branco',
    'coimbra': 'Coimbra',
    'faro': 'Faro',
    'guarda': 'Guarda',
    'leiria': 'Leiria',
    'lisboa': 'Lisboa',
    'portalegre': 'Portalegre',
    'porto': 'Porto',
    'santarem': 'Santarém',
    'setubal': 'Setúbal',
    'viana_castelo': 'Viana do Castelo',
    'vila_real': 'Vila Real',
    'viseu': 'Viseu',
  };

  /// Check if migration is needed and run it
  static Future<void> migrateIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    final migrated = prefs.getBool(_migrationKey) ?? false;

    if (!migrated) {
      await _runMigration(prefs);
      await prefs.setBool(_migrationKey, true);
    }
  }

  static Future<void> _runMigration(SharedPreferences prefs) async {
    final dbHelper = DatabaseHelper();

    // Clear existing data for clean re-migration
    await dbHelper.clearAll();

    // 2. Import all district JSON files
    for (var fileName in _districtFiles) {
      try {
        final jsonString = await rootBundle.loadString('assets/data/$fileName.json');
        final Map<String, dynamic> data = json.decode(jsonString);
        await _importDistrictData(dbHelper, data, fileName);
      } catch (e) {
        debugPrint('Warning: Could not load $fileName.json: $e');
      }
    }

    // 3. Import poi.json (Coimbra special file with cityId/cityName format)
    try {
      final poiString = await rootBundle.loadString('assets/data/poi.json');
      final Map<String, dynamic> poiData = json.decode(poiString);
      await _importPoiData(dbHelper, poiData);
    } catch (e) {
      debugPrint('Warning: Could not load poi.json: $e');
    }

    // 4. Also insert Évora if not yet present
    final evora = await dbHelper.getDistrictByName('Évora');
    if (evora == null) {
      await dbHelper.insertDistrict(District(
        name: 'Évora',
        ipmaForecastId: IpmaMapping.districtToIpmaId['Évora'] ?? 1070500,
      ));
    }

    // 5. Migrate old favorites from SharedPreferences
    await _migrateFavorites(dbHelper, prefs);
  }

  static Future<void> _importDistrictData(
    DatabaseHelper dbHelper,
    Map<String, dynamic> data,
    String fileName,
  ) async {
    final districtName = data['districtName'] as String? ??
        _fileToDistrictName[fileName] ??
        fileName;
    final jsonDistrictId = data['districtId'] as int? ?? 0;
    final ipmaId = IpmaMapping.getIpmaIdFromJsonId(jsonDistrictId);

    // Insert district
    final existingDistrict = await dbHelper.getDistrictByName(districtName);
    int districtId;
    if (existingDistrict != null) {
      districtId = existingDistrict.id!;
    } else {
      districtId = await dbHelper.insertDistrict(District(
        name: districtName,
        ipmaForecastId: ipmaId,
      ));
    }

    // Import categories and points
    final categories = data['categories'] as List? ?? [];
    for (var catJson in categories) {
      final catName = catJson['name'] as String? ?? '';
      final catIcon = catJson['icon'] as String? ?? 'travel_explore';
      final generalCat = Categoria.classifyGeneralCategory(catName);

      final catId = await dbHelper.insertCategory(Categoria(
        name: catName,
        icon: catIcon,
        districtId: districtId,
        generalCategory: generalCat,
      ));

      final points = catJson['points'] as List? ?? [];
      for (var pointJson in points) {
        final point = PontoInteresse(
          id: pointJson['id'] as int?,
          name: pointJson['name'] ?? '',
          shortDescription: pointJson['short_description'] ?? '',
          description: pointJson['description'] ?? '',
          image: pointJson['image'] ?? '',
          schedule: pointJson['schedule'] ?? '',
          averagePrice: pointJson['average_price'] ?? '',
          location: pointJson['location'] ?? '',
          categoryId: catId,
          districtId: districtId,
        );
        await dbHelper.insertPoint(point);
      }
    }
  }

  static Future<void> _importPoiData(
    DatabaseHelper dbHelper,
    Map<String, dynamic> data,
  ) async {
    // poi.json uses cityName/cityId format (Coimbra specific)
    final cityName = data['cityName'] as String? ?? 'Coimbra';
    final cityId = data['cityId'] as int? ?? 1060300;

    // Check if Coimbra district already exists (it should from coimbra.json)
    var district = await dbHelper.getDistrictByName(cityName);
    int districtId;
    if (district != null) {
      districtId = district.id!;
    } else {
      districtId = await dbHelper.insertDistrict(District(
        name: cityName,
        ipmaForecastId: cityId,
      ));
    }

    // Import categories from poi.json
    // These are the "original" Coimbra categories with specific images that exist in assets
    final categories = data['categories'] as List? ?? [];
    for (var catJson in categories) {
      final catName = catJson['name'] as String? ?? '';
      final catIcon = catJson['icon'] as String? ?? 'travel_explore';
      final generalCat = Categoria.classifyGeneralCategory(catName);

      final catId = await dbHelper.insertCategory(Categoria(
        name: catName,
        icon: catIcon,
        districtId: districtId,
        generalCategory: generalCat,
      ));

      final points = catJson['points'] as List? ?? [];
      for (var pointJson in points) {
        final point = PontoInteresse(
          id: pointJson['id'] as int?,
          name: pointJson['name'] ?? '',
          shortDescription: pointJson['short_description'] ?? '',
          description: pointJson['description'] ?? '',
          image: pointJson['image'] ?? '',
          schedule: pointJson['schedule'] ?? '',
          averagePrice: pointJson['average_price'] ?? '',
          location: pointJson['location'] ?? '',
          categoryId: catId,
          districtId: districtId,
        );
        await dbHelper.insertPoint(point);
      }
    }
  }

  static Future<void> _migrateFavorites(
    DatabaseHelper dbHelper,
    SharedPreferences prefs,
  ) async {
    final oldFavs = prefs.getStringList('favoritos_ids') ?? [];
    for (var idStr in oldFavs) {
      final id = int.tryParse(idStr);
      if (id != null) {
        final point = await dbHelper.getPointById(id);
        if (point != null) {
          final isFav = await dbHelper.isFavorite(id);
          if (!isFav) {
            await dbHelper.toggleFavorite(id);
          }
        }
      }
    }
  }

  /// Force re-migration (for debug/testing)
  static Future<void> forceMigration() async {
    final prefs = await SharedPreferences.getInstance();
    final dbHelper = DatabaseHelper();
    await dbHelper.clearAll();
    await prefs.setBool(_migrationKey, false);
    await migrateIfNeeded();
  }
}

