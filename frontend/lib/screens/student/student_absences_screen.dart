import 'package:flutter/material.dart';
import '../../models/complaint.dart';
import '../../models/presence.dart';
import '../../models/session.dart';
import '../../models/user_model.dart';
import '../../services/app_repository.dart';
import '../../theme/one_dark_theme.dart';
import '../../widgets/one_dark_badge.dart';
import '../../widgets/one_dark_card.dart';

import 'student_create_complaint_screen.dart';
import 'student_notifications_screen.dart';

class StudentAbsencesScreen extends StatefulWidget {
  final AppUser studentUser;
  final VoidCallback onLogout;

  const StudentAbsencesScreen({
    super.key,
    required this.studentUser,
    required this.onLogout,
  });

  @override
  State<StudentAbsencesScreen> createState() => _StudentAbsencesScreenState();
}

class _StudentAbsencesScreenState extends State<StudentAbsencesScreen> {
  final AppRepository _repo = AppRepository();
  String? _selectedProfFilter;
  List<AppUser> _professors = [];

  @override
  void initState() {
    super.initState();
    _loadProfessors();
  }

  void _loadProfessors() {
    _professors = _repo.getUsers(roleFilter: UserRole.PROF);
  }

  void _refresh() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final presencesData = _repo.getStudentPresencesWithSession(
      widget.studentUser.uid,
      uidProfFilter: _selectedProfFilter,
    );

    final notifications = _repo.getNotificationsForUser(widget.studentUser.uid);
    final unreadNotifsCount = notifications.where((n) => !n.lue).length;

    final totalSessions = presencesData.length;
    final presentCount = presencesData.where((d) => (d['presence'] as Presence).statut == PresenceStatus.PRESENT).length;
    final absentCount = presencesData.where((d) => (d['presence'] as Presence).statut == PresenceStatus.ABSENT).length;
    final presenceRate = totalSessions > 0 ? ((presentCount / totalSessions) * 100).toStringAsFixed(1) : '100.0';

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ESPACE ÉTUDIANT • MES ABSENCES'),
        actions: [
          Stack(
            children: [
              IconButton(
                tooltip: 'Notifications',
                icon: const Icon(Icons.notifications_outlined, color: OneDarkColors.yellow),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StudentNotificationsScreen(studentUser: widget.studentUser),
                    ),
                  );
                  _refresh();
                },
              ),
              if (unreadNotifsCount > 0)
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
                      '$unreadNotifsCount',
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
            // Student Profile Welcome
            OneDarkCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: OneDarkColors.orange.withOpacity(0.2),
                    child: Text(
                      widget.studentUser.prenom[0],
                      style: const TextStyle(color: OneDarkColors.orange, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.studentUser.fullName,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          widget.studentUser.email,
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

            // Attendance Statistics Summary Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? OneDarkColors.darkSurface : OneDarkColors.lightCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: isDark ? OneDarkColors.darkBorder : OneDarkColors.lightBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem('Séances', '$totalSessions', OneDarkColors.blue),
                  _buildStatItem('Présences', '$presentCount', OneDarkColors.green),
                  _buildStatItem('Absences', '$absentCount', OneDarkColors.red),
                  _buildStatItem('Taux Présence', '$presenceRate%', absentCount > 0 ? OneDarkColors.yellow : OneDarkColors.green),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Select Professor Filter Dropdown (Spec Section 2.3.3)
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.filter_list, color: OneDarkColors.blue),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String?>(
                          value: _selectedProfFilter,
                          isExpanded: true,
                          hint: const Text('Filtrer par Professeur (Tous)'),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('Tous les professeurs'),
                            ),
                            ..._professors.map((p) {
                              return DropdownMenuItem<String?>(
                                value: p.uid,
                                child: Text('Pr. ${p.fullName}'),
                              );
                            }),
                          ],
                          onChanged: (val) {
                            setState(() => _selectedProfFilter = val);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Sessions & Attendance Records
            Row(
              children: const [
                Icon(Icons.event_note, color: OneDarkColors.cyan, size: 18),
                SizedBox(width: 8),
                Text(
                  'Fiches de présence par séance',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            presencesData.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Center(
                      child: Text('Aucune séance enregistrée pour l\'instant.'),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: presencesData.length,
                    itemBuilder: (context, index) {
                      final item = presencesData[index];
                      final presence = item['presence'] as Presence;
                      final session = item['session'] as AttendanceSession;
                      final complaint = item['complaint'] as Complaint?;

                      final isAbsent = presence.statut == PresenceStatus.ABSENT;

                      return OneDarkCard(
                        title: session.title ?? 'Séance du ${session.dateHeureClient.day}/${session.dateHeureClient.month}',
                        icon: Icons.bookmark_border,
                        trailing: StatusBadge.presence(presence.statut),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Enseignant: ${session.profNom ?? "Professeur"}',
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Date: ${session.dateHeureClient.day}/${session.dateHeureClient.month}/${session.dateHeureClient.year} à ${session.dateHeureClient.hour}h${session.dateHeureClient.minute.toString().padLeft(2, '0')}',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? OneDarkColors.darkTextMuted : OneDarkColors.lightTextMuted,
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Complaint status or action button
                            if (isAbsent) ...[
                              if (complaint != null) ...[
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: OneDarkColors.darkSurface,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: OneDarkColors.darkBorder),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            'Votre Réclamation:',
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                          ),
                                          StatusBadge.complaint(complaint.statut),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '"${complaint.motif}"',
                                        style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                                      ),
                                      if (complaint.reponseProf != null && complaint.reponseProf!.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          'Réponse prof: ${complaint.reponseProf}',
                                          style: const TextStyle(fontSize: 11, color: OneDarkColors.cyan),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ] else ...[
                                ElevatedButton.icon(
                                  onPressed: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => StudentCreateComplaintScreen(
                                          presence: presence,
                                          session: session,
                                        ),
                                      ),
                                    );
                                    _refresh();
                                  },
                                  icon: const Icon(Icons.edit_note),
                                  label: const Text('DÉPOSER UNE RÉCLAMATION'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: OneDarkColors.yellow,
                                    foregroundColor: Colors.black,
                                  ),
                                ),
                              ],
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
        ),
      ],
    );
  }
}
