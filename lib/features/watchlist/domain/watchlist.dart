class Watchlist {
  final String id;
  final String name;
  final List<String> stockIds;

  const Watchlist({
    required this.id,
    required this.name,
    required this.stockIds,
  });

  Watchlist copyWith({
    String? id,
    String? name,
    List<String>? stockIds,
  }) {
    return Watchlist(
      id: id ?? this.id,
      name: name ?? this.name,
      stockIds: stockIds ?? List.from(this.stockIds),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'stockIds': stockIds,
      };

  factory Watchlist.fromJson(Map<String, dynamic> json) => Watchlist(
        id: json['id'] as String,
        name: json['name'] as String,
        stockIds: List<String>.from(json['stockIds'] as List),
      );
}
