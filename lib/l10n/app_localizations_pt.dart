// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Guia Turístico Portugal';

  @override
  String get home => 'Início';

  @override
  String get categories => 'Categorias';

  @override
  String get favorites => 'Favoritos';

  @override
  String get touristCategories => 'Categorias Turísticas';

  @override
  String get myFavorites => 'Meus Favoritos';

  @override
  String guideOf(String cityName) {
    return 'Guia de $cityName';
  }

  @override
  String get errorLoadingData => 'Erro ao carregar dados';

  @override
  String get errorLoadingCategories => 'Erro ao carregar categorias';

  @override
  String get errorLoadingWeather => 'Erro ao carregar meteorologia';

  @override
  String get noCategories => 'Sem categorias disponíveis.';

  @override
  String get noFavorites => 'Ainda não tens favoritos.';

  @override
  String get noData => 'Sem dados.';

  @override
  String get noResults => 'Nenhum resultado encontrado.';

  @override
  String get clearSky => 'Céu limpo';

  @override
  String get cloudy => 'Nublado';

  @override
  String get rain => 'Chuva';

  @override
  String get snow => 'Neve';

  @override
  String get thunder => 'Trovoada';

  @override
  String get unavailable => 'Indisponível';

  @override
  String get schedule => 'Horário';

  @override
  String get location => 'Local';

  @override
  String get about => 'Sobre';

  @override
  String get addedToFavorites => 'Adicionado aos Favoritos!';

  @override
  String get removedFromFavorites => 'Removido dos Favoritos';

  @override
  String get search => 'Pesquisar...';

  @override
  String get filter => 'Filtrar';

  @override
  String get allDistricts => 'Todos os distritos';

  @override
  String get district => 'Distrito';

  @override
  String get municipality => 'Concelho';

  @override
  String get price => 'Preço';

  @override
  String get foodType => 'Tipo de comida';

  @override
  String get add => 'Adicionar';

  @override
  String get edit => 'Editar';

  @override
  String get delete => 'Eliminar';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String confirmDelete(String name) {
    return 'Tem a certeza que deseja eliminar \"$name\"?';
  }

  @override
  String confirmDeleteCategory(int count) {
    return 'Esta categoria tem $count registos. Deseja eliminar tudo?';
  }

  @override
  String get deleteConfirm => 'Eliminar';

  @override
  String get name => 'Nome';

  @override
  String get shortDescription => 'Descrição curta';

  @override
  String get description => 'Descrição';

  @override
  String get image => 'Imagem';

  @override
  String get averagePrice => 'Preço médio';

  @override
  String get selectCategory => 'Selecionar categoria';

  @override
  String get selectDistrict => 'Selecionar distrito';

  @override
  String get selectIcon => 'Selecionar ícone';

  @override
  String get pickImage => 'Escolher imagem';

  @override
  String get pickIcon => 'Escolher ícone';

  @override
  String get formFieldRequired => 'Este campo é obrigatório';

  @override
  String get newPoint => 'Novo Registo';

  @override
  String get editPoint => 'Editar Registo';

  @override
  String get newCategory => 'Nova Categoria';

  @override
  String get editCategory => 'Editar Categoria';

  @override
  String get savedSuccessfully => 'Guardado com sucesso!';

  @override
  String get deletedSuccessfully => 'Eliminado com sucesso!';

  @override
  String get aboutApp => 'Sobre a Aplicação';

  @override
  String get version => 'Versão';

  @override
  String get author => 'Autor';

  @override
  String get contact => 'Contactar';

  @override
  String get exportData => 'Exportar Dados';

  @override
  String get importData => 'Importar Dados';

  @override
  String get exportSuccess => 'Dados exportados com sucesso!';

  @override
  String get importSuccess => 'Dados importados com sucesso!';

  @override
  String get importConfirm =>
      'Importar dados — registos duplicados (mesmo ID) serão atualizados com a versão importada. Deseja continuar?';

  @override
  String get importOption => 'Importar';

  @override
  String get backupRestore => 'Backup / Restaurar';

  @override
  String get emailSubject => 'Feedback — Guia Turístico Portugal';

  @override
  String get emailBody =>
      'Olá,\n\nGostaria de partilhar o seguinte feedback sobre a aplicação Guia Turístico Portugal:\n\n[Escreva aqui o seu feedback]\n\nCumprimentos';

  @override
  String get locationPermissionDenied => 'Permissão de localização negada';

  @override
  String get locationServiceDisabled => 'Serviço de localização desativado';

  @override
  String get selectDistrictManually => 'Selecionar distrito manualmente';

  @override
  String get changeDistrict => 'Alterar distrito';

  @override
  String weatherCacheUsed(String date) {
    return 'Dados meteorológicos offline (última atualização: $date)';
  }

  @override
  String get noInternetNoCache =>
      'Sem ligação à internet e sem dados guardados';

  @override
  String get refreshing => 'A atualizar...';

  @override
  String get categoryIcon => 'Ícone da categoria';

  @override
  String get customImage => 'Imagem personalizada';

  @override
  String get materialIcon => 'Ícone Material';

  @override
  String get chooseByDistrict => 'Escolhe por distrito';

  @override
  String get gastronomy => 'Gastronomia';

  @override
  String get monuments => 'Monumentos';

  @override
  String get museums => 'Museus';

  @override
  String pointsCount(int count) {
    return '$count registos';
  }
}
