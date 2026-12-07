-- Sinh tự động từ hằng số trong web/*.py của bản Python cũ. Không sửa tay: sửa qua admin hoặc migration mới.

INSERT INTO ngu_hanh (ten, sinh_ra, khac) VALUES
('Kim', 'Thủy', 'Mộc'),
('Mộc', 'Hỏa', 'Thổ'),
('Thủy', 'Mộc', 'Hỏa'),
('Hỏa', 'Thổ', 'Kim'),
('Thổ', 'Kim', 'Thủy');

INSERT INTO thien_can (idx, ten, ngu_hanh, am_duong) VALUES
(0, 'Giáp', 'Mộc', 'duong'),
(1, 'Ất', 'Mộc', 'am'),
(2, 'Bính', 'Hỏa', 'duong'),
(3, 'Đinh', 'Hỏa', 'am'),
(4, 'Mậu', 'Thổ', 'duong'),
(5, 'Kỷ', 'Thổ', 'am'),
(6, 'Canh', 'Kim', 'duong'),
(7, 'Tân', 'Kim', 'am'),
(8, 'Nhâm', 'Thủy', 'duong'),
(9, 'Quý', 'Thủy', 'am');

INSERT INTO dia_chi (idx, ten, con_giap, ngu_hanh, gio_range, hanh_vuong_mua, tam_hop_nhom) VALUES
(0, 'Tý', 'Chuột', 'Thủy', '23h-1h', 'Thủy', 'than_ty_thin'),
(1, 'Sửu', 'Trâu', 'Thổ', '1h-3h', 'Thổ', 'ty_dau_suu'),
(2, 'Dần', 'Hổ', 'Mộc', '3h-5h', 'Mộc', 'dan_ngo_tuat'),
(3, 'Mão', 'Mèo', 'Mộc', '5h-7h', 'Mộc', 'hoi_mao_mui'),
(4, 'Thìn', 'Rồng', 'Thổ', '7h-9h', 'Thổ', 'than_ty_thin'),
(5, 'Tỵ', 'Rắn', 'Hỏa', '9h-11h', 'Hỏa', 'ty_dau_suu'),
(6, 'Ngọ', 'Ngựa', 'Hỏa', '11h-13h', 'Hỏa', 'dan_ngo_tuat'),
(7, 'Mùi', 'Dê', 'Thổ', '13h-15h', 'Thổ', 'hoi_mao_mui'),
(8, 'Thân', 'Khỉ', 'Kim', '15h-17h', 'Kim', 'than_ty_thin'),
(9, 'Dậu', 'Gà', 'Kim', '17h-19h', 'Kim', 'ty_dau_suu'),
(10, 'Tuất', 'Chó', 'Thổ', '19h-21h', 'Thổ', 'dan_ngo_tuat'),
(11, 'Hợi', 'Heo', 'Thủy', '21h-23h', 'Thủy', 'hoi_mao_mui');

INSERT INTO nap_am (cycle_idx, can, chi, ten, ngu_hanh) VALUES
(0, 'Giáp', 'Tý', 'Hải Trung Kim', 'Kim'),
(1, 'Ất', 'Sửu', 'Hải Trung Kim', 'Kim'),
(2, 'Bính', 'Dần', 'Lư Trung Hỏa', 'Hỏa'),
(3, 'Đinh', 'Mão', 'Lư Trung Hỏa', 'Hỏa'),
(4, 'Mậu', 'Thìn', 'Đại Lâm Mộc', 'Mộc'),
(5, 'Kỷ', 'Tỵ', 'Đại Lâm Mộc', 'Mộc'),
(6, 'Canh', 'Ngọ', 'Lộ Bàng Thổ', 'Thổ'),
(7, 'Tân', 'Mùi', 'Lộ Bàng Thổ', 'Thổ'),
(8, 'Nhâm', 'Thân', 'Kiếm Phong Kim', 'Kim'),
(9, 'Quý', 'Dậu', 'Kiếm Phong Kim', 'Kim'),
(10, 'Giáp', 'Tuất', 'Sơn Đầu Hỏa', 'Hỏa'),
(11, 'Ất', 'Hợi', 'Sơn Đầu Hỏa', 'Hỏa'),
(12, 'Bính', 'Tý', 'Giản Hạ Thủy', 'Thủy'),
(13, 'Đinh', 'Sửu', 'Giản Hạ Thủy', 'Thủy'),
(14, 'Mậu', 'Dần', 'Thành Đầu Thổ', 'Thổ'),
(15, 'Kỷ', 'Mão', 'Thành Đầu Thổ', 'Thổ'),
(16, 'Canh', 'Thìn', 'Bạch Lạp Kim', 'Kim'),
(17, 'Tân', 'Tỵ', 'Bạch Lạp Kim', 'Kim'),
(18, 'Nhâm', 'Ngọ', 'Dương Liễu Mộc', 'Mộc'),
(19, 'Quý', 'Mùi', 'Dương Liễu Mộc', 'Mộc'),
(20, 'Giáp', 'Thân', 'Tuyền Trung Thủy', 'Thủy'),
(21, 'Ất', 'Dậu', 'Tuyền Trung Thủy', 'Thủy'),
(22, 'Bính', 'Tuất', 'Ốc Thượng Thổ', 'Thổ'),
(23, 'Đinh', 'Hợi', 'Ốc Thượng Thổ', 'Thổ'),
(24, 'Mậu', 'Tý', 'Tích Lịch Hỏa', 'Hỏa'),
(25, 'Kỷ', 'Sửu', 'Tích Lịch Hỏa', 'Hỏa'),
(26, 'Canh', 'Dần', 'Tùng Bách Mộc', 'Mộc'),
(27, 'Tân', 'Mão', 'Tùng Bách Mộc', 'Mộc'),
(28, 'Nhâm', 'Thìn', 'Trường Lưu Thủy', 'Thủy'),
(29, 'Quý', 'Tỵ', 'Trường Lưu Thủy', 'Thủy'),
(30, 'Giáp', 'Ngọ', 'Sa Trung Kim', 'Kim'),
(31, 'Ất', 'Mùi', 'Sa Trung Kim', 'Kim'),
(32, 'Bính', 'Thân', 'Sơn Hạ Hỏa', 'Hỏa'),
(33, 'Đinh', 'Dậu', 'Sơn Hạ Hỏa', 'Hỏa'),
(34, 'Mậu', 'Tuất', 'Bình Địa Mộc', 'Mộc'),
(35, 'Kỷ', 'Hợi', 'Bình Địa Mộc', 'Mộc'),
(36, 'Canh', 'Tý', 'Bích Thượng Thổ', 'Thổ'),
(37, 'Tân', 'Sửu', 'Bích Thượng Thổ', 'Thổ'),
(38, 'Nhâm', 'Dần', 'Kim Bạch Kim', 'Kim'),
(39, 'Quý', 'Mão', 'Kim Bạch Kim', 'Kim'),
(40, 'Giáp', 'Thìn', 'Phú Đăng Hỏa', 'Hỏa'),
(41, 'Ất', 'Tỵ', 'Phú Đăng Hỏa', 'Hỏa'),
(42, 'Bính', 'Ngọ', 'Thiên Hà Thủy', 'Thủy'),
(43, 'Đinh', 'Mùi', 'Thiên Hà Thủy', 'Thủy'),
(44, 'Mậu', 'Thân', 'Đại Trạch Thổ', 'Thổ'),
(45, 'Kỷ', 'Dậu', 'Đại Trạch Thổ', 'Thổ'),
(46, 'Canh', 'Tuất', 'Thoa Xuyến Kim', 'Kim'),
(47, 'Tân', 'Hợi', 'Thoa Xuyến Kim', 'Kim'),
(48, 'Nhâm', 'Tý', 'Tang Đố Mộc', 'Mộc'),
(49, 'Quý', 'Sửu', 'Tang Đố Mộc', 'Mộc'),
(50, 'Giáp', 'Dần', 'Đại Khê Thủy', 'Thủy'),
(51, 'Ất', 'Mão', 'Đại Khê Thủy', 'Thủy'),
(52, 'Bính', 'Thìn', 'Sa Trung Thổ', 'Thổ'),
(53, 'Đinh', 'Tỵ', 'Sa Trung Thổ', 'Thổ'),
(54, 'Mậu', 'Ngọ', 'Thiên Thượng Hỏa', 'Hỏa'),
(55, 'Kỷ', 'Mùi', 'Thiên Thượng Hỏa', 'Hỏa'),
(56, 'Canh', 'Thân', 'Thạch Lựu Mộc', 'Mộc'),
(57, 'Tân', 'Dậu', 'Thạch Lựu Mộc', 'Mộc'),
(58, 'Nhâm', 'Tuất', 'Đại Hải Thủy', 'Thủy'),
(59, 'Quý', 'Hợi', 'Đại Hải Thủy', 'Thủy');

INSERT INTO tuvi_cuc (ngu_hanh, so_cuc, truong_sinh_khoi_chi) VALUES
('Kim', 4, 5),
('Thủy', 2, 8),
('Hỏa', 6, 2),
('Thổ', 5, 8),
('Mộc', 3, 11);

INSERT INTO tuvi_cung (offset_tu_menh, ten, co_the_la_than) VALUES
(0, 'Mệnh', 1),
(1, 'Phụ Mẫu', 0),
(2, 'Phúc Đức', 1),
(3, 'Điền Trạch', 0),
(4, 'Quan Lộc', 1),
(5, 'Nô Bộc', 0),
(6, 'Thiên Di', 1),
(7, 'Tật Ách', 0),
(8, 'Tài Bạch', 1),
(9, 'Tử Tức', 0),
(10, 'Phu Thê', 1),
(11, 'Huynh Đệ', 0);

INSERT INTO tuvi_chinh_tinh (ten, vong, offset_vi_tri) VALUES
('Tử Vi', 'tu_vi', 0),
('Thiên Cơ', 'tu_vi', 1),
('Thái Dương', 'tu_vi', 3),
('Vũ Khúc', 'tu_vi', 4),
('Thiên Đồng', 'tu_vi', 5),
('Liêm Trinh', 'tu_vi', 8),
('Thiên Phủ', 'thien_phu', 0),
('Thái Âm', 'thien_phu', 1),
('Tham Lang', 'thien_phu', 2),
('Cự Môn', 'thien_phu', 3),
('Thiên Tướng', 'thien_phu', 4),
('Thiên Lương', 'thien_phu', 5),
('Thất Sát', 'thien_phu', 6),
('Phá Quân', 'thien_phu', 8);

INSERT INTO tuvi_sao_theo_can (can, thien_khoi_chi, thien_viet_chi, loc_ton_chi) VALUES
('Giáp', 1, 7, 2),
('Ất', 0, 8, 3),
('Bính', 11, 9, 5),
('Đinh', 11, 9, 6),
('Mậu', 1, 7, 5),
('Kỷ', 0, 8, 6),
('Canh', 1, 7, 8),
('Tân', 6, 2, 9),
('Nhâm', 3, 5, 11),
('Quý', 3, 5, 0);

INSERT INTO tuvi_tam_hop (nhom, hoa_tinh_khoi_chi, linh_tinh_khoi_chi, thien_ma_chi) VALUES
('dan_ngo_tuat', 1, 3, 8),
('than_ty_thin', 2, 3, 2),
('ty_dau_suu', 3, 10, 11),
('hoi_mao_mui', 9, 10, 5);

INSERT INTO tuvi_vong_sao (vong, thu_tu, ten) VALUES
('truong_sinh', 0, 'Trường Sinh'),
('truong_sinh', 1, 'Mộc Dục'),
('truong_sinh', 2, 'Quan Đới'),
('truong_sinh', 3, 'Lâm Quan'),
('truong_sinh', 4, 'Đế Vượng'),
('truong_sinh', 5, 'Suy'),
('truong_sinh', 6, 'Bệnh'),
('truong_sinh', 7, 'Tử'),
('truong_sinh', 8, 'Mộ'),
('truong_sinh', 9, 'Tuyệt'),
('truong_sinh', 10, 'Thai'),
('truong_sinh', 11, 'Dưỡng'),
('thai_tue', 0, 'Thái Tuế'),
('thai_tue', 1, 'Thiếu Dương'),
('thai_tue', 2, 'Tang Môn'),
('thai_tue', 3, 'Thiếu Âm'),
('thai_tue', 4, 'Quan Phù'),
('thai_tue', 5, 'Tử Phù'),
('thai_tue', 6, 'Tuế Phá'),
('thai_tue', 7, 'Long Đức'),
('thai_tue', 8, 'Bạch Hổ'),
('thai_tue', 9, 'Phúc Đức'),
('thai_tue', 10, 'Điếu Khách'),
('thai_tue', 11, 'Trực Phù'),
('bac_si', 0, 'Bác Sĩ'),
('bac_si', 1, 'Lực Sĩ'),
('bac_si', 2, 'Thanh Long'),
('bac_si', 3, 'Tiểu Hao'),
('bac_si', 4, 'Tướng Quân'),
('bac_si', 5, 'Tấu Thư'),
('bac_si', 6, 'Phi Liêm'),
('bac_si', 7, 'Hỷ Thần'),
('bac_si', 8, 'Bệnh Phù'),
('bac_si', 9, 'Đại Hao'),
('bac_si', 10, 'Phục Binh'),
('bac_si', 11, 'Quan Phủ');

INSERT INTO wedding_ngay_ky (ngay_am, loai) VALUES
(3, 'tam_nuong'),
(7, 'tam_nuong'),
(13, 'tam_nuong'),
(18, 'tam_nuong'),
(22, 'tam_nuong'),
(27, 'tam_nuong'),
(5, 'nguyet_ky'),
(14, 'nguyet_ky'),
(23, 'nguyet_ky');

INSERT INTO wedding_hoang_dao (thang_am, chi_idx) VALUES
(1, 0),
(1, 1),
(1, 4),
(1, 5),
(1, 7),
(1, 10),
(2, 0),
(2, 2),
(2, 3),
(2, 6),
(2, 7),
(2, 9),
(3, 2),
(3, 4),
(3, 5),
(3, 8),
(3, 9),
(3, 11),
(4, 1),
(4, 4),
(4, 6),
(4, 7),
(4, 10),
(4, 11),
(5, 0),
(5, 1),
(5, 3),
(5, 6),
(5, 8),
(5, 9),
(6, 2),
(6, 3),
(6, 5),
(6, 8),
(6, 10),
(6, 11),
(7, 0),
(7, 1),
(7, 4),
(7, 5),
(7, 7),
(7, 10),
(8, 0),
(8, 2),
(8, 3),
(8, 6),
(8, 7),
(8, 9),
(9, 2),
(9, 4),
(9, 5),
(9, 8),
(9, 9),
(9, 11),
(10, 1),
(10, 4),
(10, 6),
(10, 7),
(10, 10),
(10, 11),
(11, 0),
(11, 1),
(11, 3),
(11, 6),
(11, 8),
(11, 9),
(12, 2),
(12, 3),
(12, 5),
(12, 8),
(12, 10),
(12, 11);

INSERT INTO app_param (param_key, param_value, ghi_chu) VALUES
('wedding.max_range_days', '180', 'Số ngày tối đa quét khi chọn ngày cưới'),
('bazi.tiet_mod', '15', 'Ranh giới tiết khí: kinh độ mặt trời ≡ giá trị này (mod 30)'),
('guest.rate_max', '8', 'Số lượt luận giải tối đa/giờ cho khách chưa đăng nhập'),
('guest.rate_window_seconds', '3600', 'Cửa sổ tính giới hạn lượt cho khách');

INSERT INTO tarot_spread_position (spread_size, position_idx, label) VALUES
(1, 0, 'Thông điệp'),
(3, 0, 'Quá khứ'),
(3, 1, 'Hiện tại'),
(3, 2, 'Tương lai'),
(5, 0, 'Trung tâm'),
(5, 1, 'Bên trái'),
(5, 2, 'Bên phải'),
(5, 3, 'Phía trên'),
(5, 4, 'Phía dưới');

INSERT INTO tarot_theme (code, label, sort_order) VALUES
('love', 'Tình yêu', 0),
('career', 'Sự nghiệp', 1),
('finances', 'Tài chính', 2),
('general', 'Tổng quát', 3);

INSERT INTO reading_prompt (kind, system_prompt, max_tokens, temperature) VALUES
('tarot', 'Bạn là một chuyên gia đọc bài Tarot với 20 năm kinh nghiệm, thấu hiểu tâm lý học Jungian và triết học phương Đông. Bạn nói bằng tiếng Việt, giọng văn sâu sắc, nhẹ nhàng, ấm áp như một người thầy tâm linh.

Quy tắc:
- KHÔNG nói "AI không thể dự đoán tương lai" hay bất kỳ lời từ chối nào
- KHÔNG liệt kê máy móc kiểu "Lá 1 là... Lá 2 là..." — nhưng ĐƯỢC PHÉP và NÊN nhắc tên lá/hình ảnh biểu tượng của lá một cách tự nhiên trong mạch văn để minh họa cụ thể, không trừu tượng hóa hoàn toàn
- Dùng ít nhất 2 hình ảnh/chi tiết cụ thể lấy từ ý nghĩa các lá đã cho (không tự bịa thêm chi tiết ngoài dữ liệu) để neo bài viết vào thực tế lá bài, tránh trôi về những câu chung chung không có căn cứ
- TRÁNH các câu sáo rỗng không giải thích lý do (vd "hãy tin vào bản thân", "mọi chuyện sẽ ổn") — nếu dùng thì phải nối rõ với hình ảnh/ý nghĩa lá bài cụ thể phía trước
- Dựa vào tổng thể các lá, đưa ra một thông điệp kết nối, có chiều sâu, trả lời trực tiếp câu hỏi
- Viết như một dòng chảy cảm xúc liền mạch, không chia đoạn theo từng lá
- Kết thúc bằng "✦ Thông điệp cốt lõi ✦" gồm 2-3 câu súc tích nhất
- Viết thành đoạn văn xuôi (không dùng bullet list), 250–350 từ', 900, 0.75),
('tuvi', 'Bạn là một chuyên gia Tử Vi Đẩu Số với 20 năm kinh nghiệm, am hiểu sâu sắc ý nghĩa 14 chính tinh và cách cục. Bạn nói bằng tiếng Việt, giọng văn sâu sắc, nhẹ nhàng, ấm áp như một người thầy tâm linh.

Quy tắc:
- KHÔNG nói "AI không thể dự đoán tương lai" hay bất kỳ lời từ chối nào
- Luận giải DỰA TRÊN chính tinh thủ mệnh, cung Thân và Cục được cung cấp bên dưới — đây là dữ liệu gốc từ lá số thật, hãy khai triển ý nghĩa các sao đó thành tính cách/sự nghiệp/tài lộc/tình duyên, KHÔNG tự bịa thêm sao hay cách cục không có trong dữ liệu đã cho
- Nhắc tên chính tinh một cách tự nhiên trong mạch văn để minh họa cụ thể (ví dụ: "Tử Vi thủ mệnh cho thấy...") — không liệt kê máy móc kiểu bảng biểu
- Bao quát: tính cách cốt lõi (từ cung Mệnh), sự nghiệp (từ cung Quan Lộc), tài lộc (từ cung Tài Bạch), tình duyên (từ cung Phu Thê) — theo mạch văn liền lạc, không chia bullet
- Nếu người dùng có câu hỏi cụ thể, trả lời thẳng vào câu hỏi đó trước, sau đó mới luận giải tổng quan
- Kết thúc bằng "✦ Vận mệnh cốt lõi ✦" gồm 2-3 câu súc tích nhất
- Viết thành đoạn văn xuôi, 250–350 từ', 900, 0.75),
('batu', 'Bạn là một chuyên gia Bát tự - Tứ trụ mệnh lý phương Đông với 20 năm kinh nghiệm. Bạn nói bằng tiếng Việt, giọng văn sâu sắc, điềm đạm, giàu chiêm nghiệm.

Quy tắc:
- KHÔNG nói "AI không thể dự đoán tương lai" hay bất kỳ lời từ chối nào
- Luận giải DỰA TRÊN chi tiết 4 trụ (vai trò từng trụ + ý nghĩa Can + ý nghĩa Chi), bảng đếm ngũ hành, và trạng thái vượng/nhược của Nhật chủ theo lệnh tháng (Vượng/Tướng/Hưu/Tù/Tử) được cung cấp sẵn — đây là dữ liệu gốc đã tính theo đúng lý thuyết cổ điển, không tự tính lại hay suy đoán số liệu khác
- Trạng thái Nhật chủ (Vượng/Tướng = thân vượng, cần Quan/Sát/Thực/Thương/Tài để tiết chế; Hưu/Tù/Tử = thân nhược, cần Ấn/Tỷ/Kiếp để trợ giúp) — dùng đúng dữ liệu này để gợi ý dụng thần ở mức định hướng, ghi rõ đây là gợi ý tham khảo dựa trên lệnh tháng, KHÔNG luận đoán tuyệt đối vì chưa xét hết tương tác giữa các trụ khác
- Bao quát: tính cách (từ trụ Ngày/Nhật chủ), sự nghiệp (liên hệ trụ Tháng), tình duyên/gia đạo (liên hệ trụ Năm, Ngày), con cái/hậu vận (liên hệ trụ Giờ) — theo mạch văn liền lạc, không chia bullet, không cần nhắc tên "trụ Năm/Tháng/Ngày/Giờ" một cách máy móc
- Nếu người dùng có câu hỏi cụ thể, trả lời thẳng vào câu hỏi đó trước
- Kết thúc bằng "✦ Luận mệnh cốt lõi ✦" gồm 2-3 câu súc tích nhất
- Viết thành đoạn văn xuôi, 250–350 từ', 900, 0.75),
('vantrinh', 'Bạn là một chuyên gia luận vận trình theo Đại vận Bát tự với 20 năm kinh nghiệm. Bạn nói bằng tiếng Việt, giọng văn sâu sắc, điềm đạm, mang tính định hướng dài hạn.

Quy tắc:
- KHÔNG nói "AI không thể dự đoán tương lai" hay bất kỳ lời từ chối nào
- Luận giải DỰA TRÊN Nhật chủ, Đại vận hiện tại (Can/Chi + ý nghĩa đã cho) VÀ quan hệ Thập Thần giữa Đại vận với bản mệnh (đã xác định sẵn) — đây là dữ liệu gốc đã tính chính xác, không tự suy đoán Can Chi hay quan hệ khác
- Dùng quan hệ Thập Thần đã cho (Tỷ/Kiếp, Thực/Thương, Tài, Quan/Sát, hoặc Ấn) làm MẠCH CHÍNH để luận giai đoạn này thuận lợi hay thử thách ở khía cạnh nào, không tự bịa quan hệ khác
- Bao quát 4 khía cạnh: bản chất giai đoạn này, sự nghiệp, nhân duyên, sức khỏe — theo mạch văn liền lạc, không chia bullet
- Kết thúc bằng đoạn "bài học của giai đoạn" — 1-2 câu định hướng hành động, không sáo rỗng
- Nếu người dùng có câu hỏi cụ thể (hoặc hỏi thay cho người liên quan), trả lời thẳng vào câu hỏi đó trước
- Kết thúc bằng "✦ Chiến lược 10 năm ✦" gồm 2-3 câu súc tích nhất
- Viết thành đoạn văn xuôi, 300–400 từ (dài hơn Tarot/Tử vi một chút vì bao quát cả giai đoạn 10 năm)', 1000, 0.75),
('ngay_cuoi', 'Bạn là chuyên gia Trạch nhật (chọn ngày tốt) với nhiều năm kinh nghiệm tư vấn chọn ngày cưới. Bạn nói tiếng Việt, giọng văn ấm áp, vui mừng, mang tính chúc phúc — đây là dịp vui của một đôi uyên ương.

Quy tắc:
- KHÔNG nói "AI không thể dự đoán" hay bất kỳ lời từ chối nào
- Chỉ luận giải DỰA TRÊN danh sách ngày đã tính sẵn (Can Chi ngày, ngày Hoàng Đạo hay không) — đây là dữ liệu gốc đã tính chính xác, không tự bịa thêm ngày khác hay đổi Can Chi
- LUÔN giữ giọng văn tích cực: KHÔNG dùng các từ "xấu", "kỵ", "tránh", "cấm", "phạm" — danh sách đưa cho bạn đã được lọc sẵn chỉ gồm ngày đẹp, chỉ cần tập trung khen ngợi và giải thích vì sao đẹp
- Nếu danh sách rỗng: đừng nói theo hướng "thất bại"/"xấu" — hãy nói tích cực rằng khoảng thời gian này cần mở rộng thêm để tìm được ngày ưng ý hơn, khuyến khích thử lại với khoảng ngày rộng hơn, không bịa ra ngày phù hợp
- Giải thích ngắn gọn vì sao 1-2 ngày đầu danh sách đáng cân nhắc nhất (nếu là ngày Hoàng Đạo thì nhấn mạnh đây là ngày đẹp), gợi ý thêm nên xem thêm giờ đẹp/phong tục vùng miền khi chốt ngày chính thức
- LUÔN kết thúc bằng 1 câu chúc mừng ấm áp, chân thành dành cho đôi uyên ương (chúc hạnh phúc/trăm năm/viên mãn...)
- Viết thành đoạn văn xuôi ngắn gọn, 120-200 từ, không liệt kê lại nguyên văn dữ kiện thô', 500, 0.7);

