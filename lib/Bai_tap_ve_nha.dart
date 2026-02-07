import 'dart:io';

// ==========================================
// 1. LỚP TRỪU TƯỢNG: HÓA ĐƠN
// ==========================================
abstract class HoaDon {
  String _maKH = "";
  String _tenKH = "";
  int _soLuong = 0;
  double _donGia = 0;

  // --- Constructor 1: Mặc định (Rỗng) ---
  HoaDon();

  // --- Constructor 2: Đầy đủ tham số ---
  HoaDon.dayDu(String ma, String ten, int sl, double gia) {
    maKH = ma; // Sử dụng setter để validate
    tenKH = ten;
    soLuong = sl;
    donGia = gia;
  }

  // --- Getter & Setter (Có validate) ---
  String get maKH => _maKH;
  set maKH(String value) {
    // Regex: Bắt đầu bằng KH, theo sau là 4 ký số
    RegExp regex = RegExp(r'^KH\d{4}$');
    if (!regex.hasMatch(value)) {
      throw Exception("Lỗi: Mã KH phải có định dạng KHxxxx (VD: KH0002)");
    }
    _maKH = value;
  }

  String get tenKH => _tenKH;
  set tenKH(String value) {
    if (value.trim().isEmpty) throw Exception("Lỗi: Tên KH không được để trống");
    _tenKH = value;
  }

  int get soLuong => _soLuong;
  set soLuong(int value) {
    if (value <= 0) throw Exception("Lỗi: Số lượng phải > 0");
    _soLuong = value;
  }

  double get donGia => _donGia;
  set donGia(double value) {
    if (value <= 0) throw Exception("Lỗi: Giá bán phải > 0");
    _donGia = value;
  }

  // --- Các phương thức tính toán ---

  // Phương thức trừu tượng (Lớp con BẮT BUỘC override)
  double tinhChietKhau();
  double tinhTroGia();

  double tinhThueVAT() {
    return (_soLuong * _donGia) * 0.1;
  }

  double tinhThanhTien() {
    return (_soLuong * _donGia) - tinhChietKhau() + tinhThueVAT() - tinhTroGia();
  }

  // --- Nhập xuất ---
  void nhapThongTin() {
    // Nhập Mã KH (Vòng lặp cho đến khi đúng định dạng)
    while (true) {
      try {
        stdout.write("Nhập mã KH (KHxxxx): ");
        maKH = stdin.readLineSync() ?? "";
        break; // Nếu gán thành công (không throw exception) thì thoát vòng lặp
      } catch (e) {
        print(e.toString().replaceAll("Exception: ", ""));
      }
    }

    // Nhập Tên KH
    while (true) {
      try {
        stdout.write("Nhập tên KH: ");
        tenKH = stdin.readLineSync() ?? "";
        break;
      } catch (e) {
        print(e.toString().replaceAll("Exception: ", ""));
      }
    }

    // Nhập Số lượng
    while (true) {
      try {
        stdout.write("Nhập số lượng: ");
        soLuong = int.parse(stdin.readLineSync()!);
        break;
      } catch (e) {
        print("Lỗi: Số lượng không hợp lệ hoặc <= 0");
      }
    }

    // Nhập Đơn giá
    while (true) {
      try {
        stdout.write("Nhập đơn giá: ");
        donGia = double.parse(stdin.readLineSync()!);
        break;
      } catch (e) {
        print("Lỗi: Đơn giá không hợp lệ hoặc <= 0");
      }
    }
  }

  void xuatThongTin() {
    print("-" * 50);
    print("Mã: $_maKH | Tên: $_tenKH");
    print("SL: $_soLuong | Giá: ${_formatMoney(_donGia)}");
    print("VAT: ${_formatMoney(tinhThueVAT())}");
    print("Chiết khấu: ${_formatMoney(tinhChietKhau())}");
    // Chỉ in trợ giá nếu có
    if (tinhTroGia() > 0) {
      print("Trợ giá: ${_formatMoney(tinhTroGia())}");
    }
  }

  String _formatMoney(double amount) {
    return amount.toStringAsFixed(0); // Làm tròn số nguyên cho đẹp
  }
}

// ==========================================
// 2. CÁC LỚP CON (Kế thừa)
// ==========================================

// --- KHÁCH HÀNG CÁ NHÂN ---
class KhachHangCaNhan extends HoaDon {
  double khoangCach = 0;

  KhachHangCaNhan() : super();
  KhachHangCaNhan.dayDu(String ma, String ten, int sl, double gia, this.khoangCach)
      : super.dayDu(ma, ten, sl, gia);

  @override
  double tinhChietKhau() {
    double ck = 0;
    // 1. Nếu SL < 3 thì ck = 0, ngược lại 5% đơn giá trên từng SP
    if (soLuong >= 3) {
      ck += (donGia * 0.05) * soLuong;
    }
    // 2. Nếu khoảng cách < 10km, thêm 50k trên mỗi SP
    if (khoangCach < 10) {
      ck += 50000 * soLuong;
    }
    return ck;
  }

