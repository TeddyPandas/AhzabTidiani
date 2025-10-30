import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import Riverpod
import '../providers/silsila_provider.dart';
import '../models/silsila.dart';
import 'silsila_details_screen.dart'; // We will create this next

class SilsilaScreen extends ConsumerStatefulWidget {
  // Change to ConsumerStatefulWidget
  static const routeName = '/silsila';

  const SilsilaScreen({super.key});

  @override
  ConsumerState<SilsilaScreen> createState() =>
      _SilsilaScreenState(); // Change to ConsumerState
}

class _SilsilaScreenState extends ConsumerState<SilsilaScreen> {
  late Future<void> _fetchSilsilasFuture;

  @override
  void initState() {
    super.initState();
    _fetchSilsilasFuture = ref
        .read(silsilaProvider)
        .fetchSilsilas(); // Use ref.read for initial fetch
  }

  Future<void> _createSilsila(BuildContext context) async {
    String name = '';
    String? description;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create New Silsila'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Silsila Name'),
              onChanged: (value) {
                name = value;
              },
            ),
            TextField(
              decoration:
                  const InputDecoration(labelText: 'Description (Optional)'),
              onChanged: (value) {
                description = value;
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (name.isNotEmpty) {
                await ref.read(silsilaProvider).createSilsila(name,
                    description: description); // Use ref.read
                Navigator.of(ctx).pop();
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Silsilas'),
      ),
      body: FutureBuilder(
        future: _fetchSilsilasFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else {
            final silsilaNotifier = ref.watch(
                silsilaProvider); // Corrected: Use a different local variable name
            if (silsilaNotifier.silsilas.isEmpty) {
              return const Center(
                child: Text('No Silsilas created yet. Start by adding one!'),
              );
            }
            return ListView.builder(
              itemCount: silsilaNotifier.silsilas.length,
              itemBuilder: (ctx, i) {
                final silsila = silsilaNotifier.silsilas[i];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(silsila.name),
                    subtitle: silsila.description != null &&
                            silsila.description!.isNotEmpty
                        ? Text(silsila.description!)
                        : null,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () async {
                        await ref
                            .read(silsilaProvider)
                            .deleteSilsila(silsila.id); // Use ref.read
                      },
                    ),
                    onTap: () {
                      Navigator.of(context).pushNamed(
                        SilsilaDetailsScreen.routeName,
                        arguments: silsila.id,
                      );
                    },
                  ),
                );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _createSilsila(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
