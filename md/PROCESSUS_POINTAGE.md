# 🔄 Processus de Pointage - GPS et QR Code

## 📍 POINTAGE GPS

### 🎯 Comment ça fonctionne ?

Le pointage GPS utilise la géolocalisation de votre téléphone pour vérifier que vous êtes bien sur le site.

---

### 📱 **Étape par étape (Côté Application Flutter)**

#### 1. **L'employé clique sur "GPS"**
   - ✅ Vérifie qu'un site est sélectionné
   - ✅ Si aucun site → Message d'avertissement orange

#### 2. **Vérification du service de localisation**
   - ✅ Vérifie si le GPS est activé sur le téléphone
   - ❌ Si désactivé → Message : "Le service de localisation est désactivé"

#### 3. **Demande de permission**
   - ✅ Demande la permission de localisation
   - ❌ Si refusée → Message : "Permission de localisation refusée"
   - ⚠️ Si refusée définitivement → Message avec instructions

#### 4. **Récupération de la position**
   - 📍 Affiche un dialog : "Récupération de votre position..."
   - 📍 Utilise `Geolocator.getCurrentPosition()` avec précision élevée
   - ⏱️ Timeout de 10 secondes maximum

#### 5. **Envoi au serveur**
   - 📤 Ferme le dialog de position
   - 📤 Affiche un dialog : "Enregistrement du pointage..."
   - 📤 Envoie à l'API : `POST /api/pointages` avec :
     ```json
     {
       "site_id": 1,
       "type": "arrivee",
       "latitude": 48.8566,
       "longitude": 2.3522
     }
     ```

#### 6. **Réponse du serveur**
   - ✅ **Succès** → Message vert : "Pointage d'arrivée enregistré avec succès !"
   - ❌ **Erreur** → Message rouge avec le détail de l'erreur

---

### 🖥️ **Étape par étape (Côté Backend Laravel)**

#### 1. **Réception de la requête**
   - ✅ Vérifie l'authentification (token Sanctum)
   - ✅ Récupère l'utilisateur connecté

#### 2. **Validation des données**
   - ✅ Vérifie que `site_id` existe
   - ✅ Vérifie que `type` est "arrivee" ou "depart"
   - ✅ Vérifie que `latitude` et `longitude` sont des nombres

#### 3. **Récupération du site**
   - ✅ Charge le site depuis la base de données
   - ✅ Vérifie que le site appartient à l'entreprise de l'utilisateur

#### 4. **Validation GPS (Distance)**
   - 📐 Calcule la distance entre :
     - Votre position GPS (latitude, longitude)
     - Position du site (site.latitude, site.longitude)
   - 📐 Utilise la formule de Haversine (calcul de distance sur une sphère)
   - ✅ **Si distance ≤ radius** → Pointage autorisé
   - ❌ **Si distance > radius** → Erreur : "Vous êtes trop loin du site. Distance: X mètres"

#### 5. **Vérification double pointage**
   - ✅ Vérifie si l'utilisateur a déjà pointé ce type aujourd'hui
   - ❌ Si déjà pointé → Erreur : "Vous avez déjà pointé l'arrivée aujourd'hui"

#### 6. **Calcul du retard (pour arrivée uniquement)**
   - ⏰ Compare l'heure actuelle avec `heure_arrivee` de l'entreprise
   - ⏰ Si l'heure actuelle > heure_arrivee + tolérance → `is_late = true`
   - ⏰ Sinon → `is_late = false`

#### 7. **Création du pointage**
   - ✅ Enregistre dans la table `pointages` :
     - `user_id` : ID de l'utilisateur
     - `site_id` : ID du site
     - `type` : "arrivee" ou "depart"
     - `latitude` : Votre latitude
     - `longitude` : Votre longitude
     - `heure` : Heure actuelle (automatique)
     - `is_late` : true/false

#### 8. **Réponse**
   - ✅ Retourne le pointage créé avec le site associé

---

### 📊 **Exemple concret GPS**

**Scénario** : Employé pointe son arrivée au "Bureau Principal"

1. **Employé** : Clique "GPS" → Permission accordée
2. **Téléphone** : Position GPS = `48.8566, 2.3522`
3. **App** : Envoie au serveur avec ces coordonnées
4. **Serveur** : 
   - Site "Bureau Principal" = `48.8566, 2.3522` (rayon: 50m)
   - Distance calculée = `0 mètres` (vous êtes exactement au site)
   - ✅ Distance ≤ 50m → Pointage accepté
