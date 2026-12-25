import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../data/app_store.dart';
import '../data/seed_data.dart';
import '../models/models.dart';

class MyPledgesScreen extends StatefulWidget {
  final AppStore store;

  const MyPledgesScreen({super.key, required this.store});

  @override
  State<MyPledgesScreen> createState() => _MyPledgesScreenState();
}

class _MyPledgesScreenState extends State<MyPledgesScreen> {
  String _tab = 'all';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final tabs = ['all', 'accepted', 'pending', 'completed'];
        final list = _tab == 'all'
            ? widget.store.pledges
            : widget.store.pledges.where((p) => p.status == _tab).toList();
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('My Pledges', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.deepMaroon)),
                  Text('${widget.store.pledges.length} total', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: tabs.map((t) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: ChoiceChip(
                      label: Text(t[0].toUpperCase() + t.substring(1), style: const TextStyle(fontSize: 11)),
                      selected: _tab == t,
                      selectedColor: AppColors.terracotta,
                      labelStyle: TextStyle(color: _tab == t ? Colors.white : AppColors.ink),
                      onSelected: (_) => setState(() => _tab = t),
                    ),
                  ),
                )).toList(),
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? const Center(child: Text('No pledges in this category yet.', style: TextStyle(color: AppColors.muted)))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                      itemCount: list.length,
                      itemBuilder: (_, i) => _PledgeTile(pledge: list[i], store: widget.store),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _PledgeTile extends StatelessWidget {
  final Pledge pledge;
  final AppStore store;

  const _PledgeTile({required this.pledge, required this.store});

  Color get _statusColor => switch (pledge.status) {
        'completed' => Colors.green,
        'pending' => Colors.orange,
        _ => AppColors.terracotta,
      };

  @override
  Widget build(BuildContext context) {
    final idx = SeedData.categories.indexOf(pledge.category);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.creamDark,
          child: Icon(idx >= 0 ? SeedData.iconFor(SeedData.resources[idx].icon) : Icons.volunteer_activism,
              color: AppColors.terracotta),
        ),
        title: Text(pledge.title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.deepMaroon)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text('${pledge.commitment}\n${pledge.category}  •  ${pledge.status.toUpperCase()}'),
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (action) async {
            if (action == 'delete') {
              await store.deletePledge(pledge.id!);
            } else if (action == 'edit') {
              _edit(context, pledge);
            } else {
              await store.updatePledge(pledge.copyWith(status: action));
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit pledge')),
            PopupMenuItem(value: 'accepted', child: Text('Mark accepted')),
            PopupMenuItem(value: 'pending', child: Text('Mark pending')),
            PopupMenuItem(value: 'completed', child: Text('Mark completed')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, Pledge pledge) async {
    final title = TextEditingController(text: pledge.title);
    final commitment = TextEditingController(text: pledge.commitment);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Pledge'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: title, decoration: const InputDecoration(labelText: 'Title')),
            const SizedBox(height: 10),
            TextField(controller: commitment, maxLines: 4, decoration: const InputDecoration(labelText: 'Commitment')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              await store.updatePledge(pledge.copyWith(title: title.text.trim(), commitment: commitment.text.trim()));
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
