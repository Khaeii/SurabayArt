import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'data/app_state.dart';
import 'screens/login_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/organizer/organizer_dashboard_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(create: (_) => AppState(), child: const EventApp()),
  );
}

class EventApp extends StatelessWidget {
  const EventApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      title: 'Event App',
      debugShowCheckedModeBanner: false,
      theme: CupertinoThemeData(
        brightness: Brightness.light,
        primaryColor: Color(0xFF3D2B1F),
      ),
      home: RootRouter(),
    );
  }
}

/// RootRouter: mendengarkan AppState dan menampilkan screen yang sesuai.
/// Tidak perlu Navigator.push – cukup rebuild berdasarkan state.
class RootRouter extends StatelessWidget {
  const RootRouter({super.key});

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AppState>().loggedInRole;

    if (role == null) return const LoginScreen();
    if (role == 'admin') return const AdminShell();
    return const OrganizerShell();
  }
}

// ── Admin Shell ───────────────────────────────────────────────────────────────
class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Admin Dashboard'),
        trailing: GestureDetector(
          onTap: () => context.read<AppState>().logout(),
          child: const Icon(CupertinoIcons.square_arrow_right, size: 22),
        ),
        backgroundColor: const Color(0xFF3D2B1F),
        brightness: Brightness.dark,
      ),
      child: const AdminDashboardScreen(),
    );
  }
}

// ── Organizer Shell ───────────────────────────────────────────────────────────
class OrganizerShell extends StatelessWidget {
  const OrganizerShell({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Organizer Dashboard'),
        trailing: GestureDetector(
          onTap: () => context.read<AppState>().logout(),
          child: const Icon(CupertinoIcons.square_arrow_right, size: 22),
        ),
        backgroundColor: const Color(0xFF3D2B1F),
        brightness: Brightness.dark,
      ),
      child: const OrganizerDashboardScreen(),
    );
  }
}
