import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import Riverpod
import 'package:graphview/GraphView.dart'; // Using graphview for visualization
import '../providers/silsila_provider.dart';
import '../models/silsila_lineage.dart';
import '../models/silsila.dart'; // Import the Silsila model

class SilsilaDetailsScreen extends ConsumerStatefulWidget {
  // Change to ConsumerStatefulWidget
  static const routeName = '/silsila-details';
  final String silsilaId;

  const SilsilaDetailsScreen({super.key, required this.silsilaId});

  @override
  ConsumerState<SilsilaDetailsScreen> createState() =>
      _SilsilaDetailsScreenState(); // Change to ConsumerState
}

class _SilsilaDetailsScreenState extends ConsumerState<SilsilaDetailsScreen> {
  late Future<void> _fetchSilsilaLineageFuture;
  Silsila? _currentSilsila; // Added to store the current Silsila
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  String? _selectedTeacherId;
  String? _selectedStudentId;

  @override
  void initState() {
    super.initState();
    _fetchSilsilaData(); // New method to fetch Silsila data
    _fetchSilsilaLineageFuture = ref
        .read(silsilaProvider)
        .fetchSilsilaLineage(widget.silsilaId); // Use ref.read
  }

  // New method to fetch Silsila data
  Future<void> _fetchSilsilaData() async {
    try {
      final silsila = await ref
          .read(silsilaProvider)
          .fetchSilsilaById(widget.silsilaId); // Use ref.read
      if (mounted) {
        // Check if the widget is still mounted before calling setState
        setState(() {
          _currentSilsila = silsila;
        });
      }
    } catch (e) {
      debugPrint('Error fetching current silsila: $e');
      // Handle error, maybe show a snackbar
    }
  }

  Future<void> _searchUsers(String query) async {
    if (query.isEmpty) {
      if (mounted) {
        // Check if the widget is still mounted
        setState(() {
          _searchResults = [];
        });
      }
      return;
    }
    final results =
        await ref.read(silsilaProvider).searchUsers(query); // Use ref.read
    if (mounted) {
      // Check if the widget is still mounted
      setState(() {
        _searchResults = results;
      });
    }
  }

  Future<void> _addSilsilaLineageNode() async {
    if (_selectedTeacherId == null || _selectedStudentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select both a teacher and a student.')),
      );
      return;
    }

