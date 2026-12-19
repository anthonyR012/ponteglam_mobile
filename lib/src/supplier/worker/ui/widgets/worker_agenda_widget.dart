import 'package:flutter/material.dart';
import 'package:ponte_glam/config/theme/theme.dart';
import 'package:ponte_glam/core/utils/date_utils.dart';
import 'package:ponte_glam/di/shared_imports.dart';
import 'package:ponte_glam/src/supplier/worker/data/model/worker_agenda_model.dart';
import 'package:ponte_glam/src/supplier/worker/ui/cubit/worker_management_cubit.dart';

class WorkerAgendaWidget extends StatefulWidget {
  const WorkerAgendaWidget({super.key, required this.workerId});

  final int workerId;

  @override
  State<WorkerAgendaWidget> createState() => _WorkerAgendaWidgetState();
}

class _WorkerAgendaWidgetState extends State<WorkerAgendaWidget> {
  late Future<WorkerAgendaModel> _agenda;

  @override
  void initState() {
    super.initState();
    _agenda = _load();
  }

  Future<WorkerAgendaModel> _load() =>
      context.read<WorkerManagementCubit>().getWorkerAgenda(widget.workerId);

  void _reload() {
    setState(() {
      _agenda = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = getIt<AppLocalizations>();

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.workerAgendaTitle,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  color: supplierColorTheme,
                  visualDensity: VisualDensity.compact,
                  onPressed: _reload,
                ),
              ],
            ),
            const SizedBox(height: 8),
            FutureBuilder<WorkerAgendaModel>(
              future: _agenda,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return _Message(
                    icon: Icons.error_outline_rounded,
                    text: l10n.workerAgendaError,
                    color: cancelColorTheme,
                  );
                }
                return _AgendaContent(agenda: snapshot.data!);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AgendaContent extends StatelessWidget {
  const _AgendaContent({required this.agenda});

  final WorkerAgendaModel agenda;

  @override
  Widget build(BuildContext context) {
    final l10n = getIt<AppLocalizations>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (agenda.inProgress.isEmpty)
          _Message(
            icon: Icons.check_circle_outline_rounded,
            text: l10n.workerAgendaFree,
            color: grayTextColorTheme,
          )
        else ...[
          _SectionLabel(
              text: l10n.workerAgendaInProgress, color: successColorTheme),
          for (final item in agenda.inProgress)
            _AppointmentTile(item: item, highlight: true),
        ],
        const SizedBox(height: 16),
        _SectionLabel(
            text: l10n.workerAgendaUpcoming, color: supplierColorTheme),
        if (agenda.upcoming.isEmpty)
          _Message(
            icon: Icons.event_available_rounded,
            text: l10n.workerAgendaEmpty,
            color: grayTextColorTheme,
          )
        else
          for (final item in agenda.upcoming) _AppointmentTile(item: item),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 11,
          letterSpacing: 1.0,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(
      {required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: TextStyle(color: color, fontSize: 13)),
        ),
      ],
    );
  }
}

class _AppointmentTile extends StatelessWidget {
  const _AppointmentTile({required this.item, this.highlight = false});

  final WorkerAppointmentModel item;
  final bool highlight;

  String _schedule() {
    final l10n = getIt<AppLocalizations>();
    final start = AppDateUtils.fromUtc(item.startTime);
    final end = AppDateUtils.fromUtc(item.endTime);
    final now = AppDateUtils.now();
    final isToday = start.year == now.year &&
        start.month == now.month &&
        start.day == now.day;
    final day = isToday
        ? l10n.workerAgendaToday
        : AppDateUtils.format(start, pattern: 'dd/MM/yyyy');
    final from = AppDateUtils.format(start, pattern: 'hh:mm a');
    final to = AppDateUtils.format(end, pattern: 'hh:mm a');
    return '$day · $from - $to';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = getIt<AppLocalizations>();
    final Color accent = highlight
        ? successColorTheme
        : (item.isPending ? seenColorTheme : secondaryColorTheme);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: accent, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.serviceName,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            item.clientName,
            style: const TextStyle(color: grayTextColorTheme, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.schedule_rounded,
                  size: 14, color: grayTextColorTheme),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  _schedule(),
                  style:
                      const TextStyle(color: grayTextColorTheme, fontSize: 12),
                ),
              ),
              if (!highlight)
                Text(
                  item.isPending
                      ? l10n.workerAgendaPending
                      : l10n.workerAgendaConfirmed,
                  style: TextStyle(
                    color: accent,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
