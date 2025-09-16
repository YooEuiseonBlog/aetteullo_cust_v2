import 'package:aetteullo_cust/service/dio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class ItemService {
  // 좋아요(관심) 토글
  Future<void> toggleLike({required List<Map<String, dynamic>> items}) async {
    if (items.isEmpty) return;
    try {
      await DioCookieClient.http.post(
        '/c/item/like',
        data: <String, dynamic>{
          'items': items, // items를 객체로 감싸서 전송
        },
      );
    } on DioException catch (e) {
      debugPrint('toggleLikeState error: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> searchItemList({
    String? itemNm,
    String? ptnrCd, // 추가
    List<String>? mainCtgrys,
    List<String>? midCtgrys,
    List<String>? subCtgrys,
    List<int>? unitIds,
    List<String>? unitNms, // 추가
    List<String>? origins,
    List<String>? mnfcts,
    double? minPrice,
    double? maxPrice,
    String? sortBy,
    String? sortOrder, // sortDir -> sortOrder로 변경
    bool? isLiked, // 추가
    bool? isPromo, // 추가
  }) async {
    // 쿼리 파라미터 구성
    final body = <String, dynamic>{
      if (itemNm != null && itemNm.isNotEmpty) 'itemNm': itemNm,
      if (ptnrCd != null && ptnrCd.isNotEmpty) 'ptnrCd': ptnrCd,
      if (mainCtgrys != null && mainCtgrys.isNotEmpty) 'mainCtgrys': mainCtgrys,
      if (midCtgrys != null && midCtgrys.isNotEmpty) 'midCtgrys': midCtgrys,
      if (subCtgrys != null && subCtgrys.isNotEmpty) 'subCtgrys': subCtgrys,
      if (unitIds != null && unitIds.isNotEmpty) 'unitIds': unitIds,
      if (unitNms != null && unitNms.isNotEmpty) 'unitNms': unitNms,
      if (origins != null && origins.isNotEmpty) 'origins': origins,
      if (mnfcts != null && mnfcts.isNotEmpty) 'mnfcts': mnfcts,
      if (minPrice != null) 'minPrice': minPrice,
      if (maxPrice != null) 'maxPrice': maxPrice,
      if (sortBy != null && sortBy.isNotEmpty) 'sortBy': sortBy,
      if (sortOrder != null && sortOrder.isNotEmpty) 'sortOrder': sortOrder,
      if (isLiked != null) 'isLiked': isLiked,
      if (isPromo != null) 'isPromo': isPromo,
    };

    try {
      final resp = await DioCookieClient.http.post<List<dynamic>>(
        '/c/item', // 엔드포인트 변경: GET -> POST
        data: body, // queryParameters -> data로 변경
      );

      return (resp.data ?? []).cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      throw Exception('Failed to search items: ${e.message}');
    } on FormatException catch (e) {
      throw Exception('Data parsing failed: ${e.message}');
    }
  }

  Future<List<Map<String, dynamic>>> selectPoItemList({int? range}) async {
    final resp = await DioCookieClient.http.get<List<dynamic>>(
      '/c/item/po',
      queryParameters: <String, dynamic>{'range': range},
    );
    return (resp.data ?? []).cast<Map<String, dynamic>>();
  }
}
