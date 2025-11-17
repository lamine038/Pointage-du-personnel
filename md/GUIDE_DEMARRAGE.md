# Guide de Démarrage - WorkTimeTrack Flutter

## 📱 Configuration Initiale

### 1. Installer les dépendances
```bash
cd WorkTimeTrack
flutter pub get
```

### 2. Configurer l'URL de l'API

Ouvrez `lib/services/api_service.dart` et modifiez l'URL selon votre environnement :

```dart
// Pour l'émulateur Android
static const String baseUrl = 'http://10.0.2.2:8000/api';

// Pour un appareil physique (remplacez par votre IP locale)
// static const String baseUrl = 'http://192.168.1.XXX:8000/api';

// Pour trouver votre IP : ipconfig (Windows) ou ifconfig (Linux/Mac)
```

### 3. Démarrer le backend Laravel

Dans un terminal séparé :
```bash
cd WorkTimeTrackBack
php artisan serve --host=0.0.0.0 --port=8000
```

### 4. Lancer l'application Flutter

```bash
# Vérifier les appareils disponibles
flutter devices

# Lancer sur un appareil spécifique
flutter run

# Ou lancer sur un émulateur Android
flutter run -d emulator-5554
```

## 🔧 Configuration Android

Les permissions sont déjà configurées dans `android/app/src/main/AndroidManifest.xml` :
- ✅ Internet
- ✅ Localisation GPS
- ✅ Caméra (QR Code)

## 🍎 Configuration iOS

Les permissions sont déjà configurées dans `ios/Runner/Info.plist` :
- ✅ Localisation
- ✅ Caméra

## 🧪 Tester l'Application

### 1. Créer un utilisateur de test

Via l'API ou directement en base de données :
```sql
INSERT INTO users (name, email, password, role, created_at, updated_at) 
VALUES ('Test User', 'test@example.com', '$2y$12$...', 'employee', NOW(), NOW());
```

### 2. Créer une entreprise

```sql
INSERT INTO entreprises (name, heure_arrivee, tolerance_retard, created_at, updated_at)
VALUES ('Mon Entreprise', '09:00:00', 15, NOW(), NOW());
```

### 3. Créer un site

Via l'API après connexion en tant qu'admin/manager :
```bash
POST /api/sites
{
  "nom": "Bureau Principal",
  "adresse": "123 Rue Example",
  "latitude": 48.8566,
  "longitude": 2.3522,
  "radius": 50
}
```

## 📋 Fonctionnalités Disponibles

### Pour les Employés
- ✅ Connexion avec email ou téléphone
- ✅ Pointage GPS (vérification de distance)
- ✅ Pointage QR Code
- ✅ Voir les heures du jour
- ✅ Historique des pointages
- ✅ Détection automatique des retards

### Pour les Admins/Managers
- ✅ Gestion des employés
- ✅ Gestion des sites
- ✅ Dashboard avec statistiques
- ✅ Rapports journaliers

## 🐛 Dépannage

### Erreur de connexion API
- Vérifiez que le serveur Laravel est démarré
- Vérifiez l'URL dans `api_service.dart`
- Vérifiez que le firewall n'bloque pas le port 8000

### Erreur de localisation GPS
- Vérifiez les permissions dans les paramètres de l'appareil
- Activez la localisation dans les paramètres système

### Erreur de caméra QR Code
- Vérifiez les permissions caméra
- Testez avec un autre scanner QR

### Erreur "Network error"
- Vérifiez votre connexion Internet
- Vérifiez que l'URL de l'API est correcte
- Pour Android, utilisez `10.0.2.2` au lieu de `localhost`

## 📱 Commandes Utiles

```bash
# Nettoyer le projet
flutter clean
flutter pub get

# Vérifier les erreurs
flutter analyze

# Construire l'APK
flutter build apk

# Construire pour iOS
flutter build ios
```

## 🔐 Sécurité

- Les tokens d'authentification sont stockés localement avec `shared_preferences`
- Les requêtes API utilisent HTTPS en production (configurez votre serveur)
- Les mots de passe sont hashés côté serveur

## 📚 Structure du Projet

```
lib/
├── main.dart              # Point d'entrée
├── models/                # Modèles de données
│   ├── user.dart
│   ├── site.dart
│   └── pointage.dart
├── services/              # Services API
│   └── api_service.dart
├── providers/             # State management
│   ├── auth_provider.dart
│   └── pointage_provider.dart
└── screens/               # Écrans
    ├── login_screen.dart
    ├── home_screen.dart
    ├── pointage_screen.dart
    └── historique_screen.dart
```

