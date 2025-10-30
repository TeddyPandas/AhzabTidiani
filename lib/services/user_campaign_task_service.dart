import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';

class SubscriptionException implements Exception {
  final String message;
  SubscriptionException(this.message);
  @override
  String toString() => 'SubscriptionException: $message';
}

class UserCampaignTaskService {
  final SupabaseClient _client;
  UserCampaignTaskService([SupabaseClient? client])
      : _client = client ?? Supabase.instance.client;

  // Simple UUID format validator (IANA/UUID v4-ish pattern)
  bool _looksLikeUuid(String? s) {
    if (s == null) return false;
    final uuidRegExp = RegExp(
        r'^[0-9a-fA-F]{8}\-[0-9a-fA-F]{4}\-[0-9a-fA-F]{4}\-[0-9a-fA-F]{4}\-[0-9a-fA-F]{12}$');
    return uuidRegExp.hasMatch(s);
  }

  /// Appelle la RPC 'register_and_subscribe' côté Supabase.
  /// selections : Map<taskId, quantity>
  Future<void> registerAndSubscribe({
    required String userId,
    required String campaignId,
    required Map<String, int> selections,
  }) async {
    if (selections.isEmpty) return;

    // Validate userId and campaignId before any RPC/DB call
    if (!_looksLikeUuid(userId)) {
      throw SubscriptionException('Invalid user id: $userId');
    }
    if (!_looksLikeUuid(campaignId)) {
      throw SubscriptionException('Invalid campaign id: $campaignId');
    }

    // Validate each task id
    for (final taskId in selections.keys) {
      if (!_looksLikeUuid(taskId)) {
        throw SubscriptionException('Invalid task id: $taskId');
      }
      final qty = selections[taskId];
      if (qty == null || qty <= 0) {
        throw SubscriptionException('Invalid quantity for task $taskId: $qty');
      }
    }

    // Build json array expected by the RPC
    final List<Map<String, dynamic>> tasks = selections.entries
        .map((e) => {'task_id': e.key, 'quantity': e.value})
        .toList();

    try {
      final res = await _client.rpc(
        'register_and_subscribe',
        params: {
          'p_user_id': userId,
          'p_campaign_id': campaignId,
          // send JSON string for jsonb param - Supabase accepts json string for jsonb params
          'p_tasks': jsonEncode(tasks),
        },
      );

      // If RPC returns data, res may be a Map or list depending on Supabase version
      // We consider the call successful if no PostgrestException was thrown.
      return;
    } on PostgrestException catch (e) {
      // Ensure we pass a String to SubscriptionException; PostgrestException.message
      // may be non-string or non-nullable, so convert to String safely.
      final msg = e.message is String ? e.message as String : e.toString();
      throw SubscriptionException(msg);
    } catch (e) {
      throw SubscriptionException(e.toString());
    }
  }
}

/// Minimal UserCampaignTask model included inline to avoid missing import errors.
/// Adjust fields/types as needed to match your database schema.
class UserCampaignTask {
  final String? id;
  final String userId;
  final String campaignId;
  final String taskId;
  final int subscribedQuantity;
  final int completedQuantity;
  final DateTime? joinedDate;
  final bool isCompleted;

  UserCampaignTask({
    this.id,
    required this.userId,
    required this.campaignId,
    required this.taskId,
    required this.subscribedQuantity,
    required this.completedQuantity,
    this.joinedDate,
    required this.isCompleted,
  });

  factory UserCampaignTask.fromJson(Map<String, dynamic> json) {
    return UserCampaignTask(
      id: json['id']?.toString(),
      userId: json['user_id'] as String,
      campaignId: json['campaign_id'] as String,
      taskId: json['task_id'] as String,
      subscribedQuantity: (json['subscribed_quantity'] ?? 0) as int,
      completedQuantity: (json['completed_quantity'] ?? 0) as int,
      joinedDate: json['joined_date'] != null
          ? DateTime.tryParse(json['joined_date'])
          : null,
      isCompleted: (json['is_completed'] ?? false) as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'campaign_id': campaignId,
      'task_id': taskId,
      'subscribed_quantity': subscribedQuantity,
      'completed_quantity': completedQuantity,
      'joined_date': joinedDate?.toIso8601String(),
      'is_completed': isCompleted,
    };
  }
}
