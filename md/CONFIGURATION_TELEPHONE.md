# Configuration pour téléphone physique

## ✅ Modifications effectuées

L'URL de l'API a été mise à jour pour utiliser votre IP locale : `192.168.1.10`

## 📱 Étapes pour utiliser votre téléphone

### 1. Démarrer le serveur Laravel

**IMPORTANT** : Le serveur doit être démarré avec `--host=0.0.0.0` pour être accessible depuis votre téléphone :

```bash
cd C:\exo_flutter\WorkTimeTrackBack
php artisan serve --host=0.0.0.0 --port=8000
```

### 2. Vérifier que votre téléphone est sur le même réseau WiFi

- Votre ordinateur et votre téléphone doivent être connectés au **même réseau WiFi**
- Vérifiez que le WiFi est activé sur les deux appareils

### 3. Vérifier le firewall Windows

Le port 8000 doit être autorisé dans le firewall Windows :

1. Ouvrez le **Pare-feu Windows Defender**
2. Cliquez sur **Paramètres avancés**
3. Créez une règle entrante pour le port 8000 (TCP)

Ou temporairement, désactivez le firewall pour tester.

### 4. Tester la connexion

Sur votre téléphone, ouvrez un navigateur et allez à :
```
http://192.168.1.10:8000/api/login
```

Vous devriez voir une réponse JSON (même si c'est une erreur, cela confirme que la connexion fonctionne).

### 5. Lancer l'application Flutter

```bash
cd C:\exo_flutter\WorkTimeTrack
flutter run
```

Sélectionnez votre téléphone dans la liste des appareils.

## 🔧 Si ça ne fonctionne pas

### Vérifier votre IP

Si votre IP change, trouvez-la avec :
```bash
ipconfig | findstr /i "IPv4"
```

Puis modifiez `lib/services/api_service.dart` ligne 15 avec la nouvelle IP.

### Alternative : Utiliser ngrok (si vous êtes sur des réseaux différents)

Si votre téléphone et votre ordinateur ne sont pas sur le même réseau, vous pouvez utiliser ngrok :

```bash
ngrok http 8000
```

Puis utilisez l'URL fournie par ngrok dans `api_service.dart`.

## 📝 Notes

- L'IP `192.168.1.10` est votre IP locale actuelle
- Si vous changez de réseau WiFi, votre IP peut changer
- Pour l'émulateur, utilisez `10.0.2.2:8000`
- Pour un téléphone physique, utilisez votre IP locale (ex: `192.168.1.10:8000`)

