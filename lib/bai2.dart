import 'dart:io';
import 'dart:math';

// --- 1. ĐỊNH NGHĨA CLASS (OOP) ---

// Lớp cha trừu tượng
abstract class MonHoc {
  String maMH;
  String tenMH;
  int soTinChi;

  MonHoc(this.maMH, this.tenMH, this.soTinChi);

  // Phương thức trừu tượng tính Điểm Trung Bình
  double tinhDTB();

  // Quy đổi điểm hệ 4 (A, B, C, D, F)
  String quyDoiDiem() {
    double dtb = tinhDTB();
    if (dtb >= 8.5) return "A";
    if (dtb >= 7.0) return "B";
    if (dtb >= 5.5) return "C";
    if (dtb >= 4.0) return "D";
    return "F";
  }

  // Phương thức xuất thông tin
  void xuat() {
    stdout.write("Mã: ${maMH.padRight(6)} | Tên: ${tenMH.padRight(20)} | TC: $soTinChi | ");
  }
}

// Lớp con: Lý Thuyết
class LyThuyet extends MonHoc {
  double diemTL; // Tiểu luận
  double diemCK; // Cuối kỳ

  LyThuyet(String ma, String ten, int tc, this.diemTL, this.diemCK)
      : super(ma, ten, tc);

  @override
  double tinhDTB() {
    return (diemTL * 0.3) + (diemCK * 0.7);
  }

  @override
  void xuat() {
    super.xuat();
    print("DTB: ${tinhDTB().toStringAsFixed(1)} -> ${quyDoiDiem()} (Lý thuyết)");
  }
}

// Lớp con: Thực Hành
class ThucHanh extends MonHoc {
  double d1, d2, d3; // 3 bài kiểm tra

  ThucHanh(String ma, String ten, int tc, this.d1, this.d2, this.d3)
      : super(ma, ten, tc);

  @override
  double tinhDTB() {
    return (d1 + d2 + d3) / 3;
  }

  @override
  void xuat() {
    super.xuat();
    print("DTB: ${tinhDTB().toStringAsFixed(1)} -> ${quyDoiDiem()} (Thực hành)");
  }
}

// Lớp con: Đồ Án
class DoAn extends MonHoc {
  double diemGVHD;
  double diemGVPB;

  DoAn(String ma, String ten, int tc, this.diemGVHD, this.diemGVPB)
      : super(ma, ten, tc);

  @override
  double tinhDTB() {
    return (diemGVHD + diemGVPB) / 2;
  }

  @override
  void xuat() {
    super.xuat();
    print("DTB: ${tinhDTB().toStringAsFixed(1)} -> ${quyDoiDiem()} (Đồ án)");
  }
}

// --- 2. LỚP QUẢN LÝ ---

class QuanLyMonHoc {
  List<MonHoc> danhSach = [];

  // Đọc file monhoc.txt
  void docFile(String path) {
    try {
      File file = File(path);
      if (!file.existsSync()) {
        print("Chưa có file $path. Vui lòng tạo file trước!");
        return;
      }

      List<String> lines = file.readAsLinesSync();
      for (String line in lines) {
        if (line.trim().isEmpty) continue;
        List<String> parts = line.split(',');

        String ma = parts[0];
        String ten = parts[1];
        int tc = int.parse(parts[2]);

        if (ma.startsWith("LT")) {
          danhSach.add(LyThuyet(ma, ten, tc, double.parse(parts[3]), double.parse(parts[4])));
        } else if (ma.startsWith("TH")) {
          danhSach.add(ThucHanh(ma, ten, tc, double.parse(parts[3]), double.parse(parts[4]), double.parse(parts[5])));
        } else if (ma.startsWith("DA")) {
          danhSach.add(DoAn(ma, ten, tc, double.parse(parts[3]), double.parse(parts[4])));
        }
      }
    } catch (e) {
      print("Lỗi đọc file: $e");
    }
  }

