import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/district.dart';
import '../models/category.dart';
import '../models/point_interess.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'guia_turistico.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE districts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT UNIQUE NOT NULL,
        ipma_forecast_id INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        icon TEXT NOT NULL DEFAULT 'travel_explore',
        icon_image_path TEXT,
        district_id INTEGER,
        general_category TEXT NOT NULL DEFAULT 'Gastronomia',
        FOREIGN KEY (district_id) REFERENCES districts (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE points (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        short_description TEXT NOT NULL DEFAULT '',
        description TEXT NOT NULL DEFAULT '',
        image TEXT NOT NULL DEFAULT '',
        schedule TEXT NOT NULL DEFAULT '',
        average_price TEXT NOT NULL DEFAULT '',
        location TEXT NOT NULL DEFAULT '',
        category_id INTEGER,
        district_id INTEGER,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE,
        FOREIGN KEY (district_id) REFERENCES districts (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE favorites (
        point_id INTEGER PRIMARY KEY,
        FOREIGN KEY (point_id) REFERENCES points (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add general_category column
      await db.execute(
          "ALTER TABLE categories ADD COLUMN general_category TEXT NOT NULL DEFAULT 'Gastronomia'");
    }
  }

  // ===================== GENERAL CATEGORIES =====================

  /// Get distinct general category names (e.g. Gastronomia, Monumentos, Museus)
  Future<List<String>> getGeneralCategories() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT DISTINCT general_category FROM categories ORDER BY general_category ASC',
    );
    return result.map((m) => m['general_category'] as String).toList();
  }

  /// Get districts that have categories for a given general category
  Future<List<District>> getDistrictsForGeneralCategory(String generalCategory) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT DISTINCT d.*
      FROM districts d
      INNER JOIN categories c ON c.district_id = d.id
      WHERE c.general_category = ?
      ORDER BY d.name ASC
    ''', [generalCategory]);
    return result.map((m) => District.fromMap(m)).toList();
  }

  /// Get all points for a general category within a district
  Future<List<PontoInteresse>> getPointsByGeneralCategoryAndDistrict(
      String generalCategory, int districtId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT p.*, d.name as district_name
      FROM points p
      INNER JOIN categories c ON p.category_id = c.id
      LEFT JOIN districts d ON p.district_id = d.id
      WHERE c.general_category = ? AND p.district_id = ?
      ORDER BY p.name ASC
    ''', [generalCategory, districtId]);
    return result.map((m) => PontoInteresse.fromMap(m)).toList();
  }

  /// Get the count of points for a general category in a district
  Future<int> getPointCountByGeneralCategoryAndDistrict(
      String generalCategory, int districtId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT COUNT(*) as count
      FROM points p
      INNER JOIN categories c ON p.category_id = c.id
      WHERE c.general_category = ? AND p.district_id = ?
    ''', [generalCategory, districtId]);
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ===================== DISTRICTS =====================

  Future<int> insertDistrict(District district) async {
    final db = await database;
    return await db.insert(
      'districts',
      district.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<District>> getAllDistricts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'districts',
      orderBy: 'name ASC',
    );
    return maps.map((m) => District.fromMap(m)).toList();
  }

  Future<District?> getDistrictById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'districts',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return District.fromMap(maps.first);
  }

  Future<District?> getDistrictByName(String name) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'districts',
      where: 'name = ?',
      whereArgs: [name],
    );
    if (maps.isEmpty) return null;
    return District.fromMap(maps.first);
  }

  // ===================== CATEGORIES =====================

  Future<int> insertCategory(Categoria category) async {
    final db = await database;
    return await db.insert(
      'categories',
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateCategory(Categoria category) async {
    final db = await database;
    return await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;
    // Points will be cascade-deleted
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Categoria>> getAllCategories() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      orderBy: 'name ASC',
    );
    return maps.map((m) => Categoria.fromMap(m)).toList();
  }

  Future<List<Categoria>> getCategoriesByDistrict(int districtId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      where: 'district_id = ?',
      whereArgs: [districtId],
      orderBy: 'name ASC',
    );
    return maps.map((m) => Categoria.fromMap(m)).toList();
  }

  Future<List<Categoria>> getCategoriesWithPoints({int? districtId}) async {

    List<Categoria> categories;
    if (districtId != null) {
      categories = await getCategoriesByDistrict(districtId);
    } else {
      categories = await getAllCategories();
    }

    for (var cat in categories) {
      cat.points = await getPointsByCategory(cat.id!);
    }

    return categories;
  }

  Future<int> getPointCountByCategory(int categoryId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM points WHERE category_id = ?',
      [categoryId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ===================== POINTS =====================

  Future<int> insertPoint(PontoInteresse point) async {
    final db = await database;
    return await db.insert(
      'points',
      point.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updatePoint(PontoInteresse point) async {
    final db = await database;
    return await db.update(
      'points',
      point.toMap(),
      where: 'id = ?',
      whereArgs: [point.id],
    );
  }

  Future<int> deletePoint(int id) async {
    final db = await database;
    // Also remove from favorites
    await db.delete('favorites', where: 'point_id = ?', whereArgs: [id]);
    return await db.delete('points', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<PontoInteresse>> getPointsByCategory(int categoryId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT p.*, d.name as district_name
      FROM points p
      LEFT JOIN districts d ON p.district_id = d.id
      WHERE p.category_id = ?
      ORDER BY p.name ASC
    ''', [categoryId]);
    return maps.map((m) => PontoInteresse.fromMap(m)).toList();
  }

  Future<List<PontoInteresse>> getAllPoints() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT p.*, d.name as district_name
      FROM points p
      LEFT JOIN districts d ON p.district_id = d.id
      ORDER BY p.name ASC
    ''');
    return maps.map((m) => PontoInteresse.fromMap(m)).toList();
  }

  Future<PontoInteresse?> getPointById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT p.*, d.name as district_name
      FROM points p
      LEFT JOIN districts d ON p.district_id = d.id
      WHERE p.id = ?
    ''', [id]);
    if (maps.isEmpty) return null;
    return PontoInteresse.fromMap(maps.first);
  }

  Future<List<PontoInteresse>> searchPoints(String query, {int? districtId, int? categoryId}) async {
    final db = await database;
    String whereClause = "(p.name LIKE ? OR p.short_description LIKE ? OR p.location LIKE ?)";
    List<dynamic> args = ['%$query%', '%$query%', '%$query%'];

    if (districtId != null) {
      whereClause += " AND p.district_id = ?";
      args.add(districtId);
    }
    if (categoryId != null) {
      whereClause += " AND p.category_id = ?";
      args.add(categoryId);
    }

    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT p.*, d.name as district_name
      FROM points p
      LEFT JOIN districts d ON p.district_id = d.id
      WHERE $whereClause
      ORDER BY p.name ASC
    ''', args);
    return maps.map((m) => PontoInteresse.fromMap(m)).toList();
  }

  // ===================== FAVORITES =====================

  Future<bool> toggleFavorite(int pointId) async {
    final db = await database;
    final existing = await db.query(
      'favorites',
      where: 'point_id = ?',
      whereArgs: [pointId],
    );

    if (existing.isNotEmpty) {
      await db.delete('favorites', where: 'point_id = ?', whereArgs: [pointId]);
      return false;
    } else {
      await db.insert('favorites', {'point_id': pointId});
      return true;
    }
  }

  Future<bool> isFavorite(int pointId) async {
    final db = await database;
    final result = await db.query(
      'favorites',
      where: 'point_id = ?',
      whereArgs: [pointId],
    );
    return result.isNotEmpty;
  }

  Future<List<PontoInteresse>> getFavoritePoints() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT p.*, d.name as district_name
      FROM points p
      INNER JOIN favorites f ON p.id = f.point_id
      LEFT JOIN districts d ON p.district_id = d.id
      ORDER BY p.name ASC
    ''');
    return maps.map((m) => PontoInteresse.fromMap(m)).toList();
  }

  Future<List<int>> getFavoriteIds() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('favorites');
    return maps.map((m) => m['point_id'] as int).toList();
  }

  // ===================== EXPORT / IMPORT =====================

  Future<Map<String, dynamic>> getAllDataAsJson() async {
    final districts = await getAllDistricts();
    final allData = <Map<String, dynamic>>[];

    for (var district in districts) {
      final categories = await getCategoriesWithPoints(districtId: district.id);
      allData.add({
        'districtName': district.name,
        'districtId': district.id,
        'ipmaForecastId': district.ipmaForecastId,
        'categories': categories.map((c) => c.toJson()).toList(),
      });
    }

    final favoriteIds = await getFavoriteIds();

    return {
      'version': 2,
      'exportDate': DateTime.now().toIso8601String(),
      'districts': allData,
      'favoriteIds': favoriteIds,
    };
  }

  Future<void> importFromJson(Map<String, dynamic> jsonData) async {
    final db = await database;

    await db.transaction((txn) async {
      final districtsList = jsonData['districts'] as List? ?? [];

      for (var districtJson in districtsList) {
        final districtName = districtJson['districtName'] as String? ?? '';
        final ipmaId = districtJson['ipmaForecastId'] as int? ?? districtJson['districtId'] as int? ?? 0;

        // Insert or replace district
        int districtId;
        final existing = await txn.query('districts', where: 'name = ?', whereArgs: [districtName]);
        if (existing.isNotEmpty) {
          districtId = existing.first['id'] as int;
          await txn.update('districts', {'ipma_forecast_id': ipmaId}, where: 'id = ?', whereArgs: [districtId]);
        } else {
          districtId = await txn.insert('districts', {
            'name': districtName,
            'ipma_forecast_id': ipmaId,
          });
        }

        final categoriesList = districtJson['categories'] as List? ?? [];
        for (var catJson in categoriesList) {
          final catName = catJson['name'] as String? ?? '';
          final catIcon = catJson['icon'] as String? ?? 'travel_explore';
          final catIconPath = catJson['icon_image_path'] as String?;
          final catGeneral = catJson['general_category'] as String? ?? 'Gastronomia';

          // Check existing category by name + district
          int categoryId;
          final existingCat = await txn.query('categories',
              where: 'name = ? AND district_id = ?',
              whereArgs: [catName, districtId]);
          if (existingCat.isNotEmpty) {
            categoryId = existingCat.first['id'] as int;
            await txn.update('categories', {
              'icon': catIcon,
              'icon_image_path': catIconPath,
              'general_category': catGeneral,
            }, where: 'id = ?', whereArgs: [categoryId]);
          } else {
            categoryId = await txn.insert('categories', {
              'name': catName,
              'icon': catIcon,
              'icon_image_path': catIconPath,
              'district_id': districtId,
              'general_category': catGeneral,
            });
          }

          final pointsList = catJson['points'] as List? ?? [];
          for (var pointJson in pointsList) {
            final pointId = pointJson['id'] as int?;
            final pointMap = {
              'name': pointJson['name'] ?? '',
              'short_description': pointJson['short_description'] ?? '',
              'description': pointJson['description'] ?? '',
              'image': pointJson['image'] ?? '',
              'schedule': pointJson['schedule'] ?? '',
              'average_price': pointJson['average_price'] ?? '',
              'location': pointJson['location'] ?? '',
              'category_id': categoryId,
              'district_id': districtId,
            };

            if (pointId != null) {
              final existingPoint = await txn.query('points', where: 'id = ?', whereArgs: [pointId]);
              if (existingPoint.isNotEmpty) {
                await txn.update('points', pointMap, where: 'id = ?', whereArgs: [pointId]);
              } else {
                pointMap['id'] = pointId;
                await txn.insert('points', pointMap);
              }
            } else {
              await txn.insert('points', pointMap);
            }
          }
        }
      }

      // Import favorites
      final favoriteIds = jsonData['favoriteIds'] as List? ?? [];
      for (var favId in favoriteIds) {
        final id = favId is int ? favId : int.tryParse(favId.toString()) ?? 0;
        if (id > 0) {
          final existing = await txn.query('favorites', where: 'point_id = ?', whereArgs: [id]);
          if (existing.isEmpty) {
            await txn.insert('favorites', {'point_id': id}, conflictAlgorithm: ConflictAlgorithm.ignore);
          }
        }
      }
    });
  }

  /// Clear entire database
  Future<void> clearAll() async {
    final db = await database;
    await db.delete('favorites');
    await db.delete('points');
    await db.delete('categories');
    await db.delete('districts');
  }
}

