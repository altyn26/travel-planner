import 'country_currency.dart';
import 'country_flag.dart';
import 'country_name.dart';

class Country {
  const Country({
    required this.code,
    required this.name,
    required this.flag,
    required this.region,
    required this.population,
    this.subregion,
    this.capital,
    this.areaKm2,
    this.currency,
    this.mapsUrl,
  });

  final String code; // codes.alpha_2
  final CountryName name; // names — вложенный объект
  final CountryFlag flag; // flag — вложенный объект
  final String region;
  final int population;
  final String? subregion;
  final String? capital; // capitals[0].name
  final double? areaKm2; // area.kilometers
  final CountryCurrency? currency; // currencies[0]
  final String? mapsUrl; // links.google_maps

  factory Country.fromJson(Map<String, dynamic> json) {
    final codes = json['codes'] as Map<String, dynamic>;
    final capitals = json['capitals'] as List<dynamic>?;
    final currencies = json['currencies'] as List<dynamic>?;
    final area = json['area'] as Map<String, dynamic>?;
    final links = json['links'] as Map<String, dynamic>?;

    final firstCapital = (capitals == null || capitals.isEmpty)
        ? null
        : capitals.first as Map<String, dynamic>;
    final firstCurrency = (currencies == null || currencies.isEmpty)
        ? null
        : currencies.first as Map<String, dynamic>;

    return Country(
      code: codes['alpha_2'] as String,
      name: CountryName.fromJson(json['names'] as Map<String, dynamic>),
      flag: CountryFlag.fromJson(json['flag'] as Map<String, dynamic>),
      region: json['region'] as String,
      population: (json['population'] as num).toInt(),
      subregion: json['subregion'] as String?,
      capital: firstCapital?['name'] as String?,
      areaKm2: (area?['kilometers'] as num?)?.toDouble(),
      currency: firstCurrency == null
          ? null
          : CountryCurrency.fromJson(firstCurrency),
      mapsUrl: links?['google_maps'] as String?,
    );
  }

  /// Та же структура, что у API: кэш читается тем же fromJson.
  Map<String, dynamic> toJson() => {
    'codes': {'alpha_2': code},
    'names': name.toJson(),
    'flag': flag.toJson(),
    'region': region,
    'population': population,
    if (subregion != null) 'subregion': subregion,
    if (capital != null)
      'capitals': [
        {'name': capital},
      ],
    if (areaKm2 != null) 'area': {'kilometers': areaKm2},
    if (currency != null) 'currencies': [currency!.toJson()],
    if (mapsUrl != null) 'links': {'google_maps': mapsUrl},
  };

  /// R16: вычисляемое значение в модели, не в build().
  String get populationLabel {
    if (population >= 1000000) {
      return '${(population / 1000000).toStringAsFixed(1)} M';
    }
    if (population >= 1000) {
      return '${(population / 1000).toStringAsFixed(1)} K';
    }
    return '$population';
  }

  Country copyWith({
    String? code,
    CountryName? name,
    CountryFlag? flag,
    String? region,
    int? population,
    String? subregion,
    String? capital,
    double? areaKm2,
    CountryCurrency? currency,
    String? mapsUrl,
  }) {
    return Country(
      code: code ?? this.code,
      name: name ?? this.name,
      flag: flag ?? this.flag,
      region: region ?? this.region,
      population: population ?? this.population,
      subregion: subregion ?? this.subregion,
      capital: capital ?? this.capital,
      areaKm2: areaKm2 ?? this.areaKm2,
      currency: currency ?? this.currency,
      mapsUrl: mapsUrl ?? this.mapsUrl,
    );
  }
}
