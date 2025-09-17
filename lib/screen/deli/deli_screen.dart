import 'dart:async';

import 'package:aetteullo_cust/function/color_utils.dart';
import 'package:aetteullo_cust/function/format_utils.dart';
import 'package:aetteullo_cust/screen/deli/deli_dtl_screen.dart';
import 'package:aetteullo_cust/service/deli_service.dart';
import 'package:aetteullo_cust/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_cust/widget/navigationbar/mobile_bottom_navigation_bar.dart';
import 'package:aetteullo_cust/widget/nodata/no_data.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DeliScreen extends StatefulWidget {
  const DeliScreen({super.key});

  @override
  State<DeliScreen> createState() => _DeliScreenState();
}

class _DeliScreenState extends State<DeliScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final DeliService _deliService = DeliService();
  // final String _topic = CUST_DELI_STAT_TOPIC;
  // SSEService? _sseService;
  // StreamSubscription<MessageEvent>? _sseSub;

  bool _isLoading = false;

  late List<Map<String, dynamic>> _deliList;

  List<Map<String, dynamic>> get _nDeliList => _deliList
      .where((d) => d['deliDiv'] == '0')
      .where(
        (d) =>
            _selectDt == null ||
            _selectDt != null &&
                d['deliDt'] == DateFormat('yyyyMMdd').format(_selectDt!),
      )
      .toList();

  List<Map<String, dynamic>> _rtnList = [];
  List<Map<String, dynamic>> get _dispRtnList => _rtnList
      .where(
        (r) =>
            _selectDt == null ||
            _selectDt != null &&
                r['rtnDt'] == DateFormat('yyyyMMdd').format(_selectDt!),
      )
      .toList();

  DateTime? _selectDt;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(() {
        if (!_tabController.indexIsChanging) {
          setState(() {
            _selectDt = null;
          });
        }
      });
    // _initSse();
    _loadDeliList();
    _loadRtnList();
  }

  // void _initSse() async {
  //   try {
  //     final token = await DioCookieClient().getJwtToken();
  //     if (token == null) return;
  //     _sseService?.dispose();
  //     _sseService = SSEService(token: token);
  //     final stream = await _sseService!.subscribe(_topic);
  //     await _sseSub?.cancel();
  //     _sseSub = stream.listen(
  //       _handleEvent,
  //       onError: (err) {
  //         debugPrint('🔥 SSE error: $err');
  //         _retryInit();
  //       },
  //       onDone: () {
  //         debugPrint('🏁 SSE connection closed by server');
  //         _retryInit();
  //       },
  //       cancelOnError: false,
  //     );
  //   } on Exception catch (e) {
  //     debugPrint('❌ SSE subscribe failed: $e');
  //     // _retryInit();
  //   }
  // }

  // void _handleEvent(MessageEvent evt) {
  //   if (evt.type != 'trigger') return;
  //   Map<String, dynamic>? dataMap;
  //   try {
  //     final s = evt.data.trim();
  //     if (s.isEmpty || !(s.startsWith('{') || s.startsWith('['))) return;
  //     final decoded = jsonDecode(s);
  //     if (decoded is! Map) return;
  //     dataMap = (decoded).cast<String, dynamic>();
  //   } catch (_) {
  //     return;
  //   }
  //   final deliCd = dataMap['deliCd'] as String? ?? '';
  //   final stat = dataMap['stat'] as String? ?? '';
  //   final statNm = dataMap['statNm'] as String? ?? '';
  //   if (deliCd.isEmpty || !mounted) return;
  //   setState(() {
  //     final idx = _deliList.indexWhere((e) => e['deliCd'] == deliCd);
  //     if (idx != -1) {
  //       _deliList[idx]['stat'] = stat;
  //       _deliList[idx]['statNm'] = statNm;
  //     }
  //   });
  // }

  // void _retryInit() {
  //   _sseService?.dispose();
  //   _sseSub?.cancel();
  //   Future.delayed(const Duration(seconds: 5), () {
  //     if (!mounted) return;
  //     _initSse();
  //   });
  // }

  Future<void> _loadDeliList() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      _deliList = await _deliService.selectDeliList(deliDt: _selectDt);
      setState(() {});
    } catch (e) {
      debugPrint('_getDeliList err: $e');
      _deliList = [];
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadRtnList() async {
    try {
      final rst = await _deliService.selectRtnList();
      setState(() {
        _rtnList = rst;
      });
    } catch (e) {
      debugPrint('$e');
    }
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectDt ?? today,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today,
    );
    if (picked != null) {
      setState(() => _selectDt = picked);
    }
  }

  void _clearDate() {
    setState(() => _selectDt = null);
  }

  String get _formattedDateChip {
    if (_selectDt == null) return '';
    return DateFormat('yyyy-MM-dd').format(_selectDt!);
  }

  @override
  void dispose() {
    // _sseSub?.cancel(); // 선택: 구독 참조 정리
    // _sseService?.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildDeliCard(Map<String, dynamic> deli) {
    final items = (deli['items'] as List<dynamic>).cast<Map<String, dynamic>>();
    final firstItemNm = items.first['itemNm'];
    final title =
        '$firstItemNm ${items.length > 1 ? '외 ${items.length - 1}건' : ''}';

    final deliDt =
        (deli['deliDt'] is String && (deli['deliDt'] as String).isNotEmpty)
        ? formatYyyyMMdd(deli['deliDt'], '-')
        : '-';
    final deliCd = deli['deliCd'] as String? ?? '';
    final idstNm = deli['idstNm'] as String? ?? '';
    final deliDiv = deli['deliDiv'] as String? ?? '';
    final deliDivNm = deli['deliDivNm'] as String? ?? '';
    final stat = deli['stat'];
    final statColor = getDeliStatColor(stat);
    final statNm = deli['statNm'] as String? ?? '';

    return InkWell(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DeliDtlScreen(deliMap: deli)),
        );
        _loadDeliList();
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey, width: 1.5),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  deliCd,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [const Text('업체'), Text(idstNm)],
            ),

            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [const Text('배송일자'), Text(deliDt)],
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('구분'),
                Text(
                  deliDivNm,
                  style: TextStyle(
                    color: deliDiv == '1' ? Colors.red : Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('상태'),
                Text(
                  statNm,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: statColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRtnCard(Map<String, dynamic> deli) {
    final rtnDateStr =
        (deli['rtnDt'] is String && (deli['rtnDt'] as String).isNotEmpty)
        ? formatYyyyMMdd(deli['rtnDt'], '-')
        : '-';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                deli['itemNm'],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                rtnDateStr,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8), // 모서리 반경
                child: CachedNetworkImage(
                  imageUrl: deli['img1'] ?? '',
                  width: 100, // 원하는 썸네일 가로 크기
                  height: 100, // 원하는 썸네일 세로 크기
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    width: 100, // 원하는 썸네일 가로 크기
                    height: 100, // 원하는 썸네일 세로 크기
                    color: Colors.grey[200],
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    width: 100, // 원하는 썸네일 가로 크기
                    height: 100, // 원하는 썸네일 세로 크기
                    color: Colors.grey[200],
                    child: const Icon(Icons.broken_image, color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('입고번호'),
                        Text(
                          deli['inNo'] as String? ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('제조사'),
                        Text(
                          '${(deli['mnfct'])}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('단위'),
                        Text(
                          '${(deli['unitNm'])}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.normal,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('반품수량'),
                        Text(
                          '${(deli['qty'] as num? ?? 0.0).toInt()}개',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const MobileAppBar(
        title: Text(
          '배송 관리',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        showSearch: false,
      ),
      body: Column(
        children: [
          // 탭 바
          TabBar(
            controller: _tabController,
            indicatorColor: const Color(0xFF0CC377),
            labelColor: const Color(0xFF0CC377),
            unselectedLabelColor: Colors.grey,
            tabs: const [
              Tab(text: '배송'),
              Tab(text: '반품'),
            ],
          ),

          // 날짜 필터
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                if (_selectDt != null) ...[
                  Chip(
                    backgroundColor: Colors.white,
                    label: Text(_formattedDateChip),
                    deleteIcon: const Icon(Icons.clear, size: 18),
                    onDeleted: _clearDate,
                  ),
                ],
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: _pickDate,
                ),
              ],
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                Builder(
                  builder: (context) {
                    if (_isLoading) {
                      return Center(child: CircularProgressIndicator());
                    }

                    if (_nDeliList.isEmpty) {
                      return NoData();
                    }

                    return ListView.builder(
                      itemCount: _nDeliList.length,
                      itemBuilder: (_, i) => _buildDeliCard(_nDeliList[i]),
                    );
                  },
                ),

                Builder(
                  builder: (context) {
                    if (_isLoading) {
                      return Center(child: CircularProgressIndicator());
                    }

                    if (_dispRtnList.isEmpty) {
                      return NoData();
                    }

                    return ListView.builder(
                      itemCount: _dispRtnList.length,
                      itemBuilder: (_, i) => _buildRtnCard(_dispRtnList[i]),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const MobileBottomNavigationBar(),
    );
  }
}
