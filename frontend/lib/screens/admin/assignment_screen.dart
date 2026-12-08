import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/app_repository.dart';
import '../../theme/one_dark_theme.dart';
import '../../widgets/one_dark_card.dart';

class AssignmentScreen extends StatefulWidget {
  const AssignmentScreen({super.key});

  @override
  State<AssignmentScreen> createState() => _AssignmentScreenState();
}

class _AssignmentScreenState extends State<AssignmentScreen> {
  final AppRepository _repo = AppRepository();
  List<AppUser> _professors = [];
  List<AppUser> _students = [];

  String? _selectedProfUid;
  final Set<String> _selectedStudentUids = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _professors = _repo.getUsers(roleFilter: UserRole.PROF);
    _students = _repo.getUsers(roleFilter: UserRole.ETUDIANT);

    if (_professors.isNotEmpty) {
      _selectedProfUid = _professors.first.uid;
      _loadProfAssignments(_selectedProfUid!);
    }
  }

  void _loadProfAssignments(String profUid) {
    final assigned = _repo.getAssignedStudentsForProf(profUid);
    setState(() {
      _selectedProfUid = profUid;
      _selectedStudentUids.clear();
      _selectedStudentUids.addAll(assigned.map((s) => s.uid));
    });
  }

  Future<void> _saveAssignments() async {
    if (_selectedProfUid == null) return;

    setState(() => _isSaving = true);

    try {
      await _repo.updateProfAssignments(_selectedProfUid!, _selectedStudentUids.toList());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Affectations enregistrées avec succès !'),
            backgroundColor: OneDarkColors.green,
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
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedProf = _professors.firstWhere(
      (p) => p.uid == _selectedProfUid,
      orElse: () => _professors.first,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('AFFECTATION ÉTUDIANTS - PROFESSEURS'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Select Professor Card
            OneDarkCard(
              title: '1. Sélectionner le Professeur',
              icon: Icons.school,
              child: _professors.isEmpty
                  ? const Text('Aucun professeur disponible. Créez un compte prof d\'abord.')
                  : DropdownButtonFormField<String>(
                      value: _selectedProfUid,
                      decoration: const InputDecoration(
                        labelText: 'Professeur encadrant',
                        prefixIcon: Icon(Icons.person_pin),
                      ),
                      items: _professors.map((prof) {
                        return DropdownMenuItem(
                          value: prof.uid,
                          child: Text('${prof.fullName} (${prof.email})'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) _loadProfAssignments(val);
                      },
                    ),
            ),
            const SizedBox(height: 16),

            // Select Students List
            Expanded(
              child: OneDarkCard(
                title: '2. Étudiants affectés (${_selectedStudentUids.length} / ${_students.length})',
                icon: Icons.people,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedStudentUids.addAll(_students.map((s) => s.uid));
                        });
                      },
                      child: const Text('Tout cocher'),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedStudentUids.clear();
                        });
                      },
                      child: const Text('Tout décocher'),
                    ),
                  ],
                ),
                child: Expanded(
                  child: _students.isEmpty
                      ? const Center(child: Text('Aucun étudiant dans le système.'))
                      : ListView.separated(
                          itemCount: _students.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final student = _students[index];
                            final isAssigned = _selectedStudentUids.contains(student.uid);

                            return CheckboxListTile(
                              value: isAssigned,
                              activeColor: OneDarkColors.blue,
                              title: Text(
                                student.fullName,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              subtitle: Text(student.email, style: const TextStyle(fontSize: 12)),
                              secondary: CircleAvatar(
                                radius: 16,
                                backgroundColor: isAssigned
                                    ? OneDarkColors.blue.withOpacity(0.2)
                                    : OneDarkColors.darkSurface,
                                child: Icon(
                                  isAssigned ? Icons.check : Icons.person_outline,
                                  size: 16,
                                  color: isAssigned ? OneDarkColors.blue : OneDarkColors.darkTextMuted,
                                ),
                              ),
                              onChanged: (val) {
                                setState(() {
                                  if (val == true) {
                                    _selectedStudentUids.add(student.uid);
                                  } else {
                                    _selectedStudentUids.remove(student.uid);
                                  }
                                });
                              },
                            );
                          },
                        ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Save Button
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveAssignments,
              icon: _isSaving
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                  : const Icon(Icons.save),
              label: Text('ENREGISTRER AFFECTATIONS POUR ${selectedProf.nom}'),
            ),
          ],
        ),
      ),
    );
  }
}
