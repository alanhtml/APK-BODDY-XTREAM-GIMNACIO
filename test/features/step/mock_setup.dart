import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:bodyxtream/services/auth_service.dart';
import 'package:bodyxtream/providers/auth_provider.dart';

final mockAuth = MockFirebaseAuth();
final mockFirestore = FakeFirebaseFirestore();
final testAuthService = AuthService(auth: mockAuth, db: mockFirestore);
AuthProvider createTestAuthProvider() => AuthProvider(authService: testAuthService);
