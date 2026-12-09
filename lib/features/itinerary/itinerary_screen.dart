import 'package:flutter/material.dart';

import 'package:trippocket/core/widgets/empty_state_widget.dart';
import 'package:trippocket/core/widgets/section_heading.dart';

/// Foundation screen for the Itinerary Planner.
class ItineraryScreen extends StatelessWidget {
  const ItineraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            title: 'Itinerary Planner',
            subtitle: 'Organize your day-by-day travel schedule.',
          ),
          Expanded(
            child: EmptyStateWidget(
              icon: Icons.event_note_outlined,
              title: 'No itinerary items yet',
              message: 'Your scheduled activities, transport, and stays will appear here.',
            ),
          ),
        ],
      ),
    );
  }
}
