import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zikr_app/providers/silsila_provider.dart';
import 'package:zikr_app/providers/auth_provider.dart';

class SilsilaScreen extends ConsumerWidget {
  final _teacherIdController = TextEditingController();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final silsilaAsync = ref.watch(silsilaProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Silsila'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _teacherIdController,
                    decoration: InputDecoration(
                      labelText: 'Teacher ID',
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.add),
                  onPressed: () {
                    ref.read(addSilsilaProvider(_teacherIdController.text));
                    _teacherIdController.clear();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: silsilaAsync.when(
              data: (silsilaList) {
                if (silsilaList.isEmpty) {
                  return Center(
                    child: Text('Your Silsila is empty.'),
                  );
                }
                return ListView.builder(
                  itemCount: silsilaList.length,
                  itemBuilder: (context, index) {
                    final silsila = silsilaList[index];
                    final teacherProfile = ref.watch(userProfileProvider(silsila.teacherId));

                    return teacherProfile.when(
                      data: (teacher) {
                        return ListTile(
                          title: Text(teacher?.displayName ?? 'Loading...'),
                          subtitle: Text('Added on: ${silsila.createdAt}'),
                        );
                      },
                      loading: () => ListTile(title: Text('Loading...')),
                      error: (error, stack) => ListTile(title: Text('Error')),
                    );
                  },
                );
              },
              loading: () => Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Error: $error')),
            ),
          ),
        ],
      ),
    );
  }
}
