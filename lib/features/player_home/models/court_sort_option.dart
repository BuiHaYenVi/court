enum CourtSortOption {
  recommended('Nổi bật nhất'),
  nearest('Gần bạn nhất'),
  lowestPrice('Giá thấp đến cao'),
  highestRating('Đánh giá cao nhất');

  const CourtSortOption(this.label);

  final String label;
}
