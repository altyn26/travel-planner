import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.travel_explore, size: 90),
          const SizedBox(height: 16),
          Text(
            'Travel Planner',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          const Text('Explore. Plan. Discover.', textAlign: TextAlign.center),
          const SizedBox(height: 24),
          const Text(
            'Travel Planner helps users explore countries, '
            'plan trips, manage budgets and analyze '
            'their travel statistics.',
          ),
          const SizedBox(height: 24),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              return ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Version'),
                subtitle: Text(snapshot.data?.version ?? 'Unavailable'),
              );
            },
          ),
          const ListTile(
            leading: Icon(Icons.settings),
            title: Text('Environment'),
            subtitle: Text(Env.name),
          ),
          const ListTile(
            leading: Icon(Icons.cloud_outlined),
            title: Text('Data mode'),
            subtitle: Text(Env.useFakes ? 'Fake / Offline' : 'Live API'),
          ),
          const ListTile(
            leading: Icon(Icons.public),
            title: Text('Countries API'),
            subtitle: Text(Env.host),
          ),
          const ListTile(
            leading: Icon(Icons.storage),
            title: Text('Trips API'),
            subtitle: Text(Env.tripsHost),
          ),
          const ListTile(
            leading: Icon(Icons.security),
            title: Text('Authentication API'),
            subtitle: Text(Env.authHost),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.code),
            title: Text('Developer'),
            subtitle: Text('Altyngul Baisultanova'),
          ),
          const ListTile(
            leading: Icon(Icons.school),
            title: Text('KBTU'),
            subtitle: Text('Information Systems'),
          ),
        ],
      ),
    );
  }
}
