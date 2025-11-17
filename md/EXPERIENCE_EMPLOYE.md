# 👤 Expérience Employé - Guide Complet

## 📱 Vue d'ensemble

Quand un **employé** se connecte à l'application WorkTimeTrack, voici exactement ce qu'il voit et peut faire.

---

## 🔐 1. ÉCRAN DE CONNEXION

### Ce que l'employé voit :
- **Titre** : "WorkTimeTrack"
- **Champ Email ou Téléphone** : L'employé peut choisir entre email ou téléphone
- **Champ Mot de passe**
- **Bouton "Se connecter"**
- **Lien "Pas encore de compte ? S'inscrire"**

### Actions possibles :
1. ✅ Se connecter avec email/téléphone + mot de passe
2. ✅ S'inscrire (créer un nouveau compte)
3. ✅ Basculer entre email et téléphone

### Après connexion réussie :
- L'employé est redirigé vers **HomeScreen** (écran principal)

---

## 🏠 2. ÉCRAN PRINCIPAL (HomeScreen)

### Structure de l'écran :
L'écran principal contient **3 onglets** accessibles via la barre de navigation en bas :

```
┌─────────────────────────────────┐
│  WorkTimeTrack          [Logout] │ ← AppBar
├─────────────────────────────────┤
│                                 │
│   [Contenu de l'onglet actif]   │
│                                 │
├─────────────────────────────────┤
│ [Accueil] [Pointer] [Historique]│ ← Bottom Navigation
└─────────────────────────────────┘
```

---

## 📊 ONGLET 1 : ACCUEIL (Dashboard)

### Ce que l'employé voit :

#### A. Carte "Aujourd'hui"
- **Date** : Format "Lundi 17 novembre 2024" (en français)
- **Arrivée** :
  - Si pointé : Heure d'arrivée (ex: "09:15")
    - ✅ Icône verte si à l'heure
    - ⚠️ Icône rouge si en retard
  - Si non pointé : "Non pointé" (gris)
- **Départ** :
  - Si pointé : Heure de départ (ex: "17:30")
  - Si non pointé : "Non pointé" (gris)
- **Heures travaillées** :
  - Si arrivée ET départ pointés : "8h15min" (calcul automatique)
  - Sinon : Non affiché
- **Alerte retard** :
  - Si l'employé est en retard : Message rouge "Vous êtes arrivé en retard"

#### B. Carte "Profil"
- **Nom** de l'employé
- **Email ou Téléphone**
- **Badge du rôle** : "EMPLOYEE" (en majuscules)

### Actions possibles :
1. ✅ **Tirer vers le bas** pour rafraîchir les données (pull-to-refresh)
2. ✅ **Voir ses informations** du jour en temps réel
3. ✅ **Voir s'il est en retard** (alerte visuelle)

### Données affichées :
- Pointages du jour (arrivée et départ)
- Calcul automatique des heures travaillées
- Détection automatique du retard

---

## ⏰ ONGLET 2 : POINTER

### Ce que l'employé voit :

#### A. Section "Type de pointage"
- **Boutons segmentés** :
  - 🔵 **Arrivée** (sélectionné par défaut)
  - 🔵 **Départ**

#### B. Section "Sélectionner un site"
- **Liste déroulante** avec tous les sites disponibles de l'entreprise
- Si aucun site : Message "Aucun site disponible"

#### C. Section "Méthode de pointage"
- **Bouton "GPS"** : Pointer avec la géolocalisation
- **Bouton "QR Code"** : Scanner un QR code

### Actions possibles :

#### 1. Pointer avec GPS
1. Sélectionner le type (Arrivée/Départ)
2. Sélectionner un site dans la liste
3. Cliquer sur "GPS"
4. L'app demande la permission de localisation
5. L'app récupère la position GPS
6. Le pointage est enregistré avec les coordonnées GPS
7. Message de confirmation : "Pointage d'arrivée enregistré" (vert)

#### 2. Pointer avec QR Code
1. Sélectionner le type (Arrivée/Départ)
2. Sélectionner un site dans la liste
3. Cliquer sur "QR Code"
4. L'app ouvre la caméra pour scanner
5. L'employé scanne le QR code du site
6. Le pointage est enregistré
7. Message de confirmation : "Pointage d'arrivée enregistré" (vert)
8. Retour automatique à l'écran de pointage