  @override
  double tinhTroGia() {
    // 2% giá bán mỗi sp
    double troGia = (donGia * 0.02) * soLuong;
    // Nếu SL > 2, thêm 100k (tổng cộng)
    if (soLuong > 2) {
      troGia += 100000;
    }
    return troGia;
  }

  @override
  void nhapThongTin() {
    super.nhapThongTin();
    stdout.write("Nhập khoảng cách giao hàng (km): ");
    khoangCach = double.parse(stdin.readLineSync() ?? "0");
  }

  @override
  void xuatThongTin() {
    super.xuatThongTin();
    print("Loại: Cá nhân | Khoảng cách: $khoangCach km");
    print("=> THÀNH TIỀN: ${_formatMoney(tinhThanhTien())}");
  }
}

// --- ĐẠI LÝ CẤP 1 ---
class DaiLyCap1 extends HoaDon {
  int thoiGianHopTac = 0; // Năm

  DaiLyCap1() : super();
  DaiLyCap1.dayDu(String ma, String ten, int sl, double gia, this.thoiGianHopTac)
      : super.dayDu(ma, ten, sl, gia);

  @override
  double tinhChietKhau() {
    double phanTram = 0.30; // Mặc định 30%
    if (thoiGianHopTac > 5) {
      // Mỗi năm thêm 1%
      phanTram += (thoiGianHopTac - 5) * 0.01;
    }
    // Tối đa 35%
    if (phanTram > 0.35) phanTram = 0.35;

    return (donGia * soLuong) * phanTram;
  }

  @override
  double tinhTroGia() {
    return 0; // Đề bài không nhắc tới trợ giá cho Đại lý
  }

  @override
  void nhapThongTin() {
    super.nhapThongTin();
    stdout.write("Nhập thời gian hợp tác (năm): ");
    thoiGianHopTac = int.parse(stdin.readLineSync() ?? "0");
  }

  @override
  void xuatThongTin() {
    super.xuatThongTin();
    print("Loại: Đại lý C1 | Thời gian hợp tác: $thoiGianHopTac năm");
    print("=> THÀNH TIỀN: ${_formatMoney(tinhThanhTien())}");
  }
}

// --- KHÁCH HÀNG CÔNG TY ---
class KhachHangCongTy extends HoaDon {
  int soLuongNV = 0;

  KhachHangCongTy() : super();
  KhachHangCongTy.dayDu(String ma, String ten, int sl, double gia, this.soLuongNV)
      : super.dayDu(ma, ten, sl, gia);

  @override
  double tinhChietKhau() {
    double phanTram = 0;
    if (soLuongNV > 5000) {
      phanTram = 0.07;
    } else if (soLuongNV > 1000) {
      phanTram = 0.05;
    }
    return (donGia * soLuong) * phanTram;
  }

  @override
  double tinhTroGia() {
    // Giảm giá 120.000 trên mỗi sản phẩm
    return 120000.0 * soLuong;
  }

  @override
  void nhapThongTin() {
    super.nhapThongTin();
    stdout.write("Nhập số lượng nhân viên công ty: ");
    soLuongNV = int.parse(stdin.readLineSync() ?? "0");
  }

  @override
  void xuatThongTin() {
    super.xuatThongTin();
    print("Loại: Công ty | Nhân viên: $soLuongNV người");
    print("=> THÀNH TIỀN: ${_formatMoney(tinhThanhTien())}");
  }
}

// ==========================================
// 3. LỚP QUẢN LÝ HÓA ĐƠN
// ==========================================
class QuanLyHoaDon {
  List<HoaDon> dsHoaDon = [];

  // 1. Nhập danh sách
  void nhapDanhSach() {
    stdout.write("Nhập số lượng hóa đơn cần thêm: ");
    int n = int.tryParse(stdin.readLineSync() ?? "0") ?? 0;

    for (int i = 0; i < n; i++) {
      print("\n--- Nhập hóa đơn thứ ${i + 1} ---");
      print("1. KH Cá Nhân | 2. Đại Lý C1 | 3. KH Công Ty");
      stdout.write("Chọn loại khách hàng: ");
      String choice = stdin.readLineSync() ?? "";

      HoaDon? hd;
      if (choice == '1') {
        hd = KhachHangCaNhan();
      } else if (choice == '2') {
        hd = DaiLyCap1();
      } else if (choice == '3') {
        hd = KhachHangCongTy();
      } else {
        print("Lựa chọn không hợp lệ. Mặc định là KH Cá Nhân.");
        hd = KhachHangCaNhan();
      }

      hd.nhapThongTin();
      dsHoaDon.add(hd);
    }
  }

  // 2. Xuất danh sách
  void xuatDanhSach() {
    print("\n" + "="*20 + " DANH SÁCH HÓA ĐƠN " + "="*20);
    if (dsHoaDon.isEmpty) print("Danh sách rỗng.");
    for (var hd in dsHoaDon) {
      hd.xuatThongTin();
    }
  }

