import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/action_log_item.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // handles creating a new account with email and password
  Future<UserCredential> register(email, password) async {
    final userCred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    await _createOrUpdateUserDoc(userCred.user!.uid, email);
    return userCred;
  }

  // logs in a user with email and password
  Future<UserCredential> login(email, password) async {
    final userCred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    await _createOrUpdateUserDoc(userCred.user!.uid, email);
    return userCred;
  }

  // logs the current user out
  Future<void> logOut() async => await _auth.signOut();

  // listens for authentication changes
  Stream<User?> getAuthUser() => _auth.authStateChanges();

  // returns the current logged in user if any
  User? getCurrentUser() => _auth.currentUser;

  // sends a password reset email
  Future<void> forgotPassword(email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // changes the current user password
  Future<void> changePassword(newPassword) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'no-user', message: 'No user is currently signed in.');
    }
    await user.updatePassword(newPassword);
  }

  // sends a verification email to the current user
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) {
      debugPrint('No user signed in');
      return;
    }
    if (user.emailVerified) {
      debugPrint('User already verified');
      return;
    }
    try {
      await user.sendEmailVerification();
      debugPrint('Verification email sent');
    } catch (e) {
      debugPrint('Error sending verification email: $e');
    }
  }

  // checks if the current user's email is verified
  Future<bool> checkEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    return user.emailVerified;
  }

  // handles google sign in
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn(
        clientId: '546246297842-msjp74deia4ru352itd72ei4n89k5uej.apps.googleusercontent.com',
      ).signIn();

      if (googleUser == null) return null;

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCred = await _auth.signInWithCredential(credential);
      await _createOrUpdateUserDoc(userCred.user!.uid, userCred.user!.email ?? '');
      return userCred;
    } catch (e) {
      debugPrint('Google Sign-In failed: $e');
      return null;
    }
  }

  // verifies a phone number and handles otp flow
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required void Function(PhoneAuthCredential) verificationCompleted,
    required void Function(FirebaseAuthException) verificationFailed,
    required void Function(String, int?) codeSent,
    required void Function(String) codeAutoRetrievalTimeout,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: verificationCompleted,
      verificationFailed: verificationFailed,
      codeSent: codeSent,
      codeAutoRetrievalTimeout: codeAutoRetrievalTimeout,
    );
  }

  // signs in a user using phone verification id and sms code
  Future<UserCredential?> signInWithPhoneNumber(String verificationId, String smsCode) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      return await _auth.signInWithCredential(credential);
    } catch (e) {
      debugPrint('Sign in with phone number failed: $e');
      return null;
    }
  }

  // creates or updates a user document in firestore
  Future<void> _createOrUpdateUserDoc(String uid, String email) async {
    final userDoc = _firestore.collection('users').doc(uid);
    await userDoc.set({
      'email': email,
      'totalCO2Saved': 0,
      'totalActionsLogged': 0,
    }, SetOptions(merge: true));
  }

  // adds a new action log to firestore and updates user stats
  Future<void> addActionLog({
    required String title,
    required String description,
    required String category,
    required String action,
    required double co2Saved,
    required DateTime date,
  }) async {
    final userId = _auth.currentUser!.uid;

    await _firestore.collection('action_logs').add({
      'userId': userId,
      'title': title,
      'description': description,
      'category': category,
      'action': action,
      'CO2Saved': co2Saved,
      'date': date,
    });

    final userDoc = _firestore.collection('users').doc(userId);
    await userDoc.update({
      'totalCO2Saved': FieldValue.increment(co2Saved),
      'totalActionsLogged': FieldValue.increment(1),
    });
  }

  // gets action logs sorted by date 
  Stream<List<ActionLogItem>> getActionLogsSortedByDate(bool descending) {
    final userId = _auth.currentUser!.uid;
    return _firestore
        .collection('action_logs')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: descending) //newest to oldest
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              return ActionLogItem(
                id: doc.id,
                userId: data['userId'] ?? '',
                title: data['title'] ?? '',
                description: data['description'] ?? '', 
                category: data['category'] ?? '',
                action: data['action'] ?? '',
                co2Saved: (data['CO2Saved'] ?? 0).toDouble(),
                date: (data['date'] as Timestamp).toDate(),
              );
            }).toList());
  }

  // filters logs by a list of categories and sorts them by date (**Select with filter criteria (other than identifier)
  Stream<List<ActionLogItem>> filterByCategoriesSortedByDate(List<String> categories, bool descending) {
    final userId = _auth.currentUser!.uid;
    return _firestore
        .collection('action_logs')
        .where('userId', isEqualTo: userId) //not doc id
        .where('category', whereIn: categories) //**This is multiple criteria for the same field (category).
        .orderBy('date', descending: descending)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              return ActionLogItem(
                id: doc.id,
                userId: data['userId'] ?? '',
                title: data['title'] ?? '',
                description: data['description'] ?? '',
                category: data['category'] ?? '',
                action: data['action'] ?? '',
                co2Saved: (data['CO2Saved'] ?? 0).toDouble(),
                date: (data['date'] as Timestamp).toDate(),
              );
            }).toList()); //converts all the objects into a list
  }

  // filters logs by one category and minimum co2 saved, sorted by date (Select with multiple filter criteria (different fields))
  Stream<List<ActionLogItem>> filterByCategoryAndCO2SortedByDate(String category, double minCO2, bool descending) {
    final userId = _auth.currentUser!.uid;
    return _firestore
        .collection('action_logs')
        .where('userId', isEqualTo: userId)
        .where('category', isEqualTo: category)
        .where('CO2Saved', isGreaterThanOrEqualTo: minCO2)
        .orderBy('date', descending: descending)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              return ActionLogItem(
                id: doc.id,
                userId: data['userId'] ?? '',
                title: data['title'] ?? '',
                description: data['description'] ?? '',
                category: data['category'] ?? '',
                action: data['action'] ?? '',
                co2Saved: (data['CO2Saved'] ?? 0).toDouble(),
                date: (data['date'] as Timestamp).toDate(),
              );
            }).toList());
  }

  // updates an existing action log
  Future<void> updateActionLog(
    String id, {
    required String title,
    required String description,
    required String category,
    required String action,
    required double co2Saved,
    required DateTime date,
  }) async {
    await _firestore.collection('action_logs').doc(id).update({
      'title': title,
      'description': description,
      'category': category,
      'action': action,
      'CO2Saved': co2Saved,
      'date': date,
    });
  }

  // deletes an action log and updates user totals
  Future<void> deleteActionLog(String id, double co2Saved) async {
    final userId = _auth.currentUser!.uid;
    await _firestore.collection('action_logs').doc(id).delete();
    await _firestore.collection('users').doc(userId).update({
      'totalCO2Saved': FieldValue.increment(-co2Saved),
      'totalActionsLogged': FieldValue.increment(-1),
    });
  }

  // calculates total co2 saved for the current user
  Future<double> getTotalCO2Saved() async {
    final userId = _auth.currentUser!.uid;
    final querySnapshot = await _firestore.collection('action_logs').where('userId', isEqualTo: userId).get();

    double total = querySnapshot.docs.fold(0.0, (sum, doc) { //starting with 0 and it reduce collection to a singe value by adding each doc and iterating trhough it
      final co2Saved = doc['CO2Saved'];
      if (co2Saved is int) {
        return sum + co2Saved.toDouble();
      } else if (co2Saved is double) {
        return sum + co2Saved;
      } else {
        return sum;
      }
    });

    return total;
  }

  // gets all action logs without sorting
  Stream<List<ActionLogItem>> getAllActionLogs() {
    final userId = _auth.currentUser!.uid;
    return _firestore
        .collection('action_logs')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) { //query snapshot first then iterate through each ==> returns
              final data = doc.data();
              return ActionLogItem(
                id: doc.id,
                userId: data['userId'] ?? '',
                title: data['title'] ?? '',
                description: data['description'] ?? '', //if value null use empty string
                category: data['category'] ?? '',
                action: data['action'] ?? '',
                co2Saved: (data['CO2Saved'] ?? 0).toDouble(),
                date: (data['date'] as Timestamp).toDate(),
              );
            }).toList());//converts it to a list
  }
}