### Validations :
- ❌ Si aucun site sélectionné : Message "Veuillez sélectionner un site"
- ❌ Si permission GPS refusée : Message "Permission de localisation refusée"
- ❌ Si erreur réseau : Message d'erreur en rouge

### Après un pointage réussi :
- Les données du dashboard sont automatiquement rafraîchies
- L'employé peut retourner à l'onglet "Accueil" pour voir le pointage

---

## 📜 ONGLET 3 : HISTORIQUE

### Ce que l'employé voit :

#### Si aucun pointage :
- Message : "Aucun pointage enregistré"

#### Si des pointages existent :
- **Liste groupée par date** (du plus récent au plus ancien)
- Chaque date est dans une **carte extensible** (ExpansionTile)
- Format de date : "Lundi 17 novembre 2024" (en français)

#### Pour chaque pointage dans une date :
- **Icône** :
  - 🟢 Arrivée à l'heure
  - 🔴 Arrivée en retard
  - 🔵 Départ
- **Type** : "Arrivée" ou "Départ"
- **Site** : Nom du site (ex: "Bureau Principal")
- **Heure** : Format "HH:mm" (ex: "09:15")
- **Badge "Retard"** : Si arrivée en retard

### Actions possibles :
1. ✅ **Tirer vers le bas** pour rafraîchir (pull-to-refresh)
2. ✅ **Cliquer sur une date** pour voir les détails
3. ✅ **Voir tous ses pointages** passés

### Organisation :
- Les pointages sont **groupés par jour**
- Chaque jour peut être **déplié/replié**
- Affichage chronologique (du plus récent au plus ancien)

---

## 🔄 FLUX COMPLET D'UTILISATION

### Scénario 1 : Arrivée au travail

1. **Employé ouvre l'app** → Écran de connexion
2. **Se connecte** → Redirigé vers HomeScreen (onglet Accueil)
3. **Clique sur "Pointer"** → Écran de pointage
4. **Sélectionne "Arrivée"** (déjà sélectionné)
5. **Sélectionne le site** (ex: "Bureau Principal")
6. **Choisit la méthode** :
   - **Option A** : Clique "GPS" → Permission → Pointage enregistré
   - **Option B** : Clique "QR Code" → Scan → Pointage enregistré
7. **Message de confirmation** : "Pointage d'arrivée enregistré" (vert)
8. **Retour à l'onglet Accueil** → Voit son heure d'arrivée affichée
9. **Si en retard** → Voit l'alerte rouge "Vous êtes arrivé en retard"

### Scénario 2 : Départ du travail

1. **Employé est sur l'onglet "Pointer"**
2. **Sélectionne "Départ"** (bouton segmenté)
3. **Sélectionne le site** (même site ou différent)
4. **Choisit GPS ou QR Code**
5. **Pointage enregistré** → "Pointage de départ enregistré"
6. **Retour à l'onglet Accueil** → Voit :
   - Heure d'arrivée
   - Heure de départ
   - **Heures travaillées** (calcul automatique)

### Scénario 3 : Consultation de l'historique

1. **Employé clique sur "Historique"**
2. **Voit la liste de tous ses pointages** groupés par date
3. **Clique sur une date** pour voir les détails
4. **Peut tirer vers le bas** pour rafraîchir

---

## 🎨 ÉLÉMENTS VISUELS

### Couleurs utilisées :
- 🟢 **Vert** : Arrivée à l'heure, succès
- 🔴 **Rouge** : Retard, erreur
- 🔵 **Bleu** : Départ, informations
- ⚪ **Gris** : Non pointé, inactif

### Icônes utilisées :
- 📊 `Icons.dashboard` : Accueil
- ⏰ `Icons.access_time` : Pointer
- 📜 `Icons.history` : Historique
- ✅ `Icons.check_circle` : À l'heure
- ⚠️ `Icons.warning` : Retard
- 🚪 `Icons.login` : Arrivée
- 🚶 `Icons.exit_to_app` : Départ
- 📍 `Icons.location_on` : GPS
- 📷 `Icons.qr_code_scanner` : QR Code
- 👤 `Icons.person` : Profil
- 🚪 `Icons.logout` : Déconnexion

