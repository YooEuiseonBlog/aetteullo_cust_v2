class User {
  final int? usrId;
  final String loginId;
  final String usrNm;
  final String usrDiv;
  final String email;
  final String phone;
  final String? cmnt;
  final int? roleId;

  final String idstCd;
  final String? idstNm;
  final String? idstDiv;
  final String? idstTyp;
  final String? idstEmail;
  final String? idstPhone;
  final String? idstFax;
  final String? zipCd;
  final String? addr;
  final String? addrDtl;
  final String? taxDiv;
  final String? ownerNm;
  final String? idstBizCd;
  final String? idstBizKind;
  final String? idstBizTyp;
  final String? idstCoNo;

  // 기본 창고 정보
  final int? basicWhId;
  final String? basicWhNm;
  final String? basicWhZipCd;
  final String? basicWhAddr;
  final String? basicWhAddrDtl;

  // 파트너 정보
  final String? ptnrCd;
  final String? ptnrNm;

  // 등급 정보
  final int? grdId;
  final String? grdCd;
  final String? grdNm;
  final String? grdDesc;

  User({
    this.usrId,
    required this.loginId,
    required this.usrNm,
    required this.usrDiv,
    required this.email,
    required this.phone,
    this.cmnt,
    this.roleId,
    required this.idstCd,
    this.idstNm,
    this.idstDiv,
    this.idstTyp,
    this.idstEmail,
    this.idstPhone,
    this.idstFax,
    this.zipCd,
    this.addr,
    this.addrDtl,
    this.taxDiv,
    this.ownerNm,
    this.idstBizCd,
    this.idstBizKind,
    this.idstBizTyp,
    this.idstCoNo,
    this.basicWhId,
    this.basicWhNm,
    this.basicWhZipCd,
    this.basicWhAddr,
    this.basicWhAddrDtl,
    this.ptnrCd,
    this.ptnrNm,
    this.grdId,
    this.grdCd,
    this.grdNm,
    this.grdDesc,
  });

  User.empty()
    : usrId = null,
      loginId = '',
      usrNm = '',
      usrDiv = '',
      email = '',
      phone = '',
      cmnt = null,
      roleId = null,
      idstCd = '',
      idstNm = null,
      idstDiv = null,
      idstTyp = null,
      idstEmail = null,
      idstPhone = null,
      idstFax = null,
      zipCd = null,
      addr = null,
      addrDtl = null,
      taxDiv = null,
      ownerNm = null,
      idstBizCd = null,
      idstBizKind = null,
      idstBizTyp = null,
      idstCoNo = null,
      basicWhId = null,
      basicWhNm = null,
      basicWhZipCd = null,
      basicWhAddr = null,
      basicWhAddrDtl = null,
      ptnrCd = null,
      ptnrNm = null,
      grdId = null,
      grdCd = null,
      grdNm = null,
      grdDesc = '';

  bool get isEmpty => loginId.isEmpty;

  factory User.fromJson(Map<String, dynamic> json) {
    String s(dynamic v) => v?.toString() ?? '';
    String? sn(dynamic v) => v?.toString();
    int? i(dynamic v) => (v as num?)?.toInt();

    return User(
      usrId: i(json['usrId']),
      loginId: s(json['loginId']),
      usrNm: s(json['usrNm']),
      usrDiv: s(json['usrDiv']),
      email: s(json['email']),
      phone: s(json['phone']),
      cmnt: sn(json['cmnt']),
      roleId: i(json['roleId']),
      idstCd: s(json['idstCd']),
      idstNm: sn(json['idstNm']),
      idstDiv: sn(json['idstDiv']),
      idstTyp: sn(json['idstTyp']),
      idstEmail: sn(json['idstEmail']),
      idstPhone: sn(json['idstPhone']),
      idstFax: sn(json['idstFax']),
      zipCd: sn(json['zipCd']),
      addr: sn(json['addr']),
      addrDtl: sn(json['addrDtl']),
      taxDiv: sn(json['taxDiv']),
      ownerNm: sn(json['ownerNm']),
      idstBizCd: sn(json['idstBizCd']),
      idstBizKind: sn(json['idstBizKind']),
      idstBizTyp: sn(json['idstBizTyp']),
      idstCoNo: sn(json['idstCoNo']),
      basicWhId: i(json['basicWhId']), // int? 타입으로 파싱
      basicWhNm: sn(json['basicWhNm']),
      basicWhZipCd: sn(json['basicWhZipCd']),
      basicWhAddr: sn(json['basicWhAddr']),
      basicWhAddrDtl: sn(json['basicWhAddrDtl']),
      ptnrCd: sn(json['ptnrCd']),
      ptnrNm: sn(json['ptnrNm']),
      grdId: i(json['grdId']),
      grdCd: sn(json['grdCd']),
      grdNm: sn(json['grdNm']),
      grdDesc: sn(json['grdDesc']),
    );
  }

  Map<String, dynamic> toJson() => {
    'usrId': usrId,
    'loginId': loginId,
    'usrNm': usrNm,
    'usrDiv': usrDiv,
    'email': email,
    'phone': phone,
    'cmnt': cmnt,
    'roleId': roleId,
    'idstCd': idstCd,
    'idstNm': idstNm,
    'idstDiv': idstDiv,
    'idstTyp': idstTyp,
    'idstEmail': idstEmail,
    'idstPhone': idstPhone,
    'idstFax': idstFax,
    'zipCd': zipCd,
    'addr': addr,
    'addrDtl': addrDtl,
    'taxDiv': taxDiv,
    'ownerNm': ownerNm,
    'idstBizCd': idstBizCd,
    'idstBizKind': idstBizKind,
    'idstBizTyp': idstBizTyp,
    'idstCoNo': idstCoNo,
    'basicWhId': basicWhId,
    'basicWhNm': basicWhNm,
    'basicWhZipCd': basicWhZipCd,
    'basicWhAddr': basicWhAddr,
    'basicWhAddrDtl': basicWhAddrDtl,
    'ptnrCd': ptnrCd,
    'ptnrNm': ptnrNm,
    'grdId': grdId,
    'grdCd': grdCd,
    'grdNm': grdNm,
    'grdDesc': grdDesc,
  };
}
