import 'package:flutter/material.dart';
import 'package:zikr_app/models/task.dart';
import 'package:zikr_app/models/campaign.dart';

/// Dialogue qui affiche les tâches d'une campagne et permet de sélectionner
/// une ou plusieurs tâches avec la quantité souhaitée pour chacune.
///
/// Retourne Map<String /* taskId */, int /* quantity */> si l'utilisateur confirme,
/// ou `null` si l'utilisateur annule.
class SubscribeDialog extends StatefulWidget {
  final Campaign campaign;

  const SubscribeDialog({Key? key, required this.campaign}) : super(key: key);

  @override
  State<SubscribeDialog> createState() => _SubscribeDialogState();
}

class _SubscribeDialogState extends State<SubscribeDialog> {
  final Map<String, bool> _selected = {};
  final Map<String, TextEditingController> _controllers = {};
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    for (final task in widget.campaign.tasks) {
      final id = _taskId(task);
      _selected[id] = false;
      _controllers[id] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _taskName(dynamic task) {
    try {
      if (task is Task) return task.name;
      if (task is Map) return (task['name'] ?? '').toString();
      return task.name?.toString() ?? '';
    } catch (_) {
      return task.toString();
    }
  }

  String _taskId(dynamic task) {
    try {
      if (task is Task) return task.id;
      if (task is Map) return (task['id'] ?? '').toString();
      return task.id?.toString() ?? '';
    } catch (_) {
      return task.toString();
    }
  }

  int _taskRemaining(dynamic task) {
    try {
      if (task is Task) {
        // adapt to your Task model field name; use dynamic access to avoid analyzer errors
        try {
          final dynamic d = task as dynamic;
          final val =
              d.remainingNumber ?? d.remaining_number ?? d.remaining ?? 0;
          if (val is int) return val;
          if (val is String) return int.tryParse(val) ?? 0;
          return 0;
        } catch (_) {
          // if dynamic access fails, fall through to return 0
        }
      }
      if (task is Map) {
        final val = task['remaining_number'] ??
            task['remainingNumber'] ??
            task['remaining'] ??
            0;
        if (val is int) return val;
        if (val is String) return int.tryParse(val) ?? 0;
        return 0;
      }
    } catch (_) {}
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Subscribe to "${widget.campaign.name}"'),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: widget.campaign.tasks.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final task = widget.campaign.tasks[index];
              final id = _taskId(task);
              final name = _taskName(task);
              final remaining = _taskRemaining(task);
              final controller = _controllers[id]!;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Checkbox(
                    value: _selected[id],
                    onChanged: (v) {
                      setState(() => _selected[id] = v ?? false);
                      if (v == false) controller.text = '';
                    },
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text('Remaining: $remaining',
                            style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 110,
                    child: TextFormField(
                      controller: controller,
                      keyboardType: TextInputType.number,
                      enabled: _selected[id],
                      decoration: const InputDecoration(
                        labelText: 'Quantity',
                        isDense: true,
                      ),
                      validator: (v) {
                        if (_selected[id] == true) {
                          if (v == null || v.isEmpty) return 'Required';
                          final q = int.tryParse(v);
                          if (q == null || q <= 0) return 'Positive number';
                          if (q > remaining) return 'Max $remaining';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState?.validate() != true) return;

            final Map<String, int> selections = {};
            for (final task in widget.campaign.tasks) {
              final id = _taskId(task);
              if (_selected[id] == true) {
                final raw = _controllers[id]!.text;
                final q = int.tryParse(raw) ?? 0;
                if (q > 0) selections[id] = q;
              }
            }

            if (selections.isEmpty) {
              // require at least one selection
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content:
                        Text('Please select at least one task and quantity.')),
              );
              return;
            }

            Navigator.of(context).pop(selections);
          },
          child: const Text('Subscribe'),
        ),
      ],
    );
  }
}
