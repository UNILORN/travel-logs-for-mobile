import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers.dart';
import '../domain/itinerary_models.dart';
import '../providers.dart';

class ItineraryEditorPage extends ConsumerStatefulWidget {
  const ItineraryEditorPage({super.key, this.itineraryId});

  final String? itineraryId;

  @override
  ConsumerState<ItineraryEditorPage> createState() => _ItineraryEditorPageState();
}

class _ItineraryEditorPageState extends ConsumerState<ItineraryEditorPage> {
  late final TextEditingController _titleController;
  late final TextEditingController _destinationController;
  final TextEditingController _inviteEmailController = TextEditingController();
  ItineraryRole _inviteRole = ItineraryRole.viewer;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 3));
  bool _initializedFromData = false;
  bool _isSaving = false;
  bool _isInviting = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _destinationController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _destinationController.dispose();
    _inviteEmailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.itineraryId != null;
    final detailAsync = isEditing
        ? ref.watch(itineraryDetailProvider(widget.itineraryId!))
        : const AsyncValue<ItineraryDetail?>.data(null);
    final currentUser = ref.watch(authStateProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Itinerary' : 'New itinerary'),
      ),
      body: detailAsync.when(
        data: (detail) {
          if (detail != null && !_initializedFromData) {
            _initializedFromData = true;
            _titleController.text = detail.itinerary.title;
            _destinationController.text = detail.itinerary.destination;
            _startDate = detail.itinerary.startDate;
            _endDate = detail.itinerary.endDate;
          }

          final canEdit = !isEditing ||
              detail?.itinerary.canEdit(currentUser?.uid ?? '') == true;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _titleController,
                enabled: canEdit,
                decoration: const InputDecoration(labelText: 'Trip title'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _destinationController,
                enabled: canEdit,
                decoration: const InputDecoration(labelText: 'Destination'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: canEdit ? () => _pickDate(isStart: true) : null,
                      child: Text('Start: ${_dateLabel(_startDate)}'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: canEdit ? () => _pickDate(isStart: false) : null,
                      child: Text('End: ${_dateLabel(_endDate)}'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: canEdit && !_isSaving ? _save : null,
                child: Text(_isSaving ? 'Saving...' : 'Save overview'),
              ),
              const SizedBox(height: 24),
              if (detail != null) ...[
                Text('Members', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                ...detail.members.map(
                  (member) => Card(
                    child: ListTile(
                      title: Text(member.displayName),
                      subtitle: Text('${member.email} • ${member.role.name}'),
                      trailing: detail.itinerary.ownerUid != member.uid && canEdit
                          ? IconButton(
                              onPressed: () => _removeMember(member.uid),
                              icon: const Icon(Icons.person_remove),
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _inviteEmailController,
                  enabled: canEdit,
                  decoration: const InputDecoration(
                    labelText: 'Invite by registered Google account email',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ItineraryRole>(
                  initialValue: _inviteRole,
                  items: ItineraryRole.values
                      .where((role) => role != ItineraryRole.owner)
                      .map(
                        (role) => DropdownMenuItem(
                          value: role,
                          child: Text(role.name),
                        ),
                      )
                      .toList(),
                  onChanged: canEdit
                      ? (value) {
                          if (value != null) {
                            setState(() {
                              _inviteRole = value;
                            });
                          }
                        }
                      : null,
                  decoration: const InputDecoration(labelText: 'Invite role'),
                ),
                const SizedBox(height: 12),
                FilledButton.tonal(
                  onPressed: canEdit && !_isInviting ? _inviteMember : null,
                  child: Text(_isInviting ? 'Inviting...' : 'Add member'),
                ),
                const SizedBox(height: 24),
                Text(
                  'AI-generated day plan',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                if (detail.days.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No daily plan yet. Generate one from the AI planner.'),
                    ),
                  ),
                ...detail.days.map(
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
                              isThreeLine: activity.notes.isNotEmpty,
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
        error: (error, stackTrace) => Center(child: Text(error.toString())),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Future<void> _pickDate({required bool isStart}) async {
    final current = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      initialDate: current,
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

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final destination = _destinationController.text.trim();
    if (title.isEmpty || destination.isEmpty) {
      _showMessage('Title and destination are required.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final repository = ref.read(itineraryRepositoryProvider);

      if (widget.itineraryId == null) {
        final owner = ref.read(authRepositoryProvider).currentUser;
        if (owner == null) {
          throw StateError('You must be signed in to create an itinerary.');
        }

        await repository.createItinerary(
          owner: owner,
          title: title,
          destination: destination,
          startDate: _startDate,
          endDate: _endDate,
          days: const [],
        );
      } else {
        await repository.updateItineraryOverview(
          itineraryId: widget.itineraryId!,
          title: title,
          destination: destination,
          startDate: _startDate,
          endDate: _endDate,
        );
      }

      _showMessage('Itinerary saved.');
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

  Future<void> _inviteMember() async {
    final itineraryId = widget.itineraryId;
    if (itineraryId == null) {
      _showMessage('Save the itinerary before sharing it.');
      return;
    }

    if (_inviteEmailController.text.trim().isEmpty) {
      _showMessage('Enter an email address.');
      return;
    }

    setState(() {
      _isInviting = true;
    });

    try {
      await ref.read(itineraryRepositoryProvider).addMemberByEmail(
        itineraryId: itineraryId,
        email: _inviteEmailController.text,
        role: _inviteRole,
      );
      _inviteEmailController.clear();
      _showMessage('Member added.');
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isInviting = false;
        });
      }
    }
  }

  Future<void> _removeMember(String memberUid) async {
    final itineraryId = widget.itineraryId;
    if (itineraryId == null) {
      return;
    }

    try {
      await ref.read(itineraryRepositoryProvider).removeMember(
        itineraryId: itineraryId,
        memberUid: memberUid,
      );
      _showMessage('Member removed.');
    } catch (error) {
      _showMessage(error.toString());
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
