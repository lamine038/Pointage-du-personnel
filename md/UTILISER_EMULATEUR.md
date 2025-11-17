# 📱 Utiliser l'émulateur Android

## ✅ Configuration effectuée

L'URL de l'API a été changée pour utiliser l'émulateur Android :
- **URL** : `http://10.0.2.2:8000/api`
- **Explication** : `10.0.2.2` est un alias spécial de l'émulateur Android qui pointe vers `127.0.0.1` (localhost) de votre machine.

---

## 🚀 Démarrer l'émulateur

### Option 1 : Via Android Studio

1. Ouvrez **Android Studio**
2. Allez dans **Tools** > **Device Manager**
3. Cliquez sur **▶️ Play** à côté d'un émulateur
4. Attendez que l'émulateur démarre

### Option 2 : Via ligne de commande

```bash
flutter emulators --launch <nom_emulateur>
```

Pour voir la liste des émulateurs disponibles :
```bash
flutter emulators
```

---

## ✅ Vérifier que le serveur Laravel est démarré

Le serveur Laravel doit être démarré sur votre machine :

```bash
cd C:\exo_flutter\WorkTimeTrackBack
php artisan serve --host=127.0.0.1 --port=8000
```

**Note** : Pour l'émulateur, vous pouvez utiliser `127.0.0.1` ou `localhost` au lieu de `0.0.0.0`.

---

## 🧪 Tester l'application

1. **Démarrez l'émulateur** (voir ci-dessus)

2. **Démarrez l'application Flutter** :
   ```bash
   cd C:\exo_flutter\WorkTimeTrack
   flutter run
   ```

3. **L'application devrait se connecter automatiquement** au serveur Laravel

4. **Testez la connexion** avec :
   - Email : `test@test.com`
   - Mot de passe : `test123`

---

## 🔄 Revenir au téléphone physique

Quand vous voudrez tester sur un téléphone physique, changez l'URL dans `api_service.dart` :

```dart
// Pour téléphone physique
static const String baseUrl = 'http://192.168.1.10:8000/api';

// Pour émulateur (actuellement actif)
// static const String baseUrl = 'http://10.0.2.2:8000/api';
```

Et assurez-vous que :
- Le serveur Laravel est démarré avec `--host=0.0.0.0`
- Le téléphone et l'ordinateur sont sur le même WiFi
- Le profil réseau est "Privé"
- Le port 8000 est autorisé dans le firewall

---

## ✅ Avantages de l'émulateur

- ✅ Pas besoin de configurer le firewall
- ✅ Pas besoin d'être sur le même WiFi
- ✅ Plus rapide pour les tests
- ✅ Facile à déboguer

---

## ⚠️ Limitations

- ⚠️ Les fonctionnalités GPS peuvent ne pas fonctionner correctement
- ⚠️ La caméra peut nécessiter une configuration spéciale
- ⚠️ Les performances peuvent être différentes d'un vrai téléphone

---

## 🎯 Prochaines étapes

1. Démarrez l'émulateur
2. Démarrez l'application Flutter
3. Testez la connexion

Si tout fonctionne, vous pouvez continuer le développement avec l'émulateur !

