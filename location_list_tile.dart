import 'package:flutter/material.dart';
import '../models/route_model.dart';

class LocationListTile extends StatelessWidget {
  final LocationPoint location;
  final int index;
  final bool isSelected;
  final VoidCallback onTap;

  const LocationListTile({
    super.key,
    required this.location,
    required this.index,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      color: isSelected ? Colors.blue.shade50 : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isSelected ? Colors.blue : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isSelected ? Colors.blue : Colors.grey.shade300,
          foregroundColor: isSelected ? Colors.white : Colors.black87,
          child: Text('${index + 1}'),
        ),
        title: Text(
          location.name,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        subtitle: Text(location.description),
        trailing: const Icon(Icons.location_on_outlined),
        onTap: onTap,
      ),
    );
  }
}
