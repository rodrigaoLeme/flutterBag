class DeclarationTemplateEntity {
  final String id;
  final String name;

  const DeclarationTemplateEntity({
    required this.id,
    required this.name,
  });

  factory DeclarationTemplateEntity.fromJson(Map<String, dynamic> json) {
    final source = _withNestedTemplate(json);

    final id = _text(source['id']) ??
        _text(source['declarationTemplateId']) ??
        _text(source['templateId']);
    final name = _text(source['name']) ??
        _text(source['title']) ??
        _text(source['declarationName']) ??
        _text(source['templateName']) ??
        _text(source['label']) ??
        _text(source['fileName']) ??
        _text(source['filename']) ??
        _text(source['fileTitle']) ??
        _text(source['description']);

    return DeclarationTemplateEntity(
      id: id ?? '',
      name: name ?? '',
    );
  }

  static Map<String, dynamic> _withNestedTemplate(Map<String, dynamic> json) {
    final nested = json['declarationTemplate'] ?? json['template'];
    if (nested is! Map) return json;
    final merged = Map<String, dynamic>.from(nested);
    json.forEach((key, value) {
      if (key == 'declarationTemplate' || key == 'template' || value == null) {
        return;
      }
      merged[key] = value;
    });
    return merged;
  }

  static String? _text(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty || text == 'null') return null;
    return text;
  }
}
