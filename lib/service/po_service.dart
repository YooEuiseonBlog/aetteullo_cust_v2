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
      debugPrint('submitPurchase Dio error: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('submitPurchase unexpected error: $e');
      rethrow;
    }
  }
}
