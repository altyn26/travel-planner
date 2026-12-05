class CountryFlag {
  const CountryFlag({required this.png, required this.emoji});

  final String png; // flag.url_png
  final String emoji;

  factory CountryFlag.fromJson(Map<String, dynamic> json) => CountryFlag(
    png: json['url_png'] as String,
    emoji: json['emoji'] as String,
  );

  Map<String, dynamic> toJson() => {'url_png': png, 'emoji': emoji};
}
