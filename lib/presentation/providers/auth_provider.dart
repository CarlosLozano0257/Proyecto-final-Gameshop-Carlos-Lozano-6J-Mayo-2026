import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? _user;
  bool _isLoading = false;
  String? _error;
  String _userRole = 'cliente';
  String _userName = 'Usuario'; // <-- Nuevo: Guardará el nombre del usuario

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get userRole => _userRole;
  String get userName => _userName; // <-- Nuevo: Getter para leer el nombre

  AuthProvider() {
    _auth.authStateChanges().listen((User? user) async {
      _user = user;
      if (user != null) {
        var doc = await _db.collection('users').doc(user.uid).get();
        if (doc.exists) {
          _userRole = doc.data()?['tipo_usuario'] ?? 'cliente';
          _userName = doc.data()?['nombre'] ?? 'Usuario'; // <-- Nuevo
        }
      }
      notifyListeners();
    });
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      UserCredential cred = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      var doc = await _db.collection('users').doc(cred.user!.uid).get();
      if (doc.exists) {
        _userRole = doc.data()?['tipo_usuario'] ?? 'cliente';
        _userName = doc.data()?['nombre'] ?? 'Usuario'; // <-- Nuevo
      }
      return true;
    } on FirebaseAuthException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register(
      {required String email,
      required String password,
      required String nombre,
      required String telefono}) async {
    _setLoading(true);
    try {
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      await _db.collection('users').doc(cred.user!.uid).set({
        'id_user': cred.user!.uid,
        'nombre': nombre,
        'email': email,
        'telefono': telefono,
        'fecha_registro': FieldValue.serverTimestamp(),
        'tipo_usuario': 'cliente',
      });
      _userRole = 'cliente';
      _userName = nombre; // <-- Nuevo
      return true;
    } on FirebaseAuthException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    _userRole = 'cliente';
    _userName = 'Usuario';
  }

  void _setLoading(bool value) {
    _isLoading = value;
    _error = null;
    notifyListeners();
  }
}
