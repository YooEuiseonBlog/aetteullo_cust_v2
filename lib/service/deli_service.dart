import 'package:aetteullo_cust/service/dio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DeliService {
  /// 배송 목록 조회
  /// [deliDt]가 주어지면 'yyyy-MM-dd' 포맷으로 query parameter 에 전달,
  /// 없으면 전체(서버에서는 7일 전부터 필터링)
  Future<List<Map<String, dynamic>>> selectDeliList({
    String? deliDiv,
    DateTime? deliDt,
  }) async {
    // queryParameters 맵 준비
    final queryParameters = <String, String>{};

    if (deliDiv != null && deliDiv.isNotEmpty) {
      queryParameters['deliDiv'] = deliDiv;
    }

    if (deliDt != null) {
      // ISO 포맷에서 날짜 부분만 잘라내기
      final formattedDt = DateFormat('yyyyMMdd').format(deliDt);
      queryParameters['deliDt'] = formattedDt;
    }

    try {
      final resp = await DioCookieClient.http.get<List<dynamic>>(
        '/c/deli',
        queryParameters: queryParameters,
      );
      return (resp.data ?? []).cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      debugPrint(
        'selectDeliList error: ${e.response?.statusCode} ${e.message}',
      );
      rethrow;
    }
  }

  // 배송 확정 제출
  /// [item] 은 서버에 넘길 단일 Map 객체 (Java 쪽에서는 ConversionUtils.parseMap 로 처리)
  Future<void> fixDeliList({
    required List<Map<String, dynamic>> deliList,
  }) async {
    try {
      if (deliList.isEmpty) throw Exception('deliList가 빈 리스트입니다.');
      await DioCookieClient.http.post('/c/deli', data: {'deliList': deliList});
    } on DioException catch (e) {
      debugPrint('submitConfirm error: ${e.response?.statusCode} ${e.message}');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> selectRtnList() async {
    final resp = await DioCookieClient.http.get<List<dynamic>>('/c/deli/rtn');
    return (resp.data ?? []).cast<Map<String, dynamic>>();
  }
}
