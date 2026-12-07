# AnhsTarot: hệ thiết kế

Nguồn sự thật cho giao diện. Giá trị lấy từ `src/main/resources/static/css/site.css`. Đổi ở đây thì đổi cả CSS, và ngược lại.

## Hướng
Bàn bói trong đêm: tối, ấm, tĩnh, bài là nhân vật duy nhất. Mỗi trang chính có tối đa một cảnh 3D nặng, luôn có bản 2D dự phòng.

## Màu (một nền, một chữ, một nhấn)
| Token | Giá trị | Dùng cho |
|---|---|---|
| `--canvas` | `#0b0c0b` | Nền trang |
| `--felt` | `#16231c` | Mặt bàn, vùng cảnh 3D |
| `--ink` | `rgb(236 228 210)` | Chữ chính, nút đặc. Lấy từ viền giấy lá bài |
| `--gold` | `#e3b93c` | Màu nhấn duy nhất: số La Mã, vị trí lá, công tắc 3D đang bật |
Thứ bậc chữ bằng độ trong của `--ink`: 100, 80, 64, 44%. Đường kẻ 12%, khối nổi 5%. Chỉ có chế độ tối. Không thêm màu mới.

## Chữ
- Tiêu đề: Playfair Display 400 (có đủ dấu tiếng Việt). Thân và nút: Inter.
- Cỡ: trang `clamp(44px, 6vw, 88px)` dòng 1,05; mục `clamp(32px, 3.8vw, 52px)`; thân 16 đến 17px dòng 1,65; nhãn 12px chữ hoa cách chữ .2em.
- Cách chữ tiêu đề −0,03em. Nhấn mạnh bằng 1 đến 2 chữ nghiêng màu nhạt, không in đậm.
- Cấm Libre Caslon Display và mọi font thiếu glyph tiếng Việt.

## Thành phần
- Nút chính: viên đặc màu `--ink`, mũi tên trong vòng tròn tối, hover xoay −45°. Nút phụ: viền. Nút tiện ích và nav: kính (nền trắng 6%, viền 14%, mờ 16px).
- Chip chọn: viên viền, đang chọn thì đặc màu `--ink`. Mục tiêu cảm ứng tối thiểu 44px.
- Thẻ lá: tỉ lệ 300:517, bo 6px, tên Playfair, số La Mã nghiêng màu vàng.
- Bo góc: nút tròn hẳn, khối nổi 22px, lá bài 6 đến 10px.
- Hạt giấy phủ toàn trang, độ đậm 7%, chế độ overlay.

## Chuyển động
Ease ra `cubic-bezier(.22, 1, .36, 1)`. Hover 0,2s. Vào trang 0,9s, mỗi phần tử cách nhau 0,11s, mờ rồi nét dần. Cảnh 3D làm mượt bằng damp. Có nhánh `prefers-reduced-motion`. Nội dung phải hiện được khi JS lỗi (đã có chốt 2,8s).

## 3D
- Three.js r160 chạy từ `/vendor/three`, không CDN. Một cảnh nặng mỗi trang, tạm dừng khi ra khỏi màn hình.
- Ảnh trong cảnh dùng thumbnail 300px, chỉ nạp bản 640px cho lá đang xem gần.
- Công tắc **3D** trên menu bật hoặc tắt toàn bộ cảnh (Chế độ nhẹ), lưu trong `localStorage`.
- Điện thoại: giảm đổ bóng, bỏ nghiêng theo con trỏ.

## Nội dung (đã chốt)
Không nhắc AI, OpenAI hay ChatGPT ở chỗ người dùng nhìn thấy. Không hứa tuyệt đối về quyền riêng tư. Ảnh Rider–Waite (1909) ghi nguồn ở chân trang.

## Trang quản trị (`/admin`)
Công cụ làm việc, không phải trang trình diễn, nên có quy ước riêng (xem `static/css/admin.css`):
- Chữ Inter 14 đến 15px, tiêu đề 24 đến 26px đậm vừa. Không dùng cỡ chữ serif lớn của trang công khai. Playfair chỉ cho logo.
- Thanh bên trái cố định (thu thành thanh ngang trên điện thoại). Một việc chính mỗi trang.
- Ô nhập nhiều dòng tự giãn theo nội dung, không có thanh cuộn lồng nhau.
- Ô đã sửa viền vàng, tab có thay đổi có chấm vàng, thanh Lưu cố định ở đáy và hỗ trợ Ctrl+S. Mỗi ô có "Hoàn lại bản cũ".
- Mọi thao tác xóa hoặc bỏ thay đổi dùng hộp thoại xác nhận, không dùng kiểu bấm hai lần.
- Thời gian API trả dạng mili giây từ 1970 để không lệch múi giờ.
- Tạo hoặc đổi mật khẩu admin bằng `./create-admin.sh`, mật khẩu không nằm trong code hay file cấu hình.
