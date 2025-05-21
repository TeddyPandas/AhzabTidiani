import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zikr_app/database_constants.dart';

Future<List<String>> getUserBadges(SupabaseClient client, String userId) async {
  try {
    final response = await client // Removed .execute()
        .from(DatabaseConstants.userBadgesTable)
        .select(DatabaseConstants.badgesColumn)
        .eq(DatabaseConstants.userIdColumn, userId);

    return (response as List).map((e) => (e as Map)[DatabaseConstants.badgesColumn] as String).toList(); // Directly map and return
  } catch (e) {
    throw Exception('Error fetching user badges: $e');
  }
}