import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/utils/date_format.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _startedAtController = TextEditingController();
  final _endedAtController = TextEditingController();

  String _title = "";
  String _description = "";
  String _category = "internship";
  String _thumbnail = "";
  DateTime? _startedAt;
  DateTime? _endedAt;
  bool _isOngoing = false;
  bool _isSubmitting = false;

  static const Map<String, String> _categories = {
    'internship': 'Internship',
    'research': 'Research',
    'volunteer': 'Volunteer',
    'part-time': 'Part-Time',
    'full-time': 'Full-Time',
    'freelance': 'Freelance',
  };

  @override
  void dispose() {
    _startedAtController.dispose();
    _endedAtController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (isStart ? _startedAt : _endedAt ?? _startedAt) ?? now,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _startedAt = picked;
        _startedAtController.text = formatDate(picked);
      } else {
        _endedAt = picked;
        _endedAtController.text = formatDate(picked);
      }
    });
  }

  String? _validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return "$label tidak boleh kosong!";
    }
    return null;
  }

  String? _validateUrl(String? value) {
    final text = value?.trim() ?? "";
    if (text.isEmpty) return null;
    final uri = Uri.tryParse(text);
    final isValid =
        uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
    return isValid
        ? null
        : "Masukkan URL yang valid, diawali http:// atau https://";
  }

  String? _validateEndDate(String? value) {
    if (_isOngoing) return null;
    if (_endedAt == null) {
      return "Pilih tanggal selesai atau aktifkan 'Masih berlangsung'";
    }
    if (_startedAt != null && _endedAt!.isBefore(_startedAt!)) {
      return "Tanggal selesai tidak boleh sebelum tanggal mulai!";
    }
    return null;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    _startedAtController.clear();
    _endedAtController.clear();
    setState(() {
      _title = "";
      _description = "";
      _thumbnail = "";
      _startedAt = null;
      _endedAt = null;
      _isOngoing = false;
    });
  }

  DateTime _toUtcDate(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  Future<bool?> _showSuccessDialog(Experience experience) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Pengalaman berhasil disimpan!'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Judul: ${experience.title}'),
                Text('Deskripsi: ${experience.description}'),
                Text('Kategori: ${experience.categoryDisplay}'),
                Text(
                  'Thumbnail: ${experience.thumbnail.isEmpty ? '-' : experience.thumbnail}',
                ),
                Text(
                  'Periode: ${formatPeriod(experience.startedAt, experience.endedAt)}',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Tambah Lagi'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Lihat Daftar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !mounted) return;

    final authState = context.read<AuthState>();
    final apiClient = context.read<ApiClient>();
    final token = authState.token;
    if (token == null) return;

    setState(() {
      _isSubmitting = true;
    });

    final experience = Experience(
      title: _title.trim(),
      description: _description.trim(),
      category: _category,
      thumbnail: _thumbnail.trim(),
      startedAt: _toUtcDate(_startedAt!),
      endedAt: _isOngoing ? null : _toUtcDate(_endedAt!),
    );

    try {
      final created = await apiClient.createExperience(
        experience,
        token: token,
      );
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });

      final viewList = await _showSuccessDialog(created);
      if (!mounted) return;

      if (viewList == true) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ExperienceListScreen()),
        );
      } else {
        _resetForm();
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await authState.logout();
        if (!mounted) return;
        _showMessage('Sesi login berakhir. Silakan login ulang.');
        await ensureLoggedIn(context);
      } else if (e.statusCode == 403) {
        _showMessage('Akun ini tidak punya izin menambah experience.');
      } else if (e.statusCode == 400) {
        _showMessage('Data tidak valid: ${e.message}');
      } else {
        _showMessage('Gagal menyimpan experience (status ${e.statusCode}).');
      }
    } on Exception {
      if (!mounted) return;
      _showMessage(
        'Tidak dapat terhubung ke server. Pastikan Django sudah berjalan.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Experience Form',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                maxLength: 255,
                decoration: const InputDecoration(
                  labelText: "Judul Pengalaman",
                  hintText: "Contoh: Coordinator of Event Division",
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => _title = value,
                validator: (value) =>
                    _validateRequired(value, "Judul pengalaman"),
              ),
              const SizedBox(height: 12),
              TextFormField(
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: "Deskripsi",
                  hintText:
                      "Organisasi atau tempat, serta peran yang dijalankan",
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                onChanged: (value) => _description = value,
                validator: (value) => _validateRequired(value, "Deskripsi"),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: "Kategori",
                  border: OutlineInputBorder(),
                ),
                items: _categories.entries
                    .map(
                      (entry) => DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _category = value!;
                  });
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: "URL Thumbnail (opsional)",
                  hintText: "https://...",
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => _thumbnail = value,
                validator: _validateUrl,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _startedAtController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Tanggal Mulai",
                  hintText: "Pilih tanggal",
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                onTap: () => _pickDate(isStart: true),
                validator: (value) {
                  if (_startedAt == null) return "Tanggal mulai wajib dipilih!";
                  return null;
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text("Masih berlangsung"),
                value: _isOngoing,
                onChanged: (value) {
                  setState(() {
                    _isOngoing = value;
                    if (value) {
                      _endedAt = null;
                      _endedAtController.clear();
                    }
                  });
                },
              ),
              TextFormField(
                controller: _endedAtController,
                readOnly: true,
                enabled: !_isOngoing,
                decoration: const InputDecoration(
                  labelText: "Tanggal Selesai",
                  hintText: "Pilih tanggal",
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.event),
                ),
                onTap: () => _pickDate(isStart: false),
                validator: _validateEndDate,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Simpan"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
