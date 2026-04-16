import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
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
    _titleController = TextEditingController();
    _destinationController = TextEditingController();
    _travelStyleController = TextEditingController();
    _companionsController = TextEditingController();
    _budgetController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_titleController.text.isNotEmpty) {
      return;
    }

    final l10n = context.l10n;
    _titleController.text = l10n.defaultTravelTitle;
    _destinationController.text = l10n.defaultDestination;
    _travelStyleController.text = l10n.defaultTravelStyle;
    _companionsController.text = l10n.defaultCompanions;
    _budgetController.text = l10n.defaultBudget;
    _notesController.text = l10n.defaultNotes;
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
    final l10n = context.l10n;
    final draft = _draft;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aiDraftTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _titleController,
            decoration: InputDecoration(labelText: l10n.tripTitleLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _destinationController,
            decoration: InputDecoration(labelText: l10n.destinationLabel),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pickDate(isStart: true),
                  child: Text(l10n.startDateButton(l10n.dateLabel(_startDate))),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pickDate(isStart: false),
                  child: Text(l10n.endDateButton(l10n.dateLabel(_endDate))),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _travelStyleController,
            decoration: InputDecoration(labelText: l10n.travelStyleLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _companionsController,
            decoration: InputDecoration(labelText: l10n.companionsLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _budgetController,
            decoration: InputDecoration(labelText: l10n.budgetLevelLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesController,
            minLines: 3,
            maxLines: 5,
            decoration: InputDecoration(labelText: l10n.notesLabel),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _isGenerating ? null : _generate,
            icon: const Icon(Icons.auto_awesome),
            label: Text(_isGenerating ? l10n.generating : l10n.generateDraft),
          ),
          if (draft != null) ...[
            const SizedBox(height: 24),
            Text(l10n.preview, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ...draft.days.map(
              (day) => Card(
                child: ExpansionTile(
                  title: Text(
                    l10n.dayLabel(day.dayNumber, l10n.dateLabel(day.date)),
                  ),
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
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  const JsonEncoder.withIndent(
                    '  ',
                  ).convert(draft.generatedJson),
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: _isSaving ? null : _saveDraft,
              child: Text(_isSaving ? l10n.saving : l10n.saveItinerary),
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
    final l10n = context.l10n;
    final title = _titleController.text.trim();
    final destination = _destinationController.text.trim();
    if (title.isEmpty || destination.isEmpty) {
      _showMessage(l10n.titleAndDestinationRequired);
      return;
    }

    setState(() {
      _isGenerating = true;
    });

    try {
      final draft = await ref
          .read(aiTripPlannerProvider)
          .generatePlan(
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
      _showMessage(l10n.userFacingError(error));
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  Future<void> _saveDraft() async {
    final l10n = context.l10n;
    final draft = _draft;
    if (draft == null) {
      return;
    }

    final owner = ref.read(authRepositoryProvider).currentUser;
    if (owner == null) {
      _showMessage(l10n.signInRequiredToSaveItinerary);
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
      _showMessage(l10n.userFacingError(error));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
