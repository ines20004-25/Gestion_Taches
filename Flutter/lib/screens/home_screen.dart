
import 'package:flutter/material.dart';

import '../models/tache.dart';
import '../database/database_helper.dart';
import '../widgets/tache_card.dart';
import '../services/auth_service.dart';
import 'add_tache_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Tache> taches = [];

  String filtreStatut = 'Toutes';
  String filtrePriorite = 'Toutes';

  bool chargement = true;
  String? erreur;

  static const Color violet = Color(0xFF6941C6);
  static const Color violetFonce = Color(0xFF251A42);
  static const Color fond = Color(0xFFF7F6FA);
  static const Color gris = Color(0xFF858094);

  @override
  void initState() {
    super.initState();
    chargerTaches();
  }

  // Charger les tâches depuis SQLite
  Future<void> chargerTaches() async {
    if (!mounted) return;

    setState(() {
      chargement = true;
      erreur = null;
    });

    int? statut;
    String? priorite;

    if (filtreStatut == 'En cours') {
      statut = 0;
    } else if (filtreStatut == 'Terminées') {
      statut = 1;
    }

    if (filtrePriorite != 'Toutes') {
      priorite = filtrePriorite;
    }

    try {
      final resultat = await DatabaseHelper.instance.filtrerTaches(
        statut: statut,
        priorite: priorite,
      );

      if (!mounted) return;

      setState(() {
        taches = resultat;
        chargement = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        erreur = e.toString();
        chargement = false;
      });
    }
  }

  // Déconnexion
  Future<void> deconnexion() async {
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text(
          'Voulez-vous vraiment vous déconnecter ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: violet,
              foregroundColor: Colors.white,
            ),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );

    if (confirmation == true && mounted) {
      await AuthService.logout();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
            (route) => false,
      );
    }
  }

  // Ajouter une tâche
  Future<void> ajouterTache() async {
    final resultat = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddTacheScreen(),
      ),
    );

    if (!mounted) return;

    if (resultat == true) {
      await chargerTaches();
    }
  }

  // Modifier une tâche
  Future<void> modifierTache(Tache tache) async {
    final resultat = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddTacheScreen(tache: tache),
      ),
    );

    if (!mounted) return;

    if (resultat == true) {
      await chargerTaches();
    }
  }

  // Supprimer une tâche
  Future<void> supprimerTache(int id) async {
    try {
      await DatabaseHelper.instance.supprimerTache(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tâche supprimée avec succès'),
          backgroundColor: Colors.green,
        ),
      );

      await chargerTaches();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  // Terminer une tâche
  Future<void> terminerTache(int id) async {
    try {
      await DatabaseHelper.instance.terminerTache(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tâche terminée avec succès'),
          backgroundColor: Colors.green,
        ),
      );

      await chargerTaches();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  // Carte statistique
  Widget construireStatistique(
      String titre,
      String valeur,
      IconData icone,
      Color couleur,
      ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFEFEAF5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: couleur.withAlpha(22),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                icone,
                color: couleur,
                size: 20,
              ),
            ),
            const SizedBox(height: 13),
            Text(
              valeur,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w800,
                color: violetFonce,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              titre,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: gris,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Filtre
  Widget construireFiltre(
      String titre,
      String valeur,
      List<String> options,
      ValueChanged<String?> onChanged,
      IconData icone,
      ) {
    return Expanded(
      child: DropdownButtonFormField<String>(
        initialValue: valeur,
        isExpanded: true,
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: violet,
        ),
        decoration: InputDecoration(
          labelText: titre,
          labelStyle: const TextStyle(
            fontSize: 12,
            color: gris,
          ),
          prefixIcon: Icon(
            icone,
            size: 19,
            color: violet,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 13,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xFFE9E4F1),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xFFE9E4F1),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: violet,
              width: 1.5,
            ),
          ),
        ),
        items: options.map((option) {
          return DropdownMenuItem<String>(
            value: option,
            child: Text(
              option,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  // Header professionnel
  Widget construireHeader(
      int terminees,
      double progression,
      ) {
    final maintenant = DateTime.now();

    final mois = [
      'Janvier',
      'Février',
      'Mars',
      'Avril',
      'Mai',
      'Juin',
      'Juillet',
      'Août',
      'Septembre',
      'Octobre',
      'Novembre',
      'Décembre',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF8060D4),
            Color(0xFF5534A2),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: violet.withAlpha(40),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -35,
            top: -40,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withAlpha(15),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.dashboard_rounded,
                      color: Colors.white,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'PERSONAL WORKSPACE',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      letterSpacing: 1.3,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 23),
              const Text(
                'Bonjour ! 👋',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Organisez votre journée.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                '${maintenant.day} ${mois[maintenant.month - 1]} ${maintenant.year}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 25),
              Row(
                children: [
                  const Text(
                    'Progression globale',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${(progression * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: progression,
                  minHeight: 9,
                  backgroundColor: Colors.white30,
                  valueColor:
                  const AlwaysStoppedAnimation<Color>(
                    Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '$terminees tâches terminées sur ${taches.length}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Titre de section
  Widget construireSectionTitre(
      String titre,
      String sousTitre,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titre,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: violetFonce,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          sousTitre,
          style: const TextStyle(
            fontSize: 12,
            color: gris,
          ),
        ),
      ],
    );
  }

  // États : erreur ou liste vide
  Widget construireEtat(
      IconData icone,
      String titre,
      String message,
      bool bouton,
      ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: violet.withAlpha(15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icone,
              color: violet,
              size: 42,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            titre,
            style: const TextStyle(
              color: violetFonce,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: gris,
              fontSize: 13,
            ),
          ),
          if (bouton) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: chargerTaches,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final terminees = taches.where((t) => t.statut == 1).length;
    final enCours = taches.where((t) => t.statut == 0).length;

    final progression = taches.isEmpty
        ? 0.0
        : terminees / taches.length;

    return Scaffold(
      backgroundColor: fond,
      appBar: AppBar(
        backgroundColor: fond,
        elevation: 0,
        titleSpacing: 20,
        title: const Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: violet,
              size: 27,
            ),
            SizedBox(width: 9),
            Text(
              'My Tasks',
              style: TextStyle(
                color: violetFonce,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: deconnexion,
            tooltip: 'Déconnexion',
            icon: const Icon(
              Icons.logout_rounded,
              color: Colors.redAccent,
            ),
          ),
          IconButton(
            onPressed: chargement ? null : chargerTaches,
            tooltip: 'Actualiser',
            icon: const Icon(
              Icons.refresh_rounded,
              color: violetFonce,
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: ajouterTache,
        backgroundColor: violet,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Nouvelle tâche',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: violet,
          onRefresh: chargerTaches,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                  child: construireHeader(
                    terminees,
                    progression,
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 27, 18, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      construireSectionTitre(
                        'Vue d’ensemble',
                        'Suivez votre activité en un coup d’œil',
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          construireStatistique(
                            'Total affiché',
                            '${taches.length}',
                            Icons.layers_outlined,
                            violet,
                          ),
                          const SizedBox(width: 10),
                          construireStatistique(
                            'Terminées',
                            '$terminees',
                            Icons.check_circle_outline,
                            const Color(0xFF299D68),
                          ),
                          const SizedBox(width: 10),
                          construireStatistique(
                            'En cours',
                            '$enCours',
                            Icons.timelapse_rounded,
                            const Color(0xFFE69A29),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 28, 18, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      construireSectionTitre(
                        'Mes tâches',
                        'Gérez et suivez vos activités',
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          construireFiltre(
                            'Statut',
                            filtreStatut,
                            [
                              'Toutes',
                              'En cours',
                              'Terminées',
                            ],
                                (value) {
                              if (value != null) {
                                setState(() {
                                  filtreStatut = value;
                                });
                                chargerTaches();
                              }
                            },
                            Icons.filter_list_rounded,
                          ),
                          const SizedBox(width: 10),
                          construireFiltre(
                            'Priorité',
                            filtrePriorite,
                            [
                              'Toutes',
                              'Haute',
                              'Moyenne',
                              'Basse',
                            ],
                                (value) {
                              if (value != null) {
                                setState(() {
                                  filtrePriorite = value;
                                });
                                chargerTaches();
                              }
                            },
                            Icons.flag_outlined,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              if (chargement)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: violet,
                    ),
                  ),
                )
              else if (erreur != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: construireEtat(
                    Icons.storage_rounded,
                    'Erreur SQLite',
                    erreur!,
                    true,
                  ),
                )
              else if (taches.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: construireEtat(
                      Icons.inbox_outlined,
                      'Aucune tâche trouvée',
                      'Ajoutez une tâche pour commencer.',
                      false,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(18, 17, 18, 110),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          final tache = taches[index];

                          return TacheCard(
                            tache: tache,
                            onEdit: () => modifierTache(tache),
                            onDelete: () => supprimerTache(tache.id!),
                            onComplete: () => terminerTache(tache.id!),
                          );
                        },
                        childCount: taches.length,
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
