# 👔 Le Rôle MANAGER - Explication complète

## 🎯 Qui est le Manager ?

Le **Manager** est un **superviseur d'équipe** qui :
- ✅ Gère les employés de son entreprise
- ✅ Surveille les présences et retards
- ✅ Consulte les rapports de travail
- ✅ Peut aussi pointer comme un employé normal

---

## 🔐 Permissions du Manager

### ✅ Ce que le Manager PEUT faire

#### 1. **Tout ce qu'un employé peut faire**
- ✅ Pointer son arrivée (QR Code ou GPS)
- ✅ Pointer son départ
- ✅ Voir son dashboard personnel
- ✅ Voir son historique de pointages

**Pourquoi ?** Le manager est aussi un employé, il doit pouvoir pointer comme les autres.

---

#### 2. **Gestion des employés** 👥

Le manager peut **gérer tous les employés** de son entreprise :

##### a) **Voir la liste des employés**
- Liste complète de tous les employés
- Informations : Nom, email, téléphone
- Statut actuel (présent/absent)

##### b) **Ajouter un nouvel employé**
- Créer un compte pour un nouveau membre de l'équipe
- Définir :
  - Nom complet
  - Email (optionnel)
  - Téléphone (optionnel)
  - Mot de passe initial
- L'employé est automatiquement lié à l'entreprise du manager

**Exemple** :
```
Manager ajoute "Jean Dupont"
→ Jean reçoit ses identifiants
→ Jean peut se connecter et pointer
```

##### c) **Modifier un employé**
- Changer le nom
- Modifier l'email
- Modifier le téléphone
- Réinitialiser le mot de passe

**Cas d'usage** :
- Un employé change de numéro de téléphone
- Un employé oublie son mot de passe
- Correction d'une erreur dans les informations

