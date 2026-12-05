class CountryCurrency {
  const CountryCurrency({required this.code, required this.name, this.symbol});

  final String code; // KZT
  final String name; // Kazakhstani tenge
  final String? symbol; // ₸

  factory CountryCurrency.fromJson(Map<String, dynamic> json) =>
      CountryCurrency(
        code: json['code'] as String,
        name: json['name'] as String,
        symbol: json['symbol'] as String?,
      );

  Map<String, dynamic> toJson() => {
    'code': code,
    'name': name,
    if (symbol != null) 'symbol': symbol,
  };
}
