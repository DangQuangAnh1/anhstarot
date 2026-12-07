-- Đánh dấu lá bài đã được admin chỉnh sửa (để trang quản trị biết lá nào đã sửa). NULL = chưa từng sửa.
ALTER TABLE tarot_cards ADD COLUMN edited_at DATETIME NULL;
