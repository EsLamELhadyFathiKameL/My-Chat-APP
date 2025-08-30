import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

Future<FilePickerResult?> myCustomPickImageMethod({
  bool fromCamera = false,
}) async {
  if (fromCamera) {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      final bytes = await image.readAsBytes();
      return FilePickerResult([
        PlatformFile(name: image.name, size: bytes.length, bytes: bytes),
      ]);
    }
    return null;
  } else {
    return await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
  }
}
