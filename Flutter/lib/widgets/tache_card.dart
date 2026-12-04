
import 'package:flutter/material.dart';
import '../models/tache.dart';

class TacheCard extends StatelessWidget {
  final Tache tache;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onComplete;

  const TacheCard({
    super.key,
    required this.tache,
    required this.onEdit,
    required this.onDelete,
    required this.onComplete,
  });

  Color couleurPriorite() {
    switch (tache.priorite) {
      case 'Haute':
        return Colors.red;
      case 'Moyenne':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final terminee = tache.statut == 1;
    final couleur = couleurPriorite();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: terminee
              ? Colors.green.withAlpha(50)
              : const Color(0xFFEAE5F5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withAlpha(12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre et actions
            Row(
              children: [
                Container(
                  width: 4,
                  height: 42,
                  decoration: BoxDecoration(
                    color: terminee
                        ? Colors.green
                        : const Color(0xFF7651C9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    tache.titre,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: terminee
                          ? Colors.grey
                          : const Color(0xFF29213D),
                      decoration: terminee
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                ),

                IconButton(
                  tooltip: 'Modifier',
                  onPressed: onEdit,
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: Color(0xFF7651C9),
                  ),
                ),

                IconButton(
                  tooltip: 'Supprimer',
                  onPressed: () async {
                    final confirmer = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        title: const Text(
                          'Supprimer la tâche ?',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        content: const Text(
                          'Voulez-vous vraiment supprimer cette tâche ?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(context, false),
                            child: const Text('Annuler'),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () =>
                                Navigator.pop(context, true),
                            child: const Text('Supprimer'),
                          ),
                        ],
                      ),
                    );

                    if (confirmer == true) {
                      onDelete();
                    }
                  },
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Description
            if (tache.description.isNotEmpty) ...[
              Text(
                tache.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Priorité et date
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: couleur.withAlpha(25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.flag_rounded,
                        size: 15,
                        color: couleur,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        tache.priorite,
                        style: TextStyle(
                          color: couleur,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_month_outlined,
                      size: 16,
                      color: Color(0xFF8A8299),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      tache.dateEcheance,
                      style: const TextStyle(
                        color: Color(0xFF777080),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(height: 1),
            ),

            // Statut et bouton terminer
            Row(
              children: [
                Icon(
                  terminee
                      ? Icons.check_circle
                      : Icons.pending_actions,
                  color: terminee ? Colors.green : Colors.orange,
                  size: 20,
                ),
                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    terminee ? 'Terminée' : 'En cours',
                    style: TextStyle(
                      color: terminee ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),

                if (!terminee)
                  ElevatedButton.icon(
                    onPressed: onComplete,
                    icon: const Icon(
                      Icons.check,
                      size: 17,
                    ),
                    label: const Text('Terminer'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7651C9),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
