import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data_integrity/data_integrity.dart';
import '../../../../core/theme/app_theme.dart';
import '../widgets/dashboard_widgets.dart';

final class ReviewPage extends ConsumerStatefulWidget {
  const ReviewPage({super.key});

  @override
  ConsumerState<ReviewPage> createState() => _ReviewPageState();
}

final class _ReviewPageState extends ConsumerState<ReviewPage> {
  final TextEditingController _search = TextEditingController();
  final TextEditingController _date = TextEditingController();
  DataIntegrityModule? _category;
  bool _recentOnly = false;

  @override
  void dispose() {
    _search.dispose();
    _date.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(historyProvider);
    final audit = ref.watch(auditProvider);
    final check = ref.watch(integrityCheckProvider);

    return CustomScrollView(
      key: const PageStorageKey<String>('review-page'),
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.md),
          sliver: SliverConstrainedCrossAxis(
            maxExtent: 980,
            sliver: SliverMainAxisGroup(
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Review your local records',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Find entries, correct mistakes, and verify local data integrity.',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: _filterPanel()),
                SliverToBoxAdapter(
                  child: _AsyncSection<List<HistoryEntry>>(
                    title: 'History',
                    value: history,
                    builder: (entries) {
                      final filtered = _filteredHistory(entries);
                      return _EntryList(
                        emptyTitle: 'No matching history yet',
                        emptyMessage:
                            'Try a different search, date, or category filter.',
                        children: <Widget>[
                          for (final entry in filtered)
                            _HistoryTile(
                              entry: entry,
                              onEdit: () => _openEdit(entry),
                              onDelete: () => _confirmDelete(entry),
                              onUndo: entry.isDeleted
                                  ? () => _undoDelete(entry)
                                  : null,
                            ),
                        ],
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: _AsyncSection<List<AuditEntry>>(
                    title: 'Corrections',
                    value: audit,
                    builder: (entries) {
                      final corrections = entries
                          .where((entry) => entry.action == AuditAction.edit)
                          .toList(growable: false);
                      return _EntryList(
                        emptyTitle: 'No corrections recorded yet',
                        emptyMessage:
                            'Corrections will appear here after you edit a local record.',
                        children: <Widget>[
                          for (final entry in corrections.take(5))
                            _AuditTile(
                              entry: entry,
                              compactTitle:
                                  '${entry.module.label} correction #${entry.entityId}',
                            ),
                        ],
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: _AsyncSection<List<AuditEntry>>(
                    title: 'Audit',
                    value: audit,
                    builder: (entries) => _EntryList(
                      emptyTitle: 'No audit activity yet',
                      emptyMessage:
                          'Local edits and deletions will create an audit trail here.',
                      children: <Widget>[
                        for (final entry in entries.reversed.take(8))
                          _AuditTile(entry: entry),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _AsyncSection<IntegrityCheck>(
                    title: 'Integrity',
                    value: check,
                    builder: (state) => _EntryList(
                      emptyTitle: 'Your local records look consistent',
                      emptyMessage:
                          'No integrity issues were detected in the current review.',
                      children: <Widget>[
                        for (final issue in state.issues)
                          _IssueTile(issue: issue),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppSpacing.xl),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _filterPanel() {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 640;
              final fieldWidth = compact
                  ? constraints.maxWidth
                  : (constraints.maxWidth - AppSpacing.sm) / 2;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Search and filter',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _search,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      labelText: 'Search history',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      SizedBox(
                        width: fieldWidth,
                        child: TextField(
                          controller: _date,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.calendar_today_outlined),
                            labelText: 'Date',
                            hintText: 'YYYY-MM-DD',
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      SizedBox(
                        width: fieldWidth,
                        child: DropdownButtonFormField<DataIntegrityModule>(
                          isExpanded: true,
                          initialValue: _category,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                          ),
                          items: <DropdownMenuItem<DataIntegrityModule>>[
                            const DropdownMenuItem<DataIntegrityModule>(
                              child: Text('All categories'),
                            ),
                            for (final module in DataIntegrityModule.values)
                              DropdownMenuItem<DataIntegrityModule>(
                                value: module,
                                child: Text(module.label),
                              ),
                          ],
                          onChanged: (value) =>
                              setState(() => _category = value),
                        ),
                      ),
                      FilterChip(
                        selected: _recentOnly,
                        avatar: const Icon(Icons.update),
                        label: const Text('Recent only'),
                        onSelected: (value) =>
                            setState(() => _recentOnly = value),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<HistoryEntry> _filteredHistory(List<HistoryEntry> entries) {
    final keyword = _search.text.trim().toLowerCase();
    final selectedDate = _date.text.trim();
    final filtered = entries
        .where((entry) {
          final matchesCategory =
              _category == null || entry.module == _category;
          final matchesSearch =
              keyword.isEmpty ||
              entry.searchText.toLowerCase().contains(keyword);
          final matchesDate =
              selectedDate.isEmpty || entry.localDate == selectedDate;
          return matchesCategory && matchesSearch && matchesDate;
        })
        .toList(growable: false);
    return _recentOnly ? filtered.take(10).toList(growable: false) : filtered;
  }

  Future<void> _openEdit(HistoryEntry entry) async {
    final field = TextEditingController();
    final value = TextEditingController();
    final note = TextEditingController();
    final reason = ValueNotifier<AuditReason>(AuditReason.userCorrection);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        final inset = MediaQuery.of(context).viewInsets.bottom;
        return SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md + inset,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Edit ${entry.category}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: field,
                  decoration: const InputDecoration(labelText: 'Field'),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: value,
                  decoration: const InputDecoration(labelText: 'Value'),
                ),
                const SizedBox(height: AppSpacing.sm),
                ValueListenableBuilder<AuditReason>(
                  valueListenable: reason,
                  builder: (context, selected, child) {
                    return DropdownButtonFormField<AuditReason>(
                      initialValue: selected,
                      decoration: const InputDecoration(labelText: 'Reason'),
                      items: <DropdownMenuItem<AuditReason>>[
                        for (final item in AuditReason.values)
                          DropdownMenuItem<AuditReason>(
                            value: item,
                            child: Text(_reasonLabel(item)),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) reason.value = value;
                      },
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: note,
                  decoration: const InputDecoration(labelText: 'Note'),
                  minLines: 1,
                  maxLines: 3,
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.check),
                    label: const Text('Save'),
                    onPressed: () async {
                      await _saveCorrection(
                        entry: entry,
                        field: field.text.trim(),
                        rawValue: value.text.trim(),
                        reason: reason.value,
                        note: note.text.trim(),
                      );
                      if (context.mounted) Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(() {
      field.dispose();
      value.dispose();
      note.dispose();
      reason.dispose();
    });
  }

  Future<void> _saveCorrection({
    required HistoryEntry entry,
    required String field,
    required String rawValue,
    required AuditReason reason,
    required String note,
  }) async {
    if (field.isEmpty) return;
    await ref
        .read(dataIntegrityProvider)
        .correctEntry(
          CorrectionRequest(
            module: entry.module,
            entityId: entry.entityId,
            changes: <String, Object?>{field: _parseValue(rawValue)},
            reason: reason,
            note: note.isEmpty ? null : note,
          ),
        );
    _refresh();
  }

  Future<void> _confirmDelete(HistoryEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${entry.category}'),
        content: Text(entry.title),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref
        .read(dataIntegrityProvider)
        .deleteEntry(
          module: entry.module,
          entityId: entry.entityId,
          reason: AuditReason.userCorrection,
          localUser: 'local-user',
        );
    _refresh();
  }

  Future<void> _undoDelete(HistoryEntry entry) async {
    await ref
        .read(dataIntegrityProvider)
        .undoDelete(
          module: entry.module,
          entityId: entry.entityId,
          reason: AuditReason.userCorrection,
          localUser: 'local-user',
        );
    _refresh();
  }

  void _refresh() {
    ref.invalidate(historyProvider);
    ref.invalidate(auditProvider);
    ref.invalidate(integrityCheckProvider);
  }
}

final class _AsyncSection<T> extends StatelessWidget {
  const _AsyncSection({
    required this.title,
    required this.value,
    required this.builder,
  });

  final String title;
  final AsyncValue<T> value;
  final Widget Function(T value) builder;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(title: title),
        value.when(
          data: builder,
          loading: () => const LoadingWidget(),
          error: (error, stackTrace) =>
              ErrorStateWidget(message: error.toString(), onRetry: () {}),
        ),
      ],
    );
  }
}

final class _EntryList extends StatelessWidget {
  const _EntryList({
    required this.emptyTitle,
    required this.children,
    this.emptyMessage = '',
  });

  final String emptyTitle;
  final String emptyMessage;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return EmptyStateWidget(title: emptyTitle, message: emptyMessage);
    }
    return Column(
      children: <Widget>[
        for (final child in children)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: child,
          ),
      ],
    );
  }
}

final class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.entry,
    required this.onEdit,
    required this.onDelete,
    this.onUndo,
  });

  final HistoryEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    return _ReviewCard(
      child: ListTile(
        leading: Icon(_moduleIcon(entry.module)),
        title: Text(entry.title),
        subtitle: Text('${entry.category} - ${entry.localDate}'),
        trailing: Wrap(
          spacing: AppSpacing.xs,
          children: <Widget>[
            IconButton(
              tooltip: 'Edit',
              onPressed: entry.isDeleted ? null : onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            if (onUndo != null)
              IconButton(
                tooltip: 'Undo delete',
                onPressed: onUndo,
                icon: const Icon(Icons.restore_outlined),
              )
            else
              IconButton(
                tooltip: 'Delete',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
      ),
    );
  }
}

final class _AuditTile extends StatelessWidget {
  const _AuditTile({required this.entry, this.compactTitle});

  final AuditEntry entry;
  final String? compactTitle;

  @override
  Widget build(BuildContext context) {
    return _ReviewCard(
      child: ListTile(
        leading: Icon(_auditIcon(entry.action)),
        title: Text(compactTitle ?? entry.message),
        subtitle: Text('${entry.module.label} - ${_reasonLabel(entry.reason)}'),
      ),
    );
  }
}

final class _IssueTile extends StatelessWidget {
  const _IssueTile({required this.issue});

  final IntegrityIssue issue;

  @override
  Widget build(BuildContext context) {
    return _ReviewCard(
      child: ListTile(
        leading: const Icon(Icons.warning_amber_outlined),
        title: Text(issue.message),
        subtitle: Text(
          '${issue.module.label} - ${issue.localDate ?? 'No date'}',
        ),
      ),
    );
  }
}

final class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      elevation: AppElevation.sm,
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.68),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: child,
    );
  }
}

Object? _parseValue(String value) {
  if (value.isEmpty) return null;
  final intValue = int.tryParse(value);
  if (intValue != null) return intValue;
  final doubleValue = double.tryParse(value);
  if (doubleValue != null) return doubleValue;
  return value;
}

String _reasonLabel(AuditReason reason) {
  return switch (reason) {
    AuditReason.userCorrection => 'User correction',
    AuditReason.duplicateEntry => 'Duplicate entry',
    AuditReason.invalidValue => 'Invalid value',
    AuditReason.accidentalEntry => 'Accidental entry',
    AuditReason.dataCleanup => 'Data cleanup',
  };
}

IconData _moduleIcon(DataIntegrityModule module) {
  return switch (module) {
    DataIntegrityModule.water => Icons.water_drop_outlined,
    DataIntegrityModule.sleep => Icons.bedtime_outlined,
    DataIntegrityModule.steps => Icons.directions_walk_outlined,
    DataIntegrityModule.smoking => Icons.smoke_free_outlined,
    DataIntegrityModule.measurements => Icons.straighten_outlined,
    DataIntegrityModule.vitals => Icons.favorite_border,
    DataIntegrityModule.nutrition => Icons.restaurant_menu_outlined,
    DataIntegrityModule.workoutSessions => Icons.fitness_center_outlined,
    DataIntegrityModule.appearanceRoutines => Icons.face_outlined,
    DataIntegrityModule.recoveryEntries => Icons.spa_outlined,
  };
}

IconData _auditIcon(AuditAction action) {
  return switch (action) {
    AuditAction.edit => Icons.edit_outlined,
    AuditAction.delete => Icons.delete_outline,
    AuditAction.undoDelete => Icons.restore_outlined,
  };
}
