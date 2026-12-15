/// Kid-facing emoji previews for each V1 unit (home + play).
abstract final class ThemePreview {
  static const Map<String, List<String>> emojis = {
    'u_body': ['👀', '👃', '👄', '👂', '✋', '🦶'],
    'u_a1': ['🅰️', '🅱️', '©️', '🔤', '✨', '🐥'],
    'u_colors': ['🔴', '🔵', '🟡', '🟢', '🟣', '⚫️'],
    'u_farm': ['🐱', '🐶', '🐮', '🦆', '🐷', '🐑'],
    'u_fruits': ['🍌', '🍇', '🍓', '🍉', '🍐', '🍑'],
  };

  static const Map<String, String> blurb = {
    'u_body': '9 words',
    'u_a1': 'A–H',
    'u_colors': '9 colors',
    'u_farm': '8 animals',
    'u_fruits': '8 fruits',
  };
}
