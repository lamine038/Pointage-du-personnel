# 👔 Rôles et responsabilités - Admin et Manager

## 📋 Vue d'ensemble

L'application **WorkTimeTrack** a 3 profils avec des permissions différentes :

1. **👤 EMPLOYÉ** - Pointe son arrivée/départ et consulte son historique
2. **👔 MANAGER** - Gère les employés et consulte les rapports
3. **👑 ADMIN** - Contrôle total sur l'entreprise

---

## 👔 MANAGER - Ce qu'il peut faire

### ✅ Tout ce qu'un employé peut faire
- Pointer son arrivée/départ (QR Code ou GPS)
- Voir son dashboard personnel
- Voir son historique de pointages

### ✅ Gestion des employés
Le manager peut **gérer tous les employés** de son entreprise :

1. **Voir la liste des employés**
   - Nom, email, téléphone
   - Statut (présent/absent)
   - Historique de pointages

2. **Ajouter un nouvel employé**
   - Créer un compte pour un nouvel employé
   - Définir son nom, email, téléphone, mot de passe
   - L'employé est automatiquement lié à l'entreprise du manager

3. **Modifier un employé**
   - Changer le nom, email, téléphone
   - Réinitialiser le mot de passe

4. **Supprimer un employé**
   - Retirer un employé de l'entreprise

### ✅ Dashboard de gestion
Le manager peut voir **en temps réel** :

1. **Employés présents**
   - Liste des employés qui ont pointé l'arrivée mais pas encore le départ
   - Heure d'arrivée de chacun

2. **Employés absents**
   - Liste des employés qui n'ont pas pointé aujourd'hui
   - Permet de savoir qui n'est pas venu travailler

3. **Retards**
   - Liste des employés en retard aujourd'hui
   - Heure d'arrivée et nombre de minutes de retard

4. **Statistiques du jour**
   - Nombre total d'employés
   - Nombre de présents
   - Nombre d'absents
   - Nombre de retards

### ✅ Rapports journaliers
Le manager peut consulter :
- **Rapport détaillé d'un jour** :
  - Pour chaque employé : heure d'arrivée, heure de départ
  - Heures travaillées par employé
  - Liste des retards
  - Export possible (à venir)

### ❌ Ce que le manager NE peut PAS faire
- ❌ Modifier les paramètres de l'entreprise (nom, adresse, horaires)
- ❌ Gérer les sites (créer/modifier/supprimer)
- ❌ Générer des QR codes

---

## 👑 ADMIN - Ce qu'il peut faire

### ✅ Tout ce qu'un manager peut faire
- Toutes les fonctionnalités manager
- Gestion des employés
- Dashboard et rapports

### ✅ Gestion de l'entreprise
L'admin peut **modifier les paramètres** de son entreprise :

1. **Informations de base**
   - Nom de l'entreprise
   - Adresse de l'entreprise

2. **Horaires et retards**
   - **Heure d'arrivée standard** (ex: 09:00)
     - Utilisée pour calculer les retards automatiquement
   - **Tolérance de retard** (en minutes, ex: 15 minutes)
     - Si un employé arrive après 09:15, il est considéré en retard

### ✅ Gestion des sites
L'admin peut **créer et gérer les sites** où les employés pointent :

1. **Créer un nouveau site**
   - Nom du site (ex: "Bureau Principal", "Chantier Lyon")
   - Adresse du site
   - **Coordonnées GPS** (latitude, longitude)
   - **Rayon autorisé** (ex: 50m, 100m, 200m)
     - Distance maximale pour pointer par GPS
   - **Génération automatique du QR code** unique pour ce site

2. **Modifier un site existant**
   - Changer le nom, l'adresse
   - Modifier les coordonnées GPS
   - Ajuster le rayon autorisé
   - Régénérer le QR code si nécessaire

3. **Supprimer un site**
   - Retirer un site (bureau fermé, chantier terminé, etc.)

4. **Voir tous les sites**
   - Liste de tous les sites de l'entreprise
   - QR code de chaque site (pour impression)

---

## 📊 Comparaison des rôles

| Fonctionnalité | Employé | Manager | Admin |
|----------------|----------|---------|-------|
| **Pointer arrivée/départ** | ✅ | ✅ | ✅ |
| **Voir son dashboard** | ✅ | ✅ | ✅ |
| **Voir son historique** | ✅ | ✅ | ✅ |
| **Voir les employés** | ❌ | ✅ | ✅ |
| **Ajouter un employé** | ❌ | ✅ | ✅ |
| **Modifier un employé** | ❌ | ✅ | ✅ |
| **Supprimer un employé** | ❌ | ✅ | ✅ |
| **Dashboard entreprise** | ❌ | ✅ | ✅ |
| **Rapports journaliers** | ❌ | ✅ | ✅ |
| **Modifier paramètres entreprise** | ❌ | ❌ | ✅ |
| **Gérer les sites** | ❌ | ❌ | ✅ |
| **Générer QR codes** | ❌ | ❌ | ✅ |

