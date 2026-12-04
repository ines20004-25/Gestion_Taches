
import 'package:flutter_test/flutter_test.dart';
import 'package:gestion_taches/models/tache.dart';

void main() {
  group('Test du modèle Tache', () {

    test('Créer une tâche correctement', () {
      final tache = Tache(
        id: 1,
        titre: 'Réviser SOA',
        description: 'Préparer le TP SOAP',
        priorite: 'Haute',
        dateEcheance: '2026-11-28',
        statut: 0,
      );

      expect(tache.id, 1);
      expect(tache.titre, 'Réviser SOA');
      expect(tache.priorite, 'Haute');
      expect(tache.statut, 0);
    });

    test('Convertir une tâche en Map', () {
      final tache = Tache(
        id: 1,
        titre: 'Réviser Flutter',
        description: 'Préparer le projet',
        priorite: 'Moyenne',
        dateEcheance: '2026-11-28',
        statut: 0,
      );

      final map = tache.toMap();

      expect(map['titre'], 'Réviser Flutter');
      expect(map['priorite'], 'Moyenne');
      expect(map['statut'], 0);
    });

    test('Convertir un Map en tâche', () {
      final map = {
        'id': 2,
        'titre': 'Faire le TP',
        'description': 'Développement Flutter',
        'priorite': 'Haute',
        'dateEcheance': '2026-11-29',
        'statut': 1,
      };

      final tache = Tache.fromMap(map);

      expect(tache.id, 2);
      expect(tache.titre, 'Faire le TP');
      expect(tache.statut, 1);
    });

  });
}
