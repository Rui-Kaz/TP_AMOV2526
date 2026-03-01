import 'package:flutter/foundation.dart';
import '../data/database_helper.dart';
import '../models/district.dart';
import '../models/category.dart';
import '../models/point_interess.dart';

class DataProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  List<District> _districts = [];
  List<Categoria> _categories = [];
  List<PontoInteresse> _favorites = [];
  District? _selectedDistrict;
  bool _isLoading = false;

  // Getters
  List<District> get districts => _districts;
  List<Categoria> get categories => _categories;
  List<PontoInteresse> get favorites => _favorites;
  District? get selectedDistrict => _selectedDistrict;
  bool get isLoading => _isLoading;

  // ===================== INITIALIZATION =====================

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      await loadDistricts();
      await loadFavorites();
    } catch (e) {
      debugPrint('DataProvider initialize error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // ===================== DISTRICTS =====================

  Future<void> loadDistricts() async {
    _districts = await _dbHelper.getAllDistricts();
    notifyListeners();
  }

  void setSelectedDistrict(District? district) {
    _selectedDistrict = district;
    notifyListeners();
    loadCategories(districtId: district?.id);
  }

  // ===================== GENERAL CATEGORIES =====================

  Future<List<String>> getGeneralCategories() async {
    return await _dbHelper.getGeneralCategories();
  }

  Future<List<District>> getDistrictsForGeneralCategory(String generalCategory) async {
    return await _dbHelper.getDistrictsForGeneralCategory(generalCategory);
  }

  Future<List<PontoInteresse>> getPointsByGeneralCategoryAndDistrict(
      String generalCategory, int districtId) async {
    return await _dbHelper.getPointsByGeneralCategoryAndDistrict(
        generalCategory, districtId);
  }

  Future<int> getPointCountByGeneralCategoryAndDistrict(
      String generalCategory, int districtId) async {
    return await _dbHelper.getPointCountByGeneralCategoryAndDistrict(
        generalCategory, districtId);
  }

  // ===================== CATEGORIES =====================

  Future<void> loadCategories({int? districtId}) async {
    _categories = await _dbHelper.getCategoriesWithPoints(districtId: districtId);
    notifyListeners();
  }

  Future<void> loadAllCategories() async {
    _categories = await _dbHelper.getCategoriesWithPoints();
    notifyListeners();
  }

  Future<int> addCategory(Categoria category) async {
    final id = await _dbHelper.insertCategory(category);
    await loadCategories(districtId: _selectedDistrict?.id);
    return id;
  }

  Future<void> updateCategory(Categoria category) async {
    await _dbHelper.updateCategory(category);
    await loadCategories(districtId: _selectedDistrict?.id);
  }

  Future<void> deleteCategory(int id) async {
    await _dbHelper.deleteCategory(id);
    await loadCategories(districtId: _selectedDistrict?.id);
    await loadFavorites(); // Favorites may have been affected
  }

  Future<int> getPointCountByCategory(int categoryId) async {
    return await _dbHelper.getPointCountByCategory(categoryId);
  }

  // ===================== POINTS =====================

  Future<List<PontoInteresse>> getPointsByCategory(int categoryId) async {
    return await _dbHelper.getPointsByCategory(categoryId);
  }

  Future<int> addPoint(PontoInteresse point) async {
    final id = await _dbHelper.insertPoint(point);
    await loadCategories(districtId: _selectedDistrict?.id);
    return id;
  }

  Future<void> updatePoint(PontoInteresse point) async {
    await _dbHelper.updatePoint(point);
    await loadCategories(districtId: _selectedDistrict?.id);
    await loadFavorites();
  }

  Future<void> deletePoint(int id) async {
    await _dbHelper.deletePoint(id);
    await loadCategories(districtId: _selectedDistrict?.id);
    await loadFavorites();
  }

  Future<List<PontoInteresse>> searchPoints(String query, {int? districtId, int? categoryId}) async {
    return await _dbHelper.searchPoints(query, districtId: districtId, categoryId: categoryId);
  }

  // ===================== FAVORITES =====================

  Future<void> loadFavorites() async {
    _favorites = await _dbHelper.getFavoritePoints();
    notifyListeners();
  }

  Future<bool> toggleFavorite(int pointId) async {
    final result = await _dbHelper.toggleFavorite(pointId);
    await loadFavorites();
    return result;
  }

  Future<bool> isFavorite(int pointId) async {
    return await _dbHelper.isFavorite(pointId);
  }

  // ===================== RELOAD =====================

  Future<void> reloadAll() async {
    _isLoading = true;
    notifyListeners();

    await loadDistricts();
    await loadCategories(districtId: _selectedDistrict?.id);
    await loadFavorites();

    _isLoading = false;
    notifyListeners();
  }
}

