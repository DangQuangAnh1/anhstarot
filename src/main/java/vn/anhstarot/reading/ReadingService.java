package vn.anhstarot.reading;

import tools.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import vn.anhstarot.admin.SettingsService;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * Luận giải một lần rút bài Tarot. Ý nghĩa lá lấy từ DB phía server (không tin dữ liệu trình duyệt gửi lên).
 * Chưa có khóa hoặc gọi lỗi thì trả bản ghép từ ý nghĩa lá, giống bản Python cũ.
 */
@Service
public class ReadingService {

    private static final Logger log = LoggerFactory.getLogger(ReadingService.class);
    private static final Map<String, String> THEME_LABEL = Map.of("love", "tình yêu", "career", "sự nghiệp", "finances", "tài chính", "general", "tổng quát");

    public record PickedCard(int id, boolean reversed) { }

    public record Result(String text, boolean fromModel, String note) { }

    private final JdbcClient jdbc;
    private final SettingsService settings;
    private final OpenAiClient ai;
    private final ObjectMapper json = new ObjectMapper();

    public ReadingService(JdbcClient jdbc, SettingsService settings, OpenAiClient ai) {
        this.jdbc = jdbc;
        this.settings = settings;
        this.ai = ai;
    }

    public Result tarot(String question, String theme, List<PickedCard> picked) {
        List<String> positions = jdbc.sql("SELECT label FROM tarot_spread_position WHERE spread_size = ? ORDER BY position_idx")
                .param(picked.size()).query(String.class).list();
        String col = switch (theme) { case "love" -> "love"; case "career" -> "career"; case "finances" -> "finances"; default -> "general"; };
        List<String> parts = new ArrayList<>();
        List<String> meanings = new ArrayList<>();
        for (int i = 0; i < picked.size(); i++) {
            PickedCard p = picked.get(i);
            String dir = p.reversed() ? "reversed" : "upright";
            Map<String, Object> c = jdbc.sql("SELECT name_vn, " + dir + "_" + col + "_vn AS m, " + dir + "_general_vn AS g FROM tarot_cards WHERE id = ?")
                    .param(p.id()).query().singleRow();   // tên cột ghép từ hằng số, không từ người dùng
            String meaning = nz(c.get("m")).isBlank() ? nz(c.get("g")) : nz(c.get("m"));
            List<String> kws = jdbc.sql("SELECT keyword_vn FROM tarot_keywords WHERE card_id = ? AND type = ? AND keyword_vn IS NOT NULL ORDER BY sort_order LIMIT 3")
                    .params(p.id(), dir).query(String.class).list();
            parts.add(nz(c.get("name_vn")) + " (" + (p.reversed() ? "Ngược" : "Xuôi") + ", " + (i < positions.size() ? positions.get(i) : "") + "): "
                    + meaning + (kws.isEmpty() ? "" : " [" + String.join(", ", kws) + "]"));
            meanings.add(meaning);
        }
        String user = "Câu hỏi: " + question + "\nChủ đề: " + THEME_LABEL.getOrDefault(theme, "tổng quát") + "\n\n"
                + "Ngữ cảnh bài: " + String.join(" | ", parts) + "\n\n"
                + "Viết thông điệp tổng thể, liền mạch, trả lời thẳng câu hỏi. Đan xen hình ảnh/tên các lá một cách tự nhiên vào mạch văn để minh họa cụ thể, "
                + "KHÔNG liệt kê tuần tự máy móc theo kiểu \"Lá 1... Lá 2... Lá 3...\". Dệt tất cả ý nghĩa thành một câu chuyện thống nhất, nhưng phải có ít nhất 2 chi tiết cụ thể "
                + "bám sát dữ liệu ý nghĩa lá bài đã cho, tránh nói chung chung không có căn cứ.";

        Result r;
        var apiKey = settings.getSecret(SettingsService.OPENAI_KEY);
        if (apiKey.isEmpty()) {
            r = new Result(fallback(question, meanings), false, "no_key");
        } else {
            Map<String, Object> p = jdbc.sql("SELECT system_prompt, max_tokens, temperature FROM reading_prompt WHERE kind = 'tarot'").query().singleRow();
            try {
                r = new Result(ai.chat(apiKey.get(), settings.model(), nz(p.get("system_prompt")), user,
                        ((Number) p.get("max_tokens")).intValue(), ((Number) p.get("temperature")).doubleValue()), true, null);
            } catch (OpenAiClient.AiException e) {
                log.warn("Luận giải lỗi, dùng bản dự phòng: {}", e.getMessage());
                r = new Result(fallback(question, meanings), false, "error");
            }
        }
        save(question, theme, picked, r.text());
        return r;
    }

    /** Thử khóa và model bằng một yêu cầu rất ngắn. Trả null nếu ổn, ngược lại là thông báo lỗi. */
    public String test(String apiKey, String model) {
        try {
            ai.chat(apiKey, model, "Trả lời đúng một từ.", "Chào", 5, 0);
            return null;
        } catch (OpenAiClient.AiException e) {
            return e.getMessage();
        }
    }

    private void save(String question, String theme, List<PickedCard> picked, String text) {
        try {
            jdbc.sql("INSERT INTO readings (question, theme, spread, cards_json, ai_response) VALUES (?, ?, ?, ?, ?)")
                    .params(question, theme, picked.size(), json.writeValueAsString(picked), text).update();
        } catch (Exception e) {
            log.warn("Không lưu được lượt bói: {}", e.getMessage());
        }
    }

    private static String fallback(String question, List<String> meanings) {
        StringBuilder b = new StringBuilder("Về câu hỏi \"").append(question).append("\", đây là những gì các lá bài gợi ý.\n\n");
        for (String m : meanings) {
            String first = m.split("(?<=[.!?])\\s", 2)[0].strip();
            if (!first.isEmpty()) b.append(first.endsWith(".") ? first : first + ".").append(' ');
        }
        return b.toString().strip() + "\n\n✦ Thông điệp cốt lõi ✦\nHãy đọc kỹ ý nghĩa từng lá ở trên và đối chiếu với hoàn cảnh của bạn. Câu trả lời rõ nhất thường đến từ chính trực giác của bạn.";
    }

    private static String nz(Object o) { return o == null ? "" : o.toString(); }
}
