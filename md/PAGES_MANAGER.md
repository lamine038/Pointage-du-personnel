# 📱 Pages que les Managers doivent voir

## 📋 Vue d'ensemble

Les managers doivent avoir accès à **toutes les pages des employés** + **des pages supplémentaires** pour gérer leur équipe.

---

## ✅ Pages communes (Manager = Employé)

Les managers voient **les mêmes pages que les employés** car ils sont aussi des employés :

### 1. **Page de Connexion** (`LoginScreen`)
- ✅ Se connecter avec email/téléphone + mot de passe
- ✅ Lien vers l'inscription

### 2. **Page d'Inscription** (`RegisterScreen`)
- ✅ Créer un compte (si nécessaire)

### 3. **Page d'Accueil / Dashboard Personnel** (`HomeScreen`)
- ✅ **Onglet "Dashboard"** :
  - Heure d'arrivée du jour
  - Heure de départ du jour
  - Heures travaillées
  - Statut de retard
  - Informations personnelles

- ✅ **Onglet "Pointer"** :
  - Sélectionner le type (Arrivée/Départ)
  - Sélectionner un site
  - Pointer par QR Code ou GPS

- ✅ **Onglet "Historique"** :
  - Liste de tous ses pointages passés
  - Groupés par date
  - Détails : heure, site, type, retard

---

## 🆕 Pages supplémentaires pour Manager

Les managers ont besoin de **pages supplémentaires** pour gérer leur équipe :

### 4. **Page "Gestion"** (`GestionScreen`) - NOUVELLE

Cette page est **exclusive aux managers et admins**.

#### Structure proposée :

##### **Onglet "Dashboard Entreprise"**
Affiche les statistiques en temps réel :

- **Statistiques du jour** :
  - 📊 Nombre total d'employés
  - ✅ Nombre de présents
  - ❌ Nombre d'absents
  - ⚠️ Nombre de retards

- **Liste des présents** :
  - Nom de l'employé
  - Heure d'arrivée
  - Site où il a pointé
  - Statut (en cours)

- **Liste des absents** :
  - Nom de l'employé
  - Email/Téléphone (pour contact)
  - Dernier pointage (date)

- **Liste des retards** :
  - Nom de l'employé
  - Heure d'arrivée réelle
  - Minutes de retard
  - Site

##### **Onglet "Employés"**
Gestion complète des employés :

