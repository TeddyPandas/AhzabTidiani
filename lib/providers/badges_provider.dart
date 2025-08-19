// This file is now mocked and does not call Supabase.
Future<List<String>> getUserBadges(String userId) async {
  // In a real app, you might check the userId, but for demo mode, we return a fixed list.
  await Future.delayed(const Duration(milliseconds: 100)); // Simulate network delay
  return ['1', '3']; // Corresponds to the mock badges in badge_provider.
}