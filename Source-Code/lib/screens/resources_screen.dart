import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../data/app_store.dart';
import '../data/seed_data.dart';
import '../models/models.dart';

class ResourcesScreen extends StatefulWidget {
  final AppStore store;

  const ResourcesScreen({super.key, required this.store});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final filters = ['All', ...SeedData.categories];
    final items = _filter == 'All'
        ? SeedData.resources
        : SeedData.resources.where((r) => r.category == _filter).toList();
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Cultural Resources', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.deepMaroon)),
                TextButton.icon(
                  onPressed: () => Navigator.of(context).pushNamed('/reference'),
                  icon: const Icon(Icons.bookmark_outline, size: 16),
                  label: const Text('Saved'),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChip(
                label: Text(filters[i]),
                selected: _filter == filters[i],
                selectedColor: AppColors.terracotta,
                labelStyle: TextStyle(color: _filter == filters[i] ? Colors.white : AppColors.ink, fontSize: 12),
                onSelected: (_) => setState(() => _filter = filters[i]),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
              itemCount: items.length,
              itemBuilder: (_, i) => _ResourceCard(resource: items[i], store: widget.store),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResourceCard extends StatelessWidget {
  final CulturalResource resource;
  final AppStore store;

  const _ResourceCard({required this.resource, required this.store});

  @override
  Widget build(BuildContext context) {
    final saved = store.bookmarks.contains(resource.id);
    return Card(
      child: ExpansionTile(
        leading: CircleAvatar(backgroundColor: AppColors.creamDark,
            child: Icon(SeedData.iconFor(resource.icon), color: AppColors.terracotta)),
        title: Text(resource.title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.deepMaroon)),
        subtitle: Text('${resource.category}  •  ${resource.region}'),
        trailing: IconButton(
          icon: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, color: AppColors.terracotta),
          onPressed: () => store.toggleBookmark(resource.id),
          tooltip: saved ? 'Remove bookmark' : 'Bookmark resource',
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(resource.summary, style: const TextStyle(fontStyle: FontStyle.italic, color: AppColors.earthyBrown)),
                const SizedBox(height: 8),
                Text(resource.detail, style: const TextStyle(fontSize: 13, height: 1.55, color: AppColors.ink)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
