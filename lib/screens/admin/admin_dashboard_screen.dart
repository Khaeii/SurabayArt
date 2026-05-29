import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/app_state.dart';
import '../../models/models.dart';
import '../../utils/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedTab = 0; // 0=validasi 1=user 2=organizer
  final _userSearch = TextEditingController();
  final _orgSearch = TextEditingController();
  String _userQuery = '';
  String _orgQuery = '';

  @override
  void dispose() {
    _userSearch.dispose();
    _orgSearch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return CupertinoPageScaffold(
      backgroundColor: AppColors.cream,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DashboardHeader(
                title: 'Admin Dashboard',
                subtitle: 'Kelola pengguna, penyelenggara, dan validasi event.',
              ),
              const SizedBox(height: 16),
              // Overview
              _buildOverview(state),
              const SizedBox(height: 8),
              // Actions
              _buildActionsSection(state),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverview(AppState state) {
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
                  title: 'Total Pengguna',
                  value: state.totalPengguna.toString(),
                  subtitle: 'Akun terdaftar',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OverviewCard(
                  title: 'Total Organizer',
                  value: state.totalOrganizer.toString(),
                  subtitle: 'Penyelenggara Aktif',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OverviewCard(
                  title: 'Event Aktif',
                  value: state.totalEventAktif.toString(),
                  subtitle: 'Sudah disetujui',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OverviewCard(
                  title: 'Menunggu Validasi',
                  value: state.totalMenungguValidasi.toString(),
                  subtitle: 'Perlu ditinjau',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionsSection(AppState state) {
    return SectionCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Actions', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 12),
          // Tab bar
          Row(
            children: [
              _tabButton('Validasi', 0),
              const SizedBox(width: 8),
              _tabButton('User', 1),
              const SizedBox(width: 8),
              _tabButton('Organizer', 2),
            ],
          ),
          const SizedBox(height: 16),
          if (_selectedTab == 0) _buildValidasiTab(state),
          if (_selectedTab == 1) _buildUserTab(state),
          if (_selectedTab == 2) _buildOrganizerTab(state),
        ],
      ),
    );
  }

  Widget _tabButton(String label, int index) {
    final selected = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.brown : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.brown : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.white : AppColors.textMid,
          ),
        ),
      ),
    );
  }

  // ── VALIDASI TAB ──────────────────────────────────────────────────────────
  Widget _buildValidasiTab(AppState state) {
    final pending = state.pendingEvents;
    if (pending.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Tidak ada event yang menunggu validasi.',
            style: TextStyle(color: AppColors.textLight),
          ),
        ),
      );
    }
    return Column(
      children: pending.map((e) => _eventValidasiCard(e, state)).toList(),
    );
  }

  Widget _eventValidasiCard(Event event, AppState state) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  event.namaEvent,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              const StatusBadge(label: 'Pending', color: AppColors.pending),
            ],
          ),
          const SizedBox(height: 8),
          _infoRow('Tanggal', event.formattedTanggal),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(child: _infoRow('Lokasi', event.lokasi)),
              Expanded(child: _infoRow('Harga', event.formattedHarga)),
            ],
          ),
          const SizedBox(height: 4),
          _infoRow('Organizer', event.organizerNama),
          if (event.deskripsi.isNotEmpty) ...[
            const SizedBox(height: 4),
            _infoRow('Deskripsi', event.deskripsi),
          ],
          const SizedBox(height: 12),
          const Divider(color: AppColors.divider, height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    final ok = await showConfirmDialog(
                      context,
                      title: 'Setujui Event',
                      message: 'Setujui event "${event.namaEvent}"?',
                      confirmText: 'Setujui',
                    );
                    if (ok == true) state.approveEvent(event.id);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.green,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Text(
                        'Setujui Permintaan',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    final ok = await showConfirmDialog(
                      context,
                      title: 'Tolak Event',
                      message: 'Tolak event "${event.namaEvent}"?',
                      confirmText: 'Tolak',
                      destructive: true,
                    );
                    if (ok == true) state.rejectEvent(event.id);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Text(
                        'Tolak Permintaan',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── USER TAB ──────────────────────────────────────────────────────────────
  Widget _buildUserTab(AppState state) {
    final filtered = state.users
        .where(
          (u) =>
              u.nama.toLowerCase().contains(_userQuery.toLowerCase()) ||
              u.email.toLowerCase().contains(_userQuery.toLowerCase()),
        )
        .toList();
    return Column(
      children: [
        AppSearchBar(
          controller: _userSearch,
          placeholder: 'Cari nama atau email...',
          onChanged: (v) => setState(() => _userQuery = v),
        ),
        const SizedBox(height: 12),
        ...filtered.map((u) => _userCard(u, state)),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: () => _showUserDialog(context, state, null),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: AppColors.brown,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.add, color: AppColors.white, size: 16),
                SizedBox(width: 6),
                Text(
                  'Tambah User',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _userCard(AppUser user, AppState state) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            user.nama,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          _infoRow('Email', user.email),
          _infoRow('Password', '••••••••'),
          _infoRow(
            'Status',
            user.status == UserStatus.aktif ? 'Aktif' : 'Non-Aktif',
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ActionButton(
                label: 'Edit',
                color: AppColors.brown,
                onTap: () => _showUserDialog(context, state, user),
              ),
              const SizedBox(width: 8),
              ActionButton(
                label: 'Hapus',
                color: AppColors.red,
                outlined: true,
                onTap: () async {
                  final ok = await showConfirmDialog(
                    context,
                    title: 'Hapus User',
                    message: 'Hapus user ${user.nama}?',
                    confirmText: 'Hapus',
                    destructive: true,
                  );
                  if (ok == true) state.deleteUser(user.id);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showUserDialog(
    BuildContext context,
    AppState state,
    AppUser? existing,
  ) {
    final namaCtrl = TextEditingController(text: existing?.nama ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final passCtrl = TextEditingController(text: existing?.password ?? '');
    var status = existing?.status ?? UserStatus.aktif;

    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existing == null ? 'Tambah User' : 'Edit User',
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: 16),
                _formField('Nama', namaCtrl, 'Masukkan nama'),
                _formField('Email', emailCtrl, 'Masukkan email'),
                _formField(
                  'Password',
                  passCtrl,
                  'Masukkan password',
                  obscure: true,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Status',
                  style: TextStyle(fontSize: 13, color: AppColors.textMid),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _statusChip(
                      'Aktif',
                      status == UserStatus.aktif,
                      () => setLocal(() => status = UserStatus.aktif),
                    ),
                    const SizedBox(width: 8),
                    _statusChip(
                      'Non-Aktif',
                      status == UserStatus.nonaktif,
                      () => setLocal(() => status = UserStatus.nonaktif),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.divider),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Center(
                            child: Text(
                              'Batal',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (namaCtrl.text.trim().isEmpty ||
                              emailCtrl.text.trim().isEmpty) {
                            return;
                          }
                          if (existing == null) {
                            state.addUser(
                              AppUser(
                                id: DateTime.now()
                                    .millisecondsSinceEpoch
                                    .toString(),
                                nama: namaCtrl.text.trim(),
                                email: emailCtrl.text.trim(),
                                password: passCtrl.text.trim(),
                                status: status,
                              ),
                            );
                          } else {
                            state.updateUser(
                              AppUser(
                                id: existing.id,
                                nama: namaCtrl.text.trim(),
                                email: emailCtrl.text.trim(),
                                password: passCtrl.text.trim(),
                                status: status,
                              ),
                            );
                          }
                          Navigator.pop(ctx);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            color: AppColors.brown,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Center(
                            child: Text(
                              'Simpan',
                              style: TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── ORGANIZER TAB ─────────────────────────────────────────────────────────
  Widget _buildOrganizerTab(AppState state) {
    final filtered = state.organizers
        .where(
          (o) =>
              o.nama.toLowerCase().contains(_orgQuery.toLowerCase()) ||
              o.instansi.toLowerCase().contains(_orgQuery.toLowerCase()),
        )
        .toList();
    return Column(
      children: [
        AppSearchBar(
          controller: _orgSearch,
          placeholder: 'Cari nama atau instansi...',
          onChanged: (v) => setState(() => _orgQuery = v),
        ),
        const SizedBox(height: 12),
        ...filtered.map((o) => _organizerCard(o, state)),
        GestureDetector(
          onTap: () => _showOrganizerDialog(context, state, null),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: AppColors.brown,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.add, color: AppColors.white, size: 16),
                SizedBox(width: 6),
                Text(
                  'Tambah Organizer',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _organizerCard(Organizer org, AppState state) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            org.instansi,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          _infoRow('Nama', org.nama),
          _infoRow('NIK', org.nik),
          _infoRow('Email', org.email),
          _infoRow('Instansi', org.instansi),
          _infoRow('Password', '••••••••'),
          _infoRow(
            'Status',
            org.status == UserStatus.aktif ? 'Aktif' : 'Non-Aktif',
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ActionButton(
                label: 'Edit',
                color: AppColors.brown,
                onTap: () => _showOrganizerDialog(context, state, org),
              ),
              const SizedBox(width: 8),
              ActionButton(
                label: 'Hapus',
                color: AppColors.red,
                outlined: true,
                onTap: () async {
                  final ok = await showConfirmDialog(
                    context,
                    title: 'Hapus Organizer',
                    message: 'Hapus organizer ${org.nama}?',
                    confirmText: 'Hapus',
                    destructive: true,
                  );
                  if (ok == true) state.deleteOrganizer(org.id);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showOrganizerDialog(
    BuildContext context,
    AppState state,
    Organizer? existing,
  ) {
    final namaCtrl = TextEditingController(text: existing?.nama ?? '');
    final nikCtrl = TextEditingController(text: existing?.nik ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final instansiCtrl = TextEditingController(text: existing?.instansi ?? '');
    final passCtrl = TextEditingController(text: existing?.password ?? '');
    var status = existing?.status ?? UserStatus.aktif;

    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existing == null ? 'Tambah Organizer' : 'Edit Organizer',
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: 16),
                _formField('Nama', namaCtrl, 'Masukkan nama'),
                _formField(
                  'NIK',
                  nikCtrl,
                  'Masukkan NIK',
                  keyboard: TextInputType.number,
                ),
                _formField('Email', emailCtrl, 'Masukkan email'),
                _formField('Instansi', instansiCtrl, 'Masukkan nama instansi'),
                _formField(
                  'Password',
                  passCtrl,
                  'Masukkan password',
                  obscure: true,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Status',
                  style: TextStyle(fontSize: 13, color: AppColors.textMid),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _statusChip(
                      'Aktif',
                      status == UserStatus.aktif,
                      () => setLocal(() => status = UserStatus.aktif),
                    ),
                    const SizedBox(width: 8),
                    _statusChip(
                      'Non-Aktif',
                      status == UserStatus.nonaktif,
                      () => setLocal(() => status = UserStatus.nonaktif),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.divider),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Center(
                            child: Text(
                              'Batal',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (namaCtrl.text.trim().isEmpty) return;
                          if (existing == null) {
                            state.addOrganizer(
                              Organizer(
                                id: DateTime.now()
                                    .millisecondsSinceEpoch
                                    .toString(),
                                nama: namaCtrl.text.trim(),
                                nik: nikCtrl.text.trim(),
                                email: emailCtrl.text.trim(),
                                instansi: instansiCtrl.text.trim(),
                                password: passCtrl.text.trim(),
                                status: status,
                              ),
                            );
                          } else {
                            state.updateOrganizer(
                              Organizer(
                                id: existing.id,
                                nama: namaCtrl.text.trim(),
                                nik: nikCtrl.text.trim(),
                                email: emailCtrl.text.trim(),
                                instansi: instansiCtrl.text.trim(),
                                password: passCtrl.text.trim(),
                                status: status,
                              ),
                            );
                          }
                          Navigator.pop(ctx);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            color: AppColors.brown,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Center(
                            child: Text(
                              'Simpan',
                              style: TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text(label, style: AppTextStyles.label)),
          const Text(': ', style: AppTextStyles.label),
          Expanded(child: Text(value, style: AppTextStyles.value)),
        ],
      ),
    );
  }

  Widget _formField(
    String label,
    TextEditingController ctrl,
    String placeholder, {
    bool obscure = false,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textMid,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: AppColors.creamDark,
              borderRadius: BorderRadius.circular(10),
            ),
            child: CupertinoTextField(
              controller: ctrl,
              placeholder: placeholder,
              obscureText: obscure,
              keyboardType: keyboard,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: null,
              style: const TextStyle(fontSize: 14, color: AppColors.textDark),
              placeholderStyle: const TextStyle(
                fontSize: 14,
                color: AppColors.textLight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.brown : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.brown : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: selected ? AppColors.white : AppColors.textMid,
          ),
        ),
      ),
    );
  }
}