    try {
      await ref.read(silsilaProvider).addSilsilaLineageNode(widget.silsilaId,
          _selectedTeacherId!, _selectedStudentId!); // Use ref.read
      if (mounted) {
        // Check if the widget is still mounted
        setState(() {
          _selectedTeacherId = null;
          _selectedStudentId = null;
          _searchController.clear();
          _searchResults = [];
        });
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lineage node added successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add lineage node: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            _currentSilsila?.name ?? 'Silsila Details'), // Display Silsila name
      ),
      body: FutureBuilder(
        future: _fetchSilsilaLineageFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else {
            final silsilaNotifier = ref.watch(
                silsilaProvider); // Corrected: Use a different local variable name
            final lineages =
                silsilaNotifier.getSilsilaLineages(widget.silsilaId);

            // Build graph
            final Graph graph = Graph(); // Reverted to default constructor
            final Map<String, Node> nodes = {};

            // Add nodes
            for (var lineage in lineages) {
              if (!nodes.containsKey(lineage.teacherId)) {
                nodes[lineage.teacherId] = Node.Id(lineage.teacherId);
                graph.addNode(nodes[lineage.teacherId]!);
              }
              if (!nodes.containsKey(lineage.studentId)) {
                nodes[lineage.studentId] = Node.Id(lineage.studentId);
                graph.addNode(nodes[lineage.studentId]!);
              }
            }

            // Add edges
            for (var lineage in lineages) {
              graph.addEdge(
                nodes[lineage.teacherId]!,
                nodes[lineage.studentId]!,
                paint: Paint()..color = Colors.blue,
              );
            }

            final SugiyamaConfiguration config = SugiyamaConfiguration();
            config.levelSeparation = 10;
            config.nodeSeparation = 10;
            config.orientation = SugiyamaConfiguration.ORIENTATION_TOP_BOTTOM;

            final SugiyamaAlgorithm builder = SugiyamaAlgorithm(config);

            return SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      'Silsila Lineage Visualization',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  SizedBox(
                    height: 400, // Fixed height for the graph visualization
                    child: lineages.isEmpty
                        ? const Center(
                            child: Text('No lineage nodes added yet.'))
                        : InteractiveViewer(
                            constrained: false,
                            boundaryMargin: const EdgeInsets.all(20),
                            minScale: 0.1,
                            maxScale: 2.0,
                            child: GraphView(
                              graph: graph,
                              algorithm: builder,
                              builder: (Node node) {
                                final lineageNodeId = node.key!.value as String;
                                String displayName = 'Unknown';
                                // Find if this node is a teacher or a student in any lineage
                                final teacherEntry = lineages.firstWhereOrNull(
                                    (element) =>
                                        element.teacherId == lineageNodeId);
                                if (teacherEntry != null &&
                                    teacherEntry.teacherUsername != null) {
                                  displayName = teacherEntry.teacherUsername!;
                                } else {
                                  final studentEntry =
                                      lineages.firstWhereOrNull((element) =>
                                          element.studentId == lineageNodeId);
                                  if (studentEntry != null &&
                                      studentEntry.studentUsername != null) {
                                    displayName = studentEntry.studentUsername!;
                                  }
                                }

                                return Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade100,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(displayName),
                                );
                              },
                            ),
                          ),
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      'Add New Lineage Node',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8.0, vertical: 0.0),
                    child: Column(
                      children: [
                        TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            labelText: 'Search for Teacher/Student',
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.search),
                              onPressed: () {
                                _searchUsers(_searchController.text);
                              },
                            ),
                          ),
                          onChanged: (value) {
                            _searchUsers(value);
                          },
                        ),
                        if (_searchResults.isNotEmpty)
                          SizedBox(
                            height: 150,
                            child: ListView.builder(
                              itemCount: _searchResults.length,
                              itemBuilder: (ctx, i) {
                                final user = _searchResults[i];
                                return ListTile(
                                  title: Text(user['username']),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ElevatedButton(
                                        onPressed: () {
                                          if (mounted) {
                                            setState(() {
                                              _selectedTeacherId = user['id'];
                                            });
                                          }
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                                content: Text(
                                                    '${user['username']} selected as Teacher')),
                                          );
                                        },
                                        child: const Text('Teacher'),
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton(
                                        onPressed: () {
                                          if (mounted) {
                                            setState(() {
                                              _selectedStudentId = user['id'];
                                            });
                                          }
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                                content: Text(
                                                    '${user['username']} selected as Student')),
                                          );
                                        },
                                        child: const Text('Student'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        const SizedBox(height: 16),
                        Text(
                            'Selected Teacher: ${_selectedTeacherId ?? 'None'}'),
                        Text(
                            'Selected Student: ${_selectedStudentId ?? 'None'}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _addSilsilaLineageNode,
                          child: const Text('Add Lineage Node'),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      'Existing Lineage Nodes',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  if (lineages.isEmpty)
                    const Text('No lineage nodes exist for this Silsila.')
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: lineages.length,
                      itemBuilder: (ctx, i) {
                        final lineage = lineages[i];
                        return ListTile(
                          title: Text(
                              '${lineage.teacherUsername ?? 'Unknown'} -> ${lineage.studentUsername ?? 'Unknown'}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () async {
                              await silsilaNotifier.removeSilsilaLineageNode(
                                  lineage.id); // Use silsilaNotifier
                            },
                          ),
                        );
                      },
                    ),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}

extension ListExtension<T> on List<T> {
  T? firstWhereOrNull(bool Function(T element) test) {
    for (var element in this) {
      if (test(element)) {
        return element;
      }
    }
    return null;
  }
}
