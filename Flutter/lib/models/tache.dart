class Tache {
  int? id;
  String titre;
  String description;
  String priorite;
  String dateEcheance;
  int statut;

  Tache({
    this.id,
    required this.titre,
    required this.description,
    required this.priorite,
    required this.dateEcheance,
    this.statut = 0,
  });

  // Pour SQLite locale
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titre': titre,
      'description': description,
      'priorite': priorite,
      'dateEcheance': dateEcheance,
      'statut': statut,
    };
  }

  factory Tache.fromMap(Map<String, dynamic> map) {
    return Tache(
      id: map['id'],
      titre: map['titre'],
      description: map['description'],
      priorite: map['priorite'],
      dateEcheance: map['dateEcheance'],
      statut: map['statut'],
    );
  }

  // Pour REST API : objet vers JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titre': titre,
      'description': description,
      'priorite': priorite,
      'dateEcheance': dateEcheance,
      'statut': statut,
    };
  }

  // Pour REST API : JSON vers objet
  factory Tache.fromJson(Map<String, dynamic> json) {
    return Tache(
      id: json['id'] as int?,
      titre: json['titre'] ?? '',
      description: json['description'] ?? '',
      priorite: json['priorite'] ?? 'Moyenne',
      dateEcheance: json['dateEcheance'] ?? '',
      statut: json['statut'] is int
          ? json['statut']
          : int.tryParse(json['statut'].toString()) ?? 0,
    );
  }
}