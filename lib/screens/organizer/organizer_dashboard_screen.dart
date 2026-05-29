import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../../data/app_state.dart';
import '../../models/models.dart';
import '../../utils/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import 'new_event_screen.dart';

class OrganizerDashboardScreen extends StatelessWidget {
  const OrganizerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final orgId = state.loggedInOrganizerId ?? 'o1';
    final myEvents = state.eventsForOrganizer(orgId);

    return CupertinoPageScaffold(
      backgroundColor: AppColors.cream,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DashboardHeader(
                title: 'Organizer Dashboard',
                subtitle: 'Kelola event dan pantau penjualan tiket.',
              ),
              const SizedBox(height: 16),
              _buildOverview(state, orgId),
              const SizedBox(height: 8),
              _buildNewEventCard(context),
              const SizedBox(height: 8),
              _buildMyEvents(context, myEvents, state),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverview(AppState state, String orgId) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Overview', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OverviewCard(
                  title: 'Total Event',
                  value: state.totalEventOrganizer(orgId).toString(),
                  subtitle: 'Event terjalankan',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OverviewCard(
                  title: 'Event Aktif',
                  value: state.eventAktifOrganizer(orgId).toString(),
                  subtitle: 'Event sedang berjalan',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OverviewCard(
                  title: 'Tiket Terjual',
                  value: state.tiketTerjualOrganizer(orgId).toString(),
                  subtitle: 'Total tiket',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OverviewCard(
                  title: 'Menunggu Validasi',
                  value: state.menungguValidasiOrganizer(orgId).toString(),
                  subtitle: 'Event Perlu persetujuan',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNewEventCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          CupertinoPageRoute(builder: (_) => const NewEventScreen()),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.brown.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('New Event', style: AppTextStyles.sectionTitle),
                const SizedBox(height: 2),
                Text(
                  'Buat event sekarang!!',
                  style: TextStyle(fontSize: 13, color: AppColors.textLight),
                ),
              ],
            ),
            const Spacer(),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.brown,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                CupertinoIcons.add,
                color: AppColors.white,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyEvents(
    BuildContext context,
    List<Event> events,
    AppState state,
  ) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('My Event', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 12),
          if (events.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'Belum ada event.',
                  style: TextStyle(color: AppColors.textLight),
                ),
              ),
            ),
          ...events.map((e) => _eventCard(context, e, state)),
        ],
      ),
    );
  }

  Widget _eventCard(BuildContext context, Event event, AppState state) {
    Color statusColor;
    switch (event.status) {
      case EventStatus.pending:
        statusColor = AppColors.yellow;
        break;
      case EventStatus.approved:
        statusColor = AppColors.green;
        break;
      case EventStatus.rejected:
        statusColor = AppColors.red;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          // Status bar on left
          Container(
            width: 5,
            height: null,
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                bottomLeft: Radius.circular(14),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.namaEvent,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _infoRow('Tanggal', event.formattedTanggal),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Expanded(child: _infoRow('Lokasi', event.lokasi)),
                      Expanded(child: _infoRow('Harga', event.formattedHarga)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Expanded(
                        child: _infoRow(
                          'Kuota Tiket',
                          event.totalKuota.toString(),
                        ),
                      ),
                      Expanded(
                        child: _infoRow(
                          'Tiket Tersisa',
                          (event.totalKuota - event.tiketTerjual).toString(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ActionButton(
                        label: 'Edit',
                        color: AppColors.brown,
                        onTap: () {
                          Navigator.push(
                            context,
                            CupertinoPageRoute(
                              builder: (_) => NewEventScreen(existing: event),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      ActionButton(
                        label: 'Hapus',
                        color: AppColors.red,
                        outlined: true,
                        onTap: () async {
                          final ok = await showConfirmDialog(
                            context,
                            title: 'Hapus Event',
                            message: 'Hapus event "${event.namaEvent}"?',
                            confirmText: 'Hapus',
                            destructive: true,
                          );
                          if (ok == true) state.deleteEvent(event.id);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.label),
          Text(value, style: AppTextStyles.value),
        ],
      ),
    );
  }
}
