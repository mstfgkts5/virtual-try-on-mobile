import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/design/widgets.dart';
import '../core/l10n_ext.dart';
import '../models/garment_item.dart';
import '../services/garment_repository.dart';
import '../services/wardrobe_repository.dart';

/// "Kıyafetlerim" alt sayfasını açar; seçilen kıyafetin fotoğrafını döndürür (vazgeçilirse null).
Future<Uint8List?> showMyGarmentsSheet(
  BuildContext context, {
  required GarmentRepository repository,
  required String category,
}) =>
    showModalBottomSheet<Uint8List>(
      context: context,
      isScrollControlled: true,
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
      backgroundColor: context.tokens.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(SeeItOnTokens.radiusLg)),
      ),
      builder: (_) => MyGarmentsSheet(repository: repository, category: category),
    );

/// Kullanıcının kaydettiği kendi kıyafetleri; seçili kategoridekiler gösterilir.
class MyGarmentsSheet extends StatefulWidget {
  const MyGarmentsSheet({super.key, required this.repository, required this.category});

  final GarmentRepository repository;
  final String category;

  @override
  State<MyGarmentsSheet> createState() => _MyGarmentsSheetState();
}

class _MyGarmentsSheetState extends State<MyGarmentsSheet> {
  late Future<List<GarmentItem>> _future = widget.repository.fetch();
  String? _busyId; // indirilen ya da silinen kayıt

  void _reload() {
    final next = widget.repository.fetch();
    setState(() {
      _future = next;
    });
  }

  Future<void> _select(GarmentItem item) async {
    setState(() => _busyId = item.id);
    try {
      final bytes = await widget.repository.download(item);
      if (mounted) Navigator.pop(context, bytes);
    } catch (e) {
      debugPrint('[MyGarments] İndirilemedi: $e');
      if (mounted) {
        setState(() => _busyId = null);
        _snack(context.l10n.myGarmentsLoadFailed, error: true);
      }
    }
  }

  Future<void> _delete(GarmentItem item) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.myGarmentsDeleteTitle),
        content: Text(l.myGarmentsDeleteBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.wardrobeCancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.myGarmentsDelete)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busyId = item.id);
    try {
      await widget.repository.delete(item);
      if (mounted) {
        _busyId = null;
        _reload();
      }
    } catch (e) {
      debugPrint('[MyGarments] Silinemedi: $e');
      if (mounted) {
        setState(() => _busyId = null);
        _snack(l.myGarmentsDeleteFailed, error: true);
      }
    }
  }

  void _snack(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: error ? context.tokens.danger : null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EditorialHeading(l.myGarmentsTitle(categoryName(l, widget.category)), size: 22),
            const SizedBox(height: 4),
            Caption(l.myGarmentsHint),
            const HairlineDivider(verticalPadding: 14),
            FutureBuilder<List<GarmentItem>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snap.hasError) return _buildError(snap.error!);
                final items = snap.data!.where((g) => g.category == widget.category).toList();
                if (items.isEmpty) return _buildMessage(Icons.checkroom_outlined, l.myGarmentsEmpty);
                return _buildGrid(items);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(Object error) {
    final l = context.l10n;
    if (error is NotSignedInException) return _buildMessage(Icons.lock_outline, l.myGarmentsNeedLogin);
    if (error is GarmentsNotSetUpException) return _buildMessage(Icons.build_outlined, l.myGarmentsNotSetUp);
    return Column(
      children: [
        _buildMessage(Icons.cloud_off_outlined, l.myGarmentsLoadFailed),
        TextButton.icon(onPressed: _reload, icon: const Icon(Icons.refresh), label: Text(l.actionRetry)),
      ],
    );
  }

  Widget _buildMessage(IconData icon, String text) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        children: [
          Icon(icon, color: t.muted, size: 32),
          const SizedBox(height: 10),
          Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: t.muted)),
        ],
      ),
    );
  }

  Widget _buildGrid(List<GarmentItem> items) {
    final l = context.l10n;
    final t = context.tokens;
    return GridView(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 130,
        mainAxisSpacing: 12,
        crossAxisSpacing: 10,
        childAspectRatio: 0.8,
      ),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final item in items)
          Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                key: ValueKey('garment-${item.id}'),
                onTap: _busyId == null ? () => _select(item) : null,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(SeeItOnTokens.radiusSm),
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: t.surface, border: Border.all(color: t.line)),
                    child: Image(
                      image: widget.repository.thumbnail(item),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(Icons.image_not_supported_outlined, color: t.muted),
                    ),
                  ),
                ),
              ),
              if (_busyId == item.id)
                const ColoredBox(
                  color: Color(0x66000000),
                  child: Center(child: CircularProgressIndicator(color: Colors.white)),
                ),
              Positioned(
                top: 4,
                right: 4,
                child: Material(
                  color: t.paper.withValues(alpha: 0.85),
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: l.myGarmentsDelete,
                    visualDensity: VisualDensity.compact,
                    iconSize: 16,
                    icon: Icon(Icons.close, color: t.ink),
                    onPressed: _busyId == null ? () => _delete(item) : null,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
