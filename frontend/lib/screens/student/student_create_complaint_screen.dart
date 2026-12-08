import 'package:flutter/material.dart';
import '../../models/presence.dart';
import '../../models/session.dart';
import '../../services/app_repository.dart';
import '../../theme/one_dark_theme.dart';
import '../../widgets/one_dark_card.dart';

class StudentCreateComplaintScreen extends StatefulWidget {
  final Presence presence;
  final AttendanceSession session;

  const StudentCreateComplaintScreen({
    super.key,
    required this.presence,
    required this.session,
  });

  @override
  State<StudentCreateComplaintScreen> createState() => _StudentCreateComplaintScreenState();
}

class _StudentCreateComplaintScreenState extends State<StudentCreateComplaintScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _motifController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _motifController.dispose();
    super.dispose();
  }

  Future<void> _submitComplaint() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      await AppRepository().submitComplaint(
        idPresence: widget.presence.idPresence,
        motif: _motifController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Votre réclamation a été transmise à l\'enseignant !'),
            backgroundColor: OneDarkColors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: OneDarkColors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DÉPOSER UNE RÉCLAMATION'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Session Details Card
            OneDarkCard(
              title: 'Séance contestée',
              icon: Icons.event,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.session.title ?? 'Séance d\'absence',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text('Enseignant: ${widget.session.profNom ?? "Professeur"}'),
                  const SizedBox(height: 2),
                  Text(
                    'Date: ${widget.session.dateHeureClient.day}/${widget.session.dateHeureClient.month}/${widget.session.dateHeureClient.year}',
                    style: const TextStyle(fontSize: 12, color: OneDarkColors.cyan),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Form
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Motif de la contestation:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),

                  TextFormField(
                    controller: _motifController,
                    maxLines: 5,
                    maxLength: 300,
                    decoration: const InputDecoration(
                      hintText: 'Expliquez pourquoi vous contestez cette absence (ex. présence en salle mais problème d\'éclairage caméra)...',
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Veuillez saisir le motif de votre réclamation';
                      }
                      if (val.trim().length < 10) {
                        return 'Le motif doit contenir au moins 10 caractères';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _submitComplaint,
                    icon: _isSubmitting
                        ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                        : const Icon(Icons.send),
                    label: const Text('TRANSMETTRE LA RÉCLAMATION'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: OneDarkColors.blue,
                      foregroundColor: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
