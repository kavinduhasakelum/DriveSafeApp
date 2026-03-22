import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get user {
    return _auth.authStateChanges();
  }

  // Sign in with email and password
  Future<User?> signInWithEmail(String email, String password) async {
    try {
      print('?? Attempting email sign-in for: ');
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;
      print('? Email sign-in successful: ');
      print('? User email: ');
      return user;
    } on FirebaseAuthException catch (e) {
      print('? Email sign-in error:  - ');
      return null;
    } catch (e) {
      print('? Email sign-in error: ');
      return null;
    }
  }

  // Register with email and password
  Future<User?> registerWithEmail(String email, String password) async {
    try {
      print('?? Attempting email registration for: ');
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;
      print('? Email registration successful: ');
      
      // Create user document in Firestore
      if (user != null) {
        await createUserDocument(user);
      }
      
      return user;
    } on FirebaseAuthException catch (e) {
      print('? Email registration error:  - ');
      return null;
    } catch (e) {
      print('? Email registration error: ');
      return null;
    }
  }

  // Create user document in Firestore
  Future<void> createUserDocument(User user) async {
    try {
      final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
      
      // Check if document already exists
      final docSnapshot = await userRef.get();
      
      if (!docSnapshot.exists) {
        await userRef.set({
          'uid': user.uid,
          'email': user.email,
          'createdAt': FieldValue.serverTimestamp(),
          'vehicleType': 'Car',
          'breakReminder': true,
        });
        print('? User document created in Firestore');
      }
    } catch (e) {
      print('? Error creating user document: ');
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      print('?? Signing out...');
      await _auth.signOut();
      print('? Sign out successful');
    } catch (e) {
      print('? Sign out error: ');
    }
  }

  // REMOVED: Anonymous sign in method
}