---

## 🎯 Exemples concrets d'utilisation

### Scénario 1 : Manager consulte la présence du jour

**8h30** - Le manager ouvre l'application
- **Dashboard** → Voit :
  - ✅ **15 présents** : Liste des employés qui ont pointé
  - ❌ **3 absents** : Liste des employés qui n'ont pas pointé
  - ⚠️ **2 retards** : Liste des employés en retard avec l'heure

**Action** : Le manager peut contacter les absents pour savoir pourquoi ils ne sont pas venus.

---

### Scénario 2 : Manager ajoute un nouvel employé

**9h00** - Le manager veut embaucher un nouvel employé
- **Gestion** → **Ajouter employé**
- Remplit le formulaire :
  - Nom : "Jean Dupont"
  - Email : "jean.dupont@entreprise.com"
  - Téléphone : "0612345678"
  - Mot de passe : "motdepasse123"
- ✅ **Employé créé** → Jean peut maintenant se connecter et pointer

---

### Scénario 3 : Admin crée un nouveau site

**10h00** - L'entreprise ouvre un nouveau bureau
- **Paramètres** → **Gérer les sites** → **Créer un site**
- Remplit le formulaire :
  - Nom : "Bureau Lyon"
  - Adresse : "123 Rue de Lyon, 69001 Lyon"
  - Latitude : 45.7640
  - Longitude : 4.8357
  - Rayon : 50 mètres
- ✅ **Site créé** → QR code généré automatiquement
- **Action** : L'admin imprime le QR code et l'affiche dans le nouveau bureau

---

### Scénario 4 : Admin modifie les horaires

**11h00** - L'entreprise change l'heure d'arrivée de 9h à 8h30
- **Paramètres** → **Paramètres entreprise**
- Modifie :
  - Heure d'arrivée : 08:30
  - Tolérance retard : 15 minutes
- ✅ **Paramètres mis à jour**
- **Résultat** : Désormais, les employés qui arrivent après 8h45 sont considérés en retard

---

## 🔐 Sécurité et permissions

### Backend (Laravel)
- ✅ Chaque route API vérifie le rôle de l'utilisateur
- ✅ Les managers/admins ne voient que les données de leur entreprise
- ✅ Un employé ne peut pas accéder aux routes manager/admin (erreur 403)

### Frontend (Flutter)
- ⚠️ **Actuellement** : Tous les profils voient la même interface
- 🚧 **À développer** : Interface différente selon le rôle
  - Employé → Dashboard personnel uniquement
  - Manager → Dashboard personnel + Onglet "Gestion"
  - Admin → Dashboard personnel + Onglet "Gestion" + Onglet "Paramètres"

---

## 📱 Interface actuelle vs idéale

### ✅ Actuellement implémenté (Backend)
- ✅ Routes API pour manager/admin
- ✅ Vérification des permissions
- ✅ Dashboard avec statistiques
- ✅ Gestion des employés
- ✅ Gestion des sites (admin)
- ✅ Modification entreprise (admin)

### 🚧 À développer (Frontend Flutter)
- 🚧 Interface différente selon le rôle
- 🚧 Écran "Gestion" pour manager/admin
- 🚧 Écran "Paramètres" pour admin
- 🚧 Liste des employés
- 🚧 Dashboard entreprise avec statistiques
- 🚧 Rapports journaliers

---

## 💡 Résumé simple

### 👔 MANAGER
**"Je gère mon équipe"**
- Je vois qui est présent/absent/en retard
- J'ajoute/modifie/supprime des employés
- Je consulte les rapports
- Je ne peux pas modifier les paramètres de l'entreprise

### 👑 ADMIN
**"Je contrôle tout"**
- Je fais tout ce qu'un manager peut faire
- Je modifie les paramètres de l'entreprise (horaires, adresse)
- Je crée/gère les sites où les employés pointent
- Je génère les QR codes pour chaque site

---

## 🚀 Prochaines étapes

Pour que les managers et admins puissent utiliser toutes ces fonctionnalités dans l'application mobile, il faut :

1. **Détecter le rôle** de l'utilisateur connecté
2. **Afficher des onglets différents** selon le rôle
3. **Créer les écrans** :
   - `GestionScreen` pour manager/admin
   - `ParametresScreen` pour admin uniquement
4. **Implémenter les appels API** dans Flutter

Souhaitez-vous que je développe ces interfaces pour les managers et admins ?

