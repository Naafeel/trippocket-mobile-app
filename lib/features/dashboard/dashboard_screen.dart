import 'package:flutter/material.dart';

import 'package:trippocket/core/widgets/content_card.dart';
import 'package:trippocket/core/widgets/section_heading.dart';

/// Foundation screen for the TripPocket Dashboard.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        SectionHeading(
          title: 'Dashboard',
          subtitle: 'Overview of your upcoming travel plans.',
        ),
        SizedBox(height: 16),
        ContentCard(
          child: Text(
            'Trip summaries and quick actions will appear here once trips are added.',
          ),
        ),
      ],
    );
  }
}
