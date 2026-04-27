import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:get_storage/get_storage.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Sign in with Google
  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return null; // user canceled

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      print('Id token :${googleAuth.accessToken}');
      print('Id token :${googleAuth.idToken}');

      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      print('Id token :${googleAuth.accessToken}');
      print('Id token :${googleAuth.idToken}');

      final User? user = userCredential.user;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        print('This is the doc : $doc');

        if (!doc.exists) {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .set({
                'name': user.displayName ?? '',
                'email': user.email ?? '',
                'phone': user.phoneNumber ?? '',
                'image': user.photoURL ?? '',
              });
        }
      }
      return user;
    } catch (e) {
      print("The error is  $e");
      return null;
    }
  }

  // Signup with email and password

  Future<User?> signupwithEmail(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      // return result.user;
      User? user = result.user;

      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'name': user.displayName,
          'email': user.email,
          'phone': user.phoneNumber,
        });
      }
      return user;
    } catch (e) {
      print('This is ${'The error is $e'}');
      return null;
    }
  }

  // sign in with email and password
  Future<User?> signInwithEmail(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      print('The error is : $e');
      throw e.message ?? 'Login failed';
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
    await GoogleSignIn().signOut();
    await GetStorage().remove('accessToken');
  }
}
