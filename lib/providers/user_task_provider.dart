import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zikr_app/services/notification_service.dart';
import 'package:zikr_app/services/wearable_service.dart';
import 'package:zikr_app/models/task.dart';

final userTaskProvider = StateNotifierProvider.family<UserTaskNotifier, AsyncValue<Task?>, String>(
  (ref, taskId) => UserTaskNotifier(taskId),
);

class UserTaskNotifier extends StateNotifier<AsyncValue<Task?>> {
  final String taskId;
  Task? _mockTask;

  UserTaskNotifier(this.taskId) : super(const AsyncValue.loading()) {
    _loadUserTask();
  }

  Future<void> _loadUserTask() async {
    await Future.delayed(const Duration(milliseconds: 100));
    // In a real app, you'd fetch the task. Here, we create a mock one.
    _mockTask = Task(
      id: taskId,
      name: 'Mock Task $taskId',
      totalNumber: 100,
      remainingNumber: 50,
      dailyGoal: 10,
    );
    state = AsyncValue.data(_mockTask);
  }

  Future<void> completeTask() async {
    // This is a mock implementation.
    // In a real app, you would update the task's status.
    print('Task ${taskId} marked as complete.');
  }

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

  Future<void> incrementZikrCount() async {
    state.whenData((task) {
      if (task != null) {
        final newRemaining = task.remainingNumber - 1;
        _mockTask = Task(
          id: task.id,
          name: task.name,
          totalNumber: task.totalNumber,
          remainingNumber: newRemaining >= 0 ? newRemaining : 0,
          dailyGoal: task.dailyGoal,
        );
        state = AsyncValue.data(_mockTask);
        WearableService().sendZikrCountToWearable(task.totalNumber - _mockTask!.remainingNumber);
      }
    });
  }

  Future<void> updateZikrCount(int count) async {
    state.whenData((task) {
      if (task != null) {
        _mockTask = Task(
          id: task.id,
          name: task.name,
          totalNumber: task.totalNumber,
          remainingNumber: task.totalNumber - count,
          dailyGoal: task.dailyGoal,
        );
        state = AsyncValue.data(_mockTask);
        WearableService().sendZikrCountToWearable(count);
      }
    });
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

