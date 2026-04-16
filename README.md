# Frontend Flutter

Le frontend Flutter consomme le `gateway-service` via une URL adaptee a la plateforme :

- Web : `http://localhost:8000/api`
- Android emulator : `http://10.0.2.2:8000/api`
- Override manuel possible via `--dart-define=API_BASE_URL=...`

## Fonctionnalites frontend

- connexion locale
- inscription locale avec validation d email institutionnel
- Google Sign-In reel avec `firebase_core`, `firebase_auth` et `google_sign_in`
- persistance de session JWT via `shared_preferences`
- experience role-based :
  - student
  - organizer
  - admin
- module admin de gestion des utilisateurs
- approbation des demandes organisateur

## Lancement local

```bash
cd frontend_flutter
flutter pub get
flutter run -d chrome --web-port 8080
```

## Execution dans Android Studio / Android mobile

Le projet est maintenant compatible avec Android Studio pour un lancement mobile local.

### Android emulator

1. Demarrer le backend local sur la machine hote.
2. Ouvrir `frontend_flutter` dans Android Studio.
3. Lancer un emulateur Android.
4. Executer l application normalement.

Le frontend utilisera par defaut :

```bash
http://10.0.2.2:8000/api
```

### Appareil Android physique

Utiliser l IP locale de votre machine :

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.x.x:8000/api
```

ou configurer cette meme valeur dans Android Studio via les `Additional run args`.

Pour un test Google reel sur le Web :

```bash
flutter run -d chrome --web-port 8080 ^
  --dart-define=FIREBASE_WEB_API_KEY=... ^
  --dart-define=FIREBASE_WEB_APP_ID=... ^
  --dart-define=FIREBASE_WEB_MESSAGING_SENDER_ID=... ^
  --dart-define=FIREBASE_WEB_PROJECT_ID=... ^
  --dart-define=FIREBASE_WEB_AUTH_DOMAIN=... ^
  --dart-define=GOOGLE_WEB_CLIENT_ID=... ^
  --dart-define=GOOGLE_SERVER_CLIENT_ID=...
```

## Comptes de demonstration

- Etudiant : `amina@student.univ.edu` / `student123`
- Organisateur : `karim.organizer@univ.edu` / `organizer123`
- Admin : `admin@univ.edu` / `admin123`

## Test rapide

1. Connectez-vous en `admin@univ.edu`.
2. Ouvrez l onglet `Utilisateurs`.
3. Creez un nouveau compte avec role demande `organizer`.
4. Revenez dans l espace admin pour approuver ce compte.
5. Reconnectez-vous avec ce compte et verifiez l acces aux vues organisateur.

## Configuration Google / Firebase

1. Creer un projet Firebase.
2. Activer `Authentication > Google`.
3. Ajouter l application Web Firebase et recuperer les valeurs de configuration.
4. Ajouter egalement l application Android Firebase si vous souhaitez Google Sign-In mobile.
5. Executer `flutterfire configure` si vous utilisez FlutterFire CLI.
6. Ou fournir les valeurs Android via :

```bash
--dart-define=FIREBASE_ANDROID_API_KEY=... ^
--dart-define=FIREBASE_ANDROID_APP_ID=... ^
--dart-define=FIREBASE_ANDROID_MESSAGING_SENDER_ID=... ^
--dart-define=FIREBASE_ANDROID_PROJECT_ID=... ^
--dart-define=FIREBASE_ANDROID_STORAGE_BUCKET=...
```

7. Configurer un `GOOGLE_SERVER_CLIENT_ID`.
8. Renseigner le meme `GOOGLE_SERVER_CLIENT_ID` dans le backend comme `GOOGLE_CLIENT_ID`.
9. Lancer Flutter Web ou Android avec les `dart-define` necessaires si vous activez Google Sign-In mobile.

## Notes importantes Android

- Le login classique email / mot de passe fonctionne sans Firebase mobile.
- Le bouton Google mobile necessite une configuration Firebase Android reelle.
- Si Firebase Android n est pas configure, l application demarre quand meme, mais Google Sign-In reste indisponible avec un message explicite.

Le backend continue a verifier le token Google et le domaine email avant de creer la session EventHub Campus.
