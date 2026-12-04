
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/tache.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('gestion_taches.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // Création des tables
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE taches (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titre TEXT NOT NULL,
        description TEXT NOT NULL,
        priorite TEXT NOT NULL,
        dateEcheance TEXT NOT NULL,
        statut INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await _createTableUtilisateurs(db);
  }

  // Mise à jour de la base existante sans supprimer les tâches
  Future<void> _upgradeDB(
      Database db,
      int oldVersion,
      int newVersion,
      ) async {
    if (oldVersion < 2) {
      await _createTableUtilisateurs(db);
    }
  }

  Future<void> _createTableUtilisateurs(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS utilisateurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        motDePasse TEXT NOT NULL
      )
    ''');
  }

  // Inscription d'un utilisateur
  Future<int> inscrireUtilisateur({
    required String nom,
    required String email,
    required String motDePasse,
  }) async {
    final db = await instance.database;

    return await db.insert('utilisateurs', {
      'nom': nom.trim(),
      'email': email.trim().toLowerCase(),
      'motDePasse': motDePasse,
    });
  }

  // Vérification des identifiants avec diagnostic
  Future<Map<String, dynamic>?> verifierUtilisateur({
    required String email,
    required String motDePasse,
  }) async {
    final db = await instance.database;

    final result = await db.query(
      'utilisateurs',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    if (result.isEmpty) {
      print('LOGIN DEBUG: Email introuvable dans SQLite');
      return null;
    }

    final utilisateur = result.first;
    final motDePasseEnregistre =
    utilisateur['motDePasse'] as String;

    if (motDePasseEnregistre != motDePasse) {
      print('LOGIN DEBUG: Email trouvé, mais mot de passe différent');
      return null;
    }

    print('LOGIN DEBUG: Identifiants corrects');
    return utilisateur;
  }

  // Ajouter une tâche
  Future<int> ajouterTache(Tache tache) async {
    final db = await instance.database;
    return await db.insert('taches', tache.toMap());
  }

  // Afficher toutes les tâches
  Future<List<Tache>> afficherTaches() async {
    final db = await instance.database;

    final result = await db.query(
      'taches',
      orderBy: 'id DESC',
    );

    return result.map((map) => Tache.fromMap(map)).toList();
  }

  // Modifier une tâche
  Future<int> modifierTache(Tache tache) async {
    final db = await instance.database;

    return await db.update(
      'taches',
      tache.toMap(),
      where: 'id = ?',
      whereArgs: [tache.id],
    );
  }

  // Supprimer une tâche
  Future<int> supprimerTache(int id) async {
    final db = await instance.database;

    return await db.delete(
      'taches',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Terminer une tâche
  Future<int> terminerTache(int id) async {
    final db = await instance.database;

    return await db.update(
      'taches',
      {'statut': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Filtrer les tâches
  Future<List<Tache>> filtrerTaches({
    int? statut,
    String? priorite,
  }) async {
    final db = await instance.database;

    final conditions = <String>[];
    final arguments = <dynamic>[];

    if (statut != null) {
      conditions.add('statut = ?');
      arguments.add(statut);
    }

    if (priorite != null) {
      conditions.add('priorite = ?');
      arguments.add(priorite);
    }

    final result = await db.query(
      'taches',
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: arguments.isEmpty ? null : arguments,
      orderBy: 'id DESC',
    );

    return result.map((map) => Tache.fromMap(map)).toList();
  }

  // Fermer la base de données
  Future<void> fermerDB() async {
    final db = await instance.database;
    await db.close();
    _database = null;
  }
}
