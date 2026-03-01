/// Mapping from district name to IPMA globalIdLocal for weather forecast API.
/// These IDs are used in: https://api.ipma.pt/open-data/forecast/meteorology/cities/daily/{id}.json
/// Each ID corresponds to the capital/main city of the district.
class IpmaMapping {
  static const Map<String, int> districtToIpmaId = {
    'Aveiro': 1010500,
    'Beja': 1020500,
    'Braga': 1030300,
    'Bragança': 1040200,
    'Castelo Branco': 1050200,
    'Coimbra': 1060300,
    'Évora': 1070500,
    'Faro': 1080500,
    'Guarda': 1090700,
    'Leiria': 1100900,
    'Lisboa': 1110600,
    'Portalegre': 1121400,
    'Porto': 1131200,
    'Santarém': 1141600,
    'Setúbal': 1151200,
    'Viana do Castelo': 1160900,
    'Vila Real': 1171400,
    'Viseu': 1182300,
  };

  /// Mapping from the districtId in JSON files (1-18) to the district name
  static const Map<int, String> jsonIdToDistrictName = {
    1: 'Aveiro',
    2: 'Beja',
    3: 'Braga',
    4: 'Bragança',
    5: 'Castelo Branco',
    6: 'Coimbra',
    7: 'Évora',
    8: 'Faro',
    9: 'Guarda',
    10: 'Leiria',
    11: 'Lisboa',
    12: 'Portalegre',
    13: 'Porto',
    14: 'Santarém',
    15: 'Setúbal',
    16: 'Viana do Castelo',
    17: 'Vila Real',
    18: 'Viseu',
  };

  /// Get IPMA forecast ID from district name
  static int? getIpmaId(String districtName) {
    return districtToIpmaId[districtName];
  }

  /// Get IPMA forecast ID from JSON district ID (1-18)
  static int getIpmaIdFromJsonId(int jsonDistrictId) {
    final name = jsonIdToDistrictName[jsonDistrictId];
    if (name == null) return 0;
    return districtToIpmaId[name] ?? 0;
  }

  /// Get district name from JSON district ID
  static String? getDistrictName(int jsonDistrictId) {
    return jsonIdToDistrictName[jsonDistrictId];
  }
}

