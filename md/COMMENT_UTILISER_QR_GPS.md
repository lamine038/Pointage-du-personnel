# 📱 Comment utiliser le QR Code et le GPS pour pointer

## 🔍 Problème identifié

Quand vous scannez un QR code ou utilisez le GPS, vous obtenez une erreur "unauthenticated" ou "QR Code invalide".

**Cause** : Le QR code que vous scannez doit correspondre **exactement** au code stocké dans la base de données pour ce site.

---

## ✅ SOLUTION : Afficher le QR Code dans l'application

J'ai ajouté une fonctionnalité pour **afficher le QR Code du site sélectionné** directement dans l'écran de pointage.

### Comment ça fonctionne maintenant :

1. **Sélectionnez un site** dans la liste déroulante
2. **Le QR Code du site s'affiche** automatiquement en dessous
3. **Vous pouvez** :
   - **Option A** : Scanner ce QR code affiché (pour tester)
   - **Option B** : Utiliser le GPS (si vous êtes proche du site)
   - **Option C** : Scanner le QR code physique affiché sur le site réel

---

## 📋 PROCESSUS COMPLET

### Pour le QR Code :

#### Méthode 1 : Scanner le QR code affiché dans l'app (pour test)
1. Sélectionnez un site
2. Le QR code s'affiche dans l'app
3. Cliquez sur "QR Code"
4. Scannez le QR code affiché dans l'app
5. ✅ Pointage enregistré

#### Méthode 2 : Scanner le QR code physique (en production)
1. L'admin imprime le QR code du site
2. Le QR code est affiché physiquement sur le site (bureau, chantier)
3. L'employé va sur le site
4. Sélectionne le site dans l'app
5. Clique "QR Code"
6. Scanne le QR code physique affiché
7. ✅ Pointage enregistré

### Pour le GPS :

1. Sélectionnez un site
2. Cliquez sur "GPS"
3. L'app récupère votre position
4. Le serveur vérifie que vous êtes dans le rayon (ex: 50m)
5. ✅ Si vous êtes proche → Pointage accepté
6. ❌ Si vous êtes trop loin → Erreur "Trop loin du site"

---

## 🖨️ Comment obtenir le QR Code pour l'imprimer

### Option 1 : Via l'application (recommandé)
1. Sélectionnez un site dans l'onglet "Pointer"
2. Le QR code s'affiche dans l'app
3. Faites une capture d'écran
4. Imprimez la capture d'écran

### Option 2 : Via l'API (pour les admins)
```bash
GET /api/sites/{id}
```
La réponse contient `qr_code_path` qui est le code à utiliser.

### Option 3 : Via la base de données
```sql
SELECT id, nom, qr_code_path FROM sites WHERE entreprise_id = 1;
```

---

## 🔧 Pour tester maintenant

### Test QR Code :
1. Allez sur l'onglet "Pointer"
2. Sélectionnez un site (ex: "Bureau Principal")
3. **Le QR code s'affiche maintenant dans l'app** ✅
4. Cliquez sur "QR Code"
5. Scannez le QR code affiché dans l'app
6. ✅ Ça devrait fonctionner !

### Test GPS :
1. Sélectionnez un site
2. Cliquez sur "GPS"
3. Si vous êtes proche des coordonnées du site → ✅ Fonctionne
4. Si vous êtes loin → ❌ Erreur "Trop loin"

---

## ⚠️ IMPORTANT : Coordonnées GPS pour tester

Pour que le GPS fonctionne, vous devez être **proche des coordonnées du site**.

### Sites créés :

**TechCorp Solutions** :
- Bureau Principal : `48.8566, 2.3522` (Paris) - Rayon: 50m
- Agence Paris Nord : `48.8833, 2.3667` (Paris) - Rayon: 50m

**BTP Construction** :
- Chantier Lyon Centre : `45.7640, 4.8357` (Lyon) - Rayon: 100m
- Chantier Lyon Part-Dieu : `45.7600, 4.8600` (Lyon) - Rayon: 100m

**Services Pro** :
- Bureau Marseille : `43.2965, 5.3698` (Marseille) - Rayon: 50m
- Entrepôt Marseille : `43.3200, 5.3800` (Marseille) - Rayon: 200m

### Pour tester le GPS :
- **Si vous êtes à Paris** → Sélectionnez un site de TechCorp Solutions
- **Si vous êtes à Lyon** → Sélectionnez un site de BTP Construction
- **Si vous êtes à Marseille** → Sélectionnez un site de Services Pro
- **Sinon** → Utilisez le QR Code (fonctionne partout)

---

## 🎯 Résumé

### QR Code :
- ✅ **Le QR code s'affiche maintenant dans l'app** quand vous sélectionnez un site
- ✅ Vous pouvez scanner ce QR code pour tester
- ✅ En production, scannez le QR code physique affiché sur le site

### GPS :
- ✅ Fonctionne si vous êtes dans le rayon du site
- ✅ Rayon configuré : 50m (bureaux) à 200m (entrepôts)
- ✅ Vérifie automatiquement la distance

---

## 💡 Astuce pour tester

1. **QR Code** : Utilisez le QR code affiché dans l'app (le plus simple)
2. **GPS** : Si vous n'êtes pas à Paris/Lyon/Marseille, le GPS ne fonctionnera pas (trop loin)
3. **Solution** : Créez un site avec vos coordonnées GPS actuelles pour tester

Testez maintenant avec le QR code affiché dans l'app ! 🎉

