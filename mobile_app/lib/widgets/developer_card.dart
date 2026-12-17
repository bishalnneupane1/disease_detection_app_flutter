import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/theme.dart';

/// Credits the developer, with links to their public profiles.
class DeveloperCard extends StatelessWidget {
  const DeveloperCard({super.key, this.openLink = _openInBrowser});

  final Future<bool> Function(Uri link) openLink;

  static const _links = {
    'Website': 'https://www.bishalnneupane.com.np/',
    'GitHub': 'https://github.com/bishalnneupane1',
    'LinkedIn': 'https://www.linkedin.com/in/bishalnneupane/',
    'ORCID': 'https://orcid.org/0009-0004-0394-3570',
  };

  static Future<bool> _openInBrowser(Uri link) async {
    try {
      return await launchUrl(link, mode: LaunchMode.externalApplication);
    } catch (e) {
      return false;
    }
  }

  Future<void> _open(BuildContext context, String link) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await openLink(Uri.parse(link))) {
      messenger.showSnackBar(
        SnackBar(content: Text('Could not open $link')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Developed by', style: text.bodySmall),
          const SizedBox(height: 4),
          Text('Bishal Nneupane', style: text.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Precision agriculture researcher from Pokhara, Nepal. BSc '
            'Agriculture graduate working in remote sensing, GIS and '
            'agricultural data science.',
            style: text.bodyMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final link in _links.entries)
                ActionChip(
                  label: Text(link.key),
                  labelStyle: const TextStyle(color: AppTheme.primaryGreen),
                  onPressed: () => _open(context, link.value),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
