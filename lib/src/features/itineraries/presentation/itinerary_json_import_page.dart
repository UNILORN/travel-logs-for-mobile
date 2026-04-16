import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../auth/providers.dart';
import '../domain/itinerary_models.dart';
import '../providers.dart';

class ItineraryJsonImportPage extends ConsumerStatefulWidget {
  const ItineraryJsonImportPage({super.key});

  @override
  ConsumerState<ItineraryJsonImportPage> createState() =>
      _ItineraryJsonImportPageState();
}

class _ItineraryJsonImportPageState
    extends ConsumerState<ItineraryJsonImportPage> {
  late final TextEditingController _jsonController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _jsonController = TextEditingController(text: _sampleJson);
  }

  @override
  void dispose() {
    _jsonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.importTripFromJson)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.data_object, color: colorScheme.onPrimaryContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.importJsonGuide,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _jsonController,
            minLines: 18,
            maxLines: 28,
            decoration: InputDecoration(
              labelText: l10n.importJsonInputLabel,
              alignLabelWithHint: true,
            ),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _isSaving ? null : _importJson,
            icon: const Icon(Icons.upload_file),
            label: Text(_isSaving ? l10n.saving : l10n.importTripFromJson),
          ),
        ],
      ),
    );
  }

  Future<void> _importJson() async {
    final l10n = context.l10n;
    setState(() {
      _isSaving = true;
    });

    try {
      final owner = ref.read(authRepositoryProvider).currentUser;
      if (owner == null) {
        throw StateError(l10n.signInRequiredToCreateItinerary);
      }

      final draft = _parseJson(_jsonController.text);
      final itineraryId = await ref
          .read(itineraryRepositoryProvider)
          .createItinerary(
            owner: owner,
            title: draft.title,
            destination: draft.destination,
            startDate: draft.startDate,
            endDate: draft.endDate,
            days: draft.days,
          );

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

  _ImportedItinerary _parseJson(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Itinerary JSON must be an object.');
    }

    final title = _requiredString(decoded, 'title');
    final destination = _requiredString(decoded, 'destination');
    final startDate = _requiredDate(decoded, 'startDate');
    final endDate = _requiredDate(decoded, 'endDate');
    final rawDays = decoded['days'];

    if (rawDays is! List) {
      throw const FormatException('days must be an array.');
    }

    return _ImportedItinerary(
      title: title,
      destination: destination,
      startDate: startDate,
      endDate: endDate,
      days: rawDays
          .map((rawDay) => _parseDay(Map<String, dynamic>.from(rawDay as Map)))
          .toList(),
    );
  }

  ItineraryDay _parseDay(Map<String, dynamic> data) {
    final rawActivities = data['activities'] as List<dynamic>? ?? const [];
    return ItineraryDay(
      dayNumber: (data['dayNumber'] as num?)?.toInt() ?? 1,
      date: _dateFromValue(data['date']) ?? DateTime.now(),
      summary: data['summary'] as String? ?? '',
      activities: rawActivities
          .map(
            (rawActivity) =>
                _parseActivity(Map<String, dynamic>.from(rawActivity as Map)),
          )
          .toList(),
    );
  }

  ItineraryActivity _parseActivity(Map<String, dynamic> data) {
    return ItineraryActivity(
      title: data['title'] as String? ?? '',
      locationName: data['locationName'] as String? ?? '',
      notes: data['notes'] as String? ?? '',
      startsAt: _dateFromValue(data['startsAt']),
      endsAt: _dateFromValue(data['endsAt']),
    );
  }

  String _requiredString(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    throw FormatException('$key is required.');
  }

  DateTime _requiredDate(Map<String, dynamic> data, String key) {
    final value = _dateFromValue(data[key]);
    if (value != null) {
      return value;
    }
    throw FormatException('$key must be an ISO-8601 date.');
  }

  DateTime? _dateFromValue(Object? value) {
    if (value is! String || value.trim().isEmpty) {
      return null;
    }
    return DateTime.tryParse(value.trim());
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ImportedItinerary {
  const _ImportedItinerary({
    required this.title,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.days,
  });

  final String title;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final List<ItineraryDay> days;
}

const _sampleJson = '''
{
  "title": "京都 春の小旅行",
  "destination": "京都",
  "startDate": "2026-05-10",
  "endDate": "2026-05-12",
  "days": [
    {
      "dayNumber": 1,
      "date": "2026-05-10",
      "summary": "東山をゆっくり歩き、夕方は鴨川沿いで過ごす",
      "activities": [
        {
          "title": "清水寺を参拝",
          "locationName": "清水寺",
          "notes": "朝の空いている時間に参道を歩く",
          "startsAt": "2026-05-10T09:30:00",
          "endsAt": "2026-05-10T11:00:00"
        }
      ]
    }
  ]
}
''';
