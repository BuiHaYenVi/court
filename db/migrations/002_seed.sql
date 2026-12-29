-- Demo passwords (plain text before SHA-256 salt hash used by api_dart in dev seed):
-- Player: 0903842190 / Player@123
-- Owner:  0909111222 / Owner@123

INSERT INTO users (id, full_name, phone, email, password_hash, role, avatar_url)
VALUES
  (
    '11111111-1111-1111-1111-111111111101',
    'Nguyễn Minh Tuấn',
    '0903842190',
    'player@sportbooking.vn',
    encode(sha256('sportbooking_salt:Player@123'::bytea), 'hex'),
    'player',
    'assets/images/user_avatar.jpg'
  ),
  (
    '11111111-1111-1111-1111-111111111102',
    'Trần Hoàng Nam',
    '0909111222',
    'owner@sportbooking.vn',
    encode(sha256('sportbooking_salt:Owner@123'::bytea), 'hex'),
    'owner',
    'assets/images/user_avatar.jpg'
  )
ON CONFLICT (phone) DO NOTHING;

INSERT INTO refund_policies (code, name, min_hours_before, max_hours_before, refund_percent, allow_reschedule, sort_order)
VALUES
  ('REFUND_48H_PLUS', 'Hủy trước 48 giờ trở lên',     48, NULL, 100, TRUE,  1),
  ('REFUND_24_48H',   'Hủy trước 24 đến dưới 48 giờ', 24, 48,    70, TRUE,  2),
  ('REFUND_12_24H',   'Hủy trước 12 đến dưới 24 giờ', 12, 24,    50, TRUE,  3),
  ('REFUND_6_12H',    'Hủy trước 6 đến dưới 12 giờ',   6, 12,    30, FALSE, 4),
  ('REFUND_UNDER_6H', 'Hủy dưới 6 giờ hoặc no-show',   0,  6,     0, FALSE, 5)
ON CONFLICT (code) DO NOTHING;

INSERT INTO venues (
  id, slug, owner_id, name, sport_type, district, city, address,
  court_summary, distance_km, lat, lng, rating, base_price, image_url, amenities, open_hour, close_hour
)
VALUES
  (
    '22222222-2222-2222-2222-222222222201',
    'court_phu_tho_arena',
    '11111111-1111-1111-1111-111111111102',
    'Sân Cầu Lông Phú Thọ Arena',
    'badminton',
    'Quận 11',
    'TP. Hồ Chí Minh',
    '215A Lý Thường Kiệt, P.15, Quận 11, TP.HCM',
    '8 sân thảm Yonex',
    1.2,
    10.7717,
    106.6579,
    4.9,
    110000,
    'assets/images/badminton_arena.jpg',
    '["parking", "free_wifi", "drinks", "racket_rental"]'::jsonb,
    6,
    22
  ),
  (
    '22222222-2222-2222-2222-222222222202',
    'court_thao_dien_hub',
    '11111111-1111-1111-1111-111111111102',
    'CLB Pickleball Thảo Điền Hub',
    'pickleball',
    'TP. Thủ Đức',
    'TP. Hồ Chí Minh',
    '18 Xuân Thủy, Thảo Điền, TP. Thủ Đức, TP.HCM',
    '6 sân mái che',
    2.4,
    10.8035,
    106.7330,
    4.8,
    160000,
    'assets/images/pickleball_hub.jpg',
    '["parking", "free_wifi", "drinks", "racket_rental"]'::jsonb,
    6,
    22
  ),
  (
    '22222222-2222-2222-2222-222222222203',
    'court_saigon_star',
    '11111111-1111-1111-1111-111111111102',
    'Sân Bóng Đá Saigon Star',
    'football',
    'Quận 7',
    'TP. Hồ Chí Minh',
    '45 Nguyễn Thị Thập, Tân Phú, Quận 7, TP.HCM',
    'Sân 5 & sân 7 người',
    3.1,
    10.7380,
    106.7124,
    4.7,
    320000,
    'assets/images/football_star.jpg',
    '["parking", "free_wifi", "drinks", "ball_rental"]'::jsonb,
    6,
    23
  )
ON CONFLICT (slug) DO NOTHING;

INSERT INTO courts (id, venue_id, name, surface_note)
VALUES
  ('33333333-3333-3333-3333-333333333101', '22222222-2222-2222-2222-222222222201', 'Sân 1', 'Thảm Yonex tiêu chuẩn'),
  ('33333333-3333-3333-3333-333333333102', '22222222-2222-2222-2222-222222222201', 'Sân 2', 'Thảm Yonex tiêu chuẩn'),
  ('33333333-3333-3333-3333-333333333103', '22222222-2222-2222-2222-222222222201', 'Sân 3', 'Thảm Yonex tiêu chuẩn'),
  ('33333333-3333-3333-3333-333333333201', '22222222-2222-2222-2222-222222222202', 'Sân 1', 'Mặt sân acrylic có mái che'),
  ('33333333-3333-3333-3333-333333333202', '22222222-2222-2222-2222-222222222202', 'Sân 2', 'Mặt sân acrylic có mái che'),
  ('33333333-3333-3333-3333-333333333203', '22222222-2222-2222-2222-222222222202', 'Sân 3', 'Mặt sân acrylic có mái che'),
  ('33333333-3333-3333-3333-333333333301', '22222222-2222-2222-2222-222222222203', 'Sân 5A', 'Cỏ nhân tạo 5 người'),
  ('33333333-3333-3333-3333-333333333302', '22222222-2222-2222-2222-222222222203', 'Sân 5B', 'Cỏ nhân tạo 5 người'),
  ('33333333-3333-3333-3333-333333333303', '22222222-2222-2222-2222-222222222203', 'Sân 7A', 'Cỏ nhân tạo 7 người')
ON CONFLICT (venue_id, name) DO NOTHING;

INSERT INTO favorites (user_id, venue_id)
VALUES
  ('11111111-1111-1111-1111-111111111101', '22222222-2222-2222-2222-222222222201'),
  ('11111111-1111-1111-1111-111111111101', '22222222-2222-2222-2222-222222222202')
ON CONFLICT (user_id, venue_id) DO NOTHING;
