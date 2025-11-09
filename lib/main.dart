import 'package:flutter/material.dart';
import 'dart:math'; // Importer si besoin de fonctions mathématiques avancées

void main() {
  runApp(const MonApplication());
}

// --- Modèle de Données ---
class Etudiant {
  final String nom;
  final double moyenne;

  const Etudiant({required this.nom, required this.moyenne});
}

// --- Widget Principal de l'Application ---
class MonApplication extends StatelessWidget {
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion des Étudiants',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const PageAccueil(),
        '/details': (context) => const DetailPage(),
      },
    );
  }
}

// --- Page d'Accueil : Liste et Calcul ---
class PageAccueil extends StatelessWidget {
  const PageAccueil({super.key});

  final List<Etudiant> etudiants = const [
    Etudiant(nom: 'Alice', moyenne: 17.25),
    Etudiant(nom: 'Bob', moyenne: 16.5),
    Etudiant(nom: 'Charlie', moyenne: 11.75),
    Etudiant(nom: 'David', moyenne: 12.75),
    Etudiant(nom: 'Eve', moyenne: 13.5),
  ];

  @override
  Widget build(BuildContext context) {
    // ⚠️ Correction : Utiliser Column et ListView.builder correctement dans le body
    return Scaffold(
      appBar: AppBar(
        title: const Text('Liste des Étudiants 🎓'),
        centerTitle: true,
      ),
      body: Column(
        // Utilisez Column pour organiser les widgets verticalement
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
            child: Text(
              'Liste des étudiants et de leurs moyennes :',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          // La liste doit être enveloppée dans Expanded pour prendre l'espace restant
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: etudiants.length,
              itemBuilder: (context, index) {
                final etudiant = etudiants[index];
                return EtudiantTile(
                  etudiant: etudiant,
                ); // Widget extrait pour la lisibilité
              },
            ),
          ),
          // Bouton et padding en bas
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.calculate),
              label: const Text(
                'Calculer la moyenne de la classe',
                style: TextStyle(fontSize: 16),
              ),
              onPressed: () {
                final average = calculateMoyenne(etudiants);
                moyenneAlertDialog(context, average);
              },
            ),
          ),
        ],
      ),
    );
  }

  // 🐛 Correction de la Logique et du Typage de la fonction de calcul
  double calculateMoyenne(List<Etudiant> etudiants) {
    if (etudiants.isEmpty) {
      return 0.0;
    }
    double total = 0.0; // Doit être initialisé ici
    for (var etudiant in etudiants) {
      // ⚠️ Correction : Ajouter la moyenne au total. Le type est déjà double.
      // Votre code initial réinitialisait 'total' à 0 à chaque itération et tentait un cast erroné.
      total += etudiant.moyenne;
    }
    return total / etudiants.length;
  }

  void moyenneAlertDialog(BuildContext context, double average) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Moyenne de la Classe 📊'),
          // Formatage de la moyenne à deux décimales pour un meilleur affichage
          content: Text(
            'La moyenne de la classe est : **${average.toStringAsFixed(2)}**',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}

// --- Widget Extrait pour un Élément de la Liste ---
class EtudiantTile extends StatelessWidget {
  final Etudiant etudiant;

  const EtudiantTile({super.key, required this.etudiant});

  @override
  Widget build(BuildContext context) {
    // Déterminer la couleur ou l'icône selon la moyenne (petit bonus)
    final Color gradeColor = etudiant.moyenne >= 14
        ? Colors.green.shade100
        : etudiant.moyenne >= 12
        ? Colors.orange.shade100
        : Colors.red.shade100;

    final IconData gradeIcon = etudiant.moyenne >= 12
        ? Icons.check_circle
        : Icons.warning;

    return Card(
      elevation: 2, // Ajout d'une ombre légère
      margin: const EdgeInsets.only(bottom: 10.0),
      color: gradeColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
      child: ListTile(
        leading: Icon(
          gradeIcon,
          color: gradeColor == Colors.green.shade100
              ? Colors.green
              : Colors.red,
        ),
        title: Text(
          etudiant.nom,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Moyenne : ${etudiant.moyenne.toStringAsFixed(2)}',
        ), // Affichage formaté
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          // Navigation vers la page de détails
          Navigator.pushNamed(context, '/details', arguments: etudiant);
        },
      ),
    );
  }
}

// --- Page de Détails ---
class DetailPage extends StatelessWidget {
  const DetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    // ⚠️ Amélioration de la Sécurité : Vérification du type (cast sécurisé)
    final Etudiant? etudiant =
        ModalRoute.of(context)?.settings.arguments as Etudiant?;

    if (etudiant == null) {
      // Gestion d'erreur si les arguments sont manquants ou de mauvais type
      return Scaffold(
        appBar: AppBar(title: const Text('Erreur')),
        body: const Center(child: Text("Étudiant non trouvé.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Détails de ${etudiant.nom}'),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Nom : ${etudiant.nom}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                // Affichage formaté
                'Moyenne : ${etudiant.moyenne.toStringAsFixed(2)} / 20',
                style: const TextStyle(fontSize: 20, color: Colors.blueGrey),
              ),
              const SizedBox(height: 50),
              // Option : Bouton de retour personnalisé
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Retour à la liste'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
