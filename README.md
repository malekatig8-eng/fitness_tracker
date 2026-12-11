# FitTrack – Guide pour Nadine

Ce document explique comment récupérer le projet FitTrack depuis GitHub, installer les dépendances et lancer l'application sur un téléphone Android.

---

## 1. Récupérer le projet

Si le projet n'est pas encore cloné :

```powershell
git clone https://github.com/malekatig8-eng/fitness_tracker.git
cd fitness_tracker
```

Si le projet existe déjà :

```powershell
cd fitness_tracker
git pull
```

---

## 2. Vérifier Flutter

Exécuter :

```powershell
flutter doctor
```

Flutter doit être installé et l'Android SDK doit être disponible.

Vérifier également les appareils :

```powershell
flutter devices
```

Le téléphone Android doit apparaître dans la liste.

---

## 3. Connecter le téléphone Android

Sur le téléphone :

1. Ouvrir **Paramètres**
2. Aller dans **À propos du téléphone**
3. Appuyer 7 fois sur **Numéro de build**
4. Ouvrir **Options pour les développeurs**
5. Activer **Débogage USB**
6. Connecter le téléphone au PC avec un câble USB
7. Accepter **Autoriser le débogage USB** si Android affiche la demande

Puis vérifier :

```powershell
flutter devices
```

Exemple :

```text
SM A037F • android-arm64 • Android 13
```

---

## 4. Installer les dépendances Flutter

Dans le dossier du projet :

```powershell
flutter pub get
```

Puis vérifier que le projet n'a pas d'erreurs :

```powershell
flutter analyze
```

---

## 5. Firebase

Le projet utilise :

- **Firebase Authentication**
- **Cloud Firestore**

Le projet Firebase utilisé est :

```text
FitTrack
Project ID: fittrack-f2ec5
```

Les données utilisateur sont organisées comme ceci :

```text
users/{uid}
    ├── profile
    ├── routines/{routineId}
    └── workouts/{workoutId}
```

Les mots de passe ne sont pas enregistrés dans Firestore. Ils sont gérés par **Firebase Authentication**.

### Important

Les fichiers Firebase nécessaires sont déjà configurés dans le projet.

Ne crée pas un nouveau projet Firebase et ne remplace pas `firebase_options.dart` sans raison.

---

## 6. Authentification

Pour que Signup/Login fonctionne :

Firebase Console → **Authentication** → **Sign-in method**

Vérifier que :

```text
Email/Password = Enabled
```

---

## 7. Firestore

Firebase Console → **Firestore Database**

La base utilisée est :

```text
(default)
```

Les règles Firestore sont déjà configurées dans :

```text
firestore.rules
```

Elles permettent à un utilisateur authentifié d'accéder uniquement à ses propres données.

---

## 8. Lancer l'application sur Android

Une fois le téléphone détecté :

```powershell
flutter run
```

Ou, si plusieurs appareils sont connectés :

```powershell
flutter run -d ID_DU_TELEPHONE
```

Exemple :

```powershell
flutter run -d R9PR80QHSCR
```

---

## 9. Tester les fonctionnalités principales

Après le lancement, tester dans cet ordre :

### Compte

1. Sign Up
2. Créer un compte
3. Se connecter
4. Vérifier le Logout

### Profil

1. Compléter le profil
2. Enregistrer les informations
3. Vérifier que le profil est conservé après redémarrage

### Routines

Tester :

```text
Create → Read → Update → Delete
```

Donc :

1. Créer une routine
2. Vérifier qu'elle apparaît
3. Modifier la routine
4. Vérifier les modifications
5. Supprimer la routine

### Workout

1. Ouvrir une routine
2. Commencer le workout
3. Compléter les exercices/séries
4. Terminer le workout
5. Vérifier que le workout apparaît dans l'historique

---

## 10. Vérifier les données dans Firebase

Dans Firebase Console :

**Firestore Database → Data**

Après avoir créé un compte, on doit retrouver :

```text
users
 └── UID
      ├── routines
      │    └── ...
      │
      └── workouts
           └── ...
```

Chaque utilisateur possède ses propres données.

---

## 11. Si `flutter run` donne une erreur Java

Le projet actuel utilise une version de Gradle qui nécessite **Java 17 ou supérieur**.

Vérifier :

```powershell
java -version
```

Si le résultat indique :

```text
java version "1.8..."
```

Java 8 est trop ancien pour cette configuration Android.

Il faut alors utiliser **JDK 17+** sur le PC de Nadine.

⚠️ Ne modifie pas les versions Gradle du projet juste pour utiliser Java 8 sans vérifier avec l'équipe.

---

## 12. Après une modification du projet

Avant de tester :

```powershell
git pull
flutter pub get
flutter run
```

Après avoir fait une modification :

```powershell
git status
```

Puis créer un commit et pousser sur sa branche.

Exemple :

```powershell
git add .
git commit -m "Description de la modification"
git push
```

---

## 13. En cas de problème

### Le téléphone n'apparaît pas

```powershell
flutter devices
```

Vérifier :

- câble USB
- Débogage USB activé
- autorisation USB acceptée sur le téléphone

### Firebase ne fonctionne pas

Vérifier :

- connexion Internet
- Firebase Authentication → Email/Password activé
- Firestore Database créée
- `firebase_options.dart` présent

### Le projet ne compile pas

Exécuter :

```powershell
flutter clean
flutter pub get
flutter run
```

Si l'erreur concerne Java :

```powershell
java -version
flutter doctor -v
```

---

## Résumé rapide

```powershell
git pull
flutter pub get
flutter devices
flutter run
```

Puis tester :

```text
Login / Signup
      ↓
Profile
      ↓
Create Routine
      ↓
Edit / Delete Routine
      ↓
Start Workout
      ↓
Finish Workout
      ↓
Workout History
      ↓
Firebase Firestore
```

**Objectif :** vérifier que FitTrack fonctionne correctement sur un vrai téléphone Android avec Firebase.