import 'package:firebase_database/firebase_database.dart';
// NOTE: Bạn cần đảm bảo đã thêm 'firebase_database' vào pubspec.yaml

class RealtimeBlogManager {
  // Tham chiếu đến Root của Realtime Database
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('blogs');

  // Hàm tạo bài viết mới (Create)
  Future<void> addBlogPost(String title, String content,
      {String? category, String? author, DateTime? date, String? featureImageURL}) async {
    // 1. Tạo một khóa duy nhất (tương tự docId của Firestore)
    final newPostRef = _dbRef.push();

    // 2. Lưu dữ liệu
    await newPostRef.set({
      'title': title,
      'content': content,
      'category': category ?? 'Chưa phân loại',
      'author': author ?? 'Ẩn danh',
      'timestamp': ServerValue.timestamp, // Dùng ServerValue.timestamp
      'date': date?.toIso8601String() ?? DateTime.now().toIso8601String(),
      'feature_image': featureImageURL,
    });
  }
}
