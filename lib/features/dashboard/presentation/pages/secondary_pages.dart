import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/dependency_providers.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/schema/database_schema.dart';
import '../../../../core/router/app_route.dart';
import '../../../../core/theme/app_theme.dart';
import 'health_connect_card.dart';

final class DashboardFeaturePage extends ConsumerWidget {
  const DashboardFeaturePage({
    required this.title,
    required this.child,
    super.key,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.read(appSetupRepositoryProvider).isSessionAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoute.pinVerification.path);
      });
      return const Scaffold(body: Center(child: Text('Locked')));
    }
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(child: child),
    );
  }
}

final class HealthConnectStatusPage extends StatelessWidget {
  const HealthConnectStatusPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DashboardFeaturePage(
      title: 'Health Connect Status',
      child: _ConstrainedPage(
        title: 'Connected health data',
        description:
            'Review permission, imported sources, and the most recent local synchronization.',
        child: HealthConnectCard(),
      ),
    );
  }
}

final class FuturePage extends StatelessWidget {
  const FuturePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DashboardFeaturePage(
      title: 'Future',
      child: _ConstrainedPage(
        title: 'Reserved for approved milestones',
        description:
            'Future capabilities stay inactive until governance, privacy, and acceptance criteria are approved.',
        child: _InformationCard(
          icon: Icons.shield_outlined,
          title: 'Health Connect comes first',
          message:
              'Direct wearable-vendor integration remains out of scope until a physical-device review confirms a real Health Connect data gap.',
        ),
      ),
    );
  }
}

final class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DashboardFeaturePage(
      title: 'About',
      child: _ConstrainedPage(
        title: 'D365OS',
        description:
            'A private, Android-first personal operating system for focused daily execution.',
        child: Column(
          children: <Widget>[
            const _InformationCard(
              icon: Icons.lock_outline,
              title: 'Private by default',
              message:
                  'Core workflows remain local, offline-capable, and free of advertising or analytics.',
            ),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: Column(
                children: <Widget>[
                  const ListTile(
                    leading: Icon(Icons.apps_outlined),
                    title: Text('App version'),
                    trailing: Text(AppConstants.appVersion),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.storage_outlined),
                    title: const Text('Database schema'),
                    trailing: Text(D365DatabaseSchema.version.toString()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _ConstrainedPage extends StatelessWidget {
  const _ConstrainedPage({
    required this.title,
    required this.description,
    required this.child,
  });

  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(
                description,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              child,
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}

final class _InformationCard extends StatelessWidget {
  const _InformationCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, size: AppIconSizes.lg),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(message, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
