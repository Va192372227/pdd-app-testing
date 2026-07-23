class Candidate {
  final String id;
  final String name;
  final String party;
  final String position;
  final String imageUrl;

  const Candidate({required this.id, required this.name, required this.party, required this.position, required this.imageUrl});

  factory Candidate.fromJson(Map<String, dynamic> json, String docId) => Candidate(
        id: docId,
        name: json['name'] ?? '',
        party: json['party'] ?? '',
        position: json['position'] ?? '',
        imageUrl: json['imageUrl'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'party': party,
        'position': position,
        'imageUrl': imageUrl,
      };

  Candidate copyWith({
    String? id,
    String? name,
    String? party,
    String? position,
    String? imageUrl,
  }) =>
      Candidate(
        id: id ?? this.id,
        name: name ?? this.name,
        party: party ?? this.party,
        position: position ?? this.position,
        imageUrl: imageUrl ?? this.imageUrl,
      );
}
