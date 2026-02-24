import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_provider.g.dart';

@Riverpod(keepAlive: true)
Stream<User?> authState(AuthStateRef ref) {
  return FirebaseAuth.instance.authStateChanges();
}

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  bool build() {
    return false; // represents loading/working state
  }

  Future<void> login(String email, String password) async {
    state = true;
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        // ONLY allow auto-provisioning for exactly the designated test account.
        if (email.toLowerCase() == 'admin@quickseat.com' && password == 'password123') {
          try {
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
              email: email,
              password: password,
            );
            return; // Successful auto-creation & login
          } on FirebaseAuthException catch (creationError) {
            state = false;
            if (creationError.code == 'email-already-in-use') {
              throw Exception('User exists but you entered an incorrect password.');
            }
            throw creationError;
          } catch (innerE) {
            state = false;
            throw innerE;
          }
        } else {
          state = false;
          throw Exception('Invalid email or password. Please check your credentials.');
        }
      } else {
        state = false;
        throw e;
      }
    } catch (e) {
      state = false;
      throw e;
    }
    state = false;
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
  }
}
