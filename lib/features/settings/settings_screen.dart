import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_notifier.dart';
import '../about/about_screen.dart';
import 'settings_notifier.dart';

import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../core/storage/photo_service.dart';

import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/api/error_message.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _changePhoto(BuildContext context) async {
    final settings = context.read<SettingsNotifier>();
    final service = PhotoService();

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(context, ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(context, ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );

    if (source == null || !context.mounted) return;

    try {
      if (source == ImageSource.camera) {
        final status = await service.requestCameraPermission();

        if (!context.mounted) return;

        if (status.isPermanentlyDenied) {
          await _showPermissionDialog(context, service);
          return;
        }

        if (!status.isGranted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Camera access is unavailable')),
          );
          return;
        }
      }

      final path = await service.pickPhoto(source: source);

      if (path == null || !context.mounted) return;

      await settings.setPhotoPath(path);
    } on Exception {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not select photo')));
    }
  }

  Future<void> _showPermissionDialog(
    BuildContext context,
    PhotoService service,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera permission required'),
        content: const Text(
          'Camera access is disabled. '
          'You can enable it in application settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await service.openSettings();
    }
  }

  Future<void> _editName(BuildContext context) async {
    final settings = context.read<SettingsNotifier>();
    String name = settings.displayName;

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit profile'),
        content: TextFormField(
          initialValue: name,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Display name'),
          onChanged: (value) => name = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (name.trim().isNotEmpty) {
                Navigator.pop(context, name.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == null || !context.mounted) return;

    await settings.setDisplayName(result);
  }

  Future<void> _logout(BuildContext context) async {
    final auth = context.read<AuthNotifier>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();
    final auth = context.watch<AuthNotifier>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildProfile(context, settings),
          const SizedBox(height: 24),
          Text('Appearance', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          _buildThemeSettings(settings),
          const SizedBox(height: 24),
          Text('Application', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About app'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: auth.isLoading ? null : () => _logout(context),
            icon: const Icon(Icons.logout),
            label: const Text('Sign Out'),
          ),
          if (auth.error case final error?) Text(errorMessage(error)),
        ],
      ),
    );
  }

  Widget _buildProfile(BuildContext context, SettingsNotifier settings) {
    return Column(
      children: [
        CircleAvatar(
          radius: 48,
          backgroundImage: !kIsWeb && settings.photoPath != null
              // `!` is safe: photoPath was checked for null in the line above.
              ? FileImage(File(settings.photoPath!))
              : null,
          child: kIsWeb || settings.photoPath == null
              ? const Icon(Icons.person_outline, size: 48)
              : null,
        ),
        TextButton.icon(
          onPressed: kIsWeb ? null : () => _changePhoto(context),
          icon: const Icon(Icons.camera_alt_outlined),
          label: const Text('Change photo'),
        ),
        if (settings.photoPath != null)
          TextButton(
            onPressed: () {
              unawaited(settings.removePhoto());
            },
            child: const Text('Remove photo'),
          ),
        const SizedBox(height: 16),
        Text(
          settings.displayName,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        const Text('Ready for your next adventure'),
        TextButton.icon(
          onPressed: () => _editName(context),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit profile'),
        ),
      ],
    );
  }

  Widget _buildThemeSettings(SettingsNotifier settings) {
    return Card(
      child: Column(
        children: [
          _themeTile(
            settings,
            ThemeMode.light,
            Icons.light_mode_outlined,
            'Light',
          ),
          _themeTile(
            settings,
            ThemeMode.dark,
            Icons.dark_mode_outlined,
            'Dark',
          ),
          _themeTile(
            settings,
            ThemeMode.system,
            Icons.settings_suggest_outlined,
            'System',
          ),
        ],
      ),
    );
  }

  Widget _themeTile(
    SettingsNotifier settings,
    ThemeMode mode,
    IconData icon,
    String title,
  ) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: Icon(
        settings.themeMode == mode
            ? Icons.radio_button_checked
            : Icons.radio_button_unchecked,
      ),
      onTap: () {
        unawaited(settings.setThemeMode(mode));
      },
    );
  }
}
