import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';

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

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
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
        _startedAtController.text = _formatDate(picked);
      } else {
        _endedAt = picked;
        _endedAtController.text = _formatDate(picked);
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

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Pengalaman berhasil disimpan!'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Judul: ${_title.trim()}'),
                Text('Deskripsi: ${_description.trim()}'),
                Text('Kategori: ${_categories[_category]}'),
                Text(
                  'Thumbnail: ${_thumbnail.trim().isEmpty ? '-' : _thumbnail.trim()}',
                ),
                Text('Mulai: ${_formatDate(_startedAt!)}'),
                Text(
                  'Selesai: ${_isOngoing ? 'Masih berlangsung' : _formatDate(_endedAt!)}',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _resetForm();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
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
                onChanged: (String value) {
                  setState(() {
                    _title = value;
                  });
                },
                validator: (String? value) {
                  final error = _validateRequired(value, "Judul pengalaman");
                  if (error != null) return error;
                  if (value!.trim().length > 255) {
                    return "Judul maksimal 255 karakter!";
                  }
                  return null;
                },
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
                onChanged: (String value) {
                  setState(() {
                    _description = value;
                  });
                },
                validator: (String? value) =>
                    _validateRequired(value, "Deskripsi"),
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
                onChanged: (String? value) {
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
                onChanged: (String value) {
                  setState(() {
                    _thumbnail = value;
                  });
                },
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
                validator: (String? value) {
                  if (_startedAt == null) return "Tanggal mulai wajib dipilih!";
                  return null;
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text("Masih berlangsung"),
                value: _isOngoing,
                onChanged: (bool value) {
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
                onPressed: _submit,
                child: const Text("Simpan"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
