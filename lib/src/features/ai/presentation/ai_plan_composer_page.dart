import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/providers.dart';
import '../../itineraries/providers.dart';
import '../domain/ai_trip_planner.dart';
import '../providers.dart';

class AiPlanComposerPage extends ConsumerStatefulWidget {
  const AiPlanComposerPage({super.key});

  @override
  ConsumerState<AiPlanComposerPage> createState() => _AiPlanComposerPageState();
}

class _AiPlanComposerPageState extends ConsumerState<AiPlanComposerPage> {
  late final TextEditingController _titleController;
  late final TextEditingController _destinationController;
  late final TextEditingController _travelStyleController;
  late final TextEditingController _companionsController;
  late final TextEditingController _budgetController;
  late final TextEditingController _notesController;
  DateTime _startDate = DateTime.now().add(const Duration(days: 14));
  DateTime _endDate = DateTime.now().add(const Duration(days: 17));
  bool _isGenerating = false;
  bool _isSaving = false;
  AiPlanDraft? _draft;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: 'Spring city break');
    _destinationController = TextEditingController(text: 'Kyoto');
    _travelStyleController = TextEditingController(
      text: 'Walkable, local food, moderate pace',
    );
    _companionsController = TextEditingController(text: '2 adults');
    _budgetController = TextEditingController(text: 'mid-range');
    _notesController = TextEditingController(
      text: 'Prefer scenic routes, coffee breaks, and one special dinner.',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _destinationController.dispose();
    _travelStyleController.dispose();
    _companionsController.dispose();
    _budgetController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI itinerary draft')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Trip title'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _destinationController,
            decoration: const InputDecoration(labelText: 'Destination'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pickDate(isStart: true),
                  child: Text('Start: ${_dateLabel(_startDate)}'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pickDate(isStart: false),
                  child: Text('End: ${_dateLabel(_endDate)}'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _travelStyleController,
            decoration: const InputDecoration(labelText: 'Travel style'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _companionsController,
            decoration: const InputDecoration(labelText: 'Companions'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _budgetController,
            decoration: const InputDecoration(labelText: 'Budget level'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesController,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(labelText: 'Notes and preferences'),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _isGenerating ? null : _generate,
            icon: const Icon(Icons.auto_awesome),
            label: Text(_isGenerating ? 'Generating...' : 'Generate draft'),
          ),
          const SizedBox(height: 24),
          if (_draft != null) ...[
            Text('Preview', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ..._draft!.days.map(
              (day) => Card(
                child: ExpansionTile(
                  title: Text('Day ${day.dayNumber} • ${_dateLabel(day.date)}'),
                  subtitle: Text(day.summary),
                  children: day.activities
                      .map(
                        (activity) => ListTile(
                          title: Text(activity.title),
                          subtitle: Text(
                            '${activity.locationName}\n${activity.notes}',
                          ),
                          isThreeLine: true,
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: _isSaving ? null : _saveDraft,
              child: Text(_isSaving ? 'Saving...' : 'Save itinerary'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _pickDate({required bool isStart}) async {
    final current = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );

    if (picked == null) {
      return;
    }

    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(picked)) {
          _endDate = picked;
        }
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _generate() async {
    final title = _titleController.text.trim();
    final destination = _destinationController.text.trim();
    if (title.isEmpty || destination.isEmpty) {
      _showMessage('Title and destination are required.');
      return;
    }

    setState(() {
      _isGenerating = true;
    });

    try {
      final draft = await ref.read(aiTripPlannerProvider).generatePlan(
        AiPlanRequest(
          title: title,
          destination: destination,
          startDate: _startDate,
          endDate: _endDate,
          travelStyle: _travelStyleController.text.trim(),
          companions: _companionsController.text.trim(),
          budgetLevel: _budgetController.text.trim(),
          notes: _notesController.text.trim(),
        ),
      );

      if (mounted) {
        setState(() {
          _draft = draft;
        });
      }
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  Future<void> _saveDraft() async {
    final draft = _draft;
    if (draft == null) {
      return;
    }

    final owner = ref.read(authRepositoryProvider).currentUser;
    if (owner == null) {
      _showMessage('You must be signed in to save an itinerary.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final itineraryId = await ref
          .read(itineraryRepositoryProvider)
          .createItineraryFromDraft(owner: owner, draft: draft);

      if (!mounted) {
        return;
      }

      ref.invalidate(userItinerariesProvider);
      context.go('/itineraries/$itineraryId');
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  static String _dateLabel(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
