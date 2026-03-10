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
    id = json['id'];
    nik = json['nik'];
    nama = json['nama'];
    email = json['email'];
    hp = json['hp'];
    levelId = json['level_id'];
    statusAktif = json['status_aktif'];
    jabatan = json['jabatan'];
    jabatanId = json['jabatan_id'];
    ktp = json['ktp'];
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
