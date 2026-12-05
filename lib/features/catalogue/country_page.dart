import 'country.dart';

class CountryPage {
  const CountryPage({
    required this.items,
    required this.total,
    required this.hasMore,
  });

  final List<Country> items;
  final int total;
  final bool hasMore;

  factory CountryPage.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    final meta = data['meta'] as Map<String, dynamic>;
    return CountryPage(
      items: (data['objects'] as List<dynamic>)
          .map((e) => Country.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (meta['total'] as num).toInt(),
      hasMore: meta['more'] as bool,
    );
  }
}
