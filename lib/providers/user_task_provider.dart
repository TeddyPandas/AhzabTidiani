import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zikr_app/services/notification_service.dart';
import 'package:zikr_app/services/wearable_service.dart';
import 'package:zikr_app/models/task.dart';

final userTaskProvider = StateNotifierProvider.family<UserTaskNotifier, AsyncValue<Task?>, String>(
  (ref, taskId) => UserTaskNotifier(taskId),
);

class UserTaskNotifier extends StateNotifier<AsyncValue<Task?>>{
  final String taskId;
  final _supabase = Supabase.instance.client;

  UserTaskNotifier(this.taskId) : super(const AsyncValue.loading()) {
    _loadUserTask();
  }

  // Load the user's task from the database
  Future<void> _loadUserTask() async {
    try {
      final response = await _supabase
          .from('user_tasks')
          .select()
          .eq('task_id', taskId)
          .eq('user_id', _supabase.auth.currentUser!.id)
          .single();
      final userTask = Task.fromJson(response);
      state = AsyncValue.data(userTask);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  // Mark a task as completed
  Future<void> completeTask() async {
    try {
      await _supabase
          .from('user_tasks')
          .update({'is_completed': true})
          .eq('id', state.value!.userTaskId)
          .eq('user_id', _supabase.auth.currentUser!.id);

      _loadUserTask();
    } catch (e) {}
  }

  // Schedule a reminder for a task
  Future<void> scheduleReminder(DateTime reminderTime) async {
    try {
      final taskValue = state.value;
      if (taskValue != null) {        
        await NotificationService().scheduleNotification(
          id: taskValue.id.hashCode,
          title: 'Zikr Reminder',
          body: 'Time to complete your Zikr task: ${taskValue.name}',
          scheduledDate: reminderTime,
        );
      }      
    } catch (e) {
      print('Error scheduling reminder: $e');
    }
  }

  // Increment the Zikr count for a task
  Future<void> incrementZikrCount() async {
    try {
      final userTask = state.value;
      if (userTask != null) {
        await _supabase.from('user_tasks').update({'number_completed': userTask.numberCompleted + 1}).eq('id', userTask.id);
        _loadUserTask();
        await WearableService().sendZikrCountToWearable(userTask.numberCompleted + 1);
      }
    } catch (e) {
      print("Error incrementing zikr count: $e");
    }
  }

  Future<void> updateZikrCount(int count) async {
    try {
      final userTask = state.value;
      if (userTask != null) {
        print("Updating zikr count to: $count for task ${userTask.id}");
          await _supabase.from('user_tasks').update({'number_completed': count}).eq('id', userTask.id);
          _loadUserTask();

          // Send updated count to wearable
          await WearableService().sendZikrCountToWearable(count);
        }
    } catch (e) {}
  }

  Future<void> listenToWearableUpdates() async {
    WearableService().wearableStream.listen((count) {
      if (count is int) {
        print("Received wearable update: $count");
        updateZikrCount(count);
      }
    });
  }
}

