import 'dart:io';
import 'package:path/path.dart' as path;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import '../models/template_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TemplateStorageService {
  TemplateStorageService._();

  static const String _storageKey = 'custom_templates';
  static Future<File?> pickImage() async {
    final ImagePicker picker = ImagePicker();

    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 100,
    );

    if (image == null) {
      return null;
    }

    return File(image.path);
  }

  static Future<TemplateModel?> pickAndSaveTemplate() async {
    final File? pickedImage = await pickImage();

    if (pickedImage == null) {
      return null;
    }

    final File savedImage = await saveImage(pickedImage);

    await saveTemplate(savedImage.path);

    return TemplateModel(
      id: "custom_${DateTime.now().millisecondsSinceEpoch}",
      name: "Template Saya",
      assetPath: savedImage.path,
      isAsset: false,
    );
  }

  static Future<File> saveImage(File imageFile) async {
    final Directory appDir = await getApplicationDocumentsDirectory();

    final Directory templateDir = Directory(
      path.join(appDir.path, 'templates'),
    );

    if (!await templateDir.exists()) {
      await templateDir.create(recursive: true);
    }

    final String fileName =
        "${DateTime.now().millisecondsSinceEpoch}${path.extension(imageFile.path)}";

    final File newFile = File(path.join(templateDir.path, fileName));

    return imageFile.copy(newFile.path);
  }

  static Future<void> saveTemplate(String imagePath) async {
    final prefs = await SharedPreferences.getInstance();

    final List<String> templates = prefs.getStringList(_storageKey) ?? [];

    templates.add(imagePath);

    await prefs.setStringList(_storageKey, templates);
  }

  static Future<List<String>> getTemplates() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getStringList(_storageKey) ?? [];
  }

  static Future<String> getTemplateName(String imagePath) async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString("template_name_$imagePath") ?? "Template Saya";
  }

  static Future<void> renameTemplate(String imagePath, String newName) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString("template_name_$imagePath", newName);
  }

  static Future<List<TemplateModel>> loadCustomTemplates() async {
    final List<String> paths = await getTemplates();

    List<TemplateModel> templates = [];

    for (final path in paths) {
      final name = await getTemplateName(path);

      templates.add(
        TemplateModel(
          id: "custom_${path.hashCode}",
          name: name,
          assetPath: path,
          isAsset: false,
        ),
      );
    }

    return templates;
  }

  static Future<void> deleteTemplate(TemplateModel template) async {
    final prefs = await SharedPreferences.getInstance();

    final List<String> templates = prefs.getStringList(_storageKey) ?? [];

    templates.remove(template.assetPath);

    await prefs.setStringList(_storageKey, templates);

    final file = File(template.assetPath);

    if (await file.exists()) {
      await file.delete();
    }
  }
}
