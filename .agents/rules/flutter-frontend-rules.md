---
trigger: always_on
description: Quy tắc phát triển Frontend Flutter (Dart) xuyên suốt cho ứng dụng đặt lịch và quản lý sân thể thao (2 vai trò Người chơi / Chủ sân).
---

# Flutter Frontend Workspace Rules

## 0. Mục tiêu dự án

- Ứng dụng di động **Flutter (Dart)** đặt lịch và quản lý sân thể thao.
- Mô hình **1 ứng dụng duy nhất, 2 vai trò**: **Người chơi (Player)** và **Chủ sân (Owner)**.
- Giao tiếp dữ liệu với backend thông qua **REST API**.
- Quy tắc này áp dụng bắt buộc cho toàn bộ mã nguồn Frontend trong dự án.

---

## 1. Code sạch — Tuyệt đối KHÔNG viết Comment

- **Cấm tuyệt đối** mọi loại comment trong tất cả các file `.dart`:
  - Không viết inline comment (`// ...`).
  - Không viết block comment (`/* ... */`).
  - Không viết doc comment (`/// ...`).
  - Không dùng comment directive (`// ignore:...`, `// ignore_for_file:...`, `// TODO:...`).
- Khi tạo mới hoặc chỉnh sửa bất kỳ file `.dart` nào (bao gồm cả file mẫu sinh ra từ `flutter create`), phải xóa sạch toàn bộ comment có sẵn.
- Viết mã nguồn **tự giải thích (self-documenting)**: đặt tên file, class, enum, method, biến rõ nghĩa; tách widget và helper method nhỏ, mạch lạc thay vì giải thích bằng comment.

---

## 2. Cấu trúc thư mục Feature-First dưới `lib/`

Tổ chức mã nguồn nghiêm ngặt theo cấu trúc feature-first sau:

```text
lib/
├── core/
│   ├── constants/
│   ├── network/
│   ├── theme/
│   │   └── app_colors.dart
│   ├── utils/
│   └── widgets/
├── models/
└── features/
    ├── auth/
    │   ├── models/
    │   ├── services/
    │   ├── providers/
    │   ├── screens/
    │   └── widgets/
    ├── player_home/
    │   ├── models/
    │   ├── services/
    │   ├── providers/
    │   ├── screens/
    │   └── widgets/
    ├── booking/
    │   ├── models/
    │   ├── services/
    │   ├── providers/
    │   ├── screens/
    │   └── widgets/
    ├── my_bookings/
    │   ├── models/
    │   ├── services/
    │   ├── providers/
    │   ├── screens/
    │   └── widgets/
    ├── owner_schedule/
    │   ├── models/
    │   ├── services/
    │   ├── providers/
    │   ├── screens/
    │   └── widgets/
    └── owner_bookings/
        ├── models/
        ├── services/
        ├── providers/
        ├── screens/
        └── widgets/
```

- `lib/core/`: Chứa thành phần dùng chung không gắn với một nghiệp vụ cụ thể:
  - `theme/`: `app_colors.dart`, `ThemeData`, typography, spacing, border radius.
  - `constants/`: Base URL, API endpoints, hằng số ứng dụng, hằng số/enum dùng chung.
  - `network/`: API client, interceptor, gắn auth token, cấu hình timeout, chuẩn hóa exception/error.
  - `utils/`: Formatter tiền tệ/ngày giờ, validator, helper thuần túy.
  - `widgets/`: Shared UI widget tái sử dụng (loading view, error view kèm retry, empty state view, button, card, status badge).
- `lib/models/`: Chứa các data model dùng chung giữa nhiều feature (ví dụ người dùng, sân, khung giờ, đơn đặt sân).
- `lib/features/<feature_name>/`: Bắt buộc tách riêng 6 feature chính: `auth`, `player_home`, `booking`, `my_bookings`, `owner_schedule`, `owner_bookings`. Mỗi feature tổ chức theo 5 lớp con `models`, `services`, `providers`, `screens`, `widgets` (chỉ tạo thư mục khi có file tương ứng).
- Không import chéo trực tiếp các nội bộ không cần thiết giữa các feature; thành phần chia sẻ nhiều feature phải đặt tại `lib/models/` hoặc `lib/core/`.

---

## 3. Kiến trúc tách lớp (Layered Architecture)

Bắt buộc tuân thủ luồng phụ thuộc một chiều:

```text
UI (screens / widgets) ──▶ Provider (ChangeNotifier) ──▶ Service ──▶ API Client (core/network) ──▶ REST API
```

- **UI (`screens/`, `widgets/`)**:
  - Chỉ đọc state từ `Provider` và gọi method xử lý trên `Provider`.
  - **Tuyệt đối không** gọi trực tiếp `Service`, `API Client`, `http`, `dio` hay tự parse JSON trong widget/screen.
  - Giữ widget gọn gàng; tách các khối UI phức tạp thành widget riêng trong `widgets/`.
- **Provider (`providers/`, kế thừa `ChangeNotifier`)**:
  - Quản lý trạng thái giao diện (data, loading, error, filter, selected slot, pagination), gọi `Service` để thực thi nghiệp vụ và thông báo cập nhật qua `notifyListeners()`.
  - Không gọi trực tiếp HTTP client; chỉ giao tiếp với lớp `Service`.
- **Service (`services/`)**:
  - Gọi endpoint REST API thông qua `API Client` trong `lib/core/network/`.
  - Chịu trách nhiệm chuyển đổi payload request/response sang model Dart và ném ngoại lệ đã chuẩn hóa về `Provider`.
- **Network (`lib/core/network/`)**:
  - Là nơi duy nhất cấu hình HTTP client, header mặc định, đính kèm token, timeout và xử lý lỗi mạng/HTTP tập trung.

