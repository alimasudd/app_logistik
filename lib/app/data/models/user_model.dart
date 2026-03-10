class UserModel {
  int? id;
  String? nik;
  String? nama;
  String? email;
  String? hp;
  int? levelId;
  int? statusAktif;
  String? jabatan;
  int? jabatanId;
  String? ktp;

  UserModel({
    this.id,
    this.nik,
    this.nama,
    this.email,
    this.hp,
    this.levelId,
    this.statusAktif,
    this.jabatan,
    this.jabatanId,
    this.ktp,
  });

  UserModel.fromJson(Map<String, dynamic> json) {
    id = _toInt(json['id']);
    nik = json['nik']?.toString();
    nama = json['nama']?.toString();
    email = json['email']?.toString();
    hp = json['hp']?.toString();
    levelId = _toInt(json['level_id']);
    statusAktif = _toInt(json['status_aktif']);
    jabatan = json['jabatan']?.toString();
    jabatanId = _toInt(json['jabatan_id']);
    ktp = json['ktp']?.toString();
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
    return null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['nik'] = nik;
    data['nama'] = nama;
    data['email'] = email;
    data['hp'] = hp;
    data['level_id'] = levelId;
    data['status_aktif'] = statusAktif;
    data['jabatan'] = jabatan;
    data['jabatan_id'] = jabatanId;
    data['ktp'] = ktp;
    return data;
  }
}