  // 3. Tính tổng thành tiền
  double tongThanhTien() {
    return dsHoaDon.fold(0, (sum, hd) => sum + hd.tinhThanhTien());
  }

  // 4. Tính tổng tiền trợ giá
  double tongTienTroGia() {
    return dsHoaDon.fold(0, (sum, hd) => sum + hd.tinhTroGia());
  }

  // 5. Khách hàng mua nhiều nhất
  void timKHMuaNhieuNhat() {
    if (dsHoaDon.isEmpty) return;
    dsHoaDon.sort((a, b) => b.soLuong.compareTo(a.soLuong)); // Sắp xếp giảm dần
    int maxSL = dsHoaDon.first.soLuong;

    print("\n--- KHÁCH HÀNG MUA NHIỀU NHẤT (SL: $maxSL) ---");
    for (var hd in dsHoaDon) {
      if (hd.soLuong == maxSL) {
        print("${hd.tenKH} (${hd.maKH})");
      } else {
        break; // Vì đã sắp xếp nên gặp người nhỏ hơn là dừng
      }
    }
  }

  // 6. Tổng chiết khấu của KH Công Ty
  double tongChietKhauKHCongTy() {
    double tong = 0;
    for (var hd in dsHoaDon) {
      if (hd is KhachHangCongTy) {
        tong += hd.tinhChietKhau();
      }
    }
    return tong;
  }

  // 7. Sắp xếp: Tăng dần SL, nếu bằng thì Giảm dần Thành tiền
  void sapXep() {
    dsHoaDon.sort((a, b) {
      int cmpSL = a.soLuong.compareTo(b.soLuong);
      if (cmpSL != 0) return cmpSL; // Tăng dần số lượng
      return b.tinhThanhTien().compareTo(a.tinhThanhTien()); // Giảm dần tiền
    });
    print("\nĐã sắp xếp danh sách!");
    xuatDanhSach();
  }

  // 8. Xuất hóa đơn theo Mã KH
  void timKiemTheoMa(String maTim) {
    print("\n--- TÌM KIẾM MÃ: $maTim ---");
    var ketQua = dsHoaDon.where((hd) => hd.maKH.toLowerCase() == maTim.toLowerCase()).toList();

    if (ketQua.isEmpty) {
      print("Khách hàng lạ");
    } else {
      for (var hd in ketQua) hd.xuatThongTin();
    }
  }
}

// ==========================================
// 4. HÀM MAIN
// ==========================================
void main() {
  QuanLyHoaDon ql = QuanLyHoaDon();

  // -- Tạo dữ liệu mẫu để test nhanh (không cần nhập tay) --
  try {
    ql.dsHoaDon.add(KhachHangCaNhan.dayDu("KH0001", "Nguyen Van A", 5, 10000000, 5)); // Gần, SL nhiều
    ql.dsHoaDon.add(DaiLyCap1.dayDu("KH0002", "Dai Ly ABC", 10, 8000000, 10)); // Hợp tác 10 năm
    ql.dsHoaDon.add(KhachHangCongTy.dayDu("KH0003", "FPT Software", 50, 9000000, 6000)); // > 5000 NV
    ql.dsHoaDon.add(KhachHangCaNhan.dayDu("KH0004", "Le Thi B", 1, 12000000, 15)); // Xa, SL ít
  } catch (e) {
    print("Lỗi dữ liệu mẫu: $e");
  }

  bool running = true;
  while (running) {
    print("\n--- MENU QUẢN LÝ BÁN MÁY LẠNH ---");
    print("1. Nhập thêm hóa đơn");
    print("2. Xuất danh sách hóa đơn");
    print("3. Tính tổng thành tiền & Tổng trợ giá");
    print("4. Tìm khách mua nhiều nhất");
    print("5. Tổng chiết khấu KH Công Ty");
    print("6. Sắp xếp danh sách");
    print("7. Tìm kiếm theo Mã KH");
    print("0. Thoát");
    stdout.write("Chọn chức năng: ");
    String? chon = stdin.readLineSync();

    switch (chon) {
      case '1':
        ql.nhapDanhSach();
        break;
      case '2':
        ql.xuatDanhSach();
        break;
      case '3':
        print("Tổng thành tiền: ${ql.tongThanhTien()}");
        print("Tổng tiền trợ giá: ${ql.tongTienTroGia()}");
        break;
      case '4':
        ql.timKHMuaNhieuNhat();
        break;
      case '5':
        print("Tổng chiết khấu KH Công Ty: ${ql.tongChietKhauKHCongTy()}");
        break;
      case '6':
        ql.sapXep();
        break;
      case '7':
        stdout.write("Nhập mã KH cần tìm: ");
        String ma = stdin.readLineSync() ?? "";
        ql.timKiemTheoMa(ma);
        break;
      case '0':
        running = false;
        break;
      default:
        print("Chọn sai, vui lòng chọn lại!");
    }
  }
}