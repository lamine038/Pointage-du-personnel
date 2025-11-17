# 🧪 Test de connexion API

## Vérifications à faire

### 1. Vérifier que le serveur Laravel est démarré

```bash
cd C:\exo_flutter\WorkTimeTrackBack
php artisan serve --host=0.0.0.0 --port=8000
```

### 2. Vérifier l'URL de l'API

Dans `lib/services/api_service.dart`, ligne 15 :
```dart
static const String baseUrl = 'http://192.168.1.10:8000/api';
```

**Important** : Remplacez `192.168.1.10` par l'IP de votre machine.

Pour trouver votre IP :
- Windows : Ouvrez PowerShell et tapez `ipconfig`
- Cherchez "Adresse IPv4" sous votre connexion WiFi/Ethernet

### 3. Tester l'API depuis un navigateur

Ouvrez dans votre navigateur :
```
http://192.168.1.10:8000/api/login
```

Vous devriez voir une erreur JSON (normal, pas de données POST).

### 4. Vérifier les logs Flutter

J'ai ajouté des logs de débogage dans `api_service.dart`. Quand vous essayez de vous connecter, vous devriez voir dans la console Flutter :

```
🔐 [API] Tentative de connexion...
🔐 [API] URL: http://192.168.1.10:8000/api/login
🔐 [API] Email: test@test.com
📡 [API] Réponse reçue: Status 200
✅ [API] Connexion réussie
```

Si vous ne voyez **AUCUN** log, cela signifie que le code n'est pas exécuté.

### 5. Vérifier que l'application utilise bien l'API

Ouvrez `lib/providers/auth_provider.dart` - ligne 37 :
```dart
final response = await _apiService.login(email, phone, password);
```

Cette ligne doit être appelée lors de la connexion.

---

## 🔍 Diagnostic

### Si vous ne voyez AUCUN log dans la console Flutter :

1. **L'application n'appelle pas l'API**
   - Vérifiez que vous cliquez bien sur le bouton "Se connecter"
   - Vérifiez que le formulaire est valide
   - Vérifiez les logs Flutter (Run > Show Log)

2. **L'application utilise peut-être des données mockées**
   - Cherchez dans le code s'il y a des données de test
   - Vérifiez qu'il n'y a pas de `if (kDebugMode)` qui bypass l'API

### Si vous voyez les logs mais une erreur :

1. **Timeout** → Le serveur n'est pas accessible
2. **SocketException** → Problème de réseau
3. **Status 500** → Erreur serveur (vérifiez `storage/logs/laravel.log`)
4. **Status 422** → Erreur de validation (email/téléphone invalide)

---

## 🛠️ Test rapide

1. Démarrez le serveur Laravel :
   ```bash
   cd C:\exo_flutter\WorkTimeTrackBack
   php artisan serve --host=0.0.0.0 --port=8000
   ```

2. Testez avec curl (depuis PowerShell) :
   ```powershell
   $body = @{
       email = "test@test.com"
       password = "test123"
   } | ConvertTo-Json
   
   Invoke-RestMethod -Uri "http://192.168.1.10:8000/api/login" -Method Post -Body $body -ContentType "application/json"
   ```

3. Si curl fonctionne mais pas l'app Flutter :
   - Problème d'URL dans Flutter
   - Problème de réseau (téléphone et ordinateur sur le même WiFi)

---

## 📱 Test depuis l'application

1. Ouvrez l'application Flutter
2. Essayez de vous connecter avec :
   - Email : `test@test.com`
   - Mot de passe : `test123`
3. Regardez la console Flutter pour les logs `[API]`

Si vous ne voyez **AUCUN** log `[API]`, l'application n'appelle pas l'API.

