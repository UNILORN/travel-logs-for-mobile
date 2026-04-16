import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/presentation/itinerary_detail_bottom_navigation.dart';
import '../../../app/presentation/main_bottom_navigation.dart';
import '../../../core/localization/app_localizations.dart';
import '../../auth/domain/app_user.dart';
import '../../auth/providers.dart';
import '../../navigation/presentation/navigation_page.dart';
import '../domain/itinerary_models.dart';
import '../providers.dart';
import 'itinerary_budget_page.dart';
import 'itinerary_report_page.dart';

class ItineraryEditorPage extends ConsumerStatefulWidget {
  const ItineraryEditorPage({
    super.key,
    this.itineraryId,
    this.currentTab = ItineraryDetailTab.itinerary,
  });

  final String? itineraryId;
  final ItineraryDetailTab currentTab;

  @override
  ConsumerState<ItineraryEditorPage> createState() =>
      _ItineraryEditorPageState();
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

    final isNavigateTab = widget.currentTab == ItineraryDetailTab.navigate;

    return Scaffold(
      extendBody: isNavigateTab,
      appBar: isNavigateTab
          ? null
          : AppBar(title: Text(_titleForTab(context, isEditing))),
      bottomNavigationBar: isEditing
          ? ItineraryDetailBottomNavigation(
              itineraryId: widget.itineraryId!,
              currentTab: widget.currentTab,
            )
          : const MainBottomNavigation(currentTab: MainTab.create),
      body: switch (widget.currentTab) {
        ItineraryDetailTab.itinerary => _buildItineraryTab(
          context,
          detailAsync,
          currentUser,
          isEditing,
        ),
        ItineraryDetailTab.budget => _buildReadOnlyTab(
          detailAsync,
          (detail) => ItineraryBudgetView(detail: detail),
        ),
        ItineraryDetailTab.navigate =>
          isEditing
              ? ItineraryNavigationTab(itineraryId: widget.itineraryId!)
              : _buildItineraryTab(
                  context,
                  detailAsync,
                  currentUser,
                  isEditing,
                ),
        ItineraryDetailTab.report => _buildReadOnlyTab(
          detailAsync,
          (detail) => ItineraryReportView(detail: detail),
        ),
      },
    );
  }

  String _titleForTab(BuildContext context, bool isEditing) {
    final l10n = context.l10n;
    final isJapanese = Localizations.localeOf(context).languageCode == 'ja';
    if (!isEditing) return l10n.newItinerary;

    return switch (widget.currentTab) {
      ItineraryDetailTab.itinerary => l10n.itineraryTitle,
      ItineraryDetailTab.budget => isJapanese ? '予算' : 'Budget',
      ItineraryDetailTab.navigate => isJapanese ? 'ナビ' : 'Navigation',
      ItineraryDetailTab.report => isJapanese ? 'レポート' : 'Report',
    };
  }

  Widget _buildReadOnlyTab(
    AsyncValue<ItineraryDetail?> detailAsync,
    Widget Function(ItineraryDetail detail) builder,
  ) {
    final l10n = context.l10n;

    return detailAsync.when(
      data: (detail) {
        if (detail == null) {
          return Center(
            child: Text(l10n.userFacingError('Itinerary not found.')),
          );
        }
        return builder(detail);
      },
      error: (error, stackTrace) =>
          Center(child: Text(l10n.userFacingError(error))),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildItineraryTab(
    BuildContext context,
    AsyncValue<ItineraryDetail?> detailAsync,
    AppUser? currentUser,
    bool isEditing,
  ) {
    final l10n = context.l10n;

    return detailAsync.when(
      data: (detail) {
        if (detail != null && !_initializedFromData) {
          _initializedFromData = true;
          _titleController.text = detail.itinerary.title;
          _destinationController.text = detail.itinerary.destination;
          _startDate = detail.itinerary.startDate;
          _endDate = detail.itinerary.endDate;
        }

        final canEdit =
            !isEditing ||
            detail?.itinerary.canEdit(currentUser?.uid ?? '') == true;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _titleController,
              enabled: canEdit,
              decoration: InputDecoration(labelText: l10n.tripTitleLabel),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _destinationController,
              enabled: canEdit,
              decoration: InputDecoration(labelText: l10n.destinationLabel),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: canEdit ? () => _pickDate(isStart: true) : null,
                    child: Text(
                      l10n.startDateButton(l10n.dateLabel(_startDate)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: canEdit ? () => _pickDate(isStart: false) : null,
                    child: Text(l10n.endDateButton(l10n.dateLabel(_endDate))),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: canEdit && !_isSaving ? _save : null,
              child: Text(_isSaving ? l10n.saving : l10n.saveOverview),
            ),
            const SizedBox(height: 24),
            if (detail != null) ...[
              Text(
                l10n.membersTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              ...detail.members.map(
                (member) => Card(
                  child: ListTile(
                    title: Text(member.displayName),
                    subtitle: Text(
                      l10n.memberRole(
                        member.email,
                        l10n.roleLabel(member.role.name),
                      ),
                    ),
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
                decoration: InputDecoration(labelText: l10n.shareEmailLabel),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ItineraryRole>(
                initialValue: _inviteRole,
                items: [
                  DropdownMenuItem(
                    value: ItineraryRole.viewer,
                    child: Text(l10n.roleLabel(ItineraryRole.viewer.name)),
                  ),
                ],
                onChanged: canEdit
                    ? (value) {
                        if (value != null) {
                          setState(() {
                            _inviteRole = value;
                          });
                        }
                      }
                    : null,
                decoration: InputDecoration(labelText: l10n.shareRoleLabel),
              ),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: canEdit && !_isInviting ? _inviteMember : null,
                child: Text(_isInviting ? l10n.sharing : l10n.addViewer),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.dailyPlan,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              if (detail.days.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.noDailyPlan),
                  ),
                ),
              ...detail.days.map(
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
      error: (error, stackTrace) =>
          Center(child: Text(l10n.userFacingError(error))),
      loading: () => const Center(child: CircularProgressIndicator()),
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
    final l10n = context.l10n;
    final title = _titleController.text.trim();
    final destination = _destinationController.text.trim();
    if (title.isEmpty || destination.isEmpty) {
      _showMessage(l10n.titleAndDestinationRequired);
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
          throw StateError(l10n.signInRequiredToCreateItinerary);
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

      _showMessage(l10n.itinerarySaved);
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

  Future<void> _inviteMember() async {
    final l10n = context.l10n;
    final itineraryId = widget.itineraryId;
    if (itineraryId == null) {
      _showMessage(l10n.saveBeforeSharing);
      return;
    }

    if (_inviteEmailController.text.trim().isEmpty) {
      _showMessage(l10n.enterEmailAddress);
      return;
    }

    setState(() {
      _isInviting = true;
    });

    try {
      await ref
          .read(itineraryRepositoryProvider)
          .addMemberByEmail(
            itineraryId: itineraryId,
            email: _inviteEmailController.text,
            role: _inviteRole,
          );
      _inviteEmailController.clear();
      _showMessage(l10n.viewerAdded);
    } catch (error) {
      _showMessage(l10n.userFacingError(error));
    } finally {
      if (mounted) {
        setState(() {
          _isInviting = false;
        });
      }
    }
  }

  Future<void> _removeMember(String memberUid) async {
    final l10n = context.l10n;
    final itineraryId = widget.itineraryId;
    if (itineraryId == null) {
      return;
    }

    try {
      await ref
          .read(itineraryRepositoryProvider)
          .removeMember(itineraryId: itineraryId, memberUid: memberUid);
      _showMessage(l10n.viewerRemoved);
    } catch (error) {
      _showMessage(l10n.userFacingError(error));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
