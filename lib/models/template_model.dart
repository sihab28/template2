class TemplateModel {
  final String id;
  final String name;
  final String assetPath;
  final bool isAsset;

  const TemplateModel({
    required this.id,
    required this.name,
    required this.assetPath,
    this.isAsset = true,
  });
}

class TemplateCatalog {
  TemplateCatalog._();

  static const List<TemplateModel> templates = [
    TemplateModel(
      id: 'template_1',
      name: 'Template 1',
      assetPath: 'assets/templates/perempuan.png',
      isAsset: true,
    ),
    TemplateModel(
      id: 'template_2',
      name: 'Template 2',
      assetPath: 'assets/templates/astronot.png',
      isAsset: true,
    ),
    TemplateModel(
      id: 'template_3',
      name: 'Template 3',
      assetPath: 'assets/templates/template3.png',
      isAsset: true,
    ),
  ];
}
