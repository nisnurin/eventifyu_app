import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'app_exception.dart';

/// Converts any exception into a plain-language message.
/// HCI: "help users recognise, diagnose, and recover from errors".
class ErrorMessages {
  ErrorMessages._();

  static String from(Object error) {
    if (error is AppException) return error.message;

    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'That email address does not look right.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Email or password is incorrect.';
        case 'email-already-in-use':
          return 'An account already exists for this email. Try signing in.';
        case 'weak-password':
          return 'Password is too weak. Use at least 6 characters.';
        case 'network-request-failed':
          return 'No internet connection. Check your network and try again.';
        case 'too-many-requests':
          return 'Too many attempts. Please wait a moment and try again.';
        default:
          return 'Authentication failed (${error.code}).';
      }
    }

    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'You do not have permission to do that.';
        case 'unavailable':
          return 'Service unavailable. Check your connection and retry.';
        default:
          return 'Server error (${error.code}). Please try again.';
      }
    }

    return 'Something went wrong. Please try again.';
  }
}
