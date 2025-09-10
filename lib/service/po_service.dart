import 'package:aetteullo_cust/service/common_service.dart';
import 'package:aetteullo_cust/service/dio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PoService {
  Future<void> submitOrder({
    required List<Map<String, dynamic>> items,
    required String zipCd,
    required String addr,
    required String addrDtl,
    required String rqstMemo,
    required DateTime rqstDate,
    required BuildContext context,
  }) async {
    try {
      String formattedRqstDate = DateFormat('yyyyMMdd').format(rqstDate);
      await DioCookieClient.http.post(
        '/cust/po',
        data: <String, dynamic>{
          'po': <String, dynamic>{
            'zipCd': zipCd,
            'addr': addr,
            'addrDtl': addrDtl,
            'rqstMemo': rqstMemo,
            'rqstDate': formattedRqstDate,
            'items': items,
          },
        },
      );

      if (context.mounted) {
        await CommonService().fetchBasketCnt(context);
      }
    } on DioException catch (e) {
      debugPrint('submitOrder Dio error: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('submitOrder unexpected error: $e');
      rethrow;
    }
  }

  Future<void> cancelOrder({required Map<String, dynamic> po}) async {
    try {
      await DioCookieClient.http.delete(
        '/cust/po',
        data: <String, dynamic>{'po': po},
      );
    } on DioException catch (e) {
      debugPrint('cancelOrder Dio error: ${e.message}');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> selectPoList({
    String? poDt,
    List<String>? statList,
  }) async {
    Map<String, dynamic> queryParams = {};

    // poDt 파라미터 추가
    if (poDt != null && poDt.isNotEmpty) {
      queryParams['poDt'] = poDt;
    }

    // statList 파라미터 추가 (여러 개 값)
    if (statList != null && statList.isNotEmpty) {
      queryParams['statList'] = statList;
    }

    try {
      final resp = await DioCookieClient.http.get<List<dynamic>>(
        "/cust/po",
        queryParameters: queryParams,
      );
      return (resp.data ?? []).cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      debugPrint('err: $e');
      rethrow;
    }
  }
}
