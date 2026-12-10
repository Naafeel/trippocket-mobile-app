import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:trippocket/features/checklist/checklist_screen.dart';
import 'package:trippocket/features/dashboard/dashboard_screen.dart';
import 'package:trippocket/features/expenses/expenses_screen.dart';
import 'package:trippocket/features/itinerary/itinerary_screen.dart';
import 'package:trippocket/features/places/places_screen.dart';
import 'package:trippocket/providers/checklist_provider.dart';
import 'package:trippocket/providers/expense_provider.dart';
import 'package:trippocket/providers/itinerary_provider.dart';
import 'package:trippocket/providers/saved_places_provider.dart';
import 'package:trippocket/repositories/checklist_repository.dart';
import 'package:trippocket/repositories/expense_repository.dart';
import 'package:trippocket/repositories/itinerary_repository.dart';
import 'package:trippocket/repositories/saved_places_repository.dart';

/// Main five-destination navigation shell for TripPocket.
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.uid,
    this.itineraryRepository,
    this.savedPlacesRepository,
    this.expenseRepository,
    this.checklistRepository,
  });

  final String uid;
  final ItineraryRepository? itineraryRepository;
  final SavedPlacesRepository? savedPlacesRepository;
  final ExpenseRepository? expenseRepository;
  final ChecklistRepository? checklistRepository;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (index < 0 || index >= _destinations.length) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  static const List<NavigationDestination> _destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.calendar_today_outlined),
      selectedIcon: Icon(Icons.calendar_today),
      label: 'Itinerary',
    ),
    NavigationDestination(
      icon: Icon(Icons.place_outlined),
      selectedIcon: Icon(Icons.place),
      label: 'Places',
    ),
    NavigationDestination(
      icon: Icon(Icons.account_balance_wallet_outlined),
      selectedIcon: Icon(Icons.account_balance_wallet),
      label: 'Expenses',
    ),
    NavigationDestination(
      icon: Icon(Icons.checklist_outlined),
      selectedIcon: Icon(Icons.checklist),
      label: 'Checklist',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(onNavigateToTab: _selectTab),
      const ItineraryScreen(),
      const PlacesScreen(),
      const ExpensesScreen(),
      const ChecklistScreen(),
    ];

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ItineraryProvider>(
          create: (_) => ItineraryProvider(
            repository:
                widget.itineraryRepository ??
                FirestoreItineraryRepository(uid: widget.uid),
          ),
        ),
        ChangeNotifierProvider<SavedPlacesProvider>(
          create: (_) => SavedPlacesProvider(
            repository:
                widget.savedPlacesRepository ??
                FirestoreSavedPlacesRepository(uid: widget.uid),
          ),
        ),
        ChangeNotifierProvider<ExpenseProvider>(
          create: (_) => ExpenseProvider(
            repository:
                widget.expenseRepository ??
                FirestoreExpenseRepository(uid: widget.uid),
          ),
        ),
        ChangeNotifierProvider<ChecklistProvider>(
          create: (_) => ChecklistProvider(
            repository:
                widget.checklistRepository ??
                FirestoreChecklistRepository(uid: widget.uid),
          ),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: const Text('TripPocket')),
        body: IndexedStack(index: _selectedIndex, children: screens),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _selectTab,
          destinations: _destinations,
        ),
      ),
    );
  }
}
