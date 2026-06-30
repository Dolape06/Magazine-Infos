class Redacteur {
  final int? id;
  final String nom;
  final String prenom;
  final String email;

  // Constructor with all attributes
  Redacteur({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
  });

  // Constructor without id (for insertion — SQLite generates it)
  Redacteur.sansId({
    required this.nom,
    required this.prenom,
    required this.email,
  }) : id = null;

  // Convert object to Map for SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
    };
  }

  // Reconstruct a Redacteur object from a DB row Map
  factory Redacteur.fromMap(Map<String, dynamic> map) {
    return Redacteur(
      id: map['id'],
      nom: map['nom'],
      prenom: map['prenom'],
      email: map['email'],
    );
  }
}
