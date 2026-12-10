import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:trippocket/models/checklist_item.dart';
import 'package:trippocket/providers/checklist_provider.dart';

/// Modal bottom sheet for adding or editing a checklist item.
class ChecklistFormSheet extends StatefulWidget {
  const ChecklistFormSheet({super.key, this.existingItem});

  final ChecklistItem? existingItem;

  @override
  State<ChecklistFormSheet> createState() => _ChecklistFormSheetState();
}

class _ChecklistFormSheetState extends State<ChecklistFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late String _selectedCategory;
  late bool _isCompleted;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _titleController = TextEditingController(text: item?.title ?? '');
    _notesController = TextEditingController(text: item?.notes ?? '');
    _selectedCategory = item?.category ?? ChecklistItem.categories.first;
    _isCompleted = item?.isCompleted ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ChecklistProvider>();
    final bool success;
    if (widget.existingItem == null) {
      success = await provider.addItem(
        title: _titleController.text,
        category: _selectedCategory,
        notes: _notesController.text,
        isCompleted: _isCompleted,
      );
    } else {
      success = await provider.updateItem(
        widget.existingItem!.copyWith(
          title: _titleController.text,
          category: _selectedCategory,
          notes: _notesController.text,
          isCompleted: _isCompleted,
        ),
      );
    }

    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<ChecklistProvider>().isSubmitting;
    final isEditing = widget.existingItem != null;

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
                  isEditing ? 'Edit Checklist Item' : 'Add Checklist Item',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  enabled: !isSubmitting,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Item Title'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Item title is required.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: ChecklistItem.categories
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
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Completed'),
                  value: _isCompleted,
                  onChanged: isSubmitting
                      ? null
                      : (value) {
                          setState(() {
                            _isCompleted = value;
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
                      : Text(isEditing ? 'Save Changes' : 'Save Item'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
