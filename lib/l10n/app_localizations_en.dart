// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Portugal Tourist Guide';

  @override
  String get home => 'Home';

  @override
  String get categories => 'Categories';

  @override
  String get favorites => 'Favorites';

  @override
  String get touristCategories => 'Tourist Categories';

  @override
  String get myFavorites => 'My Favorites';

  @override
  String guideOf(String cityName) {
    return 'Guide of $cityName';
  }

  @override
  String get errorLoadingData => 'Error loading data';

  @override
  String get errorLoadingCategories => 'Error loading categories';

  @override
  String get errorLoadingWeather => 'Error loading weather';

  @override
  String get noCategories => 'No categories available.';

  @override
  String get noFavorites => 'You have no favorites yet.';

  @override
  String get noData => 'No data.';

  @override
  String get noResults => 'No results found.';

  @override
  String get clearSky => 'Clear sky';

  @override
  String get cloudy => 'Cloudy';

  @override
  String get rain => 'Rain';

  @override
  String get snow => 'Snow';

  @override
  String get thunder => 'Thunder';

  @override
  String get unavailable => 'Unavailable';

  @override
  String get schedule => 'Schedule';

  @override
  String get location => 'Location';

  @override
  String get about => 'About';

  @override
  String get addedToFavorites => 'Added to Favorites!';

  @override
  String get removedFromFavorites => 'Removed from Favorites';

  @override
  String get search => 'Search...';

  @override
  String get filter => 'Filter';

  @override
  String get allDistricts => 'All districts';

  @override
  String get district => 'District';

  @override
  String get municipality => 'Municipality';

  @override
  String get price => 'Price';

  @override
  String get foodType => 'Food type';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String confirmDelete(String name) {
    return 'Are you sure you want to delete \"$name\"?';
  }

  @override
  String confirmDeleteCategory(int count) {
    return 'This category has $count records. Do you want to delete everything?';
  }

  @override
  String get deleteConfirm => 'Delete';

  @override
  String get name => 'Name';

  @override
  String get shortDescription => 'Short description';

  @override
  String get description => 'Description';

  @override
  String get image => 'Image';

  @override
  String get averagePrice => 'Average price';

  @override
  String get selectCategory => 'Select category';

  @override
  String get selectDistrict => 'Select district';

  @override
  String get selectIcon => 'Select icon';

  @override
  String get pickImage => 'Pick image';

  @override
  String get pickIcon => 'Pick icon';

  @override
  String get formFieldRequired => 'This field is required';

  @override
  String get newPoint => 'New Record';

  @override
  String get editPoint => 'Edit Record';

  @override
  String get newCategory => 'New Category';

  @override
  String get editCategory => 'Edit Category';

  @override
  String get savedSuccessfully => 'Saved successfully!';

  @override
  String get deletedSuccessfully => 'Deleted successfully!';

  @override
  String get aboutApp => 'About the Application';

  @override
  String get version => 'Version';

  @override
  String get author => 'Author';

  @override
  String get contact => 'Contact';

  @override
  String get exportData => 'Export Data';

  @override
  String get importData => 'Import Data';

  @override
  String get exportSuccess => 'Data exported successfully!';

  @override
  String get importSuccess => 'Data imported successfully!';

  @override
  String get importConfirm =>
      'Import data — duplicate records (same ID) will be updated with the imported version. Do you want to continue?';

  @override
  String get importOption => 'Import';

  @override
  String get backupRestore => 'Backup / Restore';

  @override
  String get emailSubject => 'Feedback — Portugal Tourist Guide';

  @override
  String get emailBody =>
      'Hello,\n\nI would like to share the following feedback about the Portugal Tourist Guide app:\n\n[Write your feedback here]\n\nBest regards';

  @override
  String get locationPermissionDenied => 'Location permission denied';

  @override
  String get locationServiceDisabled => 'Location service disabled';

  @override
  String get selectDistrictManually => 'Select district manually';

  @override
  String get changeDistrict => 'Change district';

  @override
  String weatherCacheUsed(String date) {
    return 'Offline weather data (last update: $date)';
  }

  @override
  String get noInternetNoCache => 'No internet connection and no cached data';

  @override
  String get refreshing => 'Refreshing...';

  @override
  String get categoryIcon => 'Category icon';

  @override
  String get customImage => 'Custom image';

  @override
  String get materialIcon => 'Material icon';

  @override
  String get chooseByDistrict => 'Choose by district';

  @override
  String get gastronomy => 'Gastronomy';

  @override
  String get monuments => 'Monuments';

  @override
  String get museums => 'Museums';

  @override
  String pointsCount(int count) {
    return '$count records';
  }
}
