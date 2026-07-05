import 'package:hive/hive.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;

part 'user_model.g.dart';

@HiveType(typeId: 10)
class UserModel extends HiveObject {
  @HiveField(0)
  String uid;

  @HiveField(1)
  String? email;

  @HiveField(2)
  String? phoneNumber;

  @HiveField(3)
  String displayName;

  @HiveField(4)
  String? photoURL;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  DateTime updatedAt;

  @HiveField(7)
  List<String> authProviders;

  @HiveField(8)
  bool emailVerified;

  UserModel({
    required this.uid,
    this.email,
    this.phoneNumber,
    required this.displayName,
    this.photoURL,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? authProviders,
    this.emailVerified = false,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now(),
        authProviders = authProviders ?? [];

  // ==========  Create Map for Firestore ==========
  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'email': email,
      'phoneNumber': phoneNumber,
      'displayName': displayName,
      'photoURL': photoURL,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'authProviders': authProviders,
    };
  }

  // ==========  Firebase User ==========
  factory UserModel.fromFirebaseUser(User firebaseUser) {
    final providers = <String>[];

    //  provider
    for (var info in firebaseUser.providerData) {
      if (info.providerId == 'password') providers.add('email');
      if (info.providerId == 'phone') providers.add('phone');
      if (info.providerId == 'google.com') providers.add('google');
    }

    return UserModel(
      uid: firebaseUser.uid,
      email: firebaseUser.email,
      phoneNumber: firebaseUser.phoneNumber,
      displayName: firebaseUser.displayName ??
          firebaseUser.email?.split('@')[0] ??
          'User',
      photoURL: firebaseUser.photoURL,
      authProviders: providers,
      emailVerified: firebaseUser.emailVerified,
    );
  }

  // ========== Copy ==========
  UserModel copyWith({
    String? uid,
    String? email,
    String? phoneNumber,
    String? displayName,
    String? photoURL,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? authProviders,
    bool? emailVerified,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      displayName: displayName ?? this.displayName,
      photoURL: photoURL ?? this.photoURL,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      authProviders: authProviders ?? this.authProviders,
      emailVerified: emailVerified ?? this.emailVerified,
    );
  }

  @override
  String toString() {
    return 'UserModel(uid: $uid, displayName: $displayName, email: $email)';
  }
}
