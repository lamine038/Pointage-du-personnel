# 🔧 Solution - Erreur "No route to host"

## ✅ Diagnostic

D'après les logs, l'application **utilise bien l'API** ! Le problème est une erreur de connexion réseau :

```
❌ [API] SocketException capturée: No route to host
❌ [API] OS Error: OS Error: No route to host, errno = 113
```

Cela signifie que le téléphone ne peut pas se connecter au serveur à `http://192.168.1.10:8000`.

---

## 🔍 Causes possibles

1. **L'IP `192.168.1.10` n'est pas la bonne** (la plus probable)
2. Le serveur Laravel n'est pas démarré
3. Le serveur Laravel n'est pas démarré avec `--host=0.0.0.0`
4. Le firewall bloque le port 8000
5. Le téléphone et l'ordinateur ne sont pas sur le même réseau WiFi

---

## 🛠️ Solutions

### Solution 1 : Trouver la bonne IP de votre machine

**Windows PowerShell** :
```powershell
ipconfig
```

Cherchez "Adresse IPv4" sous votre connexion WiFi.

**Exemple** :
```
Carte réseau sans fil Wi-Fi :
   Adresse IPv4. . . . . . . . . . . . . . . . . . . .: 192.168.1.15
```

### Solution 2 : Mettre à jour l'URL dans Flutter

1. Ouvrez `lib/services/api_service.dart`
2. Ligne 15, remplacez `192.168.1.10` par votre IP :
   ```dart
   static const String baseUrl = 'http://192.168.1.15:8000/api'; // Votre IP
   ```
3. **Hot restart** l'application (pas juste hot reload)

### Solution 3 : Vérifier que le serveur Laravel est démarré

```bash
cd C:\exo_flutter\WorkTimeTrackBack
php artisan serve --host=0.0.0.0 --port=8000
```

**Important** : Utilisez `--host=0.0.0.0` (pas `127.0.0.1` ou `localhost`)

### Solution 4 : Tester depuis le navigateur

Ouvrez dans votre navigateur (sur votre ordinateur) :
```
http://192.168.1.15:8000/api/login
```

Vous devriez voir une erreur JSON (normal, pas de données POST). Si vous voyez une erreur de connexion, le serveur n'est pas accessible.

### Solution 5 : Vérifier le firewall

Le firewall Windows peut bloquer le port 8000. Vérifiez dans :
- Paramètres > Réseau et Internet > Pare-feu Windows
- Autoriser une application via le pare-feu

---

## 📱 Test rapide

1. **Trouvez votre IP** : `ipconfig` dans PowerShell
2. **Mettez à jour** `api_service.dart` avec votre IP
3. **Démarrez le serveur** : `php artisan serve --host=0.0.0.0 --port=8000`
4. **Testez la connexion** depuis l'app

---

## ✅ Vérification

Après avoir corrigé l'IP, vous devriez voir dans les logs :

```
🔐 [API] Tentative de connexion...
🔐 [API] URL: http://VOTRE_IP:8000/api/login
📡 [API] Réponse reçue: Status 200
✅ [API] Connexion réussie
```

Au lieu de :
```
❌ [API] SocketException capturée: No route to host
```

---

## 💡 Note importante

L'IP peut changer si :
- Vous vous reconnectez au WiFi
- Vous changez de réseau
- Votre routeur redémarre

Si l'IP change, vous devrez mettre à jour `api_service.dart` à nouveau.

