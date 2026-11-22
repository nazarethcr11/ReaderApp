import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../firebase_options.dart';

/// La cuenta con la que se sincroniza.
class CuentaUsuario {
  const CuentaUsuario({
    required this.uid,
    required this.nombre,
    required this.correo,
    required this.fotoUrl,
  });

  final String uid;
  final String? nombre;
  final String? correo;
  final String? fotoUrl;
}

/// No se pudo iniciar sesión. [mensaje] se muestra tal cual.
class ErrorCuenta implements Exception {
  const ErrorCuenta(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

/// Inicio y cierre de sesión. Firebase en la app; una versión falsa en los
/// tests.
abstract interface class ServicioCuenta {
  /// La cuenta actual y sus cambios (null: sin sesión).
  Stream<CuentaUsuario?> get cambios;

  /// Abre el selector de cuentas de Google. Devuelve null si el usuario lo
  /// cierra; lanza [ErrorCuenta] si falla.
  Future<CuentaUsuario?> iniciarSesion();

  Future<void> cerrarSesion();
}

Future<void>? _firebaseIniciado;

/// Inicia Firebase la primera vez que hace falta (no en el arranque de la
/// app, para no retrasarlo). La caché local de Firestore se desactiva: los
/// datos ya viven en la base de la app y la sincronización siempre debe
/// leer del servidor.
Future<void> asegurarFirebase() => _firebaseIniciado ??= () async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: false,
  );
}();

class CuentaFirebase implements ServicioCuenta {
  Future<void>? _googleIniciado;

  /// El ID de cliente web lo toma el plugin de `google-services.json`.
  Future<void> _asegurarGoogle() =>
      _googleIniciado ??= GoogleSignIn.instance.initialize();

  @override
  Stream<CuentaUsuario?> get cambios async* {
    await asegurarFirebase();
    yield* FirebaseAuth.instance.authStateChanges().map(_cuenta);
  }

  @override
  Future<CuentaUsuario?> iniciarSesion() async {
    await asegurarFirebase();
    await _asegurarGoogle();
    final GoogleSignInAccount cuentaGoogle;
    try {
      cuentaGoogle = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return null;
      }
      throw ErrorCuenta(
        e.code == GoogleSignInExceptionCode.clientConfigurationError ||
                e.code == GoogleSignInExceptionCode.providerConfigurationError
            ? 'El inicio de sesión con Google no está bien configurado '
                  '(${e.description ?? e.code.name}).'
            : 'No se pudo iniciar sesión con Google.',
      );
    }
    final idToken = cuentaGoogle.authentication.idToken;
    if (idToken == null) {
      throw const ErrorCuenta('Google no devolvió la identificación.');
    }
    try {
      final resultado = await FirebaseAuth.instance.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
      return _cuenta(resultado.user);
    } on FirebaseAuthException catch (e) {
      throw ErrorCuenta(
        e.code == 'network-request-failed'
            ? 'Sin conexión. Inténtalo de nuevo cuando tengas internet.'
            : 'No se pudo iniciar sesión (${e.code}).',
      );
    }
  }

  @override
  Future<void> cerrarSesion() async {
    await asegurarFirebase();
    await FirebaseAuth.instance.signOut();
    // Para que la próxima vez se pueda elegir otra cuenta.
    await _asegurarGoogle();
    await GoogleSignIn.instance.signOut();
  }

  static CuentaUsuario? _cuenta(User? usuario) => usuario == null
      ? null
      : CuentaUsuario(
          uid: usuario.uid,
          nombre: usuario.displayName,
          correo: usuario.email,
          fotoUrl: usuario.photoURL,
        );
}

final servicioCuentaProvider = Provider<ServicioCuenta>(
  (ref) => CuentaFirebase(),
);

/// La cuenta con sesión iniciada, o null.
final cuentaProvider = StreamProvider<CuentaUsuario?>(
  (ref) => ref.watch(servicioCuentaProvider).cambios,
);
