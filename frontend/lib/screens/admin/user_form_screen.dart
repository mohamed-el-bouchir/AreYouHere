import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/app_repository.dart';
import '../../theme/one_dark_theme.dart';

class UserFormScreen extends StatefulWidget {
  final AppUser? userToEdit;

  const UserFormScreen({super.key, this.userToEdit});

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomController;
  late TextEditingController _prenomController;
  late TextEditingController _emailController;
  UserRole _selectedRole = UserRole.ETUDIANT;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(text: widget.userToEdit?.nom ?? '');
    _prenomController = TextEditingController(text: widget.userToEdit?.prenom ?? '');
    _emailController = TextEditingController(text: widget.userToEdit?.email ?? '');
    if (widget.userToEdit != null) {
      _selectedRole = widget.userToEdit!.role;
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      if (widget.userToEdit != null) {
        final updated = widget.userToEdit!.copyWith(
          nom: _nomController.text.trim().toUpperCase(),
          prenom: _prenomController.text.trim(),
          email: _emailController.text.trim().toLowerCase(),
          role: _selectedRole,
        );
        await AppRepository().updateUser(updated);
      } else {
        await AppRepository().createUser(
          nom: _nomController.text.trim(),
          prenom: _prenomController.text.trim(),
          email: _emailController.text.trim(),
          role: _selectedRole,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.userToEdit != null
                ? 'Compte mis à jour avec succès.'
                : 'Nouveau compte créé avec succès !'),
            backgroundColor: OneDarkColors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: OneDarkColors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.userToEdit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'MODIFIER L\'UTILISATEUR' : 'CRÉER UN NOUVEAU COMPTE'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nomController,
                decoration: const InputDecoration(
                  labelText: 'Nom de famille',
                  hintText: 'ex. ALAMI',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Champ requis' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _prenomController,
                decoration: const InputDecoration(
                  labelText: 'Prénom',
                  hintText: 'ex. Mohamed',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Champ requis' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Adresse email académique',
                  hintText: 'ex. m.alami@uca.ac.ma',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Champ requis';
                  if (!val.contains('@')) return 'Email invalide';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              const Text(
                'Rôle dans le système:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 8),

              DropdownButtonFormField<UserRole>(
                value: _selectedRole,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.security),
                ),
                items: UserRole.values.map((role) {
                  return DropdownMenuItem(
                    value: role,
                    child: Text(role.displayName),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedRole = val);
                },
              ),
              const SizedBox(height: 32),

              ElevatedButton.icon(
                onPressed: _isLoading ? null : _saveUser,
                icon: const Icon(Icons.save),
                label: Text(isEdit ? 'ENREGISTRER MODIFICATIONS' : 'CRÉER LE COMPTE'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
