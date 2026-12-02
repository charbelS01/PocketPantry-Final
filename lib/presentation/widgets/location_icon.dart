import 'package:flutter/material.dart';

import '../../domain/storage_location.dart';

/// The icon shown next to each storage location (Rule C).
IconData locationIcon(StorageLocation location) {
  return switch (location) {
    StorageLocation.fridge => Icons.kitchen_outlined,
    StorageLocation.freezer => Icons.ac_unit,
    StorageLocation.pantry => Icons.shelves,
  };
}

/// A round badge with the location icon, used in the list and detail screen.
class LocationAvatar extends StatelessWidget {
  const LocationAvatar({super.key, required this.location, this.radius = 22});

  final StorageLocation location;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.secondaryContainer,
      foregroundColor: colors.onSecondaryContainer,
      child: Icon(locationIcon(location), size: radius),
    );
  }
}
