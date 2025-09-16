import 'package:aetteullo_cust/function/format_utils.dart';
import 'package:aetteullo_cust/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_cust/widget/image/custom_cached_network_image.dart';
import 'package:aetteullo_cust/widget/navigationbar/mobile_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';

class ItemScreen extends StatefulWidget {
  final Map<String, dynamic> item;
  final bool readOnly;

  const ItemScreen({super.key, required this.item, this.readOnly = false});

  @override
  State<ItemScreen> createState() => _ItemScreenState();
}

class _ItemScreenState extends State<ItemScreen> {
  int selectedImageIndex = 0;
  Map<String, dynamic> _item = {};

  // 썸네일 이미지 리스트 - null과 빈 문자열 제거
  List<String> get thumbnailImages {
    if (_item.isEmpty) return [];

    return List.generate(
      5,
      (index) => _item['img${index + 1}'] as String?,
    ).where((img) => img != null && img.isNotEmpty).cast<String>().toList();
  }

  @override
  void initState() {
    super.initState();
    _item = {...widget.item, 'qty': 0.0};
  }

  // 이미지 에러 처리 공통 메서드
  void _handleImageError(String url, dynamic error) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        // 에러 발생한 이미지를 원본 데이터에서 제거
        for (int i = 1; i <= 5; i++) {
          if (_item['img$i'] == url) {
            _item['img$i'] = null;
            break;
          }
        }

        // 인덱스 조정
        if (selectedImageIndex >= thumbnailImages.length) {
          selectedImageIndex = thumbnailImages.isNotEmpty ? 0 : 0;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: const MobileAppBar(title: '품목 정보'),
      body: Column(
        children: [
          // === 이미지 갤러리 영역 ===
          _buildImageGallerySection(),

          const SizedBox(height: 16),

          // === 품목 정보 영역 ===
          _buildProductInfoSection(),
        ],
      ),
      bottomNavigationBar: const MobileBottomNavigationBar(),
    );
  }

  // 이미지 갤러리 섹션
  Widget _buildImageGallerySection() {
    return SizedBox(
      width: double.infinity,
      height: 400,
      child: thumbnailImages.isEmpty
          ? _buildNoImageWidget()
          : _buildImageCarousel(),
    );
  }

  // 이미지가 없을 때 위젯
  Widget _buildNoImageWidget() {
    return Container(
      color: Colors.grey[100],
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image_not_supported_outlined,
              size: 60,
              color: Colors.grey,
            ),
            SizedBox(height: 8),
            Text(
              '이미지가 없습니다',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  // 이미지 캐러셀 위젯
  Widget _buildImageCarousel() {
    return Column(
      children: [
        // 메인 이미지 - 풀 사이즈
        Expanded(
          child: CustomCachedNetworkImage(
            imageUrl: thumbnailImages[selectedImageIndex],
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover, // cover로 변경하여 가득 채움
            onError: _handleImageError,
            placeholderColor: Colors.grey[100],
            errorColor: Colors.grey[100],
            placeholder: const Center(child: CircularProgressIndicator()),
            errorWidget: const Icon(
              Icons.image_not_supported_outlined,
              color: Colors.grey,
              size: 50,
            ),
          ),
        ),

        // 썸네일 리스트 (이미지가 2개 이상일 때만 표시)
        if (thumbnailImages.length > 1) _buildThumbnailList(),
      ],
    );
  }

  // 썸네일 리스트
  Widget _buildThumbnailList() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: thumbnailImages.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = selectedImageIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedImageIndex = index;
              });
            },
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? Colors.blue : Colors.grey[300]!,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: CustomCachedNetworkImage(
                  imageUrl: thumbnailImages[index],
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  onError: _handleImageError,
                  placeholderColor: Colors.grey[100],
                  errorColor: Colors.grey[100],
                  placeholder: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  errorWidget: const Icon(
                    Icons.image_not_supported_outlined,
                    color: Colors.grey,
                    size: 20,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // 품목 정보 섹션
  Widget _buildProductInfoSection() {
    return Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Builder(
          builder: (context) {
            if (_item.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline, size: 48, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      '품목 정보',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '이 영역에 품목 상세 정보가 표시됩니다.',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 상품명 및 가격 카드
                _buildMainInfoCard(),

                const SizedBox(height: 12),

                // 상품 상태 카드
                _buildStatusCard(),

                const SizedBox(height: 12),

                // 상품 상세 정보 카드
                _buildDetailInfoCard(),

                const SizedBox(height: 20),
              ],
            );
          },
        ),
      ),
    );
  }

  // 메인 정보 카드 (상품명, 가격)
  Widget _buildMainInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _item['itemNm'] ?? '상품명 없음',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '단가',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${formatCurrency(_item['price'])}원',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
              if (_item['unitNm'] != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '단위: ${_item['unitNm']}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // 상태 정보 카드 (좋아요, 수량, 프로모션)
  Widget _buildStatusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // 좋아요 상태
          Expanded(
            child: _buildStatusItem(
              icon: (_item['isLiked'] as bool?) == true
                  ? Icons.favorite
                  : Icons.favorite_border,
              iconColor: (_item['isLiked'] as bool?) == true
                  ? Colors.red
                  : Colors.grey,
              label: '좋아요',
              value: (_item['isLiked'] as bool?) == true ? '좋아함' : '일반',
            ),
          ),

          Container(width: 1, height: 40, color: Colors.grey[200]),

          // 수량
          Expanded(
            child: _buildStatusItem(
              icon: Icons.inventory_2_outlined,
              iconColor: Colors.orange,
              label: '수량',
              value: (_item['qty'] as double?)?.toStringAsFixed(0) ?? '0.0',
            ),
          ),

          Container(width: 1, height: 40, color: Colors.grey[200]),

          // 프로모션
          Expanded(
            child: _buildStatusItem(
              icon: (_item['isPromo'] as bool?) == true
                  ? Icons.local_offer
                  : Icons.local_offer_outlined,
              iconColor: (_item['isPromo'] as bool?) == true
                  ? Colors.green
                  : Colors.grey,
              label: '프로모션',
              value: (_item['isPromo'] as bool?) == true ? '진행중' : '없음',
            ),
          ),
        ],
      ),
    );
  }

  // 상태 아이템 위젯
  Widget _buildStatusItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 24),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // 상세 정보 카드 (제조사, 원산지)
  Widget _buildDetailInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '상품 정보',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 16),

          // 제조사
          if (_item['mnfct'] != null)
            _buildDetailInfoRow(
              icon: Icons.business,
              label: '제조사',
              value: _item['mnfct'],
            ),

          if (_item['mnfct'] != null && _item['origin'] != null)
            const SizedBox(height: 12),

          // 원산지
          if (_item['origin'] != null)
            _buildDetailInfoRow(
              icon: Icons.public,
              label: '원산지',
              value: _item['origin'],
            ),
        ],
      ),
    );
  }

  // 상세 정보 행 위젯
  Widget _buildDetailInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: Colors.blue[600]),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
