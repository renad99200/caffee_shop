import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:meta/meta.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial());

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? verificationId;
  String? userName;

  String _hashPin(String pin) {
    final bytes = utf8.encode(pin);
    return sha256.convert(bytes).toString();
  }

  Future<void> register({
    required String name,
    required String phone,
  }) async {
    emit(const RegisterLoading());

    userName = name;

    await _auth.verifyPhoneNumber(
      phoneNumber: phone,

      verificationCompleted: (PhoneAuthCredential credential) async {
        await _auth.signInWithCredential(credential);
        emit(const OtpSuccess());
      },

      verificationFailed: (FirebaseAuthException e) {
        emit(RegisterError(e.message ?? "Verification failed"));
      },

      codeSent: (String verId, int? resendToken) {
        verificationId = verId;
        emit(const RegisterOtpSent());
      },

      codeAutoRetrievalTimeout: (String verId) {
        verificationId = verId;
      },
    );
  }

  Future<void> verifyOtp(String otp) async {
    if (verificationId == null) {
      emit(const OtpError("No verification ID"));
      return;
    }

    try {
      emit(const OtpLoading());

      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId!,
        smsCode: otp,
      );

      final userCredential =
          await _auth.signInWithCredential(credential);

      final uid = userCredential.user!.uid;

      final doc =
          await _firestore.collection('users').doc(uid).get();

     
      if (doc.exists && doc.data()!.containsKey('pin')) {
        emit(const LoginSuccess()); // 👈 عنده PIN
      } else {
        emit(const OtpSuccess()); // 👈 يعمل PIN
      }
    } on FirebaseAuthException catch (e) {
      emit(OtpError(e.message ?? "Invalid OTP"));
    } catch (e) {
      emit(OtpError(e.toString()));
    }
  }

  Future<void> createPin(String pin) async {
    try {
      emit(const PinLoading());

      final user = _auth.currentUser;
      if (user == null) {
        emit(const PinError("User not found"));
        return;
      }

      await _firestore.collection('users').doc(user.uid).set({
        'name': userName,
        'phone': user.phoneNumber,
        'pin': _hashPin(pin),
        'uid': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      emit(const PinCreated());
    } catch (e) {
      emit(PinError(e.toString()));
    }
  }


  Future<void> loginSendOtp(String phone) async {
    emit(const LoginLoading());

    try {
      // ✅ check user exists
      final result = await _firestore
          .collection('users')
          .where('phone', isEqualTo: phone)
          .limit(1)
          .get();

      if (result.docs.isEmpty) {
        emit(const LoginError("Phone number not registered"));
        return;
      }

      await _auth.verifyPhoneNumber(
        phoneNumber: phone,

        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
          emit(const LoginOtpSent());
        },

        verificationFailed: (FirebaseAuthException e) {
          emit(LoginError(e.message ?? "Verification failed"));
        },

        codeSent: (String verId, int? resendToken) {
          verificationId = verId;
          emit(const LoginOtpSent());
        },

        codeAutoRetrievalTimeout: (String verId) {
          verificationId = verId;
        },
      );
    } catch (e) {
      emit(LoginError(e.toString()));
    }
  }

  Future<void> loginWithPin(String pin) async {
    try {
      emit(const LoginLoading());

      final user = _auth.currentUser;
      if (user == null) {
        emit(const LoginError("Session expired"));
        return;
      }

      final doc =
          await _firestore.collection('users').doc(user.uid).get();

      if (!doc.exists) {
        emit(const LoginError("User not found"));
        return;
      }

      final storedPin = doc.data()?['pin'];
      final inputHash = _hashPin(pin);

      if (storedPin == inputHash) {
        emit(const LoginSuccess());
      } else {
        emit(const LoginError("Wrong PIN"));
      }
    } catch (e) {
      emit(LoginError(e.toString()));
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    emit(const AuthInitial());
  }
}