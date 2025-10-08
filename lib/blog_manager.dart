import 'package:cloud_firestore/cloud_firestore.dart';

class BlogManager {
  // Hàm tạo bài viết mới (Create) - ĐÃ CẬP NHẬT
  Future<void> addBlogPost(String title, String content,
      {String? category, String? author, DateTime? date, String? featureImageURL}) async {
    await FirebaseFirestore.instance.collection('blogs').add({ // <== LƯU VÀO COLLECTION 'blogs'
      'title': title,
      'content': content,
      'category': category ?? 'Chưa phân loại',
      'author': author ?? 'Ẩn danh',
      'timestamp': FieldValue.serverTimestamp(),
      'date': date ?? DateTime.now(),
      'feature_image': featureImageURL, // <=== TRƯỜNG ẢNH
    });
  }

  // Các hàm Read, Update, Delete khác...
  Stream<QuerySnapshot> getBlogPosts() {
    return FirebaseFirestore.instance.collection('blogs').orderBy('timestamp', descending: true).snapshots();
  }
}

// Hàm sinh 50 bản ghi mẫu (giữ lại)
Future<void> generate50SamplePosts() async {
  final BlogManager manager = BlogManager();
  print('Bắt đầu sinh và import 50 bản ghi mẫu...');

  for (int i = 1; i <= 50; i++) {
    final String title = 'Bài viết mẫu thứ $i: Tích hợp Firestore với Flutter';
    final String content = 'Đây là nội dung được sinh tự động để kiểm tra CSDL Cloud Firestore.';
    await manager.addBlogPost(
      title,
      content,
      category: 'Bài tập',
      author: 'Sinh viên A',
      date: DateTime.now().subtract(Duration(hours: i * 3)),
    );
  }
  print('✅ Hoàn tất sinh và import 50 bản ghi mẫu!');
}
