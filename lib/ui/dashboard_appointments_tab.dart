import 'package:flutter/material.dart';

import '../core/api_exception.dart';
import '../features/appointments/appointment.dart';
import '../features/appointments/appointments_api.dart';
import '../features/clients/clients_api.dart';
import '../features/internal/internal_api.dart';
import 'dashboard_date_helpers.dart';

/// Appointments tab: list, filters, create, complete, reschedule, Bolna trigger call.
class DashboardAppointmentsTab extends StatefulWidget {
  const DashboardAppointmentsTab({
    super.key,
    required this.api,
    required this.clientsApi,
    required this.internal,
    required this.onError,
  });

  final AppointmentsApi api;
  final ClientsApi clientsApi;
  final InternalApi internal;
  final void Function(String message) onError;

  @override
  State<DashboardAppointmentsTab> createState() => _DashboardAppointmentsTabState();
}

class _DashboardAppointmentsTabState extends State<DashboardAppointmentsTab> {
  List<Appointment> _items = [];
  List<Map<String, dynamic>> _clients = [];
  bool _loading = true;
  String? _statusFilter;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  String _idOf(Map<String, dynamic> map) => map['id']?.toString() ?? map['_id']?.toString() ?? '';

  (Color, Color) _statusChipColors(ThemeData theme, String status) {
    switch (status) {
      case 'completed':
        return (
          theme.colorScheme.tertiaryContainer,
          theme.colorScheme.onTertiaryContainer,
        );
      case 'cancelled':
        return (
          theme.colorScheme.errorContainer,
          theme.colorScheme.onErrorContainer,
        );
      case 'pending_confirmation':
        return (
          theme.colorScheme.secondaryContainer,
          theme.colorScheme.onSecondaryContainer,
        );
      case 'rescheduled':
        return (
          theme.colorScheme.surfaceContainerHighest,
          theme.colorScheme.onSurfaceVariant,
        );
      default:
        return (
          theme.colorScheme.primaryContainer,
          theme.colorScheme.onPrimaryContainer,
        );
    }
  }

