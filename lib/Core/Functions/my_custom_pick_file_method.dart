import 'package:file_picker/file_picker.dart';

Future<FilePickerResult?> myCustomPickFiLeMethod() async {
  FilePickerResult? resuLt = await FilePicker.platform.pickFiles(
    type: FileType.any,
    allowMultiple: false,
  );
  return resuLt;
}