- **Liste des employés** :
  - Nom, email, téléphone
  - Statut (présent/absent aujourd'hui)
  - Bouton "Voir détails"

- **Bouton "Ajouter employé"** :
  - Formulaire :
    - Nom (requis)
    - Email (optionnel)
    - Téléphone (optionnel)
    - Mot de passe (requis)
  - Création du compte

- **Actions sur chaque employé** :
  - ✏️ Modifier (nom, email, téléphone, mot de passe)
  - 🗑️ Supprimer (avec confirmation)
  - 📊 Voir historique de pointages

##### **Onglet "Rapports"**
Consultation des rapports :

- **Sélecteur de date** :
  - Date du jour (par défaut)
  - Calendrier pour choisir une date

- **Rapport du jour sélectionné** :
  - Tableau avec colonnes :
    - Nom employé
    - Heure arrivée
    - Heure départ
    - Heures travaillées
    - Retard (Oui/Non)
    - Site
  - Tri possible par nom, heure, retard

- **Bouton "Exporter"** (futur) :
  - Export Excel
  - Export PDF

---

## 📱 Structure de navigation proposée

### Pour un Manager connecté :

```
┌─────────────────────────────────────┐
│         HomeScreen                   │
│  (Dashboard Personnel)              │
│                                     │
│  [Dashboard] [Pointer] [Historique] │
│                                     │
│  + Nouvel onglet :                  │
│  [Gestion] ← Pour manager/admin     │
└─────────────────────────────────────┘
              │
              ▼
┌─────────────────────────────────────┐
│         GestionScreen                │
│  (Dashboard Entreprise)              │
│                                     │
│  [Dashboard Entreprise]              │
│  [Employés]                          │
│  [Rapports]                          │
└─────────────────────────────────────┘
```

---

## 🎨 Détails de chaque page

### Page "Gestion" - Onglet "Dashboard Entreprise"

#### En-tête
```
📊 Dashboard Entreprise
Aujourd'hui - 17 novembre 2025
```

#### Cartes de statistiques
```
┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐
│ Total    │  │ Présents │  │ Absents  │  │ Retards  │
│   20     │  │   17     │  │    3     │  │    2     │
└──────────┘  └──────────┘  └──────────┘  └──────────┘
```

#### Section "Présents"
```
✅ Employés présents (17)

┌─────────────────────────────────────┐
│ 👤 Marie Dupont                      │
│ 📍 Arrivée : 08h30                   │
│ 🏢 Site : Bureau Principal            │
│ ⏱️ En cours                           │
└─────────────────────────────────────┘

┌─────────────────────────────────────┐
│ 👤 Paul Martin                       │
│ 📍 Arrivée : 09h00                   │
│ 🏢 Site : Chantier Lyon              │
│ ⏱️ En cours                           │
└─────────────────────────────────────┘
...
```

#### Section "Absents"
```
❌ Employés absents (3)

┌─────────────────────────────────────┐
│ 👤 Jean Bernard                      │
│ 📧 jean.bernard@entreprise.com       │
│ 📱 0612345678                         │
│ 📅 Dernier pointage : 16 nov 2025    │
└─────────────────────────────────────┘
...
```

#### Section "Retards"
```
⚠️ Retards aujourd'hui (2)

┌─────────────────────────────────────┐
│ 👤 Sophie Martin                     │
│ 📍 Arrivée : 09h25                   │
│ ⏱️ Retard : 25 minutes                │
│ 🏢 Site : Bureau Principal            │
└─────────────────────────────────────┘
...
```

---

### Page "Gestion" - Onglet "Employés"

#### En-tête avec bouton
```
👥 Employés (20)                    [+ Ajouter]
```

#### Liste des employés
```
┌─────────────────────────────────────┐
│ 👤 Marie Dupont                      │
│ 📧 marie.dupont@entreprise.com       │
│ 📱 0612345678                         │
│ ✅ Présent aujourd'hui               │
│                                      │
│ [✏️ Modifier] [🗑️ Supprimer]         │
└─────────────────────────────────────┘

┌─────────────────────────────────────┐
│ 👤 Paul Martin                       │
│ 📧 paul.martin@entreprise.com        │
│ 📱 0623456789                         │
│ ❌ Absent aujourd'hui                │
│                                      │
│ [✏️ Modifier] [🗑️ Supprimer]         │
└─────────────────────────────────────┘
...
```

#### Formulaire "Ajouter employé"
```
┌─────────────────────────────────────┐
│ ➕ Ajouter un employé                │
│                                     │
│ Nom *                               │
│ [___________________________]        │
│                                     │
│ Email                               │
│ [___________________________]        │
│                                     │
│ Téléphone                           │
│ [___________________________]        │
│                                     │
│ Mot de passe *                      │
│ [___________________________]        │
│                                     │
│ [Annuler]  [Créer]                  │
└─────────────────────────────────────┘
```

#### Formulaire "Modifier employé"
```
┌─────────────────────────────────────┐
│ ✏️ Modifier : Marie Dupont           │
│                                     │
│ Nom                                 │
│ [Marie Dupont___________]           │
│                                     │
│ Email                               │
│ [marie.dupont@entreprise.com]       │
│                                     │
│ Téléphone                           │
│ [0612345678]                        │
│                                     │
│ Nouveau mot de passe (optionnel)    │
│ [___________________________]        │
│                                     │
│ [Annuler]  [Enregistrer]            │
└─────────────────────────────────────┘
```

---

### Page "Gestion" - Onglet "Rapports"

#### En-tête avec sélecteur de date
```
📋 Rapports                    📅 17 nov 2025
```

#### Rapport du jour
```
Rapport du 17 novembre 2025

┌─────────────────────────────────────────────────────┐
│ Nom          │ Arrivée │ Départ │ Heures │ Retard  │
├──────────────┼─────────┼────────┼────────┼─────────┤
│ Marie Dupont │ 08h30   │ 17h30  │ 9h00   │ Non     │
│ Paul Martin  │ 09h25   │ 18h00  │ 8h35   │ Oui(25) │
│ Sophie B.    │ 08h45   │ 17h45  │ 9h00   │ Non     │
│ Jean Bernard │ -       │ -      │ -      │ Absent  │
└─────────────────────────────────────────────────────┘

[📊 Exporter Excel] (futur)
```

---

## 🔄 Navigation entre les pages

### Flux de navigation pour Manager :

```
1. LoginScreen
   ↓
2. HomeScreen (Dashboard Personnel)
   ├─ Onglet "Dashboard" → Dashboard personnel
   ├─ Onglet "Pointer" → PointageScreen
   ├─ Onglet "Historique" → HistoriqueScreen
   └─ Onglet "Gestion" → GestionScreen (NOUVEAU)
       ├─ Onglet "Dashboard Entreprise" → Stats + Présents/Absents/Retards
       ├─ Onglet "Employés" → Liste + Ajouter/Modifier/Supprimer
       └─ Onglet "Rapports" → Rapports journaliers
```

---

## 📝 Liste complète des pages nécessaires

### ✅ Pages existantes (à garder)
1. ✅ `LoginScreen` - Connexion
2. ✅ `RegisterScreen` - Inscription
3. ✅ `HomeScreen` - Dashboard personnel
4. ✅ `PointageScreen` - Pointage QR/GPS
5. ✅ `HistoriqueScreen` - Historique personnel

### 🆕 Pages à créer pour Manager
6. 🆕 `GestionScreen` - Page principale de gestion
   - Onglet "Dashboard Entreprise"
   - Onglet "Employés"
   - Onglet "Rapports"

7. 🆕 `AjouterEmployeScreen` - Formulaire d'ajout d'employé
   (ou dialog dans GestionScreen)

8. 🆕 `ModifierEmployeScreen` - Formulaire de modification
   (ou dialog dans GestionScreen)

9. 🆕 `DetailEmployeScreen` - Détails d'un employé
   - Informations
   - Historique de pointages
   - Statistiques personnelles

---

## 🎯 Résumé visuel

### Interface Manager complète :

```
┌─────────────────────────────────────┐
│  HomeScreen (Manager)                │
│                                     │
│  [Dashboard] [Pointer] [Historique] │
│  [Gestion] ← NOUVEAU                │
└─────────────────────────────────────┘
              │
              ▼
┌─────────────────────────────────────┐
│  GestionScreen                       │
│                                     │
│  [Dashboard Entreprise]             │
│  [Employés]                          │
│  [Rapports]                          │
└─────────────────────────────────────┘
```

---

## 🚀 Prochaines étapes de développement

### Phase 1 : Détection du rôle
- Modifier `HomeScreen` pour détecter si l'utilisateur est manager/admin
- Afficher l'onglet "Gestion" uniquement pour managers/admins

### Phase 2 : Créer GestionScreen
- Créer le fichier `lib/screens/gestion_screen.dart`
- Implémenter les 3 onglets
- Appeler les APIs backend

### Phase 3 : Fonctionnalités employés
- Liste des employés
- Ajouter employé
- Modifier employé
- Supprimer employé

### Phase 4 : Dashboard entreprise
- Statistiques
- Liste présents/absents/retards
- Appeler API `/api/dashboard`

### Phase 5 : Rapports
- Sélecteur de date
- Affichage du rapport
- Appeler API `/api/dashboard/daily-report`

---

## 📋 Checklist des pages Manager

- [ ] Détecter le rôle dans HomeScreen
- [ ] Ajouter onglet "Gestion" dans HomeScreen
- [ ] Créer GestionScreen
- [ ] Implémenter onglet "Dashboard Entreprise"
- [ ] Implémenter onglet "Employés"
- [ ] Implémenter onglet "Rapports"
- [ ] Créer formulaire "Ajouter employé"
- [ ] Créer formulaire "Modifier employé"
- [ ] Créer écran "Détails employé"
- [ ] Ajouter appels API dans ApiService
- [ ] Tester toutes les fonctionnalités

---

Souhaitez-vous que je commence à développer ces pages pour les managers ?

