-- Sửa cách ghép của V6: đoạn xuôi của nguồn phatjkk thường chỉ tả hình vẽ, nên Tổng quát xuôi
-- phải bắt đầu bằng đoạn ý nghĩa chung (để câu đầu dùng làm tóm tắt khi bói có nghĩa), rồi mới đến đoạn tả.
-- Mô tả lá bài trả về nội dung trước V6.
UPDATE tarot_cards c
  JOIN tarot_text_source o ON o.card_id = c.id AND o.orientation = 'upright' AND o.field = 'overview'
  JOIN tarot_text_source g ON g.card_id = c.id AND g.orientation = 'upright' AND g.field = 'general'
  SET c.upright_general_vn = CONCAT(o.text, '\n\n', g.text);
UPDATE tarot_cards c
  JOIN tarot_cards_backup_v6 b ON b.id = c.id
  SET c.description_vn = b.description_vn;