  /// Label vs value colors for appointment detail rows.
  Widget _detailLabelValue(
    ThemeData theme, {
    required String label,
    required String value,
    required Color labelColor,
    TextStyle? valueStyle,
  }) {
    return Text.rich(
      TextSpan(
        style: theme.textTheme.bodyMedium,
        children: [
          TextSpan(
            text: label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: labelColor,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.15,
            ),
          ),
          TextSpan(
            text: value,
            style: valueStyle ??
                theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
          ),
        ],
      ),
    );
  }

  String _clientDisplayName(String? clientId) {
    if (clientId == null || clientId.isEmpty) return 'Unknown client';
    for (final c in _clients) {
      if (_idOf(c) == clientId) {
        final name = '${c['firstName'] ?? ''} ${c['lastName'] ?? ''}'.trim();
        if (name.isNotEmpty) return name;
      }
    }
    return clientId;
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    try {
      final appts = await widget.api.list(status: _statusFilter, limit: 50);
      final cls = await widget.clientsApi.list();
      setState(() {
        _items = appts.map(Appointment.fromJson).toList();
        _clients = cls;
        _loading = false;
      });
    } on ApiException catch (e) {
      setState(() => _loading = false);
      widget.onError(e.message);
    } catch (e) {
      setState(() => _loading = false);
      widget.onError('$e');
    }
  }

  Future<void> _create() async {
    if (_clients.isEmpty) {
      widget.onError('Create a client first.');
      return;
    }
    var startsUtc = DateTime.now().toUtc().add(const Duration(hours: 1));
    var selectedId = _idOf(_clients.first);
    final serviceCtl = TextEditingController(text: 'consult');
    final resourceCtl = TextEditingController(text: 'room-1');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New appointment'),
        content: SizedBox(
          width: 380,
          child: StatefulBuilder(
            builder: (dialogContext, setLocal) => SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedId,
                    decoration: const InputDecoration(labelText: 'Client'),
                    items: [
                      for (final c in _clients)
                        DropdownMenuItem(
                          value: _idOf(c),
                          child: Text(
                            '${c['firstName'] ?? ''} ${c['lastName'] ?? ''}'.trim(),
                          ),
                        ),
                    ],
                    onChanged: (v) => setLocal(() => selectedId = v ?? selectedId),
                  ),
                  ListTile(
                    title: Text('Starts · ${formatLocalFromUtc(startsUtc)}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit_calendar),
                      onPressed: () async {
                        final picked = await pickUtcFromLocal(
                          dialogContext,
                          startsUtc.toLocal(),
                        );
                        if (picked != null) {
                          setLocal(() => startsUtc = picked);
                        }
                      },
                    ),
                  ),
                  TextField(
                    controller: serviceCtl,
                    decoration: const InputDecoration(labelText: 'serviceId'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: resourceCtl,
                    decoration: const InputDecoration(labelText: 'resourceId'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ends: +30 min from starts',
                    style: Theme.of(dialogContext).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (selectedId.isEmpty) return;
              final ends = startsUtc.add(const Duration(minutes: 30));
              try {
                await widget.api.create(
                  clientId: selectedId,
                  startsAtIso: startsUtc.toUtc().toIso8601String(),
                  endsAtIso: ends.toUtc().toIso8601String(),
                  serviceId: serviceCtl.text.trim(),
                  resourceId: resourceCtl.text.trim(),
                );
                if (ctx.mounted) Navigator.pop(ctx);
                await _reload();
              } on ApiException catch (e) {
                widget.onError(e.message);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );

    serviceCtl.dispose();
    resourceCtl.dispose();
  }

  Future<void> _editTimes(String id, DateTime startsUtc, DateTime endsUtc) async {
    var s = startsUtc.toUtc();
    var e = endsUtc.toUtc();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update times'),
        content: StatefulBuilder(
          builder: (dialogContext, setLocal) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                title: Text('Starts · ${formatLocalFromUtc(s)}'),
                trailing: IconButton(
                  icon: const Icon(Icons.edit_calendar),
                  onPressed: () async {
                    final p = await pickUtcFromLocal(
                      dialogContext,
                      s.toLocal(),
                    );
                    if (p != null) setLocal(() => s = p);
                  },
                ),
              ),
              ListTile(
                title: Text('Ends · ${formatLocalFromUtc(e)}'),
                trailing: IconButton(
                  icon: const Icon(Icons.edit_calendar),
                  onPressed: () async {
                    final p = await pickUtcFromLocal(
                      dialogContext,
                      e.toLocal(),
                    );
                    if (p != null) setLocal(() => e = p);
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              try {
                await widget.api.reschedule(
                  appointmentId: id,
                  startsAtIso: s.toUtc().toIso8601String(),
                  endsAtIso: e.toUtc().toIso8601String(),
                );
                if (ctx.mounted) Navigator.pop(ctx);
                await _reload();
              } on ApiException catch (e) {
                widget.onError(e.message);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  Text('Appointments', style: theme.textTheme.titleLarge),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 200,
                        child: DropdownButtonFormField<String?>(
                          value: _statusFilter,
                          decoration: const InputDecoration(
                            labelText: 'Status',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                          isExpanded: true,
                          hint: const Text('All statuses'),
                          items: const [
                            DropdownMenuItem<String?>(value: null, child: Text('All')),
                            DropdownMenuItem(
                              value: 'scheduled',
                              child: Text('scheduled'),
                            ),
                            DropdownMenuItem(
                              value: 'completed',
                              child: Text('completed'),
                            ),
                            DropdownMenuItem(
                              value: 'cancelled',
                              child: Text('cancelled'),
                            ),
                            DropdownMenuItem(
                              value: 'pending_confirmation',
                              child: Text('pending_confirmation'),
                            ),
                            DropdownMenuItem(
                              value: 'rescheduled',
                              child: Text('rescheduled'),
                            ),
                          ],
                          onChanged: (v) {
                            setState(() => _statusFilter = v);
                            _reload();
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: _reload,
                      ),
                      FilledButton.icon(
                        icon: const Icon(Icons.add),
                        label: const Text('Add'),
                        onPressed: _loading ? null : _create,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_items.isEmpty)
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 40,
                      ),
                      child: Text(
                        'No appointments',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: _items.length,
                itemBuilder: (context, i) {
                  final a = _items[i];
                  final id = a.id;
                  final status = a.status;
                  final s = a.startsAt ?? DateTime.now().toUtc();
                  final e = a.endsAt ?? s;
                  final voiceLine = a.voiceOutcome.displaySummary;
                  final resolved = a.voiceOutcome.resolvedOutcome;
                  final chipColors = _statusChipColors(theme, status);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: theme.colorScheme.outlineVariant,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: chipColors.$1,
                                      child: Icon(
                                        Icons.event_available_outlined,
                                        color: chipColors.$2,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${formatLocalFromUtc(s)} → ${formatLocalFromUtc(e)}',
                                            style: theme.textTheme.titleSmall?.copyWith(
                                              fontWeight: FontWeight.w600,
                                              color: theme.colorScheme.onSurface,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Align(
                                            alignment: Alignment.centerLeft,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: chipColors.$1,
                                                borderRadius: BorderRadius.circular(999),
                                                border: Border.all(
                                                  color: Color.alphaBlend(
                                                    chipColors.$2.withOpacity(0.35),
                                                    chipColors.$1,
                                                  ),
                                                ),
                                              ),
                                              child: Text(
                                                status,
                                                style: theme.textTheme.labelSmall?.copyWith(
                                                  color: chipColors.$2,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Divider(height: 1, color: theme.colorScheme.outlineVariant),
                            const SizedBox(height: 12),
                            _detailLabelValue(
                              theme,
                              label: 'CLIENT · ',
                              value: _clientDisplayName(a.clientId),
                              labelColor: theme.colorScheme.outline,
                              valueStyle: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.phone_outlined,
                                  size: 20,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _detailLabelValue(
                                    theme,
                                    label: 'PHONE · ',
                                    value: a.contactPhone?.trim().isNotEmpty == true ? a.contactPhone! : '—',
                                    labelColor: theme.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.category_outlined,
                                  size: 20,
                                  color: theme.colorScheme.secondary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _detailLabelValue(
                                    theme,
                                    label: 'SERVICE / RESOURCE · ',
                                    value: '${a.serviceId ?? '—'} · ${a.resourceId ?? '—'}',
                                    labelColor: theme.colorScheme.secondary,
                                    valueStyle: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (a.previousStartsAt != null && a.previousEndsAt != null) ...[
                              const SizedBox(height: 8),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.history,
                                    size: 20,
                                    color: theme.colorScheme.tertiary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _detailLabelValue(
                                      theme,
                                      label: 'PREVIOUS · ',
                                      value: '${formatLocalFromUtc(a.previousStartsAt!)} → '
                                          '${formatLocalFromUtc(a.previousEndsAt!)}',
                                      labelColor: theme.colorScheme.tertiary,
                                      valueStyle: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            if (voiceLine != null && voiceLine.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.secondaryContainer.withOpacity(0.55),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: theme.colorScheme.outlineVariant,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.record_voice_over_outlined,
                                        size: 18,
                                        color: theme.colorScheme.onSecondaryContainer,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text.rich(
                                          TextSpan(
                                            children: [
                                              TextSpan(
                                                text: 'VOICE · ',
                                                style: theme.textTheme.labelSmall?.copyWith(
                                                  color: theme.colorScheme.secondary,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: 0.4,
                                                ),
                                              ),
                                              TextSpan(
                                                text: voiceLine,
                                                style: theme.textTheme.bodySmall?.copyWith(
                                                  fontStyle: FontStyle.italic,
                                                  color: theme.colorScheme.onSecondaryContainer,
                                                ),
                                              ),
                                            ],
                                          ),
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            if (resolved != null && resolved.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'OUTCOME · ',
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: theme.colorScheme.error,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.35,
                                      ),
                                    ),
                                    TextSpan(
                                      text: resolved,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurface,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 6),
                            if (a.isScheduled || (status != 'completed' && status != 'cancelled')) ...[
                              const SizedBox(height: 12),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: theme.colorScheme.outlineVariant,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 10,
                                  ),
                                  child: Wrap(
                                    alignment: WrapAlignment.end,
                                    spacing: 10,
                                    runSpacing: 8,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      if (a.isScheduled)
                                        Tooltip(
                                          message: 'POST internal/trigger-bolna-call',
                                          child: OutlinedButton.icon(
                                            icon: const Icon(Icons.phone_forwarded, size: 18),
                                            label: const Text('Trigger call'),
                                            onPressed: () async {
                                              try {
                                                await widget.internal.triggerBolnaCall(id);
                                                if (!context.mounted) return;
                                                await showDialog<void>(
                                                  context: context,
                                                  builder: (ctx) => AlertDialog(
                                                    title: const Text('Voice Agent call triggered'),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () => Navigator.pop(ctx),
                                                        child: const Text('OK'),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              } on ApiException catch (ex) {
                                                widget.onError(ex.message);
                                              } catch (e) {
                                                widget.onError('$e');
                                              }
                                            },
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: theme.colorScheme.primary,
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 16,
                                                vertical: 10,
                                              ),
                                              minimumSize: Size.zero,
                                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            ),
                                          ),
                                        ),
                                      if (status != 'completed' && status != 'cancelled')
                                        FilledButton.icon(
                                          icon: const Icon(Icons.check_circle_outline, size: 18),
                                          label: const Text('Mark as Complete'),
                                          onPressed: () async {
                                            try {
                                              await widget.api.complete(id);
                                              await _reload();
                                            } on ApiException catch (ex) {
                                              widget.onError(ex.message);
                                            }
                                          },
                                          style: FilledButton.styleFrom(
                                            backgroundColor: theme.colorScheme.tertiary,
                                            foregroundColor: theme.colorScheme.onTertiary,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 18,
                                              vertical: 10,
                                            ),
                                            minimumSize: Size.zero,
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
