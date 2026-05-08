import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/profile.dart';
import '../theme/app_theme.dart';

class ProfileCard extends StatelessWidget {
  final Profile profile;
  final bool isActive;
  final VoidCallback onApply;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ProfileCard({
    super.key,
    required this.profile,
    required this.isActive,
    required this.onApply,
    required this.onEdit,
    required this.onDelete,
  });

  IconData _getIconData(String name) {
    switch (name) {
      case 'volume-high': return Icons.volume_up;
      case 'briefcase': return Icons.work;
      case 'bell-slash': return Icons.notifications_off;
      case 'sun': return Icons.wb_sunny;
      case 'moon': return Icons.nightlight_round;
      case 'bed': return Icons.bed;
      case 'car': return Icons.directions_car;
      default: return Icons.music_note;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isActive ? AppTheme.primaryColor.withOpacity(0.15) : AppTheme.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isActive ? AppTheme.primaryColor : Colors.white.withOpacity(0.05),
          width: isActive ? 2 : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onApply,
            onLongPress: onEdit,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: isActive ? AppTheme.primaryColor : Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Icon(
                        _getIconData(profile.icon),
                        color: isActive ? Colors.white : Colors.white70,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: isActive ? Colors.white : Colors.white.withOpacity(0.9),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${(profile.ringtoneVolume * 100).toInt()}% Vol • ${profile.ringerMode.name.toUpperCase()}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (isActive)
                    const Icon(Icons.check_circle, color: AppTheme.primaryColor, size: 20)
                        .animate()
                        .scale(duration: 300.ms, curve: Curves.easeOutBack),
                  PopupMenuButton(
                    icon: const Icon(Icons.more_vert, color: Colors.white54),
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: Colors.red))),
                    ],
                    onSelected: (val) {
                      if (val == 'edit') onEdit();
                      if (val == 'delete') onDelete();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }
}
