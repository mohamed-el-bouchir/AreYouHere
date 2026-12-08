import 'package:flutter/material.dart';
import '../../models/complaint.dart';
import '../../models/user_model.dart';
import '../../services/app_repository.dart';
import '../../theme/one_dark_theme.dart';
import '../../widgets/one_dark_badge.dart';
import '../../widgets/one_dark_card.dart';

class ProfComplaintsScreen extends StatefulWidget {
  final AppUser profUser;

  const ProfComplaintsScreen({super.key, required this.profUser});

  @override
  State<ProfComplaintsScreen> createState() => _ProfComplaintsScreenState();
}

class _ProfComplaintsScreenState extends State<ProfComplaintsScreen> {
  final AppRepository _repo = AppRepository();
  List<Complaint> _complaints = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadComplaints();
  }

  void _loadComplaints() {
    setState(() {
      _complaints = _repo.getComplaintsForProf(widget.profUser.uid);
    });
  }

  void _showResolutionDialog(Complaint complaint, bool accept) {
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(accept ? 'Accepter la réclamation ?' : 'Refuser la réclamation ?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Étudiant: ${complaint.etudiantNom ?? "Étudiant"}'),
            const SizedBox(height: 4),
            Text('Motif: "${complaint.motif}"'),
            const SizedBox(height: 12),
            if (accept)
              const Text(
                'En acceptant, la présence de l\'étudiant pour cette séance passera au statut PRÉSENT (méthode MANUEL).',
                style: TextStyle(color: OneDarkColors.green, fontSize: 12),
              )
            else
              TextField(
                controller: commentController,
                decoration: const InputDecoration(
                  labelText: 'Motif du refus (Optionnel)',
                  hintText: 'ex. Photo non probante, absence confirmée...',
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: accept ? OneDarkColors.green : OneDarkColors.red,
              foregroundColor: accept ? Colors.black : Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => _isLoading = true);

              try {
                await _repo.resolveComplaint(
                  idReclamation: complaint.idReclamation,
                  accept: accept,
                  reponseProf: accept ? 'Réclamation acceptée par l\'enseignant.' : commentController.text.trim(),
                );

                _loadComplaints();

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(accept
                          ? 'Réclamation acceptée ! Présence mise à jour.'
                          : 'Réclamation refusée.'),
                      backgroundColor: accept ? OneDarkColors.green : OneDarkColors.red,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur: $e'), backgroundColor: OneDarkColors.red),
                  );
                }
              } finally {
                if (mounted) setState(() => _isLoading = false);
              }
            },
            child: Text(accept ? 'ACCEPTER' : 'REFUSER'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingComplaints = _complaints.where((c) => c.statut == ComplaintStatus.EN_ATTENTE).toList();
    final resolvedComplaints = _complaints.where((c) => c.statut != ComplaintStatus.EN_ATTENTE).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('TRAITEMENT DES RÉCLAMATIONS'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Pending Complaints Header
                  Row(
                    children: [
                      const Icon(Icons.pending_actions, color: OneDarkColors.yellow),
                      const SizedBox(width: 8),
                      Text(
                        'Réclamations en attente (${pendingComplaints.length})',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (pendingComplaints.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.0),
                      child: Text('Aucune réclamation en attente de traitement.'),
                    )
                  else
                    ...pendingComplaints.map((complaint) {
                      return OneDarkCard(
                        title: complaint.etudiantNom ?? 'Étudiant',
                        icon: Icons.person,
                        trailing: StatusBadge.complaint(complaint.statut),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Motif: "${complaint.motif}"',
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            if (complaint.seanceDate != null)
                              Text(
                                'Séance du ${complaint.seanceDate!.day}/${complaint.seanceDate!.month}/${complaint.seanceDate!.year}',
                                style: const TextStyle(fontSize: 12, color: OneDarkColors.cyan),
                              ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () => _showResolutionDialog(complaint, false),
                                  icon: const Icon(Icons.close, size: 16),
                                  label: const Text('Refuser'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: OneDarkColors.red,
                                    side: const BorderSide(color: OneDarkColors.red),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                ElevatedButton.icon(
                                  onPressed: () => _showResolutionDialog(complaint, true),
                                  icon: const Icon(Icons.check, size: 16),
                                  label: const Text('Accepter'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: OneDarkColors.green,
                                    foregroundColor: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),

                  const SizedBox(height: 24),

                  // Resolved Complaints History
                  Row(
                    children: [
                      const Icon(Icons.history, color: OneDarkColors.cyan),
                      const SizedBox(width: 8),
                      Text(
                        'Historique des réclamations traitées (${resolvedComplaints.length})',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (resolvedComplaints.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.0),
                      child: Text('Aucune réclamation traitée pour l\'instant.'),
                    )
                  else
                    ...resolvedComplaints.map((complaint) {
                      return OneDarkCard(
                        title: complaint.etudiantNom ?? 'Étudiant',
                        icon: Icons.person_outline,
                        trailing: StatusBadge.complaint(complaint.statut),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Motif: "${complaint.motif}"'),
                            if (complaint.reponseProf != null && complaint.reponseProf!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Réponse prof: ${complaint.reponseProf}',
                                style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }
}
