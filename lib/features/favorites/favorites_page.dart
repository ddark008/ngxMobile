import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../domain/models/app_settings.dart';
import '../../shared/widgets/document_tile.dart';
import '../../shared/widgets/states.dart';
import '../documents/document_actions.dart';

/// Locally stored favourites – available offline. With "keep favourites
/// offline" enabled their files are downloaded automatically.
class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final favorites = ref.watch(favoritesProvider);
    final layout = ref.watch(settingsProvider.select((s) => s.listLayout));
    return Scaffold(
      appBar: AppBar(title: Text(l.navFavorites)),
      body: switch (favorites) {
        AsyncData(:final value) when value.isEmpty => EmptyState(
          icon: Icons.star_outline_rounded,
          title: l.noFavorites,
          message: l.noFavoritesMessage,
        ),
        AsyncData(:final value) => ListView.builder(
          padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + Insets.xl),
          itemCount: value.length,
          itemBuilder: (context, i) {
            final doc = value[i];
            return Dismissible(
              key: ValueKey('fav-${doc.id}'),
              direction: DismissDirection.endToStart,
              background: Container(
                color: Theme.of(context).colorScheme.errorContainer,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: Insets.xl),
                child: Icon(Icons.star_border, color: Theme.of(context).colorScheme.onErrorContainer),
              ),
              onDismissed: (_) async {
                await toggleFavorite(ref, doc, false);
                if (!context.mounted) return;
                showSnack(
                  context,
                  l.favoriteRemoved,
                  action: SnackBarAction(label: l.undo, onPressed: () => toggleFavorite(ref, doc, true)),
                );
              },
              child: DocumentTile(
                document: doc,
                layout: layout == DocumentListLayout.grid ? DocumentListLayout.comfortable : layout,
                onTap: () => context.push(Routes.document(doc.id)),
              ),
            );
          },
        ),
        AsyncError(:final error) => ErrorState(error: error),
        _ => const DocumentListSkeleton(),
      },
    );
  }
}
