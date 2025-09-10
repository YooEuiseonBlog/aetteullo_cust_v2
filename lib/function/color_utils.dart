import 'package:flutter/material.dart';

Color getPoStatusColor(String stat) {
  switch (stat) {
    // 10: 주문접수 (파란색)
    case '10':
      return Colors.blue;

    // 거래중 (빈 코드 '', 10 < x < 90 범위) - 진행 중 (오렌지)
    case '20':
    case '30':
    case '40':
    case '50':
    case '60':
    case '70':
      return Colors.orange;

    // 80: 거래완료 (녹색)
    case '80':
      return Colors.green;

    // 90: 주문취소 (빨간색)
    case '90':
      return Colors.red;

    // 99: 주문거절 (어두운 빨간색)
    case '99':
      return Colors.red.shade700;

    // 그 외 (기본값)
    default:
      return Colors.grey;
  }
}

Color getDeliStatColor(String stat) {
  switch (stat) {
    // 코드 0,1: 배송 접수 단계 (블루)
    case '0':
    case '1':
      return Colors.blue.shade500;
    // 코드 2: 배송 중 단계 (앰버/오렌지)
    case '2':
      return Colors.amber.shade600;
    // 코드 3: 배송 완료 단계 (그린)
    case '3':
      return Colors.green.shade600;
    // 그 외: 회색으로 표시
    default:
      return Colors.grey;
  }
}
