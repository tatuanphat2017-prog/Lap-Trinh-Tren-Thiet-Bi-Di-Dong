# Phân công đồ án "App đi chợ hộ"

## Nhánh và nhiệm vụ

| Người | Nhánh | Thư mục | Nhiệm vụ code | Việc thêm |
|---|---|---|---|---|
| Phát (trưởng nhóm) | `feature/auth` | `lib/features/auth/` | Đăng ký, đăng nhập, chọn vai trò, hồ sơ cá nhân, Security Rules | Firebase, duyệt và gộp code |
| Lãng | `feature/products` | `lib/features/products/` | Trang chủ, danh mục, tìm kiếm, chi tiết sản phẩm, giỏ hàng | Dữ liệu mẫu và ảnh sản phẩm |
| Bảo | `feature/orders` | `lib/features/orders/` | Nhập địa chỉ, đặt đơn (COD), lịch sử đơn, theo dõi trạng thái | Kiểm thử cả app, ghi lỗi |
| Huy | `feature/shopper` | `lib/features/shopper/` | Đơn mới, nhận đơn, tick món đã mua, cập nhật trạng thái, thu nhập | Ghép báo cáo và slide |

`main` là bản ổn định để nộp. `develop` là nơi gộp code. Không code trực tiếp trên hai nhánh này.

## Cách làm việc

1. Chuyển sang `develop`, bấm Pull để lấy code mới nhất.
2. Tạo nhánh của mình từ `develop` (tên như bảng trên).
3. Chỉ sửa thư mục của mình. Muốn sửa `lib/models/`, `lib/main.dart` hoặc `pubspec.yaml` thì báo cả nhóm trước.
4. Commit, Push, rồi tạo Pull Request vào `develop`. Nhớ đổi ô "base" từ `main` sang `develop`.
5. Phát xem và gộp.

Chạy lần đầu: `flutter pub get` rồi `flutter run`.

## Dữ liệu dùng chung (Firestore)

| Collection | Trường | Model |
|---|---|---|
| `users` | name, phone, role (`customer` / `shopper`), gender (`male` / `female`), address | `lib/models/app_user.dart` |
| `products` | name, category, price, unit, imageUrl | `lib/models/product.dart` |
| `orders/{id}/messages` | senderId, text, createdAt | `lib/features/chat/chat_service.dart` |
| `orders` | customerId, shopperId, items, address, phone, note, total (tiền hàng), shippingFee, distanceKm, completedAt, cancelReason, status, rating, review, createdAt | `lib/models/order.dart` |

Trạng thái đơn: `pending` → `accepted` → `shopping` → `delivering` → `done` (hoặc `cancelled`).

Firestore đang khóa toàn bộ. App chưa đọc/ghi được cho đến khi có Security Rules.
