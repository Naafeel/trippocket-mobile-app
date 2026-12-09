import 'package:flutter/material.dart';

import 'package:trippocket/core/widgets/empty_state_widget.dart';
import 'package:trippocket/core/widgets/section_heading.dart';

/// Foundation screen for the Travel Checklist.
class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            title: 'Travel Checklist',
            subtitle: 'Prepare essentials and pre-departure tasks.',
          ),
          Expanded(
            child: EmptyStateWidget(
              icon: Icons.checklist_outlined,
              title: 'No checklist items yet',
              message: 'Add packing items and pre-trip tasks to stay ready.',
            ),
          ),
        ],
      ),
    );
  }
}
