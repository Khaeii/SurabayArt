// ============================================================
// MODELS
// ============================================================

enum EventStatus { pending, approved, rejected }

enum UserStatus { aktif, nonaktif }

class AppUser {
  String id;
  String nama;
  String email;
  String password;
  UserStatus status;

  AppUser({
    required this.id,
    required this.nama,
    required this.email,
    required this.password,
    this.status = UserStatus.aktif,
  });
}

class Organizer {
  String id;
  String nama;
  String nik;
  String email;
  String instansi;
  String password;
  UserStatus status;

  Organizer({
    required this.id,
    required this.nama,
    required this.nik,
    required this.email,
    required this.instansi,
    required this.password,
    this.status = UserStatus.aktif,
  });
}

class EventSession {
  String id;
  TimeOfDaySimple startTime;
  TimeOfDaySimple endTime;
  int kuota;

  EventSession({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.kuota,
  });
}

class TimeOfDaySimple {
  final int hour;
  final int minute;

  const TimeOfDaySimple({required this.hour, required this.minute});

  String format() {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class Event {
  String id;
  String namaEvent;
  DateTime tanggalMulai;
  DateTime tanggalSelesai;
  double hargaTiket;
  String lokasi;
  String deskripsi;
  List<EventSession> sesi;
  String? posterPath;
  EventStatus status;
  String organizerId;
  String organizerNama;
  int totalKuota;
  int tiketTerjual;

  Event({
    required this.id,
    required this.namaEvent,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.hargaTiket,
    required this.lokasi,
    required this.deskripsi,
    required this.sesi,
    this.posterPath,
    this.status = EventStatus.pending,
    required this.organizerId,
    required this.organizerNama,
    required this.totalKuota,
    this.tiketTerjual = 0,
  });

  String get formattedTanggal {
    return '${_formatDate(tanggalMulai)} - ${_formatDate(tanggalSelesai)}';
  }

  String get formattedHarga {
    return 'Rp ${hargaTiket.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')},00';
  }

  String _formatDate(DateTime d) {
    const months = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${d.day} ${months[d.month]} ${d.year}';
  }
}
