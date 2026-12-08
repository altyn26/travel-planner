import '../catalogue/country.dart';
import 'trip.dart';

class TripWithCountry {
  const TripWithCountry({required this.trip, this.country});

  final Trip trip;
  final Country? country;

  String get countryName => country?.name.common ?? trip.countryName;

  String get flag => country?.flag.emoji ?? '🌍';

  String get capital => country?.capital ?? 'Unknown';

  String get region => country?.region ?? 'Unknown';

  String get currencyCode => country?.currency?.code ?? 'Unknown';

  double get dailyBudget {
    final days = trip.durationDays;

    return days > 0 ? trip.budget / days : trip.budget;
  }

  bool get hasCountryDetails => country != null;

  TripWithCountry copyWith({Trip? trip, Country? country}) {
    return TripWithCountry(
      trip: trip ?? this.trip,
      country: country ?? this.country,
    );
  }
}
