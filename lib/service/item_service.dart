import 'package:aetteullo_cust/service/dio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class ItemService {
  // 좋아요(관심) 토글
  Future<void> toggleLike({required List<Map<String, dynamic>> items}) async {
    if (items.isEmpty) return;
    try {
      await DioCookieClient.http.post(
        '/cust/item/like',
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
        '/cust/item', // 엔드포인트 변경: GET -> POST
        data: body, // queryParameters -> data로 변경
      );

      return (resp.data ?? []).cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      throw Exception('Failed to search items: ${e.message}');
    } on FormatException catch (e) {
      throw Exception('Data parsing failed: ${e.message}');
    }
  }

  /// 서버에서 “최근 7일 이내 주문 아이템” 리스트를 조회합니다.
  /// GET /mobile/order/item
  Future<List<Map<String, dynamic>>> getLatestPoItemList() async {
    try {
      // GET 요청
      final resp = await DioCookieClient.http.get<List<dynamic>>(
        '/mobile/item/order',
      );
      return (resp.data ?? []).cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      debugPrint('getLatestPoItemList Dio error: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('getLatestPoItemList unexpected error: $e');
      rethrow;
    }
  }

  // 사용자가 좋아요 표기한 아이템 리스트 조회
  Future<List<Map<String, dynamic>>> getLikeItemList() async {
    try {
      final resp = await DioCookieClient.http.get<List<dynamic>>(
        '/mobile/item/like',
      );
      return (resp.data ?? []).cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      debugPrint('getLikeItemList Dio error: ${e.message}');
      rethrow;
    } on FormatException catch (e) {
      throw Exception('Data parsing failed: ${e.message}');
    }
  }

  /// 세트 아이템 리스트 조회
  /// GET /mobile/item/set?setNm={setNm}
  Future<List<Map<String, dynamic>>> getItemSetList({
    String? setNm,
    String? itemNm,
  }) async {
    final query = <String, dynamic>{
      if (setNm != null && setNm.trim().isNotEmpty) 'setNm': setNm,
      if (itemNm != null && itemNm.trim().isNotEmpty) 'itemNm': itemNm,
    };

    try {
      final resp = await DioCookieClient.http.get<List<dynamic>>(
        '/mobile/item/set',
        queryParameters: query,
      );
      return (resp.data ?? []).cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      debugPrint('getItemSetList Dio error: ${e.message}');
      rethrow;
    } on FormatException catch (e) {
      throw Exception('Data parsing failed: ${e.message}');
    }
  }

  /// 새로운 세트 등록
  /// POST /mobile/item/set
  Future<void> saveItemSet({
    required List<Map<String, dynamic>> items,
    required String setNm,
  }) async {
    final body = {'items': items, 'setNm': setNm};
    try {
      await DioCookieClient.http.post('/mobile/item/set', data: body);
    } on DioException catch (e) {
      debugPrint('saveItemSet Dio error: ${e.message}');
      rethrow;
    }
  }

  /// 기존 세트 수정
  /// POST /mobile/item/set/{setId}
  Future<void> updateItemSet({
    required int setId,
    required List<Map<String, dynamic>> items,
    required String setNm,
  }) async {
    final body = {'items': items, 'setNm': setNm};
    try {
      await DioCookieClient.http.post('/mobile/item/set/$setId', data: body);
    } on DioException catch (e) {
      debugPrint('updateItemSet Dio error: ${e.message}');
      rethrow;
    }
  }

  /// 세트 삭제
  /// DELETE /mobile/item/set/{setId}
  Future<void> deleteItemSet({required int setId}) async {
    try {
      await DioCookieClient.http.delete('/mobile/item/set/$setId');
    } on DioException catch (e) {
      debugPrint('deleteItemSet Dio error: ${e.message}');
      rethrow;
    }
  }

  Future<void> deleteItemSets({required List<int> setIds}) async {
    try {
      await DioCookieClient.http.delete(
        '/mobile/item/set/list',
        data: <String, dynamic>{'setIds': setIds},
      );
    } on DioException catch (e) {
      debugPrint('deleteItemSet Dio error: ${e.message}');
      rethrow;
    }
  }
}
