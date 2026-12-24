import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/smart_room_repository.dart';
import '../state/automation_state.dart';

class CreateReportPage extends StatefulWidget {
  const CreateReportPage({
    super.key,
    this.initialTitle = '',
    this.initialBody = '',
    this.repository,
  });

  final String initialTitle;
  final String initialBody;
  final SmartRoomRepository? repository;

  @override
  State<CreateReportPage> createState() => _CreateReportPageState();
}

class _CreateReportPageState extends State<CreateReportPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late final SmartRoomRepository _repo;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _bodyController = TextEditingController(text: widget.initialBody);
    _repo = widget.repository ?? SmartRoomRepository();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final automation = context.read<AutomationState>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _isSending = true);
    try {
      final created = await _repo.submitOrSaveReport(
        _titleController.text.trim(),
        _bodyController.text.trim(),
      );

      automation.recordLog(
        deviceName: 'Laporan Eksternal',
        temperature: automation.averageRoomTemperature,
        message: created != null
            ? 'Laporan terkirim ke API (id ${created.id}).'
            : 'Offline: laporan disimpan sebagai draf lokal.',
      );

      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            created != null
                ? 'Berhasil (201). Laporan terkirim dengan id ${created.id}'
                : 'Tidak ada koneksi. Laporan disimpan sebagai draf lokal',
          ),
        ),
      );
      navigator.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSending = false);
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal menyimpan laporan: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kirim Laporan Insiden')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                key: const Key('report_title'),
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Laporan',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if ((value?.trim().length ?? 0) < 3) {
                    return 'Judul minimal 3 karakter';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('report_body'),
                controller: _bodyController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Detail Insiden Suhu',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if ((value?.trim().length ?? 0) < 10) {
                    return 'Detail laporan minimal 10 karakter';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  key: const Key('report_submit'),
                  onPressed: _isSending ? null : _submit,
                  child: _isSending
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Kirim Laporan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
