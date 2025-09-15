import 'dart:async';
import 'dart:convert';

import 'package:aetteullo_cust/constant/constants.dart';
import 'package:aetteullo_cust/function/color_utils.dart';
import 'package:aetteullo_cust/function/format_utils.dart';
import 'package:aetteullo_cust/observer/route_observer.dart';
import 'package:aetteullo_cust/provider/user_provider.dart';
import 'package:aetteullo_cust/screen/order/order_list_screen.dart';
import 'package:aetteullo_cust/screen/orderhist/order_hist_dtl_screen.dart';
import 'package:aetteullo_cust/service/common_service.dart';
import 'package:aetteullo_cust/service/dio_service.dart';
import 'package:aetteullo_cust/service/po_service.dart';
import 'package:aetteullo_cust/service/sse_service.dart';
import 'package:aetteullo_cust/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_cust/widget/card/order_card.dart';
import 'package:aetteullo_cust/widget/navigationbar/mobile_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:launchdarkly_event_source_client/launchdarkly_event_source_client.dart';
import 'package:provider/provider.dart';

class OrderHistScreen extends StatefulWidget {
  final int? tabIdx;
  const OrderHistScreen({super.key, this.tabIdx});

  @override
  State<OrderHistScreen> createState() => _OrderHistScreenState();
}

