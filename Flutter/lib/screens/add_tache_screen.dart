
import 'package:flutter/material.dart';

import '../models/tache.dart';
import '../database/database_helper.dart';

class AddTacheScreen extends StatefulWidget {
  final Tache? tache;

  const AddTacheScreen({super.key, this.tache});

  @override
  State<AddTacheScreen> createState() => _AddTacheScreenState();
}

class _AddTacheScreenState extends State<AddTacheScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController titreController;
  late TextEditingController descriptionController;

  String priorite = 'Moyenne';
  DateTime? dateEcheance;
  bool enregistrement = false;

  bool get modeModification => widget.tache != null;

  static const Color violet = Color(0xFF7651C9);
  static const Color violetClair = Color(0xFFF4F0FC);

  @override
  void initState() {
    super.initState();

    titreController = TextEditingController(
      text: widget.tache?.titre ?? '',
    );

    descriptionController = TextEditingController(
      text: widget.tache?.description ?? '',
    );

    priorite = widget.tache?.priorite ?? 'Moyenne';

    if (widget.tache != null) {
      dateEcheance = DateTime.tryParse(
        widget.tache!.dateEcheance,
      );
    }
  }

  @override
  void dispose() {
    titreController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> choisirDate() async {
    final maintenant = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: dateEcheance ?? maintenant,
      firstDate: DateTime(
        maintenant.year,
        maintenant.month,
        maintenant.day,
      ),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: violet,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF29213D),
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      setState(() {
        dateEcheance = date;
      });
    }
  }

  // Enregistrer la tâche dans SQLite locale
  Future<void> enregistrerTache() async {
    if (!_formKey.currentState!.validate()) return;

    if (dateEcheance == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez choisir une date d échéance'),
        ),
      );
      return;
    }

    final tache = Tache(
      id: widget.tache?.id,
      titre: titreController.text.trim(),
      description: descriptionController.text.trim(),
      priorite: priorite,
      dateEcheance:
      '${dateEcheance!.year.toString().padLeft(4, '0')}-'
          '${dateEcheance!.month.toString().padLeft(2, '0')}-'
          '${dateEcheance!.day.toString().padLeft(2, '0')}',
      statut: widget.tache?.statut ?? 0,
    );

    setState(() {
      enregistrement = true;
    });

    try {
      if (modeModification) {
        await DatabaseHelper.instance.modifierTache(tache);
      } else {
        await DatabaseHelper.instance.ajouterTache(tache);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            modeModification
                ? 'Tâche modifiée avec succès'
                : 'Tâche ajoutée avec succès',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          enregistrement = false;
        });
      }
    }
  }

  InputDecoration decorationChamp({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: violet),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5DDF4)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5DDF4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: violet,
          width: 1.8,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 1.5,
        ),
      ),
    );
  }

  Widget titreSection(String titre, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: violet, size: 21),
        const SizedBox(width: 9),
        Text(
          titre,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF29213D),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF29213D),
        elevation: 0,
        title: Text(
          modeModification ? 'Modifier une tâche' : 'Nouvelle tâche',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF7651C9),
                      Color(0xFF9A79DD),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(35),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        modeModification
                            ? Icons.edit_note_rounded
                            : Icons.add_task_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            modeModification
                                ? 'Modifier votre tâche'
                                : 'Organisez votre journée',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Remplissez les informations ci-dessous',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              titreSection(
                'Informations générales',
                Icons.description_outlined,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: titreController,
                enabled: !enregistrement,
                textCapitalization: TextCapitalization.sentences,
                decoration: decorationChamp(
                  label: 'Titre de la tâche',
                  hint: 'Exemple : Réviser Flutter',
                  icon: Icons.task_alt,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez saisir le titre';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: descriptionController,
                enabled: !enregistrement,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: decorationChamp(
                  label: 'Description',
                  hint: 'Décrire la tâche...',
                  icon: Icons.notes,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez saisir une description';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 25),

              titreSection(
                'Priorité de la tâche',
                Icons.flag_outlined,
              ),

              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                initialValue: priorite,
                decoration: decorationChamp(
                  label: 'Priorité',
                  hint: 'Choisir une priorité',
                  icon: Icons.flag,
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Haute',
                    child: Text('Haute'),
                  ),
                  DropdownMenuItem(
                    value: 'Moyenne',
                    child: Text('Moyenne'),
                  ),
                  DropdownMenuItem(
                    value: 'Basse',
                    child: Text('Basse'),
                  ),
                ],
                onChanged: enregistrement
                    ? null
                    : (value) {
                  if (value != null) {
                    setState(() {
                      priorite = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 25),

              titreSection(
                'Date d échéance',
                Icons.calendar_month_outlined,
              ),

              const SizedBox(height: 15),

              InkWell(
                onTap: enregistrement ? null : choisirDate,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFE5DDF4),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: violetClair,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.calendar_today,
                          color: violet,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dateEcheance == null
                                  ? 'Choisir une date'
                                  : 'Date sélectionnée',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              dateEcheance == null
                                  ? 'Aucune date sélectionnée'
                                  : '${dateEcheance!.day.toString().padLeft(2, '0')}/'
                                  '${dateEcheance!.month.toString().padLeft(2, '0')}/'
                                  '${dateEcheance!.year}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Color(0xFF29213D),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 17,
                        color: violet,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: enregistrement ? null : enregistrerTache,
                  icon: enregistrement
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : Icon(
                    modeModification
                        ? Icons.save_outlined
                        : Icons.add_task,
                  ),
                  label: Text(
                    enregistrement
                        ? 'Enregistrement...'
                        : modeModification
                        ? 'Enregistrer les modifications'
                        : 'Ajouter la tâche',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: violet,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                    Colors.deepPurple.shade200,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