---

## 🔒 PERMISSIONS REQUISES

### Android :
- ✅ **INTERNET** : Pour communiquer avec l'API
- ✅ **ACCESS_FINE_LOCATION** : Pour le pointage GPS
- ✅ **ACCESS_COARSE_LOCATION** : Pour le pointage GPS
- ✅ **CAMERA** : Pour scanner les QR codes

### iOS :
- ✅ **NSLocationWhenInUseUsageDescription** : Pour le pointage GPS
- ✅ **NSCameraUsageDescription** : Pour scanner les QR codes

---

## 📡 API BACKEND UTILISÉES

### Connexion :
- `POST /api/login` : Se connecter
- `POST /api/register` : S'inscrire
- `GET /api/me` : Récupérer le profil

### Pointage :
- `POST /api/pointages` : Créer un pointage
- `GET /api/pointages/today` : Voir les pointages du jour
- `GET /api/pointages` : Voir l'historique

### Sites :
- `GET /api/sites` : Liste des sites disponibles

---

## ⚠️ RESTRICTIONS POUR L'EMPLOYÉ

### Ce que l'employé **NE PEUT PAS** faire :
- ❌ Voir les autres employés
- ❌ Gérer les employés (ajouter, modifier, supprimer)
- ❌ Voir le dashboard entreprise (présents/absents/retards)
- ❌ Voir les rapports de l'entreprise
- ❌ Modifier les paramètres de l'entreprise
- ❌ Gérer les sites (créer, modifier, supprimer)
- ❌ Générer des QR codes

### Ce que l'employé **PEUT** faire :
- ✅ Pointer son arrivée/départ
- ✅ Voir son dashboard personnel
- ✅ Voir son historique
- ✅ Se déconnecter

---

## 🎯 RÉSUMÉ DES FONCTIONNALITÉS

| Fonctionnalité | Disponible | Description |
|---------------|------------|-------------|
| **Connexion** | ✅ | Email/téléphone + mot de passe |
| **Inscription** | ✅ | Créer un nouveau compte |
| **Dashboard personnel** | ✅ | Voir ses heures du jour |
| **Pointer arrivée** | ✅ | GPS ou QR Code |
| **Pointer départ** | ✅ | GPS ou QR Code |
| **Voir historique** | ✅ | Tous ses pointages passés |
| **Détection retard** | ✅ | Alerte automatique |
| **Calcul heures** | ✅ | Automatique si arrivée + départ |
| **Déconnexion** | ✅ | Bouton dans l'AppBar |

---

## 💡 AMÉLIORATIONS POSSIBLES (Futures)

### À ajouter :
- 📊 **Graphiques** : Évolution des heures travaillées
- 📅 **Calendrier** : Vue mensuelle des pointages
- 📧 **Notifications** : Rappel de pointer le départ
- 📱 **Widget** : Pointage rapide depuis l'écran d'accueil
- 🌐 **Mode hors ligne** : Enregistrer les pointages sans connexion
- 📸 **Photo** : Prendre une photo lors du pointage (preuve)

---

## 📝 NOTES IMPORTANTES

1. **Tous les pointages sont horodatés** automatiquement par le serveur
2. **Le calcul des heures** se fait automatiquement si arrivée ET départ sont pointés
3. **Le retard est détecté** en comparant l'heure d'arrivée avec l'heure d'arrivée standard de l'entreprise
4. **Les sites** sont définis par l'admin de l'entreprise
5. **L'historique** montre uniquement les pointages de l'employé connecté

---

## ✅ CONCLUSION

L'application mobile pour l'employé est **simple et intuitive** :
- **3 onglets principaux** : Accueil, Pointer, Historique
- **2 méthodes de pointage** : GPS ou QR Code
- **Interface claire** avec codes couleur (vert = OK, rouge = retard)
- **Fonctionnalités essentielles** pour le suivi du temps de travail

L'employé peut facilement :
- ✅ Pointer son arrivée et départ
- ✅ Voir ses heures travaillées
- ✅ Consulter son historique
- ✅ Être alerté en cas de retard

