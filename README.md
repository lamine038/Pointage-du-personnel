# WorkTimeTrack - Application de Pointage

Application mobile Flutter pour le suivi du temps de travail avec pointage QR Code et GPS.

## Fonctionnalités

- ✅ Authentification par email ou téléphone
- ✅ Pointage par QR Code
- ✅ Pointage par GPS (géolocalisation)
- ✅ Suivi des heures travaillées
- ✅ Détection automatique des retards
- ✅ Historique des pointages
- ✅ Dashboard employé

## Configuration

### Backend Laravel

1. Installer les dépendances :
```bash
cd WorkTimeTrackBack
composer install
```

2. Configurer la base de données dans `.env` :
```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=worktimetrack
DB_USERNAME=root
DB_PASSWORD=
```

3. Exécuter les migrations :
```bash
php artisan migrate
```

4. Installer Laravel Sanctum (si nécessaire) :
```bash
php artisan vendor:publish --provider="Laravel\Sanctum\SanctumServiceProvider"
php artisan migrate
```

5. Démarrer le serveur :
```bash
php artisan serve
```

### Application Flutter

1. Installer les dépendances :
```bash
cd WorkTimeTrack
flutter pub get
```

2. Configurer l'URL de l'API dans `lib/services/api_service.dart` :
```dart
// Pour l'émulateur Android
static const String baseUrl = 'http://10.0.2.2:8000/api';

// Pour un appareil physique (remplacez par votre IP locale)
// static const String baseUrl = 'http://192.168.1.XXX:8000/api';
```

**Important** : 
- Pour l'émulateur Android : utilisez `http://10.0.2.2:8000/api`
- Pour un appareil physique : utilisez l'IP de votre machine (ex: `http://192.168.1.100:8000/api`)
- Pour trouver votre IP : `ipconfig` (Windows) ou `ifconfig` (Linux/Mac)

3. Les permissions Android et iOS sont déjà configurées :
   - ✅ Permissions Internet
   - ✅ Permissions GPS (localisation)
   - ✅ Permission Caméra (QR Code)
   - ✅ Configuration iOS dans `Info.plist`

4. Lancer l'application :
```bash
flutter run
```

## Structure du Projet

```
WorkTimeTrack/
├── lib/
│   ├── models/          # Modèles de données
│   ├── services/        # Services API
│   ├── providers/        # State management (Provider)
│   ├── screens/          # Écrans de l'application
│   └── main.dart         # Point d'entrée
└── pubspec.yaml          # Dépendances Flutter

WorkTimeTrackBack/
├── app/
│   ├── Http/Controllers/Api/  # Contrôleurs API
│   └── Models/                # Modèles Eloquent
├── database/migrations/       # Migrations
└── routes/api.php             # Routes API
```

## API Endpoints

### Authentification
- `POST /api/login` - Connexion
- `POST /api/logout` - Déconnexion
- `GET /api/me` - Profil utilisateur

### Pointages
- `POST /api/pointages` - Créer un pointage
- `GET /api/pointages` - Liste des pointages
- `GET /api/pointages/today` - Pointages du jour

### Sites
- `GET /api/sites` - Liste des sites
- `POST /api/sites` - Créer un site (admin/manager)

## Notes

- Pour le développement mobile, utilisez l'IP de votre machine au lieu de `localhost`
- Assurez-vous que le backend accepte les requêtes CORS depuis l'application mobile
- Les permissions de localisation et caméra sont nécessaires pour le pointage GPS et QR Code
