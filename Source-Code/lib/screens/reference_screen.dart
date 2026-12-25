import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../data/app_store.dart';
import '../data/seed_data.dart';

class ReferenceScreen extends StatefulWidget {
  final AppStore store;

  const ReferenceScreen({super.key, required this.store});

  @override
  State<ReferenceScreen> createState() => _ReferenceScreenState();
}

class _ReferenceScreenState extends State<ReferenceScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _addNote() async {
    final title = TextEditingController();
    final body = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Reference Note'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: title, decoration: const InputDecoration(labelText: 'Title')),
            const SizedBox(height: 10),
            TextField(controller: body, maxLines: 5, decoration: const InputDecoration(labelText: 'Your note or commitment')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (title.text.trim().isEmpty && body.text.trim().isEmpty) return;
              await widget.store.addNote(title.text.trim().isEmpty ? 'Untitled note' : title.text.trim(), body.text.trim());
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) => Column(
        children: [
          TabBar(
            controller: _tabs,
            indicatorColor: AppColors.gold,
            labelColor: AppColors.deepMaroon,
            unselectedLabelColor: AppColors.muted,
            tabs: const [
              Tab(text: 'Notes'),
              Tab(text: 'Bookmarks'),
              Tab(text: 'Commitments'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _NotesTab(store: widget.store, add: _addNote),
                _BookmarksTab(store: widget.store),
                _CommitmentsTab(store: widget.store),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotesTab extends StatelessWidget {
  final AppStore store;
  final VoidCallback add;

  const _NotesTab({required this.store, required this.add});

  @override
  Widget build(BuildContext context) => Scaffold(
        floatingActionButton: FloatingActionButton.small(
          onPressed: add,
          backgroundColor: AppColors.terracotta,
          foregroundColor: Colors.white,
          child: const Icon(Icons.add),
        ),
        body: store.notes.isEmpty
            ? const Center(child: Text('No notes yet. Save cultural references and commitments here.'))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
                itemCount: store.notes.length,
                itemBuilder: (_, i) {
                  final n = store.notes[i];
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.sticky_note_2_outlined, color: AppColors.terracotta),
                      title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(n.body),
                      isThreeLine: n.body.length > 60,
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.muted),
                        onPressed: () => store.deleteNote(n.id!),
                      ),
                    ),
                  );
                },
              ),
      );
}

class _BookmarksTab extends StatelessWidget {
  final AppStore store;

  const _BookmarksTab({required this.store});

  @override
  Widget build(BuildContext context) {
    final items = SeedData.resources.where((r) => store.bookmarks.contains(r.id)).toList();
    if (items.isEmpty) return const Center(child: Text('Bookmark favourite cultural resources to find them here.'));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final r = items[i];
        return Card(
          child: ListTile(
            leading: Icon(SeedData.iconFor(r.icon), color: AppColors.terracotta),
            title: Text(r.title, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${r.category} • ${r.summary}'),
            trailing: IconButton(
              icon: const Icon(Icons.bookmark_remove_outlined, color: AppColors.terracotta),
              onPressed: () => store.toggleBookmark(r.id),
            ),
          ),
        );
      },
    );
  }
}

class _CommitmentsTab extends StatelessWidget {
  final AppStore store;

  const _CommitmentsTab({required this.store});

  @override
  Widget build(BuildContext context) {
    if (store.pledges.isEmpty) return const Center(child: Text('Your personal cultural commitments appear here.'));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: store.pledges.length,
      itemBuilder: (_, i) {
        final p = store.pledges[i];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.volunteer_activism_outlined, color: AppColors.deepMaroon),
            title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${p.commitment}\nStatus: ${p.status}'),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}
