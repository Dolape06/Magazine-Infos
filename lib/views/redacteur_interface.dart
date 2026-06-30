import 'package:flutter/material.dart';
import '../modele/redacteur.dart';
import '../services/database_manager.dart';

class RedacteurInterface extends StatefulWidget {
  const RedacteurInterface({super.key});

  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  // Controllers for the main input fields
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  // The list of writers displayed on screen
  List<Redacteur> _redacteurs = [];

  // Database manager instance
  final DatabaseManager _dbManager = DatabaseManager();

  // Called once when the widget is created — loads existing data
  @override
  void initState() {
    super.initState();
    _chargerRedacteurs();
  }

  // Dispose controllers to free memory
  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // Load all writers from the database and update the UI
  Future<void> _chargerRedacteurs() async {
    final liste = await _dbManager.getAllRedacteurs();
    setState(() {
      _redacteurs = liste;
    });
  }

  // Add a writer to the database
  Future<void> _ajouterRedacteur() async {
    final nom = _nomController.text.trim();
    final prenom = _prenomController.text.trim();
    final email = _emailController.text.trim();

    // Basic validation: all fields must be filled
    if (nom.isEmpty || prenom.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs.')),
      );
      return;
    }

    final nouveau = Redacteur.sansId(nom: nom, prenom: prenom, email: email);
    await _dbManager.insertRedacteur(nouveau);

    // Clear fields after successful insertion
    _nomController.clear();
    _prenomController.clear();
    _emailController.clear();

    // Reload the list
    await _chargerRedacteurs();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Rédacteur ajouté avec succès.')),
    );
  }

  // Show an edit dialog pre-filled with the writer's current data
  Future<void> _modifierRedacteur(Redacteur redacteur) async {
    final nomCtrl = TextEditingController(text: redacteur.nom);
    final prenomCtrl = TextEditingController(text: redacteur.prenom);
    final emailCtrl = TextEditingController(text: redacteur.email);

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Modifier Rédacteur'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nomCtrl,
                decoration: const InputDecoration(labelText: 'Nouveau Nom'),
              ),
              TextField(
                controller: prenomCtrl,
                decoration:
                    const InputDecoration(labelText: 'Nouveau Prénom'),
              ),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: 'Nouvel Email'),
                keyboardType: TextInputType.emailAddress,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                final nom = nomCtrl.text.trim();
                final prenom = prenomCtrl.text.trim();
                final email = emailCtrl.text.trim();

                // Do nothing if any field is empty
                if (nom.isEmpty || prenom.isEmpty || email.isEmpty) return;

                final modifie = Redacteur(
                  id: redacteur.id,
                  nom: nom,
                  prenom: prenom,
                  email: email,
                );

                await _dbManager.updateRedacteur(modifie);
                Navigator.of(context).pop();
                await _chargerRedacteurs();

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Rédacteur modifié avec succès.')),
                );
              },
              child: const Text(
                'Enregistrer',
                style: TextStyle(color: Color(0xFFB71C6E)),
              ),
            ),
          ],
        );
      },
    );
  }

  // Show a confirmation dialog before deleting a writer
  Future<void> _supprimerRedacteur(Redacteur redacteur) async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirmer la suppression'),
          content: Text(
            'Voulez-vous vraiment supprimer ${redacteur.nom} ${redacteur.prenom} ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                await _dbManager.deleteRedacteur(redacteur.id!);
                Navigator.of(context).pop();
                await _chargerRedacteurs();

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Rédacteur supprimé avec succès.')),
                );
              },
              child: const Text(
                'Supprimer',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFB71C6E),
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () {},
        ),
        title: const Text(
          'Gestion des rédacteurs',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Input fields
            TextField(
              controller: _nomController,
              decoration: const InputDecoration(labelText: 'Nom'),
            ),
            TextField(
              controller: _prenomController,
              decoration: const InputDecoration(labelText: 'Prénom'),
            ),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),

            // Add button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _ajouterRedacteur,
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text(
                  'Ajouter un Rédacteur',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB71C6E),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Writers list
            Expanded(
              child: _redacteurs.isEmpty
                  ? const Center(
                      child: Text(
                        'Aucun rédacteur enregistré.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _redacteurs.length,
                      itemBuilder: (context, index) {
                        final r = _redacteurs[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            title: Text(
                              '${r.nom} ${r.prenom}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500),
                            ),
                            subtitle: Text(r.email),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Delete icon
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.grey),
                                  onPressed: () => _supprimerRedacteur(r),
                                ),
                                // Edit icon
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.grey),
                                  onPressed: () => _modifierRedacteur(r),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}


