class User {
  final int? usrId;
  final String loginId;
  final String usrNm;
  final String phone;
  final String custPhone;
  final String email;
  final String custCd;
  final String custNm;
  final String custEmail;
  final String custFax;
  final String ownerNm;
  final String bizType;
  final String bizKind;
  final String custZipCd;
  final String custAddr;
  final String custAddrDtl;
  final int? custGrdId;
  final String custGrdCd;
  final String custGrdNm;
  final String usrDiv;
  final String usrDivNm;

  User({
    required this.usrId,
    required this.loginId,
    required this.usrNm,
    required this.phone,
    required this.custPhone,
    required this.email,
    required this.custEmail,
    required this.custFax,
    required this.custCd,
    required this.custNm,
    required this.ownerNm,
    required this.bizType,
    required this.bizKind,
    required this.custZipCd,
    required this.custAddr,
    required this.custAddrDtl,
    required this.custGrdId,
    required this.custGrdCd,
    required this.custGrdNm,
    required this.usrDiv,
    required this.usrDivNm,
  });

  User.empty()
    : usrId = null,
      loginId = '',
      usrNm = '',
      phone = '',
      custPhone = '',
      email = '',
      custEmail = '',
      custFax = '',
      custCd = '',
      custNm = '',
      ownerNm = '',
      bizType = '',
      bizKind = '',
      custZipCd = '',
      custAddr = '',
      custAddrDtl = '',
      custGrdId = null,
      custGrdCd = '',
      custGrdNm = '',
      usrDiv = '',
      usrDivNm = '';

  bool get isEmpty => loginId.isEmpty;

  factory User.fromJson(Map<String, dynamic> json) {
    String s(dynamic v) => v?.toString() ?? '';
    return User(
      usrId: json['usrId'] as int?,
      loginId: s(json['loginId']),
      usrNm: s(json['usrNm']),
      phone: s(json['phone']),
      custPhone: s(json['custPhone']),
      email: s(json['email']),
      custEmail: s(json['custEmail']),
      custFax: s(json['custFax']),
      custCd: s(json['custCd']),
      custNm: s(json['custNm']),
      ownerNm: s(json['ownerNm']),
      bizType: s(json['bizType']),
      bizKind: s(json['bizKind']),
      custZipCd: s(json['custZipCd']),
      custAddr: s(json['custAddr']),
      custAddrDtl: s(json['custAddrDtl']),
      custGrdId: json['custGrdId'] as int?,
      custGrdCd: s(json['custGrdCd']),
      custGrdNm: s(json['custGrdNm']),
      usrDiv: s(json['usrDiv']),
      usrDivNm: s(json['usrDivNm']),
    );
  }

  Map<String, dynamic> toJson() => {
    'usrId': usrId,
    'loginId': loginId,
    'usrNm': usrNm,
    'phone': phone,
    'email': email,
    'custEmail': custEmail,
    'custFax': custFax,
    'custCd': custCd,
    'custNm': custNm,
    'ownerNm': ownerNm,
    'bizType': bizType,
    'bizKind': bizKind,
    'custZipCd': custZipCd,
    'custAddr': custAddr,
    'custAddrDtl': custAddrDtl,
    'custGrdId': custGrdId,
    'custGrdNm': custGrdNm,
    'usrDiv': usrDiv,
    'usrDivNm': usrDivNm,
  };
}
