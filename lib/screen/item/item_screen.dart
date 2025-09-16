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
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(24),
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
        child: Builder(
          builder: (context) {
            if (_item.isEmpty) {
              return Center(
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
                Row(children: [Text('품목명'), Text(_item['itemNm'])]),
                Row(
                  children: [Text('단가'), Text(formatCurrency(_item['price']))],
                ),
                Row(
                  children: [
                    Text('단가'),
                    Text('${(_item['isLiked'] as bool?)?.toString()}'),
                  ],
                ),
                Row(children: [Text('단위'), Text(_item['unitNm'])]),
                Row(children: [Text('제조사'), Text(_item['mnfct'])]),
                Row(children: [Text('제조국'), Text(_item['origin'])]),
              ],
            );
          },
        ),
      ),
    );
  }
}
