import 'database_helper.dart';
import '../models/district.dart';
import '../models/point_interess.dart';
import '../models/category.dart';

/// Legacy wrapper around DatabaseHelper for backward compatibility.
/// New code should use DataProvider instead.
class DataManager {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<List<District>> getDistricts() async {
    return await _dbHelper.getAllDistricts();
  }

  Future<List<Categoria>> getCategories({int? districtId}) async {
    return await _dbHelper.getCategoriesWithPoints(districtId: districtId);
  }

  Future<List<PontoInteresse>> getFavoritePoints() async {
    return await _dbHelper.getFavoritePoints();
  }

  Future<List<String>> getFavoriteIds() async {
    final ids = await _dbHelper.getFavoriteIds();
    return ids.map((id) => id.toString()).toList();
  }

  Future<bool> toggleFavorite(int id) async {
    return await _dbHelper.toggleFavorite(id);
  }

  Future<bool> isFavorite(int id) async {
    return await _dbHelper.isFavorite(id);
  }
}