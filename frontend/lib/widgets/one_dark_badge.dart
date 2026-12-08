import 'package:flutter/material.dart';
import '../models/complaint.dart';
import '../models/presence.dart';
import '../models/session.dart';
import '../models/user_model.dart';
import '../theme/one_dark_theme.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final bool isOutline;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.isOutline = false,
  });

  factory StatusBadge.presence(PresenceStatus status) {
    switch (status) {
      case PresenceStatus.PRESENT:
        return const StatusBadge(
          label: 'PRÉSENT',
          color: OneDarkColors.green,
          icon: Icons.check_circle_outline,
        );
      case PresenceStatus.ABSENT:
        return const StatusBadge(
          label: 'ABSENT',
          color: OneDarkColors.red,
          icon: Icons.cancel_outlined,
        );
      case PresenceStatus.A_VERIFIER:
        return const StatusBadge(
          label: 'À VÉRIFIER',
          color: OneDarkColors.yellow,
          icon: Icons.help_outline,
        );
    }
  }

  factory StatusBadge.complaint(ComplaintStatus status) {
    switch (status) {
      case ComplaintStatus.EN_ATTENTE:
        return const StatusBadge(
          label: 'EN ATTENTE',
          color: OneDarkColors.yellow,
          icon: Icons.hourglass_empty,
        );
      case ComplaintStatus.ACCEPTEE:
        return const StatusBadge(
          label: 'ACCEPTÉE',
          color: OneDarkColors.green,
          icon: Icons.task_alt,
        );
      case ComplaintStatus.REFUSEE:
        return const StatusBadge(
          label: 'REFUSÉE',
          color: OneDarkColors.red,
          icon: Icons.block,
        );
    }
  }

  factory StatusBadge.role(UserRole role) {
    switch (role) {
      case UserRole.ADMIN:
        return const StatusBadge(
          label: 'ADMIN',
          color: OneDarkColors.purple,
          icon: Icons.admin_panel_settings,
        );
      case UserRole.PROF:
        return const StatusBadge(
          label: 'PROF',
          color: OneDarkColors.cyan,
          icon: Icons.school,
        );
      case UserRole.ETUDIANT:
        return const StatusBadge(
          label: 'ÉTUDIANT',
          color: OneDarkColors.orange,
          icon: Icons.person,
        );
    }
  }

  factory StatusBadge.session(SessionStatus status) {
    switch (status) {
      case SessionStatus.EN_COURS:
        return const StatusBadge(
          label: 'EN COURS',
          color: OneDarkColors.blue,
          icon: Icons.play_circle_fill,
        );
      case SessionStatus.TERMINEE:
        return const StatusBadge(
          label: 'CLÔTURÉE',
          color: OneDarkColors.darkTextMuted,
          icon: Icons.check_circle,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = color.withOpacity(0.15);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isOutline ? Colors.transparent : bgColor,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.6), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}
