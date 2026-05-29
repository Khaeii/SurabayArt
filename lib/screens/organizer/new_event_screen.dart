import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../../data/app_state.dart';
import '../../models/models.dart';
import '../../utils/app_theme.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class NewEventScreen extends StatefulWidget {
  final Event? existing;
  const NewEventScreen({super.key, this.existing});
  @override
  State<NewEventScreen> createState() => _NewEventScreenState();
}

class _NewEventScreenState extends State<NewEventScreen> {
  final _namaCtrl = TextEditingController();
  final _hargaCtrl = TextEditingController();
  final _lokasiCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();
  DateTime? _tanggalMulai;
  DateTime? _tanggalSelesai;
  List<_SesiForm> _sesiList = [];
  bool _isLoading = false;
  File? _posterImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final e = widget.existing!;
      _namaCtrl.text = e.namaEvent;
      _hargaCtrl.text = e.hargaTiket.toStringAsFixed(0);
      _lokasiCtrl.text = e.lokasi;
      _deskripsiCtrl.text = e.deskripsi;
      _tanggalMulai = e.tanggalMulai;
      _tanggalSelesai = e.tanggalSelesai;
      _sesiList = e.sesi
          .map(
            (s) => _SesiForm(
              id: s.id,
              startHour: s.startTime.hour,
              startMin: s.startTime.minute,
              endHour: s.endTime.hour,
              endMin: s.endTime.minute,
              kuotaCtrl: TextEditingController(text: s.kuota.toString()),
            ),
          )
          .toList();
    }
    if (_sesiList.isEmpty) {
      _addSesi();
    }
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _hargaCtrl.dispose();
    _lokasiCtrl.dispose();
    _deskripsiCtrl.dispose();
    for (final s in _sesiList) {
      s.kuotaCtrl.dispose();
    }
    super.dispose();
  }

  void _addSesi() {
    setState(() {
      _sesiList.add(
        _SesiForm(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          startHour: 9,
          startMin: 0,
          endHour: 12,
          endMin: 0,
          kuotaCtrl: TextEditingController(text: '50'),
        ),
      );
    });
  }

  void _removeSesi(int index) {
    if (_sesiList.length <= 1) return;
    setState(() {
      _sesiList[index].kuotaCtrl.dispose();
      _sesiList.removeAt(index);
    });
  }

  Future<void> _pickDate(bool isStart) async {
    final initial = isStart
        ? (_tanggalMulai ?? DateTime.now())
        : (_tanggalSelesai ?? DateTime.now());
    await showCupertinoModalPopup(
      context: context,
      builder: (ctx) => Container(
        height: 280,
        color: AppColors.white,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text(
                      'Batal',
                      style: TextStyle(color: AppColors.textMid),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                  Text(
                    isStart ? 'Tanggal Mulai' : 'Tanggal Selesai',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text(
                      'Selesai',
                      style: TextStyle(
                        color: AppColors.brown,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: initial,
                onDateTimeChanged: (dt) {
                  setState(() {
                    if (isStart) {
                      _tanggalMulai = dt;
                    } else {
                      _tanggalSelesai = dt;
                    }
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickTime(int sesiIndex, bool isStart) async {
    final sesi = _sesiList[sesiIndex];
    final initialHour = isStart ? sesi.startHour : sesi.endHour;
    final initialMin = isStart ? sesi.startMin : sesi.endMin;
    await showCupertinoModalPopup(
      context: context,
      builder: (ctx) => Container(
        height: 250,
        color: AppColors.white,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text(
                      'Batal',
                      style: TextStyle(color: AppColors.textMid),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                  Text(
                    isStart ? 'Jam Mulai' : 'Jam Selesai',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text(
                      'Selesai',
                      style: TextStyle(
                        color: AppColors.brown,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.time,
                use24hFormat: true,
                initialDateTime: DateTime(2024, 1, 1, initialHour, initialMin),
                onDateTimeChanged: (dt) {
                  setState(() {
                    if (isStart) {
                      _sesiList[sesiIndex].startHour = dt.hour;
                      _sesiList[sesiIndex].startMin = dt.minute;
                    } else {
                      _sesiList[sesiIndex].endHour = dt.hour;
                      _sesiList[sesiIndex].endMin = dt.minute;
                    }
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (pickedFile != null) {
      setState(() {
        _posterImage = File(pickedFile.path);
      });
    }
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'dd/mm/yy';
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year.toString().substring(2)}';
  }

  void _save() async {
    if (_namaCtrl.text.trim().isEmpty ||
        _tanggalMulai == null ||
        _tanggalSelesai == null ||
        _lokasiCtrl.text.trim().isEmpty) {
      showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: const Text('Data Tidak Lengkap'),
          content: const Text('Mohon isi semua field yang diperlukan.'),
          actions: [
            CupertinoDialogAction(
              child: const Text('OK'),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      );
      return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 300));
    final state = context.read<AppState>();
    final orgId = state.loggedInOrganizerId ?? 'o1';
    final org = state.organizers.firstWhere(
      (o) => o.id == orgId,
      orElse: () => state.organizers.first,
    );
    final sessions = _sesiList
        .map(
          (s) => EventSession(
            id: s.id,
            startTime: TimeOfDaySimple(hour: s.startHour, minute: s.startMin),
            endTime: TimeOfDaySimple(hour: s.endHour, minute: s.endMin),
            kuota: int.tryParse(s.kuotaCtrl.text) ?? 0,
          ),
        )
        .toList();
    final totalKuota = sessions.fold(0, (sum, s) => sum + s.kuota);
    if (widget.existing == null) {
      state.addEvent(
        Event(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          namaEvent: _namaCtrl.text.trim(),
          tanggalMulai: _tanggalMulai!,
          tanggalSelesai: _tanggalSelesai!,
          hargaTiket: double.tryParse(
                _hargaCtrl.text.replaceAll('.', '').replaceAll(',', ''),
              ) ??
              0,
          lokasi: _lokasiCtrl.text.trim(),
          deskripsi: _deskripsiCtrl.text.trim(),
          sesi: sessions,
          status: EventStatus.pending,
          organizerId: orgId,
          organizerNama: org.instansi,
          totalKuota: totalKuota,
        ),
      );
    } else {
      state.updateEvent(
        Event(
          id: widget.existing!.id,
          namaEvent: _namaCtrl.text.trim(),
          tanggalMulai: _tanggalMulai!,
          tanggalSelesai: _tanggalSelesai!,
          hargaTiket: double.tryParse(
                _hargaCtrl.text.replaceAll('.', '').replaceAll(',', ''),
              ) ??
              0,
          lokasi: _lokasiCtrl.text.trim(),
          deskripsi: _deskripsiCtrl.text.trim(),
          sesi: sessions,
          status: widget.existing!.status,
          organizerId: widget.existing!.organizerId,
          organizerNama: widget.existing!.organizerNama,
          totalKuota: totalKuota,
          tiketTerjual: widget.existing!.tiketTerjual,
        ),
      );
    }
    setState(() => _isLoading = false);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: const Color(0xFF3D2B1F),
      child: Stack(
        children: [
          // Background
          Container(
            height: 220,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2A1D14), Color(0xFF5C3D2E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Top bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(
                          CupertinoIcons.chevron_left,
                          color: AppColors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        widget.existing == null
                            ? 'Create Your Event'
                            : 'Edit Event',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 22,
                          fontFamily: 'Georgia',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                // Form card
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.white.withOpacity(0.92),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.only(
                        left: 20,
                        right: 20,
                        top: 20,
                        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _formLabel('Nama Event'),
                          _textField(_namaCtrl, 'Masukkan nama event'),
                          const SizedBox(height: 14),
                          // Date picker
                          GestureDetector(
                            onTap: () {},
                            child: Row(
                              children: [
                                const Icon(
                                  CupertinoIcons.calendar,
                                  size: 18,
                                  color: AppColors.textMid,
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () => _pickDate(true),
                                  child: Text(
                                    _formatDate(_tanggalMulai),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textDark,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 8),
                                  child: Icon(
                                    CupertinoIcons.arrow_right,
                                    size: 14,
                                    color: AppColors.textLight,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => _pickDate(false),
                                  child: Text(
                                    _formatDate(_tanggalSelesai),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textDark,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _formLabel('Harga Tiket'),
                                    _textField(
                                      _hargaCtrl,
                                      'Rp 10.xxx',
                                      keyboard: TextInputType.number,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _formLabel('Lokasi'),
                                    _textField(_lokasiCtrl, 'Lokasi event'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          // Sesi
                          ..._sesiList.asMap().entries.map((entry) {
                            final i = entry.key;
                            final s = entry.value;
                            return _buildSesiRow(i, s);
                          }),
                          // Sesi buttons
                          Row(
                            children: [
                              if (_sesiList.length > 1)
                                GestureDetector(
                                  onTap: () =>
                                      _removeSesi(_sesiList.length - 1),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: AppColors.divider,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'Hapus Sesi',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textMid,
                                      ),
                                    ),
                                  ),
                                ),
                              const Spacer(),
                              GestureDetector(
                                onTap: _addSesi,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.brown,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'Tambah Sesi',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _formLabel('Deskripsi'),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.creamDark,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: CupertinoTextField(
                              controller: _deskripsiCtrl,
                              placeholder: 'Tuliskan deskripsi event',
                              maxLines: 5,
                              minLines: 4,
                              padding: const EdgeInsets.all(12),
                              decoration: null,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textDark,
                              ),
                              placeholderStyle: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textLight,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _formLabel('Upload Poster'),
                          GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 24),
                              decoration: BoxDecoration(
                                color: AppColors.creamDark,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.divider,
                                ),
                              ),
                              child: _posterImage != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.file(
                                        _posterImage!,
                                        height: 200,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : const Column(
                                      children: [
                                        Icon(
                                          CupertinoIcons.photo,
                                          color: AppColors.textLight,
                                          size: 28,
                                        ),
                                        SizedBox(height: 8),
                                        Text(
                                          'Klik untuk mengunggah',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: AppColors.brown,
                                            decoration:
                                                TextDecoration.underline,
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'PNG atau JPG',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textLight,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 13,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: AppColors.divider,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Center(
                                      child: Text(
                                        'Cancel',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textMid,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: GestureDetector(
                                  onTap: _isLoading ? null : _save,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 13,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.brown,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Center(
                                      child: _isLoading
                                          ? const CupertinoActivityIndicator(
                                              color: AppColors.white,
                                            )
                                          : const Text(
                                              'Save',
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSesiRow(int i, _SesiForm s) {
    final sesiNum = i + 1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Sesi $sesiNum : ',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMid,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.creamDark,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: CupertinoTextField(
                          controller: s.kuotaCtrl,
                          placeholder: 'Isi kuota',
                          keyboardType: TextInputType.number,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: null,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => _pickTime(i, true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.creamDark,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          TimeOfDaySimple(
                            hour: s.startHour,
                            minute: s.startMin,
                          ).format(),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(
                        CupertinoIcons.arrow_right,
                        size: 12,
                        color: AppColors.textLight,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _pickTime(i, false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.creamDark,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          TimeOfDaySimple(
                            hour: s.endHour,
                            minute: s.endMin,
                          ).format(),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _formLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
      ),
    );
  }

  Widget _textField(
    TextEditingController ctrl,
    String placeholder, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.creamDark,
        borderRadius: BorderRadius.circular(10),
      ),
      child: CupertinoTextField(
        controller: ctrl,
        placeholder: placeholder,
        keyboardType: keyboard,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: null,
        style: const TextStyle(fontSize: 14, color: AppColors.textDark),
        placeholderStyle: const TextStyle(
          fontSize: 14,
          color: AppColors.textLight,
        ),
      ),
    );
  }
}

class _SesiForm {
  final String id;
  int startHour, startMin, endHour, endMin;
  final TextEditingController kuotaCtrl;
  _SesiForm({
    required this.id,
    required this.startHour,
    required this.startMin,
    required this.endHour,
    required this.endMin,
    required this.kuotaCtrl,
  });
}
