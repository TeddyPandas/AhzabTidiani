
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/silsila.dart';
import '../models/silsila_lineage.dart';

final silsilaProvider = ChangeNotifierProvider<SilsilaProvider>((ref) {
  return SilsilaProvider(Supabase.instance.client);
});

class SilsilaProvider with ChangeNotifier {
  final SupabaseClient _supabaseClient;
  List<Silsila> _silsilas = [];
  Map<String, List<SilsilaLineage>> _silsilaLineages = {};

  SilsilaProvider(this._supabaseClient);

  List<Silsila> get silsilas => _silsilas;

  List<SilsilaLineage> getSilsilaLineages(String silsilaId) {
    return _silsilaLineages[silsilaId] ?? [];
  }

  Future<void> fetchSilsilas() async {
    try {
      final response = await _supabaseClient
          .from('silsilas')
          .select()
          .order('created_at', ascending: false);
      _silsilas = response.map((json) => Silsila.fromJson(json)).toList();
      notifyListeners();
    } catch (error) {
      debugPrint('Error fetching silsilas: $error');
      rethrow;
    }
  }

  Future<Silsila?> fetchSilsilaById(String silsilaId) async {
    try {
      final response = await _supabaseClient
          .from('silsilas')
          .select()
          .eq('id', silsilaId)
          .single();
      return Silsila.fromJson(response);
    } catch (error) {
      debugPrint('Error fetching silsila by ID: $error');
      return null;
    }
  }

  Future<Silsila> createSilsila(String name, {String? description}) async {
    try {
      final response = await _supabaseClient.from('silsilas').insert({
        'user_id': _supabaseClient.auth.currentUser!.id,
        'name': name,
        'description': description,
      }).select().single();
      final newSilsila = Silsila.fromJson(response);
      _silsilas.insert(0, newSilsila);
      notifyListeners();
      return newSilsila;
    } catch (error) {
      debugPrint('Error creating silsila: $error');
      rethrow;
    }
  }

  Future<void> updateSilsila(Silsila silsila) async {
    try {
      await _supabaseClient
          .from('silsilas')
          .update(silsila.toJson())
          .eq('id', silsila.id);
      final index = _silsilas.indexWhere((s) => s.id == silsila.id);
      if (index != -1) {
        _silsilas[index] = silsila;
        notifyListeners();
      }
    } catch (error) {
      debugPrint('Error updating silsila: $error');
      rethrow;
    }
  }

  Future<void> deleteSilsila(String silsilaId) async {
    try {
      await _supabaseClient.from('silsilas').delete().eq('id', silsilaId);
      _silsilas.removeWhere((s) => s.id == silsilaId);
      _silsilaLineages.remove(silsilaId);
      notifyListeners();
    } catch (error) {
      debugPrint('Error deleting silsila: $error');
      rethrow;
    }
  }

  Future<void> fetchSilsilaLineage(String silsilaId) async {
    try {
      final response = await _supabaseClient
          .from('silsila_lineages')
          .select('*, teacher:teacher_id(profiles(username)), student:student_id(profiles(username)))')
          .eq('silsila_id', silsilaId);

      _silsilaLineages[silsilaId] =
          response.map((json) => SilsilaLineage.fromJson(json)).toList();
      notifyListeners();
    } catch (error) {
      debugPrint('Error fetching silsila lineage: $error');
      rethrow;
    }
  }

  Future<SilsilaLineage> addSilsilaLineageNode(
      String silsilaId, String teacherId, String studentId) async {
    try {
      final response = await _supabaseClient.from('silsila_lineages').insert({
        'silsila_id': silsilaId,
        'teacher_id': teacherId,
        'student_id': studentId,
      }).select('*, teacher:teacher_id(profiles(username)), student:student_id(profiles(username)))').single();
      final newLineage = SilsilaLineage.fromJson(response);
      _silsilaLineages.update(
        silsilaId,
        (list) => [...list, newLineage],
        ifAbsent: () => [newLineage],
      );
      notifyListeners();
      return newLineage;
    } catch (error) {
      debugPrint('Error adding silsila lineage node: $error');
      rethrow;
    }
  }

  Future<void> removeSilsilaLineageNode(String lineageId) async {
    try {
      await _supabaseClient
          .from('silsila_lineages')
          .delete()
          .eq('id', lineageId);
      _silsilaLineages.forEach((silsilaId, lineages) {
        lineages.removeWhere((lineage) => lineage.id == lineageId);
      });
      notifyListeners();
    } catch (error) {
      debugPrint('Error removing silsila lineage node: $error');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    try {
      final response = await _supabaseClient
          .from('profiles')
          .select('id, username')
          .ilike('username', '%$query%')
          .limit(10);
      return response;
    } catch (error) {
      debugPrint('Error searching users: $error');
      rethrow;
    }
  }
}
