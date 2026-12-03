# 📱 TaskFlow Mobile — Application Flutter (Architecture Hybride REST & SOAP)

Application mobile développée avec **Flutter / Dart** permettant la gestion complète des tâches (*To-Do / Task Management*), l'authentification des utilisateurs ainsi que l'interopérabilité avec un **Web Service SOAP** et des **API REST**.

---

## 🎯 Objectifs du projet

* Concevoir une interface mobile moderne, fluide et multiplateforme avec **Flutter**.
* Mettre en œuvre une **architecture hybride** combinant deux styles d'intégration backend :
  * **REST / JSON** pour l'authentification et les opérations CRUD sur les tâches.
  * **SOAP / XML** pour l'appel et le test d'opérations exposées par un service Web SOAP (Java / GlassFish).
* Structurer le projet selon une séparation claire des responsabilités (*Models*, *Services*, *Screens*, *Widgets*).

---

## 🏗️ Architecture & Structure du projet

```text
taskflow_mobile/
├── lib/
│   ├── main.dart                     # Point d'entrée de l'application et configuration des routes
│   ├── models/
│   │   └── task.dart                 # Modèle de données d'une tâche (sérialisation / désérialisation JSON)
│   ├── services/
│   │   ├── auth_service.dart         # Service REST : inscription (register) et connexion (login)
│   │   ├── task_service.dart         # Service REST : récupération, ajout, modification et suppression des tâches
│   │   └── soap_service.dart         # Service SOAP : construction d'enveloppes XML, requêtes HTTP POST et parsing de réponse
│   ├── screens/
│   │   ├── login_screen.dart         # Écran de connexion utilisateur
│   │   ├── register_screen.dart      # Écran de création de compte
│   │   ├── home_screen.dart          # Tableau de bord principal affichant la liste des tâches
│   │   ├── add_task_screen.dart      # Formulaire d'ajout d'une nouvelle tâche
│   │   ├── edit_task_screen.dart     # Formulaire de modification d'une tâche existante
│   │   ├── task_details_screen.dart  # Écran de consultation détaillée d'une tâche
│   │   └── soap_test_screen.dart     # Interface dédiée au test et à la validation des appels SOAP
│   └── widgets/
│       └── task_card.dart            # Composant UI réutilisable pour l'affichage d'une carte de tâche
├── pubspec.yaml                      # Dépendances et configuration du projet Flutter
└── README.md                         # Documentation du projet

---

## Intégration & Relation avec le Web Service SOAP
Construction de l'enveloppe SOAP (lib/services/soap_service.dart) :

Préparation du corps de la requête au format XML (Envelope, Header, Body).

Envoi de requêtes HTTP POST avec les en-têtes appropriés (Content-Type: text/xml; charset=utf-8, SOAPAction).

Traitement de la réponse XML :

Réception de la réponse XML retournée par le serveur SOAP (GlassFish / Java) et extraction des données utiles pour l'affichage mobile.

Écran de test dédié (lib/screens/soap_test_screen.dart) :

Interface permettant d'appeler directement les méthodes du service SOAP depuis l'application et d'afficher le résultat.

---

 ## Étapes de réalisation du projet
Initialisation du projet Flutter : création de l'arborescence (models, services, screens, widgets) et configuration du package http dans pubspec.yaml.

Modélisation des données : implémentation de la classe Task (task.dart) avec conversion JSON (fromJson / toJson).

Développement de la couche Authentification (auth_service.dart) : appels POST vers /register et /login avec gestion du timeout et des erreurs.

Développement du CRUD des tâches (task_service.dart) : connexion aux endpoints REST pour lister, créer, modifier et supprimer les tâches.

Intégration du service SOAP (soap_service.dart & soap_test_screen.dart) : appels XML SOAP et interface de test.

Conception des interfaces utilisateur (UI) : écrans d'authentification, d'accueil, de gestion des tâches et composant TaskCard.

Tests & Versioning Git / GitHub : tests sur Chrome et Android, puis publication du code sur GitHub.

---

## Installation et exécution
Prérequis
Flutter SDK installé et configuré (flutter doctor).

Serveurs backend actifs : API REST locale (ex. XAMPP / Apache) et serveur GlassFish hébergeant le Web Service SOAP.


## Lancer l'application
git clone https://github.com/hmadjalila256-stack/taskflow_mobile.git
cd taskflow_mobile
flutter pub get
flutter run

---

## Technologies utilisées
Frontend Mobile : Flutter, Dart

Réseau : Package http (REST / JSON et SOAP / XML)

Backend : Web Service SOAP (Java / GlassFish), API REST

Outils : Android Studio, Git, GitHub


