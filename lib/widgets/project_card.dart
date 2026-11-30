import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

class ItemCard extends StatelessWidget {
  final ItemHomepage item;

  const ItemCard(this.item, {super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }

  Future<void> _openProtected(BuildContext context, Widget page) async {
    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !context.mounted) return;
    _open(context, page);
  }

  Future<void> _handleTap(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);

    void showMessage(String message) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    switch (item.name) {
      case "Lihat Experience":
        _open(context, const ExperienceListScreen());
      case "Lihat Proyek":
        _open(context, const ProjectListScreen());
      case "Tambah Proyek":
        await _openProtected(context, const ProjectFormPage());
      case "Tambah Experience":
        await _openProtected(context, const ExperienceFormPage());
      case "Logout":
        final authState = context.read<AuthState>();
        if (!authState.isLoggedIn) {
          showMessage("Kamu belum login.");
          return;
        }
        await authState.logout();
        showMessage("Berhasil logout.");
      default:
        showMessage("Kamu telah menekan tombol ${item.name}!");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _handleTap(context),
        child: Container(
          padding: const EdgeInsets.all(8),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.icon, color: Colors.white, size: 30.0),
                const Padding(padding: EdgeInsets.all(3)),
                Text(
                  item.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
