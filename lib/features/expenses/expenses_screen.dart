import 'package:flutter/material.dart';

import 'package:trippocket/core/widgets/empty_state_widget.dart';
import 'package:trippocket/core/widgets/section_heading.dart';

/// Foundation screen for Travel Expenses.
class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            title: 'Travel Expenses',
            subtitle: 'Monitor your trip spending and categories.',
          ),
          Expanded(
            child: EmptyStateWidget(
              icon: Icons.account_balance_wallet_outlined,
              title: 'No expenses recorded yet',
              message: 'Log travel expenses to keep track of your trip budget.',
            ),
          ),
        ],
      ),
    );
  }
}
