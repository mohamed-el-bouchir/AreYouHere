import 'package:flutter/material.dart';
import '../../models/presence.dart';
import '../../models/user_model.dart';
import '../../services/app_repository.dart';
import '../../theme/one_dark_theme.dart';
import '../../widgets/one_dark_badge.dart';
import '../../widgets/one_dark_card.dart';

import 'prof_camera_attendance_screen.dart';
import 'prof_complaints_screen.dart';

class ProfHomeScreen extends StatefulWidget {
  final AppUser profUser;
  final VoidCallback onLogout;

  const ProfHomeScreen({
    super.key,
    required this.profUser,
    required this.onLogout,
  });

  @override
  State<ProfHomeScreen> createState() => _ProfHomeScreenState();
}

class _ProfHomeScreenState extends State<ProfHomeScreen> {
  final AppRepository _repo = AppRepository();
  bool _isStartingSession = false;

  void _refresh() {
    setState(() {});
  }

  Future<void> _startNewSession() async {
    setState(() => _isStartingSession = true);

    try {
      final session = await _repo.startSession(widget.profUser.uid);
      if (mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProfCameraAttendanceScreen(session: session),
          ),
        );
        _refresh();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: OneDarkColors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isStartingSession = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeSession = _repo.getActiveSessionForProf(widget.profUser.uid);
    final pastSessions = _repo.getSessionsForProf(widget.profUser.uid);
    final assignedStudents = _repo.getAssignedStudentsForProf(widget.profUser.uid);
    final complaints = _repo.getComplaintsForProf(widget.profUser.uid);
    final pendingComplaintsCount = complaints.where((c) => c.statut.name == 'EN_ATTENTE').length;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ESPACE PROFESSEUR'),
        actions: [
          Stack(
            children: [
              IconButton(
                tooltip: 'Réclamations étudiantes',
                icon: const Icon(Icons.feedback_outlined, color: OneDarkColors.yellow),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProfComplaintsScreen(profUser: widget.profUser),
                    ),
                  );
                  _refresh();
                },
              ),
              if (pendingComplaintsCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: OneDarkColors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$pendingComplaintsCount',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            tooltip: 'Basculer le thème',
            icon: Icon(themeNotifier.value == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeNotifier.toggleTheme(),
          ),
          IconButton(
            tooltip: 'Se déconnecter',
            icon: const Icon(Icons.logout, color: OneDarkColors.red),
            onPressed: widget.onLogout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Welcome Banner Card
            OneDarkCard(
              backgroundColor: isDark ? OneDarkColors.darkSurface : OneDarkColors.lightCard,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: OneDarkColors.cyan.withOpacity(0.2),
                    child: const Icon(Icons.school, size: 28, color: OneDarkColors.cyan),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bienvenue, ${widget.profUser.fullName}',
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${assignedStudents.length} étudiant(s) affecté(s) à vos cours',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? OneDarkColors.darkTextMuted : OneDarkColors.lightTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Active Session Alert if any
            if (activeSession != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: OneDarkColors.blue.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: OneDarkColors.blue, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.circle, color: OneDarkColors.green, size: 12),
                        SizedBox(width: 8),
                        Text(
                          'SÉANCE EN COURS',
                          style: TextStyle(
                            color: OneDarkColors.blue,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      activeSession.title ?? 'Séance active',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Démarrée à ${activeSession.dateHeureClient.hour}h${activeSession.dateHeureClient.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProfCameraAttendanceScreen(session: activeSession),
                          ),
                        );
                        _refresh();
                      },
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('REPRENDRE L\'APPEL PAR CAMÉRA'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ] else ...[
              // Start Session Main Action Button (Spec Section 2.3.2)
              ElevatedButton.icon(
                onPressed: _isStartingSession ? null : _startNewSession,
                icon: _isStartingSession
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                    : const Icon(Icons.play_circle_fill, size: 24),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6.0),
                  child: Text(
                    'DÉMARRER UNE SÉANCE',
                    style: TextStyle(fontSize: 16, letterSpacing: 1.0),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: OneDarkColors.green,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'L\'heure de la séance est lue automatiquement depuis votre téléphone. Tous les étudiants affectés sont initialisés au statut ABSENT.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? OneDarkColors.darkTextMuted : OneDarkColors.lightTextMuted,
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Quick Stats & Complaints Shortcut Card
            Row(
              children: [
                Expanded(
                  child: OneDarkCard(
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProfComplaintsScreen(profUser: widget.profUser),
                        ),
                      );
                      _refresh();
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.mark_chat_unread, color: pendingComplaintsCount > 0 ? OneDarkColors.yellow : OneDarkColors.blue, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              '$pendingComplaintsCount',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Réclamation(s) en attente',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OneDarkCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.history_edu, color: OneDarkColors.cyan, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              '${pastSessions.length}',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Séance(s) enregistrée(s)',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Past Sessions History Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  'Historique des séances',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Past Sessions List
            pastSessions.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Center(
                      child: Text('Aucune séance dans l\'historique.'),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: pastSessions.length,
                    itemBuilder: (context, index) {
                      final session = pastSessions[index];
                      final presences = _repo.getPresencesForSession(session.idSeance);
                      final presentCount = presences.where((p) => p.statut == PresenceStatus.PRESENT).length;
                      final totalCount = presences.length;

                      return Card(
                        child: ListTile(
                          title: Text(
                            session.title ?? 'Séance #${session.idSeance}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                'Le ${session.dateHeureClient.day}/${session.dateHeureClient.month}/${session.dateHeureClient.year} à ${session.dateHeureClient.hour}h${session.dateHeureClient.minute.toString().padLeft(2, '0')}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(
                                    'Présences: $presentCount / $totalCount ',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: presentCount > 0 ? OneDarkColors.green : OneDarkColors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  StatusBadge.session(session.statut),
                                ],
                              ),
                            ],
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProfCameraAttendanceScreen(session: session),
                              ),
                            );
                            _refresh();
                          },
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
