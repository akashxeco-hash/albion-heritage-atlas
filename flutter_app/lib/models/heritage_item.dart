class StoreLink {
  final String label;
  final String url;
  final String type;

  const StoreLink({
    required this.label,
    required this.url,
    required this.type,
  });

  factory StoreLink.fromJson(Map<String, dynamic> json) => StoreLink(
        label: json['label'] as String? ?? 'Link',
        url: json['url'] as String? ?? '',
        type: json['type'] as String? ?? 'official',
      );
}

class HeritageCategory {
  final String id;
  final String name;
  final String icon;
  final String desc;

  const HeritageCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.desc,
  });

  factory HeritageCategory.fromJson(Map<String, dynamic> json) =>
      HeritageCategory(
        id: json['id'] as String,
        name: json['name'] as String,
        icon: json['icon'] as String? ?? 'book',
        desc: json['desc'] as String? ?? '',
      );
}

class HeritageItem {
  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String nation;
  final String region;
  final String county;
  final String era;
  final List<String> occupations;
  final String year;
  final String summary;
  final String christianHeritageNote;
  final String etiquetteOrTip;
  final List<String> tags;
  final double? mapX;
  final double? mapY;
  final double? lat;
  final double? lon;
  final String image;
  final List<StoreLink> links;

  const HeritageItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.nation,
    required this.region,
    required this.county,
    required this.era,
    required this.occupations,
    required this.year,
    required this.summary,
    required this.christianHeritageNote,
    required this.etiquetteOrTip,
    required this.tags,
    required this.mapX,
    required this.mapY,
    required this.lat,
    required this.lon,
    required this.image,
    required this.links,
  });

  factory HeritageItem.fromJson(Map<String, dynamic> json) {
    final coords = json['mapCoords'] as Map<String, dynamic>?;
    return HeritageItem(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String? ?? '',
      category: json['category'] as String,
      nation: json['nation'] as String? ?? 'All Britain',
      region: json['region'] as String? ?? '',
      county: json['county'] as String? ?? 'All Counties',
      era: json['era'] as String? ?? '',
      occupations: List<String>.from(json['occupations'] as List? ?? const []),
      year: json['year'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      christianHeritageNote: json['christianHeritageNote'] as String? ?? '',
      etiquetteOrTip: json['etiquetteOrTip'] as String? ?? '',
      tags: List<String>.from(json['tags'] as List? ?? const []),
      mapX: (coords?['x'] as num?)?.toDouble(),
      mapY: (coords?['y'] as num?)?.toDouble(),
      lat: (json['lat'] as num?)?.toDouble(),
      lon: (json['lon'] as num?)?.toDouble(),
      image: json['image'] as String? ??
          'assets/images/hero_heritage_painting.jpg',
      links: (json['links'] as List? ?? const [])
          .map((e) => StoreLink.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class StudyPath {
  final String id;
  final String title;
  final String subtitle;
  final String duration;
  final String level;
  final List<String> itemIds;

  const StudyPath({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.level,
    required this.itemIds,
  });

  factory StudyPath.fromJson(Map<String, dynamic> json) => StudyPath(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String? ?? '',
        duration: json['duration'] as String? ?? '',
        level: json['level'] as String? ?? '',
        itemIds: List<String>.from(json['itemIds'] as List? ?? const []),
      );
}

class QuizQuestion {
  final String id;
  final String category;
  final String nation;
  final String question;
  final List<String> options;
  final int answer;
  final String explanation;

  const QuizQuestion({
    required this.id,
    required this.category,
    required this.nation,
    required this.question,
    required this.options,
    required this.answer,
    required this.explanation,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
        id: json['id'] as String,
        category: json['category'] as String,
        nation: json['nation'] as String? ?? 'All Britain',
        question: json['question'] as String,
        options: List<String>.from(json['options'] as List? ?? const []),
        answer: json['answer'] as int? ?? 0,
        explanation: json['explanation'] as String? ?? '',
      );
}

class FocusPreset {
  final String id;
  final String name;
  final String desc;
  final String nation;
  final String era;
  final String occupation;
  final String category;

  const FocusPreset({
    required this.id,
    required this.name,
    required this.desc,
    required this.nation,
    required this.era,
    required this.occupation,
    required this.category,
  });

  factory FocusPreset.fromJson(Map<String, dynamic> json) => FocusPreset(
        id: json['id'] as String,
        name: json['name'] as String,
        desc: json['desc'] as String? ?? '',
        nation: json['nation'] as String? ?? 'All',
        era: json['era'] as String? ?? 'All',
        occupation: json['occupation'] as String? ?? 'All',
        category: json['category'] as String? ?? 'All',
      );
}

class HeritageCatalog {
  final List<HeritageCategory> categories;
  final List<String> eras;
  final List<String> occupations;
  final List<FocusPreset> presets;
  final List<StudyPath> studyPaths;
  final List<QuizQuestion> quizQuestions;
  final List<HeritageItem> items;

  const HeritageCatalog({
    required this.categories,
    required this.eras,
    required this.occupations,
    required this.presets,
    required this.studyPaths,
    required this.quizQuestions,
    required this.items,
  });

  List<String> get counties => items
      .map((i) => i.county)
      .where((c) => c != 'All Counties')
      .toSet()
      .toList()
    ..sort();

  HeritageCategory? categoryById(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  HeritageItem? itemById(String id) {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }

  factory HeritageCatalog.fromJson(Map<String, dynamic> json) =>
      HeritageCatalog(
        categories: (json['categories'] as List)
            .map((e) => HeritageCategory.fromJson(e as Map<String, dynamic>))
            .toList(),
        eras: List<String>.from(json['eras'] as List),
        occupations: List<String>.from(json['occupations'] as List),
        presets: (json['presets'] as List)
            .map((e) => FocusPreset.fromJson(e as Map<String, dynamic>))
            .toList(),
        studyPaths: (json['studyPaths'] as List)
            .map((e) => StudyPath.fromJson(e as Map<String, dynamic>))
            .toList(),
        quizQuestions: (json['quizQuestions'] as List)
            .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
            .toList(),
        items: (json['items'] as List)
            .map((e) => HeritageItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
