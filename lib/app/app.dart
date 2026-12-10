import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:trippocket/app/auth_gate.dart';
import 'package:trippocket/core/theme/app_theme.dart';
import 'package:trippocket/providers/auth_provider.dart';
import 'package:trippocket/repositories/checklist_repository.dart';
import 'package:trippocket/repositories/expense_repository.dart';
import 'package:trippocket/repositories/itinerary_repository.dart';
import 'package:trippocket/repositories/saved_places_repository.dart';
import 'package:trippocket/services/auth_service.dart';

/// Root application widget for TripPocket.
class TripPocketApp extends StatelessWidget {
  const TripPocketApp({
    super.key,
    this.authService,
    this.itineraryRepository,
    this.savedPlacesRepository,
    this.expenseRepository,
    this.checklistRepository,
  });

  final AuthService? authService;
  final ItineraryRepository? itineraryRepository;
  final SavedPlacesRepository? savedPlacesRepository;
  final ExpenseRepository? expenseRepository;
  final ChecklistRepository? checklistRepository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AuthProvider>(
      create: (_) =>
          AuthProvider(authService: authService ?? FirebaseAuthService()),
      child: MaterialApp(
        title: 'TripPocket',
        theme: AppTheme.lightTheme,
        home: AuthGate(
          itineraryRepository: itineraryRepository,
          savedPlacesRepository: savedPlacesRepository,
          expenseRepository: expenseRepository,
          checklistRepository: checklistRepository,
        ),
      ),
    );
  }
}
