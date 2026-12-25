import 'package:flutter/material.dart';
import '../models/models.dart';

abstract final class SeedData {
  static const List<String> categories = [
    'Traditional Arts',
    'Languages',
    'Festivals',
    'Monuments',
    'Food',
    'Customs',
  ];

  static const Map<String, String> categoryDescriptions = {
    'Traditional Arts': 'Keep crafts, music, dance and weaving alive through practice and patronage.',
    'Languages': 'Speak, document and pass on mother tongues and oral traditions.',
    'Festivals': 'Celebrate seasonal festivals with their authentic rituals and stories.',
    'Monuments': 'Respect, protect and share the histories of heritage sites.',
    'Food': 'Preserve ancestral recipes, ingredients and communal foodways.',
    'Customs': 'Honour ceremonies, etiquette and community values across generations.',
  };

  static const Map<String, String> categoryPledgeTemplates = {
    'Traditional Arts': 'I pledge to learn and support one traditional art form each month and share it with others.',
    'Languages': 'I pledge to speak my heritage language daily and teach ten words to a younger person.',
    'Festivals': 'I pledge to participate in and document a local festival with its original meaning.',
    'Monuments': 'I pledge to treat heritage monuments with care and volunteer for one conservation drive.',
    'Food': 'I pledge to cook and pass down one ancestral recipe with its story.',
    'Customs': 'I pledge to uphold one meaningful community custom and explain its value to a friend.',
  };

  static final List<CulturalResource> resources = [
    CulturalResource(id: 1, category: 'Traditional Arts', title: 'Handloom & Weaving', summary: 'Interlaced stories in every thread.', detail: 'Handloom weaving carries region-specific motifs, natural dyes and loom techniques that have been passed down for centuries. Supporting artisan cooperatives keeps these skills viable.', region: 'South Asia', icon: IconName.palette),
    CulturalResource(id: 2, category: 'Traditional Arts', title: 'CLASSICAL DANCE FORMS', summary: 'Movement as living scripture.', detail: 'Classical dances encode mythology, rhythm and discipline through mudras and footwork. Attending performances and mentoring students sustains the lineage.', region: 'India', icon: IconName.palette),
    CulturalResource(id: 3, category: 'Languages', title: 'Oral Storytelling', summary: 'The library that never wrote itself down.', detail: 'Folk songs, ballads and proverbs preserve ecological knowledge and community memory. Recording elders creates a lasting archive for future generations.', region: 'Worldwide', icon: IconName.language),
    CulturalResource(id: 4, category: 'Languages', title: 'Mother Tongue Revival', summary: 'A language is a worldview.', detail: 'Daily use, children\'s literature and community classes help keep endangered languages vibrant rather than merely documented.', region: 'Worldwide', icon: IconName.language),
    CulturalResource(id: 5, category: 'Festivals', title: 'Harvest & Seasonal Festivals', summary: 'Gratitude mapped to the calendar.', detail: 'Seasonal festivals mark sowing, harvest and solstices with music, offerings and shared meals that bind communities together.', region: 'Worldwide', icon: IconName.festival),
    CulturalResource(id: 6, category: 'Monuments', title: 'Living Heritage Sites', summary: 'Stone that remembers.', detail: 'Historic stepwells, temples, forts and markets are living spaces. Responsible tourism, documentation and local stewardship protect them.', region: 'Worldwide', icon: IconName.monument),
    CulturalResource(id: 7, category: 'Food', title: 'Ancestral Kitchens', summary: 'Recipes as heirlooms.', detail: 'Traditional fermentation, spice blends and festive dishes carry migration histories and seasonal wisdom. Cooking with elders keeps them alive.', region: 'Worldwide', icon: IconName.food),
    CulturalResource(id: 8, category: 'Customs', title: 'Rites of Welcome', summary: 'Hospitality as a cultural signature.', detail: 'Greetings, offerings and communal rituals express respect and belonging. Practising them with understanding strengthens intergenerational ties.', region: 'Worldwide', icon: IconName.custom),
  ];

  static List<Challenge> challenges() => [
        Challenge(id: 1, title: 'Speak 10 words in a heritage language', description: 'Greet a family member or friend in your mother tongue today.', cadence: 'Daily', category: 'Languages'),
        Challenge(id: 2, title: 'Learn one craft motif', description: 'Sketch or research a traditional pattern and its meaning.', cadence: 'Daily', category: 'Traditional Arts'),
        Challenge(id: 3, title: 'Cook a traditional dish', description: 'Prepare an ancestral recipe and write down its story.', cadence: 'Daily', category: 'Food'),
        Challenge(id: 4, title: 'Share a heritage story', description: 'Tell a younger person a folk tale or family memory.', cadence: 'Weekly', category: 'Customs'),
        Challenge(id: 5, title: 'Visit or honour a monument', description: 'Visit a local heritage site or write about one you cherish.', cadence: 'Weekly', category: 'Monuments'),
        Challenge(id: 6, title: 'Document a festival tradition', description: 'Record a ritual, song or outfit from a recent celebration.', cadence: 'Weekly', category: 'Festivals'),
      ];

  static const List<QuizQuestion> quizQuestions = [
    QuizQuestion('What is the main goal of cultural preservation?', ['Replacing old traditions', 'Safeguarding living heritage for future generations', 'Tourism only', 'Archiving buildings alone'], 1, 'Preservation keeps traditions alive and meaningful, not frozen in museums.'),
    QuizQuestion('Which of these is an intangible cultural heritage?', ['A stone fort', 'A folk song', 'A museum building', 'A highway'], 1, 'Oral traditions, music, dance and crafts are intangible heritage.'),
    QuizQuestion('Why are mother tongues important?', ['They carry unique worldviews and knowledge', 'They have no practical use', 'They are only for ceremonies', 'They replace all other languages'], 0, 'Each language encodes distinct ecological, social and artistic knowledge.'),
    QuizQuestion('How can an individual support traditional artisans?', ['Buy mass-produced copies only', 'Ignore local crafts', 'Purchase directly and share their work', 'Remove motifs from context'], 2, 'Direct patronage and respectful sharing sustain artisan livelihoods.'),
    QuizQuestion('What makes a heritage monument "living"?', ['It is locked away', 'It remains part of community life and memory', 'It has no visitors', 'It is newly built'], 1, 'Living heritage sites continue to serve and mean something to communities.'),
  ];

  static void mergeRemoteResources(List<dynamic> remote) {
    for (final item in remote) {
      if (item is! Map) continue;
      final id = int.tryParse('${item['id']}');
      if (id == null || id > resources.length) continue;
      final title = '${item['title'] ?? ''}';
      if (title.isEmpty) continue;
      final idx = resources.indexWhere((r) => r.id == id);
      if (idx < 0) continue;
      final existing = resources[idx];
      resources[idx] = CulturalResource(
        id: existing.id,
        category: '${item['category'] ?? existing.category}',
        title: title,
        summary: '${item['summary'] ?? existing.summary}',
        detail: '${item['detail'] ?? existing.detail}',
        region: '${item['region'] ?? existing.region}',
        icon: existing.icon,
      );
    }
  }

  static IconData iconFor(IconName name) {
    switch (name) {
      case IconName.palette: return Icons.palette_outlined;
      case IconName.language: return Icons.translate;
      case IconName.festival: return Icons.celebration_outlined;
      case IconName.monument: return Icons.account_balance_outlined;
      case IconName.food: return Icons.restaurant_outlined;
      case IconName.custom: return Icons.festival_outlined;
    }
  }
}
