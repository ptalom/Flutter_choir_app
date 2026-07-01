class Chant {
  final String id;
  final String title;
  final int? year;
  final String? author;
  final String? style;
  final String? key;
  final String? tempo;
  final String? theme;
  final String? lyrics;
  final String? translation;
  final String? audioSoprano;
  final String? audioAlto;
  final String? audioTenor;
  final String? audioBass;
  final String? audioFull;

  Chant({
    required this.id,
    required this.title,
    this.year,
    this.author,
    this.style,
    this.key,
    this.tempo,
    this.theme,
    this.lyrics,
    this.translation,
    this.audioSoprano,
    this.audioAlto,
    this.audioTenor,
    this.audioBass,
    this.audioFull,
  });

  factory Chant.fromMap(Map<String, dynamic> map, String id) {
    return Chant(
      id: id,
      title: map['title'] ?? '',
      year: map['year'] is int
          ? map['year']
          : int.tryParse(map['year']?.toString() ?? ''),
      author: map['author'],
      style: map['style'],
      key: map['key'],
      tempo: map['tempo'],
      theme: map['theme'],
      lyrics: map['lyrics'],
      translation: map['translation'],
      audioSoprano: map['audio_soprano'],
      audioAlto: map['audio_alto'],
      audioTenor: map['audio_tenor'],
      audioBass: map['audio_bass'],
      audioFull: map['audio_full'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'year': year,
      'author': author,
      'style': style,
      'key': key,
      'tempo': tempo,
      'theme': theme,
      'lyrics': lyrics,
      'translation': translation,
      'audio_soprano': audioSoprano,
      'audio_alto': audioAlto,
      'audio_tenor': audioTenor,
      'audio_bass': audioBass,
      'audio_full': audioFull,
    };
  }
}