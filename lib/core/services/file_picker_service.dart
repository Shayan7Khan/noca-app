import 'dart:io';
import 'package:path/path.dart' as path;
// import 'package:heic_to_jpg/heic_to_jpg.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';

class FilePickerService {
  File? selectedImage;
  final _imagePicker = ImagePicker();
  final Logger log = Logger();

  Future<File?> pickImage() async {
    return await pickImageWithCompression();
  }

  Future<File?> pickImageWithCompression() async {
    File? selectedImage;
    final image50 = await _imagePicker.pickImage(
        source: ImageSource.gallery, imageQuality: 70);
    // final image100 = await _imagePicker.pickImage(
    //     source: ImageSource.gallery, imageQuality: 100);
    // final newPath = '${image50!.path}/test.jpg'
    // Get the directory part of the path
    String directory = path.dirname(image50!.path);
    log.w(path.basenameWithoutExtension("image50.path ===> ${image50.path}"));
    String basenameWithoutExtension =
        path.basenameWithoutExtension(image50.path);

    String newPath = '$directory/${basenameWithoutExtension}_test.jpg';
    log.d(image50.path);
    File? compressFile = await _compressImageFile(File(image50.path), newPath);

    // selectedImage = File(image50.path);
    selectedImage = compressFile;
    return selectedImage;
  }

  // pickImageWithoutCompression() async {
  //   File? selectedImage;
  //   final _filePicker = FilePicker.platform;
  //   FilePickerResult? result = await _filePicker.pickFiles(
  //     type: FileType.image,
  //     allowMultiple: false,
  //   );
  //   if (result != null) {
  //     selectedImage = File(result.paths.first!);
  //     final extension = p.extension(selectedImage.path);
  //     log.d('@FilePickerService.pickImage ==> Extension: $extension');
  //     if (extension == '.heic') {
  //       String? jpegPath = await HeicToJpg.convert(selectedImage.path);
  //       if (jpegPath != null) selectedImage = File(jpegPath);
  //     }
  // final newPath = '$dir/test.jpg';
  // final compressedImage = await _compressImageFile(selectedImage, newPath);
  // if (compressedImage != null) {
  //   selectedImage = compressedImage;
  // }
  //   }
  //   return selectedImage;
  // }

  Future<File?> _compressImageFile(File file, String targetPath) async {
    log.d('File compressed successfully');
    log.d(
        '@compressImageFile => Size before compression: ${await file.length()}');
    var result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 70,
      minWidth: 256,
      minHeight: 128,
    );
    if (result != null) {
      log.d('File compressed successfully');
    } else {
      log.d('Compressed file path is null');
    }
    log.d(
        '@compressImageFile => Size after compression: ${await result?.length()}');
    return File(result!.path);
  }

  Future<File?> pickImageFromCamera() async {
    final image = await _imagePicker.pickImage(
        source: ImageSource.camera, imageQuality: 70);
    log.d(image?.path);
    // Get the directory part of the path
    String directory = path.dirname(image!.path);

    String newPath = '$directory/test.jpg';
    // const newPath = '/data/user/0/com.meetnoca.app/cache/test.jpg';
    File? compressFile = await _compressImageFile(File(image.path), newPath);
    return compressFile;
  }
}
