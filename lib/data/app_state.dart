import 'package:flutter/foundation.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  // ── Auth ──────────────────────────────────────────────────
  String? _loggedInRole; // 'admin' | 'organizer'
  String? _loggedInOrganizerId;

  String? get loggedInRole => _loggedInRole;
  String? get loggedInOrganizerId => _loggedInOrganizerId;

  void login(String role, {String? organizerId}) {
    _loggedInRole = role;
    _loggedInOrganizerId = organizerId;
    notifyListeners();
  }

  void logout() {
    _loggedInRole = null;
    _loggedInOrganizerId = null;
    notifyListeners();
  }

  // ── Users ─────────────────────────────────────────────────
  final List<AppUser> _users = [
    AppUser(
      id: 'u1',
      nama: 'Sakha',
      email: 'sakha@gmail.com',
      password: 'surabayaArt12345678',
    ),
    AppUser(
      id: 'u2',
      nama: 'Budi Santoso',
      email: 'budi@gmail.com',
      password: 'password123',
    ),
    AppUser(
      id: 'u3',
      nama: 'Dewi Rahayu',
      email: 'dewi@gmail.com',
      password: 'dewi2024',
    ),
    AppUser(
      id: 'u4',
      nama: 'Andi Pratama',
      email: 'andi@gmail.com',
      password: 'andi123',
      status: UserStatus.nonaktif,
    ),
  ];

  List<AppUser> get users => List.unmodifiable(_users);

  void addUser(AppUser u) {
    _users.add(u);
    notifyListeners();
  }

  void updateUser(AppUser updated) {
    final idx = _users.indexWhere((u) => u.id == updated.id);
    if (idx != -1) {
      _users[idx] = updated;
      notifyListeners();
    }
  }

  void deleteUser(String id) {
    _users.removeWhere((u) => u.id == id);
    notifyListeners();
  }

  // ── Organizers ────────────────────────────────────────────
  final List<Organizer> _organizers = [
    Organizer(
      id: 'o1',
      nama: 'Amanda Zahra',
      nik: '3201012304900001',
      email: 'ArtSpace_Sub@gmail.com',
      instansi: 'Art Space Sub',
      password: 'ARTsub!!',
    ),
    Organizer(
      id: 'o2',
      nama: 'Rizky Hidayat',
      nik: '3578901234560001',
      email: 'galeri_rizky@gmail.com',
      instansi: 'Galeri Rizky',
      password: 'galeri2024',
    ),
    Organizer(
      id: 'o3',
      nama: 'Sinta Maharani',
      nik: '3573219876540001',
      email: 'sinta_art@gmail.com',
      instansi: 'Sinta Creative',
      password: 'sinta123',
      status: UserStatus.nonaktif,
    ),
  ];

  List<Organizer> get organizers => List.unmodifiable(_organizers);

  void addOrganizer(Organizer o) {
    _organizers.add(o);
    notifyListeners();
  }

  void updateOrganizer(Organizer updated) {
    final idx = _organizers.indexWhere((o) => o.id == updated.id);
    if (idx != -1) {
      _organizers[idx] = updated;
      notifyListeners();
    }
  }

  void deleteOrganizer(String id) {
    _organizers.removeWhere((o) => o.id == id);
    notifyListeners();
  }

  // ── Events ────────────────────────────────────────────────
  final List<Event> _events = [
    Event(
      id: 'e1',
      namaEvent: 'O. H. SUPONO',
      tanggalMulai: DateTime(2024, 9, 28),
      tanggalSelesai: DateTime(2024, 10, 13),
      hargaTiket: 55000,
      lokasi: 'Orasis Art Space',
      deskripsi:
          'Pameran lukisan karya O. H. Supono yang menampilkan karya-karya terbaik seniman legendaris Indonesia.',
      sesi: [
        EventSession(
          id: 's1',
          startTime: const TimeOfDaySimple(hour: 9, minute: 0),
          endTime: const TimeOfDaySimple(hour: 12, minute: 0),
          kuota: 50,
        ),
        EventSession(
          id: 's2',
          startTime: const TimeOfDaySimple(hour: 13, minute: 0),
          endTime: const TimeOfDaySimple(hour: 17, minute: 0),
          kuota: 50,
        ),
      ],
      status: EventStatus.pending,
      organizerId: 'o1',
      organizerNama: 'Art Space Sub',
      totalKuota: 100,
      tiketTerjual: 24,
    ),
    Event(
      id: 'e2',
      namaEvent: 'O. H. SUPONO',
      tanggalMulai: DateTime(2024, 9, 28),
      tanggalSelesai: DateTime(2024, 10, 13),
      hargaTiket: 55000,
      lokasi: 'Orasis Art Space',
      deskripsi: 'Pameran seni rupa kontemporer.',
      sesi: [
        EventSession(
          id: 's3',
          startTime: const TimeOfDaySimple(hour: 10, minute: 0),
          endTime: const TimeOfDaySimple(hour: 14, minute: 0),
          kuota: 40,
        ),
      ],
      status: EventStatus.approved,
      organizerId: 'o1',
      organizerNama: 'Art Space Sub',
      totalKuota: 40,
      tiketTerjual: 10,
    ),
    Event(
      id: 'e3',
      namaEvent: 'Pameran Batik Nusantara',
      tanggalMulai: DateTime(2024, 10, 1),
      tanggalSelesai: DateTime(2024, 10, 20),
      hargaTiket: 35000,
      lokasi: 'Balai Pemuda Surabaya',
      deskripsi: 'Pameran batik dari seluruh nusantara.',
      sesi: [
        EventSession(
          id: 's4',
          startTime: const TimeOfDaySimple(hour: 8, minute: 0),
          endTime: const TimeOfDaySimple(hour: 16, minute: 0),
          kuota: 200,
        ),
      ],
      status: EventStatus.approved,
      organizerId: 'o2',
      organizerNama: 'Galeri Rizky',
      totalKuota: 200,
      tiketTerjual: 150,
    ),
    Event(
      id: 'e4',
      namaEvent: 'Festival Musik Indie',
      tanggalMulai: DateTime(2024, 11, 5),
      tanggalSelesai: DateTime(2024, 11, 5),
      hargaTiket: 75000,
      lokasi: 'Taman Bungkul',
      deskripsi: 'Festival musik indie lokal Surabaya.',
      sesi: [
        EventSession(
          id: 's5',
          startTime: const TimeOfDaySimple(hour: 16, minute: 0),
          endTime: const TimeOfDaySimple(hour: 22, minute: 0),
          kuota: 500,
        ),
      ],
      status: EventStatus.rejected,
      organizerId: 'o1',
      organizerNama: 'Art Space Sub',
      totalKuota: 500,
      tiketTerjual: 0,
    ),
  ];

  List<Event> get events => List.unmodifiable(_events);

  List<Event> get pendingEvents =>
      _events.where((e) => e.status == EventStatus.pending).toList();
  List<Event> get approvedEvents =>
      _events.where((e) => e.status == EventStatus.approved).toList();

  List<Event> eventsForOrganizer(String organizerId) =>
      _events.where((e) => e.organizerId == organizerId).toList();

  void addEvent(Event e) {
    _events.add(e);
    notifyListeners();
  }

  void updateEvent(Event updated) {
    final idx = _events.indexWhere((e) => e.id == updated.id);
    if (idx != -1) {
      _events[idx] = updated;
      notifyListeners();
    }
  }

  void deleteEvent(String id) {
    _events.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void approveEvent(String id) {
    final idx = _events.indexWhere((e) => e.id == id);
    if (idx != -1) {
      _events[idx].status = EventStatus.approved;
      notifyListeners();
    }
  }

  void rejectEvent(String id) {
    final idx = _events.indexWhere((e) => e.id == id);
    if (idx != -1) {
      _events[idx].status = EventStatus.rejected;
      notifyListeners();
    }
  }

  // ── Computed stats ────────────────────────────────────────
  int get totalPengguna => _users.length;
  int get totalOrganizer => _organizers.length;
  int get totalEventAktif =>
      _events.where((e) => e.status == EventStatus.approved).length;
  int get totalMenungguValidasi =>
      _events.where((e) => e.status == EventStatus.pending).length;

  int totalEventOrganizer(String orgId) => eventsForOrganizer(orgId).length;
  int eventAktifOrganizer(String orgId) => eventsForOrganizer(
    orgId,
  ).where((e) => e.status == EventStatus.approved).length;
  int tiketTerjualOrganizer(String orgId) =>
      eventsForOrganizer(orgId).fold(0, (sum, e) => sum + e.tiketTerjual);
  int menungguValidasiOrganizer(String orgId) => eventsForOrganizer(
    orgId,
  ).where((e) => e.status == EventStatus.pending).length;
}
