import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  // THAY ĐỔI: Dùng biến static để đảm bảo instance được khởi tạo một lần
  // VÀ nếu cần, bạn có thể truyền tên bucket vào đây (nếu có lỗi cấu hình)
  final FirebaseStorage _storage = FirebaseStorage.instance;
  // FINAL CHECK: Đảm bảo rằng Firebase Storage đã được kích hoạt trong Firebase Console.

  // Hàm tải tệp ảnh lên Storage và trả về URL
  Future<String?> uploadImage(File file, String postId) async {
    try {
      // 1. Định nghĩa đường dẫn lưu trữ
      // Ví dụ: 'blog_images/postId/ten_file.jpg'
      String fileName = file.path.split('/').last;
      // Đặt postId là một thư mục cấp cao nhất để dễ theo dõi
      String filePath = 'blog_images/$postId/$fileName';
      Reference ref = _storage.ref().child(filePath);

      // 2. Thực hiện tải lên
      print("Đang tải tệp ${fileName} lên đường dẫn: $filePath");
      // === CẬP NHẬT: In ra đường dẫn đầy đủ để kiểm tra ===
      print("Đường dẫn Storage đầy đủ: ${ref.fullPath}");
      UploadTask uploadTask = ref.putFile(file);

      // Lắng nghe tiến trình để tránh bị timeout hoặc lỗi session
      await uploadTask.whenComplete(() => print("Tải lên hoàn tất."));

      // 3. Lấy URL công khai
      String downloadURL = await ref.getDownloadURL();
      print("URL ảnh tải lên: $downloadURL");
      return downloadURL;

    } on FirebaseException catch (e) {
      // In lỗi chi tiết từ Storage
      print("LỖI CẤP CAO STORAGE: Mã lỗi: ${e.code}, Chi tiết: ${e.message}");
      return null;
    } catch (e) {
      print("Lỗi không xác định khi tải ảnh: $e");
      return null;
    }
  }
}
