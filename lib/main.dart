import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:firebase_core/firebase_core.dart';
// Đảm bảo import các dịch vụ mới:
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Giữ lại cho việc mô phỏng
import 'package:firebase_database/firebase_database.dart'; // Realtime Database
import 'storage_service.dart'; // Import dịch vụ Storage
import 'realtime_blog_manager.dart'; // Import Blog Manager

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Chạy mô phỏng upload ảnh + tạo bài viết
  await simulateImageUploadAndPost();

  runApp(const MyApp());
}

final RealtimeBlogManager _blogManager = RealtimeBlogManager();
final StorageService _storageService = StorageService();

// Cập nhật hàm mô phỏng để dùng các dịch vụ mới
Future<void> simulateImageUploadAndPost() async {
  try {
    // 1. Lấy file ảnh thật từ assets
    File myImage = await getLocalImageFile();

    if (await myImage.exists()) {
      print("✅ Ảnh tạm đã được tạo: ${myImage.path}");

      // 2. Upload ảnh và lấy URL công khai
      // Sử dụng ID tạm thời (timestamp) cho đường dẫn storage
      final postId = DateTime.now().millisecondsSinceEpoch.toString();
      final imageUrl = await _storageService.uploadImage(myImage, postId);

      if (imageUrl != null) {
        // 3. Tạo bài viết trong Realtime Database với URL ảnh
        await _blogManager.addBlogPost(
          'Bài viết test tự động (Q4)',
          'Đây là nội dung được tạo tự động sau khi upload ảnh thành công.',
          featureImageURL: imageUrl,
        );
        print("✅ Upload ảnh và Tạo bài viết (Realtime DB) thành công!");
      } else {
        print("❌ Upload ảnh thất bại. Không tạo bài viết.");
      }
    } else {
      print("❌ Không tìm thấy ảnh tạm sau khi copy.");
    }
  } catch (e) {
    print("❌ Lỗi mô phỏng upload ảnh và post: $e");
  }
}

// ✅ Hàm copy ảnh từ assets sang thư mục tạm (Giữ nguyên)
Future<File> getLocalImageFile() async {
  final byteData = await rootBundle.load('assets/images/test.jpg');
  final tempDir = await getTemporaryDirectory();
  final file = File('${tempDir.path}/test.jpg');
  await file.writeAsBytes(byteData.buffer.asUint8List());
  return file;
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text('🔥 Mô phỏng upload ảnh và tạo bài viết hoàn tất. Kiểm tra Realtime Database và Storage.'),
        ),
      ),
    );
  }
}