class _OrderHistScreenState extends State<OrderHistScreen>
    with SingleTickerProviderStateMixin, RouteAware {
  late final TabController _tabController;
  bool _isLoading = false;
  bool _isRetrying = false; // 재시도 플래그 추가

  DateTime? _poDt;

  // 주문/취소 리스트
  List<Map<String, dynamic>> _poList = [];
  List<Map<String, dynamic>> get _ordrList => _poList
      .where((p) => !['90', '99'].contains(p['stat'] as String?))
      .where(
        (p) =>
            _poDt == null ||
            (_poDt != null &&
                p['poDt'] == DateFormat('yyyyMMdd').format(_poDt!)),
      )
      .toList();
  List<Map<String, dynamic>> get _cnclList => _poList
      .where((p) => ['90', '99'].contains(p['stat'] as String?))
      .where(
        (p) =>
            _poDt == null ||
            (_poDt != null &&
                p['poDt'] == DateFormat('yyyyMMdd').format(_poDt!)),
      )
      .toList();

  final PoService _poService = PoService();
  final CommonService _commonService = CommonService();

  SSEService? _sseService;
  StreamSubscription<MessageEvent>? _sseSub;

  final String _errorMessage = '';
  final String _topic = CUST_PO_STAT_TOPIC;

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: 2, vsync: this, initialIndex: widget.tabIdx ?? 0)
          ..addListener(() {
            if (_tabController.indexIsChanging) {
              setState(() {
                _poDt = null;
              });
            }
          });

    _initSse();
    _fetchPoList();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) routeObserver.subscribe(this, route);
  }

  @override
  void didPopNext() {
    // 아무것도 하지 않음 - 개별 onClickDtlBtn에서 처리
    _commonService.setNavIndex(context, 1);
  }

  @override
  void dispose() {
    _isRetrying = false; // 재시도 플래그 리셋

    // 비동기 정리를 동기적으로 처리
    _sseSub?.cancel().catchError((e) {
      debugPrint('Dispose SSE subscription error: $e');
    });

    try {
      _sseService?.dispose();
    } catch (e) {
      debugPrint('Dispose SSE service error: $e');
    }

    routeObserver.unsubscribe(this);
    _tabController.dispose();
    super.dispose();
  }

  // tab event method

  // po list load
  Future<void> _fetchPoList() async {
    if (_isLoading) return;

    try {
      setState(() => _isLoading = true);
      _poList = await _poService.selectPoList();
      setState(() {});
    } on Exception catch (e) {
      debugPrint('err: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('데이터를 가져오는 중에 에러가 발생하였습니다.')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // SSE 정리를 위한 별도 메서드
  Future<void> _cleanupSse() async {
    try {
      await _sseSub?.cancel();
    } catch (e) {
      debugPrint('SSE subscription cancel error: $e');
    } finally {
      _sseSub = null;
    }

    try {
      _sseService?.dispose();
    } catch (e) {
      debugPrint('SSE service dispose error: $e');
    } finally {
      _sseService = null;
    }
  }

  Future<void> _initSse() async {
    if (_isRetrying || !mounted) return; // 재시도 중이면 중단

    final token = await DioCookieClient().getJwtToken();
    if (token == null || !mounted) return;

    try {
      // 기존 연결 정리
      await _cleanupSse();

      _sseService = SSEService(token: token);
      final stream = await _sseService!.subscribe(_topic);

      if (!mounted) {
        await _cleanupSse();
        return;
      }

      _sseSub = stream.listen(
        _handleEvent,
        onError: (err, [st]) {
          debugPrint('🔥 SSE error: $err');
          if (mounted && !_isRetrying) {
            _retryInit();
          }
        },
        onDone: () {
          debugPrint('🏁 SSE connection closed by server');
          if (mounted && !_isRetrying) {
            _retryInit();
          }
        },
        cancelOnError: false,
      );
    } catch (e, st) {
      debugPrint('❌ SSE subscribe failed: $e\n$st');
      if (mounted && !_isRetrying) {
        _retryInit();
      }
    }
  }

  void _handleEvent(MessageEvent evt) {
    if (_tabController.index != 0) return; // 📌 주문 탭에서만 반영
    if (evt.type != 'trigger') return;

    Map<String, dynamic>? dataMap;
    try {
      final s = evt.data.trim();
      if (s.isEmpty || !(s.startsWith('{') || s.startsWith('['))) return;
      final decoded = jsonDecode(s);
      if (decoded is! Map) return;
      dataMap = (decoded).cast<String, dynamic>();
    } catch (_) {
      return;
    }

    final poNo = dataMap['poNo'] as String? ?? '';
    final stat = dataMap['stat'] as String? ?? '';
    final statNm = dataMap['statNm'] as String? ?? '';
    final fixYn = dataMap['fixYn'] as String? ?? '';

    if (!mounted || poNo.isEmpty) return;
    setState(() {
      final idx = _poList.indexWhere((e) => e['poNo'] == poNo);
      if (idx != -1) {
        _poList[idx]['stat'] = stat;
        _poList[idx]['statNm'] = statNm;
        _poList[idx]['fixYn'] = fixYn;
      }
    });
  }

  // 수정된 _retryInit 메서드
  void _retryInit() {
    if (!mounted || _isRetrying) return;

    _isRetrying = true;

    _cleanupSse()
        .then((_) {
          if (!mounted) {
            _isRetrying = false;
            return;
          }

          Future.delayed(const Duration(seconds: 5), () {
            _isRetrying = false;
            if (mounted) {
              _initSse();
            }
          });
        })
        .catchError((e) {
          debugPrint('Cleanup error in retry: $e');
          _isRetrying = false;
        });
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _poDt ?? today,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today,
    );
    if (picked != null) {
      setState(() => _poDt = picked);
    }
  }

  void _clearDate() {
    setState(() => _poDt = null);
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          if (_poDt != null) ...[
            Chip(
              backgroundColor: Colors.white,
              label: Text(DateFormat('yyyy-MM-dd').format(_poDt!)),
              onDeleted: () => _clearDate(),
            ),
          ],
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.calendar_today, size: 20),
            onPressed: () => _pickDate(),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent({required List<Map<String, dynamic>> list}) {
    // 📌 로딩 중
    if (_isLoading) {
      return Column(
        children: [
          _buildFilterBar(),
          const Expanded(child: Center(child: CircularProgressIndicator())),
        ],
      );
    }

    // 📌 데이터가 비어있을 때
    if (list.isEmpty) {
      return Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: Center(
              child: Text(
                _errorMessage.isNotEmpty ? _errorMessage : '데이터가 없습니다.',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
            ),
          ),
        ],
      );
    }

    // 📌 데이터가 있을 때
    return Column(
      children: [
        _buildFilterBar(),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final order = list[index];
              final poDt = order['poDt'] as String? ?? '';

              final items = (order['items'] as List<dynamic>)
                  .cast<Map<String, dynamic>>();

              final first = items.isNotEmpty ? items.first : null;
              final title =
                  (first?['itemNm'] ?? '') +
                  (items.length > 1 ? ' 외 ${items.length - 1}건' : '');
              final img = first?['img1'] ?? '';
              final amt = items.fold<double>(
                0,
                (s, e) => s + (e['amt'] as double? ?? 0),
              );
              final stat = order['stat'] as String? ?? '';
              final statNm = order['statNm'] as String? ?? '';

              return OrderCard(
                margin: const EdgeInsets.only(bottom: 5),
                title: title,
                receiver: context.read<UserProvider>().user.usrNm,
                subDate: order['clDate'] != null
                    ? formatYyyyMMdd(order['clDate'], '.')
                    : null,
                image: img,
                amount: amt,
                stat: statNm,
                color: getPoStatusColor(stat),
                cnt: items.length.toDouble(),
                date: formatYyyyMMdd(poDt, '-'),
                onClickDtlBtn: () async {
                  final currentTabIndex =
                      _tabController.index; // 📌 현재 탭 인덱스 저장

                  final stat = await Navigator.push<String>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OrderHistDtlScreen(po: order),
                    ),
                  );

                  // 📌 주문 탭(index 0)에서만 둘 다 로딩
                  if (currentTabIndex == 0) {
                    debugPrint('📊 주문 탭에서 상세 돌아옴 - 둘 다 다시 로드');
                    _fetchPoList();
                  }

                  // 📌 상태 변경이 있었다면 해당 탭으로 이동
                  if (stat != null) {
                    final targetIdx = stat == '90' ? 1 : 0;
                    _tabController.animateTo(targetIdx);
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => OrderListScreen()),
          );
        },
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        child: Icon(Icons.add_shopping_cart),
      ),
      appBar: const MobileAppBar(
        title: Text(
          '주문내역',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        showSearch: false,
      ),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            indicatorColor: const Color(0xFF0CC377),
            labelColor: const Color(0xFF0CC377),
            unselectedLabelColor: Colors.grey,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorPadding: const EdgeInsets.symmetric(horizontal: 10),
            tabs: const [
              Tab(text: '주문'),
              Tab(text: '취소'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTabContent(list: _ordrList),
                _buildTabContent(list: _cnclList),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const MobileBottomNavigationBar(),
    );
  }
}
