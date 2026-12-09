import 'package:flutter/material.dart';

import 'package:trippocket/core/widgets/empty_state_widget.dart';
import 'package:trippocket/core/widgets/section_heading.dart';

/// Foundation screen for Saved Places.
class PlacesScreen extends StatelessWidget {
  const PlacesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            title: 'Saved Places',
            subtitle: 'Keep track of destinations and points of interest.',
          ),
          Expanded(
            child: EmptyStateWidget(
              icon: Icons.place_outlined,
              title: 'No saved places yet',
              message:
                  'Bookmark landmarks, restaurants, and attractions to visit.',
            ),
          ),
        ],
      ),
    );
  }
}