##### d) **Supprimer un employé**
- Retirer un employé de l'entreprise
- (Quand un employé quitte l'entreprise)

---

#### 3. **Dashboard de gestion** 📊

Le manager peut voir **en temps réel** la situation de son équipe :

##### a) **Employés présents** ✅
- Liste des employés qui ont :
  - ✅ Pointé leur arrivée aujourd'hui
  - ❌ Pas encore pointé leur départ
- **Utilité** : Savoir qui est actuellement au travail

**Exemple** :
```
Aujourd'hui à 14h00 :
- Marie : Arrivée à 08h30 (présente)
- Paul : Arrivée à 09h00 (présente)
- Sophie : Arrivée à 08h45 (présente)
```

##### b) **Employés absents** ❌
- Liste des employés qui :
  - ❌ N'ont pas pointé leur arrivée aujourd'hui
- **Utilité** : Savoir qui n'est pas venu travailler

**Exemple** :
```
Aujourd'hui à 10h00 :
- Jean : Absent (pas de pointage)
- Luc : Absent (pas de pointage)
```

##### c) **Retards** ⚠️
- Liste des employés en retard aujourd'hui
- Affiche :
  - Nom de l'employé
  - Heure d'arrivée réelle
  - Nombre de minutes de retard
- **Utilité** : Identifier les problèmes de ponctualité

**Exemple** :
```
Retards aujourd'hui :
- Marie : Arrivée à 09h25 (25 minutes de retard)
- Paul : Arrivée à 09h18 (18 minutes de retard)
```

##### d) **Statistiques du jour** 📈
- **Nombre total d'employés** dans l'entreprise
- **Nombre de présents** (ont pointé l'arrivée)
- **Nombre d'absents** (n'ont pas pointé)
- **Nombre de retards**

**Exemple** :
```
Statistiques du jour :
- Total employés : 20
- Présents : 17
- Absents : 3
- Retards : 2
```

---

#### 4. **Rapports journaliers** 📋

Le manager peut consulter des **rapports détaillés** :

##### Rapport d'un jour spécifique
Pour chaque employé, le rapport affiche :
- ✅ **Heure d'arrivée** (si pointée)
- ✅ **Heure de départ** (si pointée)
- ⏱️ **Heures travaillées** (calcul automatique)
- ⚠️ **Statut de retard** (oui/non)

**Exemple de rapport** :
```
Rapport du 17 novembre 2025 :

Marie Dupont :
- Arrivée : 08h30
- Départ : 17h30
- Heures travaillées : 9h00
- Retard : Non

Paul Martin :
- Arrivée : 09h25
- Départ : 18h00
- Heures travaillées : 8h35
- Retard : Oui (25 minutes)

Sophie Bernard :
- Arrivée : 08h45
- Départ : (non pointé)
- Heures travaillées : (en cours)
- Retard : Non
```

**Utilité** :
- Vérifier les heures travaillées
- Préparer les fiches de paie
- Analyser les retards
- Suivre la productivité

---

### ❌ Ce que le Manager NE PEUT PAS faire

#### 1. **Modifier les paramètres de l'entreprise**
- ❌ Changer le nom de l'entreprise
- ❌ Modifier l'adresse
- ❌ Changer l'heure d'arrivée standard (ex: 09:00)
- ❌ Modifier la tolérance de retard (ex: 15 minutes)

**Pourquoi ?** Ces paramètres sont critiques et réservés à l'admin.

#### 2. **Gérer les sites**
- ❌ Créer un nouveau site (bureau, chantier)
- ❌ Modifier un site existant
- ❌ Supprimer un site
- ❌ Générer des QR codes

**Pourquoi ?** La gestion des sites nécessite des coordonnées GPS précises et est réservée à l'admin.

---

## 📊 Comparaison des rôles

| Fonctionnalité | Employé | Manager | Admin |
|----------------|---------|---------|-------|
| Pointer arrivée/départ | ✅ | ✅ | ✅ |
| Voir son dashboard | ✅ | ✅ | ✅ |
| Voir son historique | ✅ | ✅ | ✅ |
| **Voir les employés** | ❌ | ✅ | ✅ |
| **Ajouter employé** | ❌ | ✅ | ✅ |
| **Modifier employé** | ❌ | ✅ | ✅ |
| **Supprimer employé** | ❌ | ✅ | ✅ |
| **Dashboard entreprise** | ❌ | ✅ | ✅ |
| **Rapports journaliers** | ❌ | ✅ | ✅ |
| Modifier paramètres entreprise | ❌ | ❌ | ✅ |
| Gérer les sites | ❌ | ❌ | ✅ |

---

## 🎯 Exemples concrets d'utilisation

### Scénario 1 : Manager surveille la présence du matin

**8h30** - Le manager ouvre l'application

**Dashboard entreprise** :
- ✅ **15 présents** : Employés qui ont pointé
- ❌ **3 absents** : Employés qui n'ont pas pointé
  - Jean Dupont
  - Marie Martin
  - Paul Bernard
- ⚠️ **2 retards** :
  - Sophie : 15 minutes de retard
  - Luc : 10 minutes de retard

**Action** : Le manager contacte les 3 absents pour savoir pourquoi ils ne sont pas venus.

---

### Scénario 2 : Manager embauche un nouvel employé

**9h00** - Le manager veut embaucher "Thomas Petit"

1. **Gestion** → **Ajouter employé**
2. Remplit le formulaire :
   - Nom : "Thomas Petit"
   - Email : "thomas.petit@entreprise.com"
   - Téléphone : "0612345678"
   - Mot de passe : "motdepasse123"
3. ✅ **Employé créé**

**Résultat** : Thomas reçoit ses identifiants et peut maintenant se connecter et pointer.

---

### Scénario 3 : Manager consulte le rapport du jour

**18h00** - Fin de journée, le manager veut vérifier les heures travaillées

**Rapport journalier du 17 novembre** :

| Employé | Arrivée | Départ | Heures | Retard |
|---------|---------|--------|--------|--------|
| Marie | 08h30 | 17h30 | 9h00 | Non |
| Paul | 09h25 | 18h00 | 8h35 | Oui (25min) |
| Sophie | 08h45 | 17h45 | 9h00 | Non |
| Jean | 09h00 | 18h00 | 9h00 | Non |

**Action** : Le manager note que Paul est arrivé en retard et lui en parlera demain.

---

### Scénario 4 : Manager modifie les informations d'un employé

**10h00** - Un employé a changé de numéro de téléphone

1. **Gestion** → **Liste des employés**
2. Clique sur "Marie Dupont"
3. **Modifier** → Change le téléphone
4. ✅ **Informations mises à jour**

---

## 🔐 Sécurité et restrictions

### Isolation par entreprise
- ✅ Le manager ne voit **que les employés de son entreprise**
- ✅ Il ne peut pas voir les employés d'autres entreprises
- ✅ Toutes les données sont filtrées par `entreprise_id`

### Permissions backend
Dans le code Laravel, chaque route vérifie le rôle :
```php
if (!in_array($user->role, ['admin', 'manager'])) {
    return response()->json(['message' => 'Non autorisé'], 403);
}
```

Un employé qui essaie d'accéder aux routes manager/admin recevra une erreur 403 (Forbidden).

---

## 📱 Interface actuelle vs idéale

### ✅ Actuellement implémenté (Backend)
- ✅ Routes API pour manager
- ✅ Vérification des permissions
- ✅ Dashboard avec statistiques
- ✅ Gestion des employés (CRUD)
- ✅ Rapports journaliers

### 🚧 À développer (Frontend Flutter)
- 🚧 Interface différente selon le rôle
- 🚧 Écran "Gestion" pour manager
- 🚧 Liste des employés
- 🚧 Dashboard entreprise avec statistiques
- 🚧 Rapports journaliers

**Actuellement** : Tous les profils voient la même interface (celle des employés).

---

## 💡 Résumé simple

### Le Manager est comme un "Chef d'équipe"

**Il peut** :
- ✅ Pointer comme un employé normal
- ✅ Voir qui est présent/absent/en retard
- ✅ Ajouter/modifier/supprimer des employés
- ✅ Consulter les rapports de travail

**Il ne peut pas** :
- ❌ Modifier les paramètres de l'entreprise (horaires, adresse)
- ❌ Créer/gérer les sites (bureaux, chantiers)

**En résumé** : Le manager gère **les personnes**, pas **les paramètres de l'entreprise**.

---

## 🎯 Différence Manager vs Admin

| Aspect | Manager | Admin |
|--------|---------|-------|
| **Gère les employés** | ✅ | ✅ |
| **Dashboard entreprise** | ✅ | ✅ |
| **Rapports** | ✅ | ✅ |
| **Modifie paramètres entreprise** | ❌ | ✅ |
| **Gère les sites** | ❌ | ✅ |
| **Génère QR codes** | ❌ | ✅ |

**En bref** :
- **Manager** = Gère les **personnes** (employés)
- **Admin** = Gère les **personnes** + **l'entreprise** (paramètres, sites)

---

## ❓ Questions fréquentes

### Q1 : Un manager peut-il pointer ?
**R :** Oui ! Un manager est aussi un employé, il peut pointer son arrivée/départ comme les autres.

### Q2 : Un manager peut-il voir les pointages des autres employés ?
**R :** Oui, via le dashboard entreprise et les rapports journaliers.

### Q3 : Un manager peut-il modifier les horaires de l'entreprise ?
**R :** Non, seul l'admin peut modifier les paramètres de l'entreprise (horaires, adresse, etc.).

### Q4 : Un manager peut-il créer un nouveau site ?
**R :** Non, seul l'admin peut créer/gérer les sites.

### Q5 : Combien de managers peut avoir une entreprise ?
**R :** Autant que nécessaire. Il n'y a pas de limite technique.

---

## 🚀 Prochaines étapes

Pour que les managers puissent utiliser toutes ces fonctionnalités dans l'application mobile, il faut :

1. **Détecter le rôle** de l'utilisateur connecté
2. **Afficher un onglet "Gestion"** pour les managers/admins
3. **Créer l'écran "Gestion"** avec :
   - Liste des employés
   - Dashboard entreprise
   - Rapports journaliers
4. **Implémenter les appels API** dans Flutter

Souhaitez-vous que je développe l'interface mobile pour les managers ?