5. **Serveur** : Crée le pointage avec `is_late = false` (arrivé à l'heure)
6. **App** : Affiche "Pointage d'arrivée enregistré avec succès !"

**Si vous êtes à 60 mètres du site** :
- ❌ Distance = 60m > 50m (radius)
- ❌ Erreur : "Vous êtes trop loin du site. Distance: 60m"

---

## 📷 POINTAGE QR CODE

### 🎯 Comment ça fonctionne ?

Le pointage QR Code utilise un code unique par site. L'employé scanne le QR code affiché sur le site.

---

### 📱 **Étape par étape (Côté Application Flutter)**

#### 1. **L'employé clique sur "QR Code"**
   - ✅ Vérifie qu'un site est sélectionné
   - ✅ Si aucun site → Message d'avertissement

#### 2. **Demande de permission caméra**
   - ✅ Demande la permission de la caméra
   - ❌ Si refusée → Message : "Permission de la caméra refusée"

#### 3. **Ouverture du scanner**
   - 📷 Initialise `MobileScannerController`
   - 📷 Affiche l'écran de scan avec la caméra
   - 📷 Overlay avec instructions : "Scannez le QR Code du site"

#### 4. **Détection du QR Code**
   - 📷 La caméra détecte automatiquement le QR code
   - 📷 Appelle `_onQRCodeDetect()` avec le code scanné
   - 📷 Ferme immédiatement le scanner

#### 5. **Envoi au serveur**
   - 📤 Affiche un dialog : "Enregistrement du pointage..."
   - 📤 Envoie à l'API : `POST /api/pointages` avec :
     ```json
     {
       "site_id": 1,
       "type": "arrivee",
       "qr_code": "abc123xyz..."
     }
     ```

#### 6. **Réponse du serveur**
   - ✅ **Succès** → Message vert : "Pointage d'arrivée enregistré avec succès !"
   - ❌ **Erreur** → Message rouge avec le détail

---

### 🖥️ **Étape par étape (Côté Backend Laravel)**

#### 1. **Réception de la requête**
   - ✅ Vérifie l'authentification
   - ✅ Récupère l'utilisateur connecté

#### 2. **Validation des données**
   - ✅ Vérifie que `site_id` existe
   - ✅ Vérifie que `type` est "arrivee" ou "depart"
   - ✅ Vérifie que `qr_code` est fourni

#### 3. **Récupération du site**
   - ✅ Charge le site depuis la base de données
   - ✅ Vérifie que le site appartient à l'entreprise de l'utilisateur

#### 4. **Validation QR Code**
   - 🔍 Compare le QR code scanné avec `site.qr_code_path`
   - ✅ **Si identique** → Pointage autorisé
   - ❌ **Si différent** → Erreur : "QR Code invalide"

#### 5. **Vérification double pointage**
   - ✅ Vérifie si l'utilisateur a déjà pointé ce type aujourd'hui
   - ❌ Si déjà pointé → Erreur

#### 6. **Calcul du retard**
   - ⏰ Même logique que GPS (compare avec heure_arrivee)

#### 7. **Création du pointage**
   - ✅ Enregistre dans la table `pointages` :
     - `user_id`, `site_id`, `type`, `heure`, `is_late`
     - `latitude` et `longitude` = NULL (pas de GPS)

#### 8. **Réponse**
   - ✅ Retourne le pointage créé

---

### 📊 **Exemple concret QR Code**

**Scénario** : Employé scanne le QR code du "Bureau Principal"

1. **Employé** : Clique "QR Code" → Permission caméra accordée
2. **App** : Ouvre le scanner de caméra
3. **Employé** : Pointe la caméra vers le QR code affiché sur le site
4. **App** : Détecte le code → `"bureau_principal_001"`
5. **App** : Ferme le scanner et envoie au serveur
6. **Serveur** :
   - Site "Bureau Principal" → `qr_code_path = "bureau_principal_001"`
   - Code scanné = `"bureau_principal_001"`
   - ✅ Codes identiques → Pointage accepté
7. **Serveur** : Crée le pointage
8. **App** : Affiche "Pointage d'arrivée enregistré avec succès !"

**Si le QR code est incorrect** :
- ❌ Code scanné = `"autre_code"`
- ❌ Code du site = `"bureau_principal_001"`
- ❌ Erreur : "QR Code invalide"

---

## 🔄 COMPARAISON GPS vs QR CODE

| Aspect | GPS | QR Code |
|--------|-----|---------|
| **Précision** | ~10-50 mètres | Exact (code unique) |
| **Validation** | Distance ≤ radius | Code doit correspondre |
| **Permission** | Localisation | Caméra |
| **Utilisation** | Équipes mobiles, chantiers | Bureaux fixes |
| **Avantage** | Pas besoin de QR code physique | Plus sécurisé (code unique) |
| **Inconvénient** | Moins précis, dépend du GPS | Nécessite un QR code imprimé |

---

## 🛡️ SÉCURITÉ

### GPS
- ✅ Vérifie que vous êtes dans le rayon (évite le pointage à distance)
- ⚠️ Peut être contourné si quelqu'un est proche du site
- 💡 Idéal pour les chantiers où les employés se déplacent

### QR Code
- ✅ Plus sécurisé : code unique par site
- ✅ Impossible de pointer sans le QR code physique
- ✅ Le QR code peut être changé régulièrement
- 💡 Idéal pour les bureaux fixes

---

## 📋 RÉSUMÉ DU FLUX COMPLET

### GPS
```
Employé → Clique GPS → Permission → Position GPS → 
Distance calculée → Validation → Pointage créé → Succès
```

### QR Code
```
Employé → Clique QR → Permission caméra → Scan QR → 
Code validé → Validation → Pointage créé → Succès
```

---

## ⚠️ CAS D'ERREUR

### GPS
- ❌ Trop loin du site (> radius)
- ❌ GPS désactivé
- ❌ Permission refusée
- ❌ Déjà pointé aujourd'hui

### QR Code
- ❌ QR Code invalide (ne correspond pas au site)
- ❌ Caméra non disponible
- ❌ Permission refusée
- ❌ Déjà pointé aujourd'hui

---

## 💡 RECOMMANDATIONS

1. **Bureaux fixes** → Utiliser QR Code (plus sécurisé)
2. **Chantiers/Équipes mobiles** → Utiliser GPS (plus pratique)
3. **Les deux** → Permettre les deux méthodes pour plus de flexibilité

---

## 🔧 CONFIGURATION

### Pour un site GPS
- Définir `latitude` et `longitude` du site
- Définir `radius` (ex: 50m pour un bureau, 100m pour un chantier)

### Pour un site QR Code
- Générer un `qr_code_path` unique
- Imprimer le QR code et l'afficher sur le site
- Le code doit correspondre exactement à `qr_code_path` dans la base

### Pour un site mixte (GPS + QR)
- Configurer les deux
- L'employé choisit la méthode qu'il préfère

