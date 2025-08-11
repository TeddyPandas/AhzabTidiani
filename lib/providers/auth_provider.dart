import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import 'package:zikr_app/models/profile.dart';
import 'package:zikr_app/services/firebase_auth_service.dart';

final firebaseAuthServiceProvider = Provider<FirebaseAuthService>((ref) {
  return FirebaseAuthService();
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthServiceProvider).authStateChanges;
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authStateProvider).asData?.value;
});

final userProfileProvider = FutureProvider.autoDispose.family<Profile?, String>((ref, userId) async {
  final supabaseClient = supabase.Supabase.instance.client;
  final response = await supabaseClient
      .from('profiles')
      .select()
      .eq('id', userId)
      .single();

  if (response == null) {
    return null;
  }
  return Profile.fromMap(response);
});

final userSearchProvider = FutureProvider.autoDispose.family<List<Profile>, String>((ref, query) async {
  if (query.isEmpty) {
    return [];
  }
  final supabaseClient = supabase.Supabase.instance.client;
  final response = await supabaseClient
      .from('profiles')
      .select()
      .ilike('display_name', '%$query%');

  final List<dynamic> data = response as List<dynamic>;
  return data.map((json) => Profile.fromMap(json)).toList();
});
