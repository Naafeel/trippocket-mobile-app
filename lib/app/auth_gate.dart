import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:trippocket/app/main_shell.dart';
import 'package:trippocket/core/widgets/loading_indicator.dart';
import 'package:trippocket/features/auth/auth_screen.dart';
import 'package:trippocket/providers/auth_provider.dart';
import 'package:trippocket/repositories/checklist_repository.dart';
import 'package:trippocket/repositories/expense_repository.dart';
import 'package:trippocket/repositories/itinerary_repository.dart';
import 'package:trippocket/repositories/saved_places_repository.dart';

/// Routes between loading, authentication, and the main application shell.
class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    this.itineraryRepository,
    this.savedPlacesRepository,
    this.expenseRepository,
    this.checklistRepository,
  });

  final ItineraryRepository? itineraryRepository;
  final SavedPlacesRepository? savedPlacesRepository;
  final ExpenseRepository? expenseRepository;
  final ChecklistRepository? checklistRepository;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isInitializing) {
      return const Scaffold(
        body: LoadingIndicator(label: 'Checking session...'),
      );
    }

    if (!auth.isAuthenticated) {
      return const AuthScreen();
    }

    final uid = auth.user!.uid;
    // Keyed by UID so user-specific shell state is disposed on sign-out.
    return MainShell(
      key: ValueKey(uid),
      uid: uid,
      itineraryRepository: itineraryRepository,
      savedPlacesRepository: savedPlacesRepository,
      expenseRepository: expenseRepository,
      checklistRepository: checklistRepository,
    );
  }
}