  void xuatDanhSach() {
    print("\n--- DANH SÁCH MÔN HỌC ---");
    if (danhSach.isEmpty) print("Danh sách rỗng.");
    for (var mh in danhSach) mh.xuat();
  }

  // Kiểm tra sắp xếp theo Tên
  void kiemTraSapXepTen() {
    bool isSorted = true;
    for (int i = 0; i < danhSach.length - 1; i++) {
      if (danhSach[i].tenMH.compareTo(danhSach[i + 1].tenMH) > 0) {
        isSorted = false;
        break;
      }
    }
    print("\nKiểm tra: Danh sách ${isSorted ? "ĐÃ" : "CHƯA"} được sắp xếp theo tên.");
  }

  // Sắp xếp tăng dần theo Tín chỉ
  void sapXepTheoTinChi() {
    danhSach.sort((a, b) => a.soTinChi.compareTo(b.soTinChi));
    print("\n=> Đã sắp xếp danh sách tăng dần theo số tín chỉ.");
  }

  // Tìm môn có tín chỉ cao nhất
  void timMaxTinChi() {
    if (danhSach.isEmpty) return;
    int maxTC = danhSach.map((e) => e.soTinChi).reduce(max);
    print("\n--- MÔN CÓ TÍN CHỈ CAO NHẤT ($maxTC) ---");
    for (var mh in danhSach.where((e) => e.soTinChi == maxTC)) {
      mh.xuat();
    }
  }

  // Tìm kiếm theo tên, nếu không có thì thêm mới
  void timKiemHoacThem(String tenCanTim) {
    print("\n--- TÌM KIẾM: '$tenCanTim' ---");
    // Tìm tương đối (không phân biệt hoa thường)
    var ketQua = danhSach.where((mh) => mh.tenMH.toLowerCase() == tenCanTim.toLowerCase()).toList();

    if (ketQua.isNotEmpty) {
      print("Tìm thấy ${ketQua.length} môn học:");
      for (var mh in ketQua) mh.xuat();
    } else {
      print("Không tìm thấy môn nào tên '$tenCanTim'. Đang thêm mới vào danh sách...");
      // Thêm mặc định môn Lý thuyết 2 tín chỉ để demo
      danhSach.add(LyThuyet("NEW01", tenCanTim, 2, 5.0, 5.0));
      print("Đã thêm môn '$tenCanTim' thành công!");
    }
  }

  // Tính tín chỉ trung bình
  void tinhTinChiTrungBinh() {
    if (danhSach.isEmpty) return;
    double tongTC = danhSach.fold(0, (sum, mh) => sum + mh.soTinChi);
    print("\n=> Số tín chỉ trung bình của các môn: ${(tongTC / danhSach.length).toStringAsFixed(2)}");
  }
}

// --- 3. CHƯƠNG TRÌNH CHÍNH (MAIN) ---

void main() {
  QuanLyMonHoc ql = QuanLyMonHoc();

  // 1. Đọc file
  ql.docFile('monhoc.txt');
  ql.xuatDanhSach();

  // 2. Kiểm tra sắp xếp tên
  ql.kiemTraSapXepTen();

  // 3. Sắp xếp theo tín chỉ
  ql.sapXepTheoTinChi();
  ql.xuatDanhSach();

  // 4. Môn nhiều tín chỉ nhất
  ql.timMaxTinChi();

  // 5. Tính tín chỉ trung bình
  ql.tinhTinChiTrungBinh();

  // 6. Tìm kiếm (Demo tìm môn không có để tự động thêm)
  print("\nNhập tên môn cần tìm (ví dụ: 'Toan Roi Rac'): ");
  String? input = stdin.readLineSync();
  if (input != null && input.isNotEmpty) {
    ql.timKiemHoacThem(input);
    ql.xuatDanhSach(); // Xuất lại để kiểm chứng
  }
}