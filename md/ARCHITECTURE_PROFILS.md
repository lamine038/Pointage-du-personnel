# 🏢 Architecture de l'application - Les 3 profils

## 📋 Vue d'ensemble

L'application **WorkTimeTrack** gère 3 types de profils utilisateurs avec des permissions différentes :

1. **👤 EMPLOYÉ (employee)** - Utilise l'application mobile pour pointer
2. **👔 MANAGER** - Gère les employés et consulte les rapports
3. **👑 ADMIN** - Contrôle total sur l'entreprise et les paramètres

---

## 🔐 1. PROFIL EMPLOYÉ (employee)

### Rôle dans la base de données
- `role = 'employee'`
- Lié à une entreprise via `entreprise_id`

### Fonctionnalités disponibles

#### ✅ Pointage
- **Arrivée** : Pointer son arrivée (QR Code ou GPS)
- **Départ** : Pointer son départ
- Voir si on est en retard (détection automatique)

#### ✅ Consultation
- **Dashboard personnel** : Voir ses heures du jour
  - Heure d'arrivée
  - Heure de départ
  - Heures travaillées
  - Statut de retard
- **Historique** : Voir tous ses pointages passés

#### ❌ Restrictions
- Ne peut pas voir les autres employés
- Ne peut pas gérer les sites
- Ne peut pas modifier les paramètres de l'entreprise
- Ne peut pas accéder au dashboard admin

### Écrans Flutter
- `HomeScreen` : Dashboard personnel
- `PointageScreen` : Pointer arrivée/départ
- `HistoriqueScreen` : Historique des pointages

### API Backend
- `POST /api/pointages` : Créer un pointage
- `GET /api/pointages/today` : Voir ses pointages du jour
- `GET /api/pointages` : Voir son historique
- `GET /api/sites` : Voir les sites disponibles pour pointer

---

## 👔 2. PROFIL MANAGER

### Rôle dans la base de données
- `role = 'manager'`
- Lié à une entreprise via `entreprise_id`

### Fonctionnalités disponibles

#### ✅ Tout ce qu'un employé peut faire
- Pointer son arrivée/départ
- Voir son dashboard personnel
- Voir son historique

#### ✅ Gestion des employés
- **Voir la liste** des employés de l'entreprise
- **Ajouter** un nouvel employé
- **Modifier** les informations d'un employé
- **Supprimer** un employé

#### ✅ Dashboard de gestion
- **Voir les présents** : Employés qui ont pointé l'arrivée mais pas le départ
- **Voir les absents** : Employés qui n'ont pas pointé aujourd'hui
- **Voir les retards** : Employés en retard aujourd'hui
- **Statistiques** : Nombre total d'employés, présents, absents, retards

#### ✅ Rapports
- **Rapport journalier** : Détails de tous les pointages d'un jour
- Voir les heures travaillées par chaque employé

#### ❌ Restrictions
- Ne peut pas modifier les paramètres de l'entreprise (nom, adresse, horaires)
- Ne peut pas gérer les sites (créer/modifier/supprimer)

### API Backend
- Toutes les routes employé +
- `GET /api/dashboard` : Statistiques et liste des présents/absents/retards
- `GET /api/dashboard/daily-report` : Rapport journalier
- `GET /api/entreprise/employees` : Liste des employés
- `POST /api/entreprise/employees` : Ajouter un employé
- `PUT /api/entreprise/employees/{id}` : Modifier un employé
- `DELETE /api/entreprise/employees/{id}` : Supprimer un employé

### Vérification des permissions
Dans `DashboardController.php` et `EntrepriseController.php` :
```php
if (!in_array($user->role, ['admin', 'manager'])) {
    return response()->json(['message' => 'Non autorisé'], 403);
}
```

---

## 👑 3. PROFIL ADMIN

### Rôle dans la base de données
- `role = 'admin'`
- Lié à une entreprise via `entreprise_id`

### Fonctionnalités disponibles

#### ✅ Tout ce qu'un manager peut faire
- Toutes les fonctionnalités manager
- Gestion des employés
- Dashboard et rapports

#### ✅ Gestion de l'entreprise
- **Modifier les paramètres** de l'entreprise :
  - Nom de l'entreprise
  - Adresse
  - Heure d'arrivée standard
  - Tolérance de retard (en minutes)

#### ✅ Gestion des sites
- **Créer** un nouveau site (bureau, chantier, etc.)
- **Modifier** un site existant
- **Supprimer** un site
- **Générer des QR codes** pour chaque site

### API Backend
- Toutes les routes manager +
- `PUT /api/entreprise` : Modifier les paramètres de l'entreprise
- `POST /api/sites` : Créer un site
- `PUT /api/sites/{id}` : Modifier un site
- `DELETE /api/sites/{id}` : Supprimer un site

### Vérification des permissions
Dans `EntrepriseController.php` :
```php
if ($user->role !== 'admin') {
    return response()->json(['message' => 'Non autorisé'], 403);
}
```

---

## 🔄 Flux d'authentification

### 1. Connexion
```
POST /api/login
Body: { email/phone, password }
Response: { user: {...}, token: "..." }
```

Le token est stocké dans `shared_preferences` et envoyé dans chaque requête via le header `Authorization: Bearer {token}`.

### 2. Vérification du rôle
À chaque requête protégée, le backend :
1. Vérifie le token (middleware `auth:sanctum`)
2. Récupère l'utilisateur connecté
3. Vérifie son rôle avec `$user->role`
4. Autorise ou refuse l'accès (403 si non autorisé)

