import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zikr_app/models/silsila.dart';

final silsilaProvider = FutureProvider.autoDispose<List<Silsila>>((ref) async {
  final supabase = Supabase.instance.client;
  final userId = supabase.auth.currentUser!.id;

  final response = await supabase
      .from('silsila')
      .select()
      .eq('user_id', userId)
      .order('created_at', ascending: true);

  final silsilaList = (response as List).map((e) => Silsila.fromMap(e)).toList();
  return silsilaList;
});

final addSilsilaProvider =
    FutureProvider.autoDispose.family<void, String>((ref, teacherId) async {
  final supabase = Supabase.instance.client;
  final userId = supabase.auth.currentUser!.id;

  await supabase.from('silsila').insert({
    'user_id': userId,
    'teacher_id': teacherId,
  });

  ref.refresh(silsilaProvider);
});

final silsilaChainProvider = FutureProvider.autoDispose.family<List<Silsila>, String>((ref, userId) async {
  final supabase = Supabase.instance.client;

  final response = await supabase.rpc(
    'get_silsila_chain',
    params: {'user_id_input': userId},
  );

  final silsilaList = (response as List).map((e) => Silsila.fromMap(e)).toList();
  return silsilaList;
});
