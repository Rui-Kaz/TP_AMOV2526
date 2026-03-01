import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In pt, this message translates to:
  /// **'Guia Turístico Portugal'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get home;

  /// No description provided for @categories.
  ///
  /// In pt, this message translates to:
  /// **'Categorias'**
  String get categories;

  /// No description provided for @favorites.
  ///
  /// In pt, this message translates to:
  /// **'Favoritos'**
  String get favorites;

  /// No description provided for @touristCategories.
  ///
  /// In pt, this message translates to:
  /// **'Categorias Turísticas'**
  String get touristCategories;

  /// No description provided for @myFavorites.
  ///
  /// In pt, this message translates to:
  /// **'Meus Favoritos'**
  String get myFavorites;

  /// No description provided for @guideOf.
  ///
  /// In pt, this message translates to:
  /// **'Guia de {cityName}'**
  String guideOf(String cityName);

  /// No description provided for @errorLoadingData.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar dados'**
  String get errorLoadingData;

  /// No description provided for @errorLoadingCategories.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar categorias'**
  String get errorLoadingCategories;

  /// No description provided for @errorLoadingWeather.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar meteorologia'**
  String get errorLoadingWeather;

  /// No description provided for @noCategories.
  ///
  /// In pt, this message translates to:
  /// **'Sem categorias disponíveis.'**
  String get noCategories;

  /// No description provided for @noFavorites.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não tens favoritos.'**
  String get noFavorites;

  /// No description provided for @noData.
  ///
  /// In pt, this message translates to:
  /// **'Sem dados.'**
  String get noData;

  /// No description provided for @noResults.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum resultado encontrado.'**
  String get noResults;

  /// No description provided for @clearSky.
  ///
  /// In pt, this message translates to:
  /// **'Céu limpo'**
  String get clearSky;

  /// No description provided for @cloudy.
  ///
  /// In pt, this message translates to:
  /// **'Nublado'**
  String get cloudy;

  /// No description provided for @rain.
  ///
  /// In pt, this message translates to:
  /// **'Chuva'**
  String get rain;

  /// No description provided for @snow.
  ///
  /// In pt, this message translates to:
  /// **'Neve'**
  String get snow;

  /// No description provided for @thunder.
  ///
  /// In pt, this message translates to:
  /// **'Trovoada'**
  String get thunder;

  /// No description provided for @unavailable.
  ///
  /// In pt, this message translates to:
  /// **'Indisponível'**
  String get unavailable;

  /// No description provided for @schedule.
  ///
  /// In pt, this message translates to:
  /// **'Horário'**
  String get schedule;

  /// No description provided for @location.
  ///
  /// In pt, this message translates to:
  /// **'Local'**
  String get location;

  /// No description provided for @about.
  ///
  /// In pt, this message translates to:
  /// **'Sobre'**
  String get about;

  /// No description provided for @addedToFavorites.
  ///
  /// In pt, this message translates to:
  /// **'Adicionado aos Favoritos!'**
  String get addedToFavorites;

  /// No description provided for @removedFromFavorites.
  ///
  /// In pt, this message translates to:
  /// **'Removido dos Favoritos'**
  String get removedFromFavorites;

  /// No description provided for @search.
  ///
  /// In pt, this message translates to:
  /// **'Pesquisar...'**
  String get search;

  /// No description provided for @filter.
  ///
  /// In pt, this message translates to:
  /// **'Filtrar'**
  String get filter;

  /// No description provided for @allDistricts.
  ///
  /// In pt, this message translates to:
  /// **'Todos os distritos'**
  String get allDistricts;

  /// No description provided for @district.
  ///
  /// In pt, this message translates to:
  /// **'Distrito'**
  String get district;

  /// No description provided for @municipality.
  ///
  /// In pt, this message translates to:
  /// **'Concelho'**
  String get municipality;

  /// No description provided for @price.
  ///
  /// In pt, this message translates to:
  /// **'Preço'**
  String get price;

  /// No description provided for @foodType.
  ///
  /// In pt, this message translates to:
  /// **'Tipo de comida'**
  String get foodType;

  /// No description provided for @add.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In pt, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In pt, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @confirmDelete.
  ///
  /// In pt, this message translates to:
  /// **'Tem a certeza que deseja eliminar \"{name}\"?'**
  String confirmDelete(String name);

  /// No description provided for @confirmDeleteCategory.
  ///
  /// In pt, this message translates to:
  /// **'Esta categoria tem {count} registos. Deseja eliminar tudo?'**
  String confirmDeleteCategory(int count);

  /// No description provided for @deleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Eliminar'**
  String get deleteConfirm;

  /// No description provided for @name.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get name;

  /// No description provided for @shortDescription.
  ///
  /// In pt, this message translates to:
  /// **'Descrição curta'**
  String get shortDescription;

  /// No description provided for @description.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get description;

  /// No description provided for @image.
  ///
  /// In pt, this message translates to:
  /// **'Imagem'**
  String get image;

  /// No description provided for @averagePrice.
  ///
  /// In pt, this message translates to:
  /// **'Preço médio'**
  String get averagePrice;

  /// No description provided for @selectCategory.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar categoria'**
  String get selectCategory;

  /// No description provided for @selectDistrict.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar distrito'**
  String get selectDistrict;

  /// No description provided for @selectIcon.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar ícone'**
  String get selectIcon;

  /// No description provided for @pickImage.
  ///
  /// In pt, this message translates to:
  /// **'Escolher imagem'**
  String get pickImage;

  /// No description provided for @pickIcon.
  ///
  /// In pt, this message translates to:
  /// **'Escolher ícone'**
  String get pickIcon;

  /// No description provided for @formFieldRequired.
  ///
  /// In pt, this message translates to:
  /// **'Este campo é obrigatório'**
  String get formFieldRequired;

  /// No description provided for @newPoint.
  ///
  /// In pt, this message translates to:
  /// **'Novo Registo'**
  String get newPoint;

  /// No description provided for @editPoint.
  ///
  /// In pt, this message translates to:
  /// **'Editar Registo'**
  String get editPoint;

  /// No description provided for @newCategory.
  ///
  /// In pt, this message translates to:
  /// **'Nova Categoria'**
  String get newCategory;

  /// No description provided for @editCategory.
  ///
  /// In pt, this message translates to:
  /// **'Editar Categoria'**
  String get editCategory;

  /// No description provided for @savedSuccessfully.
  ///
  /// In pt, this message translates to:
  /// **'Guardado com sucesso!'**
  String get savedSuccessfully;

  /// No description provided for @deletedSuccessfully.
  ///
  /// In pt, this message translates to:
  /// **'Eliminado com sucesso!'**
  String get deletedSuccessfully;

  /// No description provided for @aboutApp.
  ///
  /// In pt, this message translates to:
  /// **'Sobre a Aplicação'**
  String get aboutApp;

  /// No description provided for @version.
  ///
  /// In pt, this message translates to:
  /// **'Versão'**
  String get version;

  /// No description provided for @author.
  ///
  /// In pt, this message translates to:
  /// **'Autor'**
  String get author;

  /// No description provided for @contact.
  ///
  /// In pt, this message translates to:
  /// **'Contactar'**
  String get contact;

  /// No description provided for @exportData.
  ///
  /// In pt, this message translates to:
  /// **'Exportar Dados'**
  String get exportData;

  /// No description provided for @importData.
  ///
  /// In pt, this message translates to:
  /// **'Importar Dados'**
  String get importData;

  /// No description provided for @exportSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Dados exportados com sucesso!'**
  String get exportSuccess;

  /// No description provided for @importSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Dados importados com sucesso!'**
  String get importSuccess;

  /// No description provided for @importConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Importar dados — registos duplicados (mesmo ID) serão atualizados com a versão importada. Deseja continuar?'**
  String get importConfirm;

  /// No description provided for @importOption.
  ///
  /// In pt, this message translates to:
  /// **'Importar'**
  String get importOption;

  /// No description provided for @backupRestore.
  ///
  /// In pt, this message translates to:
  /// **'Backup / Restaurar'**
  String get backupRestore;

  /// No description provided for @emailSubject.
  ///
  /// In pt, this message translates to:
  /// **'Feedback — Guia Turístico Portugal'**
  String get emailSubject;

  /// No description provided for @emailBody.
  ///
  /// In pt, this message translates to:
  /// **'Olá,\n\nGostaria de partilhar o seguinte feedback sobre a aplicação Guia Turístico Portugal:\n\n[Escreva aqui o seu feedback]\n\nCumprimentos'**
  String get emailBody;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In pt, this message translates to:
  /// **'Permissão de localização negada'**
  String get locationPermissionDenied;

  /// No description provided for @locationServiceDisabled.
  ///
  /// In pt, this message translates to:
  /// **'Serviço de localização desativado'**
  String get locationServiceDisabled;

  /// No description provided for @selectDistrictManually.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar distrito manualmente'**
  String get selectDistrictManually;

  /// No description provided for @changeDistrict.
  ///
  /// In pt, this message translates to:
  /// **'Alterar distrito'**
  String get changeDistrict;

  /// No description provided for @weatherCacheUsed.
  ///
  /// In pt, this message translates to:
  /// **'Dados meteorológicos offline (última atualização: {date})'**
  String weatherCacheUsed(String date);

  /// No description provided for @noInternetNoCache.
  ///
  /// In pt, this message translates to:
  /// **'Sem ligação à internet e sem dados guardados'**
  String get noInternetNoCache;

  /// No description provided for @refreshing.
  ///
  /// In pt, this message translates to:
  /// **'A atualizar...'**
  String get refreshing;

  /// No description provided for @categoryIcon.
  ///
  /// In pt, this message translates to:
  /// **'Ícone da categoria'**
  String get categoryIcon;

  /// No description provided for @customImage.
  ///
  /// In pt, this message translates to:
  /// **'Imagem personalizada'**
  String get customImage;

  /// No description provided for @materialIcon.
  ///
  /// In pt, this message translates to:
  /// **'Ícone Material'**
  String get materialIcon;

  /// No description provided for @chooseByDistrict.
  ///
  /// In pt, this message translates to:
  /// **'Escolhe por distrito'**
  String get chooseByDistrict;

  /// No description provided for @gastronomy.
  ///
  /// In pt, this message translates to:
  /// **'Gastronomia'**
  String get gastronomy;

  /// No description provided for @monuments.
  ///
  /// In pt, this message translates to:
  /// **'Monumentos'**
  String get monuments;

  /// No description provided for @museums.
  ///
  /// In pt, this message translates to:
  /// **'Museus'**
  String get museums;

  /// No description provided for @pointsCount.
  ///
  /// In pt, this message translates to:
  /// **'{count} registos'**
  String pointsCount(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
