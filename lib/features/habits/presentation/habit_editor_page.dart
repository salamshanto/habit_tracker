import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/validators.dart';
import '../domain/habit.dart';

class HabitEditorPage extends ConsumerStatefulWidget {
  final Habit? habit;
  const HabitEditorPage({super.key, this.habit});

  @override
  ConsumerState<HabitEditorPage> createState() => _HabitEditorPageState();
}

class _HabitEditorPageState extends ConsumerState<HabitEditorPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  String _category = 'Health';
  Frequency _freq = Frequency.daily;
  final _notes = TextEditingController();
  DateTime? _startDate;

  @override
  void initState() {
    super.initState();
    final h = widget.habit;
    if (h != null) {
      _title.text = h.title;
      _category = h.category;
      _freq = h.frequency;
      _notes.text = h.notes ?? '';
      _startDate = h.createdAt;
    } else {
      _startDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const categories = ['Health', 'Study', 'Fitness', 'Productivity', 'Mental Health', 'Others'];
    return Scaffold(
      appBar: AppBar(title: Text(widget.habit == null ? 'New Habit' : 'Edit Habit')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (v) => Validators.requiredField(v, name: 'Title'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _category = v ?? 'Health'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<Frequency>(
              value: _freq,
              decoration: const InputDecoration(labelText: 'Frequency'),
              items: const [
                DropdownMenuItem(value: Frequency.daily, child: Text('Daily')),
                DropdownMenuItem(value: Frequency.weekly, child: Text('Weekly')),
              ],
              onChanged: (v) => setState(() => _freq = v ?? Frequency.daily),
            ),
            const SizedBox(height: 12),
            ListTile(
              title: const Text('Start Date'),
              subtitle: Text(_startDate != null 
                ? '${_startDate!.day}/${_startDate!.month}/${_startDate!.year}'
                : 'Select start date'),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _startDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) {
                  setState(() => _startDate = date);
                }
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop({
                'title': _title.text.trim(),
                'category': _category,
                'frequency': _freq,
                'startDate': _startDate,
                'notes': _notes.text.trim().isEmpty ? null : _notes.text.trim(),
              }),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}