import 'dart:io';

// --- PHẦN 1: ĐỊNH NGHĨA CÁC CLASS (OOP) ---

// 1. Lớp cha trừu tượng
abstract class PhongThue {
  String maPhong;
  int soNguoi;
  int soDien;
  int soNuoc;

  PhongThue(this.maPhong, this.soNguoi, this.soDien, this.soNuoc);

  // Phương thức trừu tượng (Lớp con bắt buộc phải viết lại)
  double tinhTien();

  // Phương thức xuất thông tin cơ bản
  void xuatThongTin() {
    // Sử dụng padRight để căn lề cho đẹp
    stdout.write("Mã: ${maPhong.padRight(5)} | Người: ${soNguoi.toString().padRight(2)} | Điện: ${soDien.toString().padRight(3)} | Nước: ${soNuoc.toString().padRight(3)} | ");
  }
}

// 2. Lớp con: Phòng Loại A
class PhongLoaiA extends PhongThue {
  int soNguoiThan;

  PhongLoaiA(String ma, int ng, int dien, int nuoc, this.soNguoiThan)
      : super(ma, ng, dien, nuoc);

  @override
  double tinhTien() {
    return 1400 + (2 * soDien) + (8 * soNuoc) + (50 * soNguoiThan) + 0.0;
  }

  @override
  void xuatThongTin() {
    super.xuatThongTin();
    print("Thân nhân: $soNguoiThan | => TIỀN: ${tinhTien()}");
  }
}

// 3. Lớp con: Phòng Loại B
class PhongLoaiB extends PhongThue {
  int giatUi;
  int soMay;

  PhongLoaiB(String ma, int ng, int dien, int nuoc, this.giatUi, this.soMay)
      : super(ma, ng, dien, nuoc);

  @override
  double tinhTien() {
    return 2000 + (2 * soDien) + (8 * soNuoc) + (5 * giatUi) + (100 * soMay) + 0.0;
  }

  @override
  void xuatThongTin() {
    super.xuatThongTin();
    print("Giặt: ${giatUi}kg, Máy: $soMay | => TIỀN: ${tinhTien()}");
  }
}

// --- PHẦN 2: HÀM MAIN VÀ XỬ LÝ ---

void main() async {
  List<PhongThue> danhSach = [];
  String filePath = 'phongthue.txt';

  // [Bước phụ] Tạo file mẫu tự động nếu chưa có (để bạn chạy code không bị lỗi)
  taoFileMauNeuChuaCo(filePath);

  // 1. Đọc file
  try {
    File file = File(filePath);
    List<String> lines = file.readAsLinesSync();

    for (String line in lines) {
      if (line.trim().isEmpty) continue;

      // Tách chuỗi: A001#4#30#10#2
      List<String> parts = line.split('#');

      String ma = parts[0];
      int nguoi = int.parse(parts[1]);
      int dien = int.parse(parts[2]);
      int nuoc = int.parse(parts[3]);

      if (ma.startsWith('A')) {
        int nguoiThan = int.parse(parts[4]);
        danhSach.add(PhongLoaiA(ma, nguoi, dien, nuoc, nguoiThan));
      } else if (ma.startsWith('B')) {
        int giatUi = int.parse(parts[4]);
        int soMay = int.parse(parts[5]);
        danhSach.add(PhongLoaiB(ma, nguoi, dien, nuoc, giatUi, soMay));
      }
    }
  } catch (e) {
    print("Lỗi đọc file: $e");
    return;
  }

  // 2. Xuất danh sách
  print("\n--- DANH SÁCH PHÒNG ---");
  for (var p in danhSach) p.xuatThongTin();

  // 3. In phòng có số người > 2
  print("\n--- PHÒNG CÓ > 2 NGƯỜI ---");
  for (var p in danhSach.where((p) => p.soNguoi > 2)) {
    p.xuatThongTin();
  }

  // 4. Tính tổng tiền
  double tongTien = danhSach.fold(0, (sum, p) => sum + p.tinhTien());
  print("\n--- TỔNG TIỀN THU ĐƯỢC ---");
  print("Tổng cộng: $tongTien");

  // 5. Sắp xếp giảm dần theo số điện
  print("\n--- SẮP XẾP GIẢM DẦN THEO ĐIỆN ---");
  danhSach.sort((a, b) => b.soDien.compareTo(a.soDien));
  for (var p in danhSach) {
    print("Phòng ${p.maPhong}: ${p.soDien} số điện");
  }

  // 6. In danh sách phòng loại A
  print("\n--- DANH SÁCH PHÒNG LOẠI A ---");
  for (var p in danhSach) {
    if (p is PhongLoaiA) { // Kiểm tra kiểu dữ liệu
      p.xuatThongTin();
    }
  }
}

// Hàm hỗ trợ tạo file mẫu
void taoFileMauNeuChuaCo(String path) {
  File f = File(path);
  if (!f.existsSync()) {
    print("Đang tạo file dữ liệu mẫu $path ...");
    f.writeAsStringSync(
        "A001#4#30#10#2\n"
            "A002#6#45#20#4\n"
            "B001#4#50#20#32#4\n"
            "B002#2#30#40#20#2"
    );
  }
}