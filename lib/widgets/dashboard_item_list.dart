import 'package:flutter/material.dart';

class DashboardItemList extends StatelessWidget {
  final List<String> items;
  final void Function(int)? onTap; // Added onTap callback

  const DashboardItemList({Key? key, required this.items, this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return ListTile(
          title: Text(items[index]),
          onTap: onTap != null ? () => onTap!(index) : null, // Call onTap with index
        );
      },
    );
  }
}