class CountryName {
  const CountryName({required this.common, required this.official});

  final String common;
  final String official;

  factory CountryName.fromJson(Map<String, dynamic> json) => CountryName(
    common: json['common'] as String,
    official: json['official'] as String,
  );

  Map<String, dynamic> toJson() => {'common': common, 'official': official};
}
