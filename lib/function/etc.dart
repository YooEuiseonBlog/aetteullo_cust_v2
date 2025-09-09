String getLikeMessage(String itemNm, bool like) {
  if (like) {
    return '$itemNm은 관심품목에 추가되었습니다.';
  } else {
    return '$itemNm은 관심품목에서 제외되었습니다.';
  }
}
