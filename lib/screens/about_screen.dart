import 'package:material_ui/material_ui.dart';

/// About screen: what the app does, data source and author.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Center(
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0277BD), Color(0xFF29B6F6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(
                Icons.wb_sunny_rounded,
                color: Colors.white,
                size: 52,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Abhawa BD',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            'Bangladesh weather, beautifully simple',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          const _AboutTile(
            icon: Icons.cloud_rounded,
            title: 'Live forecasts',
            body:
                'Current conditions, next-24-hours and 7-day forecasts for '
                'Dhaka, Chattogram, Khulna, Rajshahi, Sylhet and cities '
                'across all 8 divisions of Bangladesh.',
          ),
          _AboutTile(
            icon: Icons.api_rounded,
            title: 'Free data, no API key',
            body:
                'Weather, air-quality and city search data come from the '
                'Open-Meteo APIs (open-meteo.com), which are free to use '
                'and need no API key.',
          ),
          const _AboutTile(
            icon: Icons.cloud_off_rounded,
            title: 'Works offline (demo mode)',
            body:
                'If live data cannot be loaded, the app can show '
                'clearly-labelled demo data so the interface stays usable.',
          ),
          const _AboutTile(
            icon: Icons.code_rounded,
            title: 'Built with Flutter',
            body:
                'Material 3 design with light/dark themes, °C/°F toggle, '
                'favourite cities and pull-to-refresh.',
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: const ListTile(
              leading: Icon(Icons.person_rounded),
              title: Text('Md Rabbi Rayhan'),
              subtitle: Text('Developer · Version 1.0.0 · MIT License'),
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutTile extends StatelessWidget {
  const _AboutTile({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(body),
      ),
    );
  }
}
