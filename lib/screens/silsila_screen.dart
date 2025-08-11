import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphview/GraphView.dart';
import 'package:zikr_app/models/profile.dart';
import 'package:zikr_app/providers/auth_provider.dart';
import 'package:zikr_app/providers/silsila_provider.dart';
import 'package:zikr_app/screens/user_search_screen.dart';

class SilsilaScreen extends ConsumerWidget {
  final Graph graph = Graph();
  BuchheimWalkerConfiguration builder = BuchheimWalkerConfiguration();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final silsilaChainAsync = ref.watch(silsilaChainProvider(currentUser!.uid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Silsila'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final selectedProfile = await Navigator.of(context).push<Profile>(
                MaterialPageRoute(
                  builder: (context) => const UserSearchScreen(),
                ),
              );
              if (selectedProfile != null) {
                ref.read(addSilsilaProvider(selectedProfile.id));
              }
            },
          ),
        ],
      ),
      body: silsilaChainAsync.when(
        data: (silsilaChain) {
          if (silsilaChain.isEmpty) {
            return const Center(child: Text('Your Silsila is empty.'));
          }

          final nodes = <String, Node>{};

          for (final silsila in silsilaChain) {
            nodes.putIfAbsent(silsila.userId, () => Node.Id(silsila.userId));
            nodes.putIfAbsent(silsila.teacherId, () => Node.Id(silsila.teacherId));
            graph.addEdge(nodes[silsila.userId]!, nodes[silsila.teacherId]!);
          }

          builder
            ..siblingSeparation = (100)
            ..levelSeparation = (150)
            ..subtreeSeparation = (150)
            ..orientation = (BuchheimWalkerConfiguration.ORIENTATION_TOP_BOTTOM);

          return InteractiveViewer(
            constrained: false,
            boundaryMargin: const EdgeInsets.all(100),
            minScale: 0.01,
            maxScale: 5.6,
            child: GraphView(
              graph: graph,
              algorithm: BuchheimWalkerAlgorithm(builder, TreeEdgeRenderer(builder)),
              paint: Paint()
                ..color = Colors.green
                ..strokeWidth = 1
                ..style = PaintingStyle.stroke,
              builder: (Node node) {
                String a = node.key!.value as String;
                final userProfile = ref.watch(userProfileProvider(a));
                return userProfile.when(
                  data: (profile) => Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.blue,
                    ),
                    child: Text(profile?.displayName ?? '...'),
                  ),
                  loading: () => const CircularProgressIndicator(),
                  error: (error, stack) => const Icon(Icons.error),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
