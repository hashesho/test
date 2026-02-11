import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/menu_provider.dart';
import '../l10n/app_localizations.dart';

class CacheIndicator extends StatelessWidget {
  const CacheIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MenuProvider>(
      builder: (context, menuProvider, child) {
        return FutureBuilder<bool>(
          future: menuProvider.isMenuCached(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox.shrink();
            }

            final isCached = snapshot.data ?? false;
            
            if (isCached) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.offline_bolt,
                      size: 16,
                      color: Colors.green[700],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Offline Menu',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        );
      },
    );
  }
}

class CacheControlButton extends StatelessWidget {
  const CacheControlButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Consumer<MenuProvider>(
      builder: (context, menuProvider, child) {
        return PopupMenuButton<String>(
          icon: Icon(
            Icons.more_vert,
            color: Theme.of(context).colorScheme.primary,
          ),
          onSelected: (String value) async {
            switch (value) {
              case 'refresh_cache':
                await menuProvider.refreshCache();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          const Icon(Icons.refresh, color: Colors.white),
                          const SizedBox(width: 8),
                          Text('Menu cache refreshed'),
                        ],
                      ),
                      backgroundColor: Colors.green[600],
                    ),
                  );
                }
                break;
              case 'clear_cache':
                await menuProvider.clearCache();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          const Icon(Icons.delete_outline, color: Colors.white),
                          const SizedBox(width: 8),
                          Text('Menu cache cleared'),
                        ],
                      ),
                      backgroundColor: Colors.orange[600],
                    ),
                  );
                }
                break;
            }
          },
          itemBuilder: (BuildContext context) => [
            PopupMenuItem<String>(
              value: 'refresh_cache',
              child: Row(
                children: [
                  const Icon(Icons.refresh),
                  const SizedBox(width: 12),
                  Text('Refresh Cache'),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'clear_cache',
              child: Row(
                children: [
                  const Icon(Icons.delete_outline),
                  const SizedBox(width: 12),
                  Text('Clear Cache'),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
