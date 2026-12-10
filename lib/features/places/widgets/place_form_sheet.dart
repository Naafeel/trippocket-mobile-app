import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:trippocket/models/saved_place.dart';
import 'package:trippocket/providers/saved_places_provider.dart';

/// Modal bottom sheet for adding or editing a saved place.
class PlaceFormSheet extends StatefulWidget {
  const PlaceFormSheet({super.key, this.existingPlace});

  final SavedPlace? existingPlace;

  @override
  State<PlaceFormSheet> createState() => _PlaceFormSheetState();
}

class _PlaceFormSheetState extends State<PlaceFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _notesController;
  late String _selectedCategory;
  late bool _isVisited;

  @override
  void initState() {
    super.initState();
    final place = widget.existingPlace;
    _nameController = TextEditingController(text: place?.name ?? '');
    _locationController = TextEditingController(text: place?.location ?? '');
    _notesController = TextEditingController(text: place?.notes ?? '');
    _selectedCategory = place?.category ?? SavedPlace.categories.first;
    _isVisited = place?.isVisited ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<SavedPlacesProvider>();
    final bool success;
    if (widget.existingPlace == null) {
      success = await provider.addPlace(
        name: _nameController.text,
        location: _locationController.text,
        category: _selectedCategory,
        notes: _notesController.text,
        isVisited: _isVisited,
      );
    } else {
      success = await provider.updatePlace(
        widget.existingPlace!.copyWith(
          name: _nameController.text,
          location: _locationController.text,
          category: _selectedCategory,
          notes: _notesController.text,
          isVisited: _isVisited,
        ),
      );
    }

    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<SavedPlacesProvider>().isSubmitting;
    final isEditing = widget.existingPlace != null;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isEditing ? 'Edit Place' : 'Add Place',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  enabled: !isSubmitting,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Place Name'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Place name is required.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _locationController,
                  enabled: !isSubmitting,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Location'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Location is required.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: SavedPlace.categories
                      .map(
                        (category) => DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ),
                      )
                      .toList(),
                  onChanged: isSubmitting
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() {
                              _selectedCategory = value;
                            });
                          }
                        },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  enabled: !isSubmitting,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Already visited'),
                  value: _isVisited,
                  onChanged: isSubmitting
                      ? null
                      : (value) {
                          setState(() {
                            _isVisited = value;
                          });
                        },
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: isSubmitting ? null : _submit,
                  child: isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(isEditing ? 'Save Changes' : 'Save Place'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