---

## 4. Tách biệt 2 vai trò: Người chơi và Chủ sân

- Xây dựng **2 navigation shell hoàn toàn tách biệt**:
  - **Player Navigation Shell**: Phục vụ luồng Người chơi (`player_home`, `booking`, `my_bookings`, tài khoản/chuyển vai trò).
  - **Owner Navigation Shell**: Phục vụ luồng Chủ sân (`owner_schedule`, `owner_bookings`, tài khoản/chuyển vai trò).
- Tách riêng hoàn toàn các `Provider` dữ liệu của vai trò Người chơi và vai trò Chủ sân; không dùng chung state nghiệp vụ giữa hai vai trò.
- **Bắt buộc cách ly và dọn dẹp state khi chuyển vai trò hoặc đăng xuất**:
  - Reset/clear toàn bộ dữ liệu, bộ lọc, thông báo lỗi và trạng thái tạm của các Provider thuộc vai trò cũ.
  - Làm mới toàn bộ navigation stack (ví dụ gắn `ValueKey` theo vai trò cho shell hoặc xóa sạch stack điều hướng) để không rò rỉ màn hình, tab index hay dữ liệu cũ sang vai trò mới.

---

## 5. Design System đồng nhất (Phong cách hiện đại như ONTO)

- Phong cách giao diện: tối giản, hiện đại, sáng thoáng, phân cấp rõ ràng bằng bề mặt thẻ trắng nổi trên nền xám sáng.
- **Hệ màu chủ đạo** (khai báo tập trung trong `lib/core/theme/app_colors.dart`):
  - **Nền ứng dụng (Background)**: `#F4F6F8`.
  - **Bề mặt Card / Container**: `#FFFFFF`.
  - **Màu chủ đạo (Primary)**: Xanh ngọc `#10B981`.
- **Màu trạng thái sân / khung giờ** — Bắt buộc định nghĩa tập trung trong `lib/core/theme/app_colors.dart` và dùng nhất quán trên toàn ứng dụng (từ lưới đặt sân của Người chơi đến lịch sân của Chủ sân):
  - **Trống (Available)**: Nền trắng (`#FFFFFF`), viền xanh lá (`#10B981`).
  - **Đang giữ (Held)**: Màu vàng (`#F59E0B`).
  - **Đã đặt (Booked)**: Màu đỏ nhạt (`#EF4444`) hoặc xám trung tính (định nghĩa token rõ ràng trong `AppColors` theo ngữ cảnh hiển thị).
- **Bo góc (Border Radius)**:
  - Áp dụng bo góc lớn **`16px`–`20px`** (`BorderRadius.circular(16)` đến `BorderRadius.circular(20)`) cho các card, container chính, bottom sheet, dialog, ô nhập liệu và nút hành động chính.
- Không hardcode `Color(0x...)`, kích thước bo góc tùy tiện hoặc `TextStyle` lặp lại trực tiếp trong `screens/` và `widgets/`; luôn tham chiếu qua `lib/core/theme/`.

---

## 6. Best Practices Flutter / Dart & Kiểm tra chất lượng

- **`const` và `final`**:
  - Sử dụng `const` ở mức tối đa cho constructor, widget không đổi, `EdgeInsets`, `SizedBox`, `BorderRadius`, hằng số.
  - Sử dụng `final` cho mọi biến cục bộ và field không cần gán lại giá trị.
- **Kiểm tra `mounted` sau `await`**:
  - Sau mọi thao tác `await`, bắt buộc kiểm tra `if (!mounted) return;` (trong `State`) hoặc `if (!context.mounted) return;` trước khi gọi `setState`, truy cập `BuildContext`, điều hướng, hoặc hiển thị `SnackBar`/`Dialog`.
- **Quản lý vòng đời tài nguyên (`dispose`)**:
  - Luôn giải phóng toàn bộ `TextEditingController`, `ScrollController`, `PageController`, `TabController`, `AnimationController`, `FocusNode`, `Timer`, `StreamSubscription` trong `dispose()` của `State` hoặc `ChangeNotifier`.
  - Trong `ChangeNotifier`, tránh gọi `notifyListeners()` sau khi đã `dispose()`.
- **Xử lý đầy đủ 3 trạng thái Async** trên mọi màn hình và khối dữ liệu bất đồng bộ:
  1. **Loading**: Hiển thị trạng thái đang tải rõ ràng; vô hiệu hóa nút gửi trong lúc đang gọi API để tránh gửi trùng request.
  2. **Error có Retry**: Hiển thị thông báo lỗi thân thiện kèm nút **Thử lại** gọi lại hàm tải dữ liệu từ `Provider`.
  3. **Empty**: Hiển thị trạng thái rỗng rõ ràng, dễ hiểu khi danh sách sân, khung giờ hoặc đơn đặt không có dữ liệu.
- **Không hardcode URL hoặc chuỗi trạng thái**:
  - Khai báo tập trung Base URL và toàn bộ đường dẫn endpoint trong `lib/core/constants/`.
  - Dùng `enum` hoặc hằng số tập trung trong `lib/core/constants/` / `lib/models/` cho mọi trạng thái sân, trạng thái đơn đặt, vai trò người dùng; tuyệt đối không dùng chuỗi trần (magic string) để so sánh hay gửi nhận trong UI/Provider/Service.
- **Chuẩn `flutter analyze`**:
  - Mã nguồn sau mỗi lần viết hoặc sửa phải đạt **`flutter analyze` không lỗi (0 errors) và không cảnh báo (0 warnings / 0 lint issues)**.
  - Phải sửa triệt để nguyên nhân gây cảnh báo, tuyệt đối không dùng comment bỏ qua lint.
