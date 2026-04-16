import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/firebase_bootstrap.dart';
import '../firebase_options.dart';

class GoogleAuthService {
  GoogleAuthService._();

  static final GoogleAuthService instance = GoogleAuthService._();
  static const String _googleServerClientId =
      String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

  GoogleSignIn get _googleSignIn => GoogleSignIn(
        scopes: const ['email', 'profile'],
        serverClientId:
            _googleServerClientId.isNotEmpty ? _googleServerClientId : null,
      );

  Future<String> signInAndGetIdToken() async {
    if (!kIsWeb && _googleServerClientId.isEmpty) {
      throw Exception(
          'Google Sign-In n est pas encore configure pour cette application.');
    }

    await _ensureFirebaseInitialized();
    await signOutSilently();

    if (kIsWeb) {
      return _signInOnWeb();
    }

    return _signInOnMobile();
  }

  Future<void> _ensureFirebaseInitialized() async {
    if (Firebase.apps.isNotEmpty) {
      return;
    }

    if (DefaultFirebaseOptions.currentPlatformOrNull == null) {
      throw Exception(
        kIsWeb
            ? 'Configuration Firebase Web invalide ou incomplete.'
            : 'Firebase mobile n est pas configure pour cette application.',
      );
    }

    try {
      await FirebaseBootstrap.initializeIfConfigured();
    } catch (_) {
      if (Firebase.apps.isEmpty) {
        throw Exception(
          kIsWeb
              ? 'Configuration Firebase Web invalide ou incomplete.'
              : 'Configuration Firebase mobile invalide ou incomplete.',
        );
      }
    }
  }

  Future<String> _signInOnWeb() async {
    try {
      final provider = GoogleAuthProvider()
        ..addScope('email')
        ..addScope('profile')
        ..setCustomParameters(const {'prompt': 'select_account'});

      final userCredential =
          await FirebaseAuth.instance.signInWithPopup(provider);
      final credential = userCredential.credential;
      if (credential is OAuthCredential &&
          credential.idToken != null &&
          credential.idToken!.isNotEmpty) {
        return credential.idToken!;
      }

      throw Exception('Impossible de recuperer un jeton Google valide.');
    } on FirebaseAuthException catch (error) {
      throw Exception(_mapFirebaseAuthError(error));
    }
  }

  Future<String> _signInOnMobile() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) {
        throw Exception('Connexion Google annulee.');
      }

      final authentication = await account.authentication;
      final idToken = authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw Exception('Impossible de recuperer un jeton Google valide.');
      }

      final accessToken = authentication.accessToken;
      final credential = GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: accessToken,
      );
      try {
        await FirebaseAuth.instance.signInWithCredential(credential);
      } catch (_) {
        // The backend remains the source of truth for the application session.
      }

      return idToken;
    } on FirebaseAuthException catch (error) {
      throw Exception(_mapFirebaseAuthError(error));
    }
  }

  String _mapFirebaseAuthError(FirebaseAuthException error) {
    switch (error.code) {
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
        return 'Connexion Google annulee.';
      case 'popup-blocked':
        return 'Autorisez la fenetre Google dans votre navigateur puis reessayez.';
      case 'operation-not-allowed':
        return 'Google Sign-In n est pas active dans Firebase Authentication.';
      case 'network-request-failed':
        return 'Connexion impossible pour le moment. Verifiez votre reseau puis reessayez.';
      default:
        return 'Impossible de se connecter avec Google pour le moment.';
    }
  }

  Future<void> signOutSilently() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    if (kIsWeb) {
      return;
    }
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
  }
}
