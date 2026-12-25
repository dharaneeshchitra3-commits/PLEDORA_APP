import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../core/app_config.dart';
import '../data/app_store.dart';
import '../data/seed_data.dart';

class PledgeTakerScreen extends StatefulWidget {
  final AppStore store;
  final String? initialCategory;

  const PledgeTakerScreen({super.key, required this.store, this.initialCategory});

  @override
  State<PledgeTakerScreen> createState() => _PledgeTakerScreenState();
}

class _PledgeTakerScreenState extends State<PledgeTakerScreen> {
  late String _category = widget.initialCategory ?? SeedData.categories.first;
  late final TextEditingController _title = TextEditingController(text: _category);
  late final TextEditingController _commitment =
      TextEditingController(text: SeedData.categoryPledgeTemplates[_category] ?? '');
  String _status = 'accepted';
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _commitment.dispose();
    super.dispose();
  }

  void _selectCategory(String cat) {
    setState(() {
      _category = cat;
      _title.text = cat;
      _commitment.text = SeedData.categoryPledgeTemplates[cat] ?? '';
    });
  }

  Future<void> _save() async {
    if (_commitment.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Write your commitment first.')));
      return;
    }
    setState(() => _saving = true);
    await widget.store.addPledge(
      category: _category,
      title: _title.text.trim(),
      commitment: _commitment.text.trim(),
      status: _status,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pledge saved to your device.')));
    Navigator.of(context).pop();
  }

  void _share() {
    final text = 'I pledge to protect $_category: ${_commitment.text.trim()} — PLEDORA Cultural Preservation Pledge';
    Share.share(text, subject: 'My PLEDORA Cultural Preservation Pledge');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Take a Pledge')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('1. Choose a heritage pillar', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.deepMaroon)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: SeedData.categories.map((cat) {
              final selected = cat == _category;
              return ChoiceChip(
                label: Text(cat),
                selected: selected,
                selectedColor: AppColors.terracotta,
                labelStyle: TextStyle(color: selected ? Colors.white : AppColors.ink, fontWeight: FontWeight.w600),
                onSelected: (_) => _selectCategory(cat),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
          const Text('2. Personalize your pledge', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.deepMaroon)),
          const SizedBox(height: 10),
          TextField(controller: _title, decoration: const InputDecoration(labelText: 'Pledge title')),
          const SizedBox(height: 12),
          TextField(
            controller: _commitment,
            maxLines: 5,
            decoration: const InputDecoration(labelText: 'Your commitment', alignLabelWithHint: true),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _status,
            decoration: const InputDecoration(labelText: 'Initial status'),
            items: const [
              DropdownMenuItem(value: 'accepted', child: Text('Accepted')),
              DropdownMenuItem(value: 'pending', child: Text('Pending')),
            ],
            onChanged: (v) => setState(() => _status = v ?? 'accepted'),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_rounded),
              label: Text(_saving ? 'Saving...' : 'Accept & Save Pledge'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _share,
              icon: const Icon(Icons.share_outlined),
              label: const Text('Share Pledge'),
            ),
          ),
        ],
      ),
    );
  }
}
