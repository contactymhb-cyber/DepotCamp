import "package:depotcamp/chat/data/datasources/file_picker_data_source.dart";
import "package:file_picker/file_picker.dart";
import "package:image_picker/image_picker.dart";

class FilePickerDataSourceImpl implements FilePickerDataSource {
  final ImagePicker _imagePicker;
  final FilePicker _filePicker;

  FilePickerDataSourceImpl({
    ImagePicker? imagePicker,
    FilePicker? filePicker,
  })  : _imagePicker = imagePicker ?? ImagePicker(),
        _filePicker = filePicker ?? FilePicker.platform;

  @override
  Future<List<String>> pickImages({int maxSelection = 10}) async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage(
        imageQuality: 85,
      );

      if (images.isEmpty) {
        return <String>[];
      }

      // Limit to maxSelection
      final List<XFile> limitedImages = images.take(maxSelection).toList();

      return limitedImages.map((XFile file) => file.path).toList();
    } catch (e) {
      throw Exception("Erreur lors de la sélection des images: $e");
    }
  }

  @override
  Future<String?> pickVideo() async {
    try {
      final XFile? video = await _imagePicker.pickVideo(
        source: ImageSource.gallery,
      );

      return video?.path;
    } catch (e) {
      throw Exception("Erreur lors de la sélection de la vidéo: $e");
    }
  }

  @override
  Future<String?> pickFile() async {
    try {
      final FilePickerResult? result = await _filePicker.pickFiles(
        
      );

      if (result == null || result.files.isEmpty) {
        return null;
      }

      return result.files.single.path;
    } catch (e) {
      throw Exception("Erreur lors de la sélection du fichier: $e");
    }
  }
}