### 3. Chargement du profil
```
GET /api/me
Headers: Authorization: Bearer {token}
Response: { user: { id, name, email, phone, role, entreprise_id, entreprise: {...} } }
```

---

## 📱 Interface Flutter actuelle

### Écran unique pour tous
Actuellement, **tous les profils** voient le même écran `HomeScreen` avec :
- Dashboard personnel (arrivée, départ, heures travaillées)
- Onglet "Pointer"
- Onglet "Historique"

### À développer (fonctionnalités manager/admin)
L'interface Flutter ne différencie pas encore les profils. Il faudrait ajouter :

#### Pour Manager/Admin :
- **Onglet "Gestion"** :
  - Liste des employés
  - Ajouter/Modifier/Supprimer employé
  - Dashboard entreprise (présents/absents/retards)
  - Rapports journaliers

#### Pour Admin uniquement :
- **Onglet "Paramètres"** :
  - Modifier les paramètres de l'entreprise
  - Gérer les sites (CRUD)
  - Générer QR codes

---

## 🗄️ Structure de la base de données

### Table `users`
```sql
- id
- name
- email
- phone
- password
- role (enum: 'admin', 'manager', 'employee')
- entreprise_id (foreign key)
```

### Relations
- Un utilisateur appartient à **une entreprise** (`entreprise_id`)
- Une entreprise a **plusieurs utilisateurs**
- Un utilisateur a **plusieurs pointages** (`pointages`)
- Un utilisateur peut avoir **un horaire personnalisé**

---

## 🔒 Sécurité et permissions

### Backend (Laravel)
- **Middleware `auth:sanctum`** : Vérifie que l'utilisateur est authentifié
- **Vérification du rôle** : Dans chaque contrôleur, vérification explicite du rôle
- **Isolation par entreprise** : Les managers/admins ne voient que les données de leur entreprise

### Frontend (Flutter)
- **Token stocké** : Dans `shared_preferences`
- **Token envoyé** : Dans chaque requête API via header `Authorization`
- **Affichage conditionnel** : (À implémenter) Afficher les fonctionnalités selon le rôle

---

## 📊 Exemple de flux complet

### Scénario : Un employé pointe son arrivée

1. **Employé ouvre l'app** → `HomeScreen` s'affiche
2. **Clique sur "Pointer"** → `PointageScreen` s'affiche
3. **Sélectionne "Arrivée"** et scanne un QR code ou utilise GPS
4. **App envoie** `POST /api/pointages` avec :
   - `type: 'arrivee'`
   - `site_id: 1`
   - `latitude: 48.8566`
   - `longitude: 2.3522`
5. **Backend vérifie** :
   - Token valide ? ✅
   - Utilisateur existe ? ✅
   - Site existe et appartient à l'entreprise ? ✅
   - Calcul si retard (compare avec `heure_arrivee` de l'entreprise)
6. **Backend crée** le pointage dans la base de données
7. **Backend retourne** le pointage créé
8. **App affiche** confirmation et met à jour le dashboard

### Scénario : Un manager consulte le dashboard

1. **Manager ouvre l'app** → `HomeScreen` s'affiche
2. **App envoie** `GET /api/dashboard`
3. **Backend vérifie** :
   - Token valide ? ✅
   - Rôle = 'admin' ou 'manager' ? ✅
4. **Backend calcule** :
   - Employés présents (ont pointé arrivée mais pas départ)
   - Employés absents (n'ont pas pointé arrivée)
   - Retards (pointages avec `is_late = true`)
5. **Backend retourne** les statistiques et listes
6. **App affiche** (À implémenter) le dashboard manager avec les statistiques

---

## 🚀 Prochaines étapes pour différencier les profils

### 1. Modifier `HomeScreen` pour détecter le rôle
```dart
final user = authProvider.user;
if (user?.role == 'admin' || user?.role == 'manager') {
  // Afficher onglet "Gestion"
}
```

### 2. Créer `GestionScreen` pour manager/admin
- Liste des employés
- Dashboard entreprise
- Rapports

### 3. Créer `ParametresScreen` pour admin uniquement
- Modifier entreprise
- Gérer sites
- Générer QR codes

### 4. Ajouter les appels API manquants dans `ApiService`
- `getDashboard()`
- `getEmployees()`
- `addEmployee()`
- `updateEmployee()`
- `deleteEmployee()`
- `updateEntreprise()`
- `createSite()`
- `updateSite()`
- `deleteSite()`

---

## 📝 Résumé des permissions

| Fonctionnalité | Employee | Manager | Admin |
|---------------|----------|---------|-------|
| Pointer arrivée/départ | ✅ | ✅ | ✅ |
| Voir son dashboard | ✅ | ✅ | ✅ |
| Voir son historique | ✅ | ✅ | ✅ |
| Voir les employés | ❌ | ✅ | ✅ |
| Ajouter employé | ❌ | ✅ | ✅ |
| Modifier employé | ❌ | ✅ | ✅ |
| Supprimer employé | ❌ | ✅ | ✅ |
| Dashboard entreprise | ❌ | ✅ | ✅ |
| Rapports journaliers | ❌ | ✅ | ✅ |
| Modifier entreprise | ❌ | ❌ | ✅ |
| Gérer sites | ❌ | ❌ | ✅ |

