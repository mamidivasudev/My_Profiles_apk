import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/profile_provider.dart';
import '../widgets/profile_card.dart';
import 'profile_editor.dart';
import '../theme/app_theme.dart';
import '../../services/system_settings_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _system = SystemSettingsService();

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final granted = await _system.checkPermissions();
    ref.read(permissionsGrantedProvider.notifier).state = granted;
  }

  @override
  Widget build(BuildContext context) {
    final profiles = ref.watch(profilesProvider);
    final activeId = ref.watch(activeProfileProvider);
    final permissionsGranted = ref.watch(permissionsGrantedProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('My Profiles'),
            backgroundColor: AppTheme.backgroundColor,
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () => _system.requestPermissions(),
              ),
            ],
          ),
          if (!permissionsGranted)
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.amber.withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.amber),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Text(
                        'DND access is required to change ringer modes.',
                        style: TextStyle(color: Colors.amber),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        await _system.requestPermissions();
                        _checkPermissions();
                      },
                      child: const Text('Grant'),
                    ),
                  ],
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: profiles.isEmpty
                ? const SliverFillRemaining(
                    child: Center(child: Text('No profiles created yet')),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final profile = profiles[index];
                        return ProfileCard(
                          profile: profile,
                          isActive: activeId == profile.id,
                          onApply: () async {
                            await ref.read(profilesProvider.notifier).applyProfile(profile);
                            ref.read(activeProfileProvider.notifier).state = profile.id;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Profile "${profile.name}" applied'),
                                behavior: SnackBarBehavior.floating,
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                          onEdit: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (c) => ProfileEditorScreen(profile: profile)),
                          ),
                          onDelete: () => ref.read(profilesProvider.notifier).deleteProfile(profile.id),
                        );
                      },
                      childCount: profiles.length,
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (c) => const ProfileEditorScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Create Profile'),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }
}
