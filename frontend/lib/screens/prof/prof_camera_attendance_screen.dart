import 'package:flutter/material.dart';
import '../../models/presence.dart';
import '../../models/session.dart';
import '../../services/app_repository.dart';
import '../../theme/one_dark_theme.dart';
import '../../widgets/camera_simulation_widget.dart';
import '../../widgets/one_dark_badge.dart';

class ProfCameraAttendanceScreen extends StatefulWidget {
  final AttendanceSession session;

  const ProfCameraAttendanceScreen({super.key, required this.session});

  @override
  State<ProfCameraAttendanceScreen> createState() => _ProfCameraAttendanceScreenState();
}

class _ProfCameraAttendanceScreenState extends State<ProfCameraAttendanceScreen> {
  final AppRepository _repo = AppRepository();
  late AttendanceSession _currentSession;
  List<Presence> _presences = [];
  bool _isProcessingScan = false;
  bool _isClosingSession = false;

  @override
  void initState() {
    super.initState();
    _currentSession = widget.session;
    _loadPresences();
  }

  void _loadPresences() {
    setState(() {
      _presences = _repo.getPresencesForSession(_currentSession.idSeance);
    });
  }

  Future<void> _handleCameraScan() async {
    if (_currentSession.statut == SessionStatus.TERMINEE) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La séance est déjà clôturée.')),
      );
      return;
    }

    setState(() => _isProcessingScan = true);

    try {
      final updatedList = await _repo.processCameraScan(_currentSession.idSeance);
      if (mounted) {
        setState(() {
          _presences = updatedList;
          _isProcessingScan = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Scan IA TensorFlow terminé. Statuts mis à jour !'),
            backgroundColor: OneDarkColors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessingScan = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur du scan IA: $e'), backgroundColor: OneDarkColors.red),
        );
      }
    }
  }

  void _showManualCorrectionDialog(Presence presence) {
    if (_currentSession.statut == SessionStatus.TERMINEE) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cette séance est clôturée. Modifications désactivées.')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'SAISIE MANUELLE • ${presence.studentFullName}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Statut actuel: ${presence.statut.displayName} (Méthode: ${presence.methode.name})',
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.check_circle, color: OneDarkColors.green),
                title: const Text('Marquer PRÉSENT'),
                subtitle: const Text('Forcer la présence de l\'étudiant (Méthode MANUEL)'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _repo.updatePresenceStatus(presence.idPresence, PresenceStatus.PRESENT);
                  _loadPresences();
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.cancel, color: OneDarkColors.red),
                title: const Text('Marquer ABSENT'),
                subtitle: const Text('Forcer l\'absence de l\'étudiant (Méthode MANUEL)'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _repo.updatePresenceStatus(presence.idPresence, PresenceStatus.ABSENT);
                  _loadPresences();
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.help_outline, color: OneDarkColors.yellow),
                title: const Text('Marquer À VÉRIFIER'),
                subtitle: const Text('Signaler comme incertain'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _repo.updatePresenceStatus(presence.idPresence, PresenceStatus.A_VERIFIER);
                  _loadPresences();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _closeSession() async {
    final absentsCount = _presences.where((p) => p.statut == PresenceStatus.ABSENT).length;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clôturer la séance ?'),
        content: Text(
          'Voulez-vous clôturer définitivement cette séance ?\n\n'
          '• Total absents: $absentsCount étudiant(s)\n'
          '• Des notifications automatiques (FCM) seront envoyées aux étudiants absents.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: OneDarkColors.green, foregroundColor: Colors.black),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('CLÔTURER LA SÉANCE'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isClosingSession = true);

    try {
      final closed = await _repo.closeSession(_currentSession.idSeance);
      if (mounted) {
        setState(() {
          _currentSession = closed;
          _isClosingSession = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Séance clôturée ! Notifications envoyées aux absents.'),
            backgroundColor: OneDarkColors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isClosingSession = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: OneDarkColors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final presentsCount = _presences.where((p) => p.statut == PresenceStatus.PRESENT).length;
    final absentsCount = _presences.where((p) => p.statut == PresenceStatus.ABSENT).length;
    final pendingCount = _presences.where((p) => p.statut == PresenceStatus.A_VERIFIER).length;
    final isSessionActive = _currentSession.statut == SessionStatus.EN_COURS;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('APPEL CAMÉRA • ${_currentSession.title ?? "SÉANCE"}'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: StatusBadge.session(_currentSession.statut),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Live Camera Scanning Section (if active)
          if (isSessionActive)
            CameraSimulationWidget(
              title: 'Reconnaissance Faciale (OpenCV + TensorFlow)',
              subtitle: 'Positionnez la caméra vers la classe pour marquer les présences',
              isScanningMode: true,
              onScanTriggered: _handleCameraScan,
            ),

          // Attendance Statistics Counter Header
          Container(
            padding: const EdgeInsets.all(12),
            color: isDark ? OneDarkColors.darkSurface : OneDarkColors.lightCard,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildCountColumn('PRÉSENTS', presentsCount, OneDarkColors.green),
                _buildCountColumn('ABSENTS', absentsCount, OneDarkColors.red),
                _buildCountColumn('À VÉRIFIER', pendingCount, OneDarkColors.yellow),
                _buildCountColumn('TOTAL', _presences.length, OneDarkColors.blue),
              ],
            ),
          ),
          const Divider(height: 1),

          // Student Presences List Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Fiche de présence (Cliquer pour saisie manuelle)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
                if (isSessionActive)
                  const Text(
                    'Saisie manuelle active',
                    style: TextStyle(fontSize: 11, color: OneDarkColors.cyan),
                  ),
              ],
            ),
          ),

          // Student Presences List
          Expanded(
            child: _presences.isEmpty
                ? const Center(child: Text('Aucun étudiant affecté à cette séance.'))
                : ListView.builder(
                    itemCount: _presences.length,
                    itemBuilder: (context, index) {
                      final presence = _presences[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: ListTile(
                          onTap: () => _showManualCorrectionDialog(presence),
                          title: Text(
                            presence.studentFullName,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          subtitle: Row(
                            children: [
                              Text(
                                'Méthode: ${presence.methode.name}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              if (presence.scoreConfiance > 0) ...[
                                const SizedBox(width: 8),
                                Text(
                                  '• Confiance: ${(presence.scoreConfiance * 100).toStringAsFixed(0)}%',
                                  style: const TextStyle(fontSize: 12, color: OneDarkColors.cyan),
                                ),
                              ],
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              StatusBadge.presence(presence.statut),
                              const SizedBox(width: 6),
                              if (isSessionActive)
                                const Icon(Icons.edit, size: 16, color: OneDarkColors.blue),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Bottom Bar Actions
          if (isSessionActive)
            Container(
              padding: const EdgeInsets.all(16),
              color: isDark ? OneDarkColors.darkSurface : OneDarkColors.lightSurface,
              child: ElevatedButton.icon(
                onPressed: _isClosingSession ? null : _closeSession,
                icon: _isClosingSession
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                    : const Icon(Icons.check_circle_outline),
                label: const Text('CLÔTURER LA SÉANCE & NOTIFIER ABSENTS'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: OneDarkColors.green,
                  foregroundColor: Colors.black,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCountColumn(String label, int count, Color color) {
    return Column(
      children: [
        Text(
          '$count',
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }
}
