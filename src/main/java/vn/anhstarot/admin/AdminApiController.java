package vn.anhstarot.admin;

import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;
import vn.anhstarot.reading.ReadingService;
import vn.anhstarot.tarot.CardApiService;

import java.security.Principal;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/** API quản trị. Mọi đường /api/admin/** đã bị SecurityConfig chặn cho người chưa đăng nhập. */
@RestController
@RequestMapping("/api/admin")
public class AdminApiController {

    /** Cột được phép sửa của tarot_cards. Mọi khóa khác trong yêu cầu bị từ chối, nên không thể sửa cột lạ. */
    private static final Set<String> CARD_FIELDS = Set.of(
            "name_vn", "description_vn",
            "upright_general_vn", "upright_love_vn", "upright_career_vn", "upright_finances_vn",
            "reversed_general_vn", "reversed_love_vn", "reversed_career_vn", "reversed_finances_vn",
            "yes_no_answer_vn", "yes_no_explanation_vn", "time_past_vn", "time_present_vn", "time_future_vn");
    private static final int MAX_TEXT = 20000;

    private final JdbcClient jdbc;
    private final CardApiService cardCache;
    private final SettingsService settings;
    private final ReadingService readings;

    public AdminApiController(JdbcClient jdbc, CardApiService cardCache, SettingsService settings, ReadingService readings) {
        this.jdbc = jdbc;
        this.cardCache = cardCache;
        this.settings = settings;
        this.readings = readings;
    }

    // ---------- Cài đặt luận giải (khóa OpenAI không bao giờ gửi ra trình duyệt) ----------

    @GetMapping("/settings")
    public Map<String, Object> settings() {
        var key = settings.getSecret(SettingsService.OPENAI_KEY);
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("model", settings.model());
        m.put("keySet", key.isPresent());
        m.put("keyHint", key.map(k -> "…" + k.substring(Math.max(0, k.length() - 4))).orElse(""));
        m.put("canStore", settings.canStoreSecrets());
        m.put("readings", jdbc.sql("SELECT COUNT(*) FROM readings").query(Long.class).single());
        m.put("readings24h", jdbc.sql("SELECT COUNT(*) FROM readings WHERE created_at >= NOW() - INTERVAL 1 DAY").query(Long.class).single());
        return m;
    }

    public record SettingsEdit(String apiKey, String model, Boolean clearKey) { }

    @PutMapping("/settings")
    public Map<String, Object> saveSettings(@RequestBody SettingsEdit in) {
        if (in.model() != null) {
            String model = in.model().strip();
            if (!model.matches("[A-Za-z0-9._:-]{2,60}")) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Tên model không hợp lệ.");
            }
            settings.set(SettingsService.OPENAI_MODEL, model);
        }
        if (Boolean.TRUE.equals(in.clearKey())) {
            settings.delete(SettingsService.OPENAI_KEY);
        } else if (in.apiKey() != null && !in.apiKey().isBlank()) {
            String k = in.apiKey().strip();
            if (k.length() < 20 || k.length() > 300 || !k.matches("\\S+")) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Khóa API không đúng định dạng.");
            }
            if (!settings.canStoreSecrets()) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Server chưa có APP_SECRET trong .env nên không lưu được khóa.");
            }
            settings.setSecret(SettingsService.OPENAI_KEY, k);
        }
        return settings();
    }

    public record TestIn(String apiKey, String model) { }

    /** Thử kết nối bằng khóa vừa nhập (chưa lưu) hoặc khóa đang lưu. */
    @PostMapping("/settings/test")
    public Map<String, Object> testSettings(@RequestBody TestIn in) {
        String key = in.apiKey() != null && !in.apiKey().isBlank() ? in.apiKey().strip() : settings.getSecret(SettingsService.OPENAI_KEY).orElse("");
        if (key.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Chưa có khóa API để thử.");
        }
        String model = in.model() != null && !in.model().isBlank() ? in.model().strip() : settings.model();
        String err = readings.test(key, model);
        return err == null ? Map.of("ok", true, "message", "Kết nối thành công với model " + model + ".") : Map.of("ok", false, "message", err);
    }

    @GetMapping("/me")
    public Map<String, Object> me(Principal p) {
        return Map.of("username", p.getName());
    }

    @GetMapping("/stats")
    public Map<String, Object> stats() {
        Map<String, Object> m = new LinkedHashMap<>();
        for (String t : List.of("tarot_cards", "tarot_keywords", "tarot_faqs", "astro_meanings", "feedback", "users", "readings", "admins")) {
            m.put(t, jdbc.sql("SELECT COUNT(*) FROM " + t).query(Long.class).single());   // tên bảng là hằng số, không đến từ người dùng
        }
        m.put("feedback_7d", jdbc.sql("SELECT COUNT(*) FROM feedback WHERE created_at >= NOW() - INTERVAL 7 DAY").query(Long.class).single());
        m.put("edited_cards", jdbc.sql("SELECT COUNT(*) FROM tarot_cards WHERE edited_at IS NOT NULL").query(Long.class).single());
        m.put("recentCards", jdbc.sql("""
                SELECT id, name_vn, name, image_url, UNIX_TIMESTAMP(edited_at) * 1000 AS updated_at FROM tarot_cards
                WHERE edited_at IS NOT NULL ORDER BY edited_at DESC LIMIT 5
                """).query().listOfRows());
        m.put("recentFeedback", jdbc.sql("SELECT id, email, message, UNIX_TIMESTAMP(created_at) * 1000 AS created_at FROM feedback ORDER BY id DESC LIMIT 4").query().listOfRows());
        return m;
    }

    // ---------- Lá bài ----------

    @GetMapping("/cards")
    public List<Map<String, Object>> cards(@RequestParam(defaultValue = "") String q) {
        return jdbc.sql("""
                SELECT id, slug, name, name_vn, IF(suit_vn IS NULL OR suit_vn = '', arcana_type_vn, suit_vn) AS grp, image_url,
                       (edited_at IS NOT NULL) AS edited
                FROM tarot_cards WHERE :q = '' OR name LIKE :like OR name_vn LIKE :like ORDER BY id
                """).param("q", q.strip()).param("like", "%" + q.strip() + "%").query().listOfRows();
    }

    @GetMapping("/cards/{id}")
    public Map<String, Object> card(@PathVariable int id) {
        Map<String, Object> c = jdbc.sql("SELECT id, slug, name, image_url, " + String.join(", ", CARD_FIELDS) + " FROM tarot_cards WHERE id = ?")
                .param(id).query().listOfRows().stream().findFirst()
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        c.put("keywords", jdbc.sql("SELECT id, type, keyword, keyword_vn FROM tarot_keywords WHERE card_id = ? ORDER BY type DESC, sort_order, id")
                .param(id).query().listOfRows());
        c.put("faqs", jdbc.sql("SELECT id, question_vn, answer_vn FROM tarot_faqs WHERE card_id = ? ORDER BY sort_order, id")
                .param(id).query().listOfRows());
        return c;
    }

    public record KeywordEdit(Integer id, String keywordVn) { }
    public record FaqEdit(Integer id, String questionVn, String answerVn) { }
    public record CardEdit(Map<String, String> fields, List<KeywordEdit> keywords, List<FaqEdit> faqs) { }

    @PutMapping("/cards/{id}")
    @Transactional
    public Map<String, Object> saveCard(@PathVariable int id, @RequestBody CardEdit in) {
        Integer exists = jdbc.sql("SELECT COUNT(*) FROM tarot_cards WHERE id = ?").param(id).query(Integer.class).single();
        if (exists == 0) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        }
        if (in.fields() != null && !in.fields().isEmpty()) {
            for (Map.Entry<String, String> e : in.fields().entrySet()) {
                if (!CARD_FIELDS.contains(e.getKey())) {
                    throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Trường không được phép sửa: " + e.getKey());
                }
                check(e.getValue(), MAX_TEXT);
            }
            String name = in.fields().get("name_vn");
            if (name != null && name.isBlank()) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Tên lá không được để trống.");
            }
            String set = String.join(", ", in.fields().keySet().stream().map(k -> k + " = :" + k).toList());   // khóa đã nằm trong whitelist
            JdbcClient.StatementSpec st = jdbc.sql("UPDATE tarot_cards SET " + set + " WHERE id = :id").param("id", id);
            for (Map.Entry<String, String> e : in.fields().entrySet()) {
                st = st.param(e.getKey(), e.getValue() == null || e.getValue().isEmpty() ? null : e.getValue());
            }
            st.update();
        }
        if (in.keywords() != null) {
            for (KeywordEdit k : in.keywords()) {
                check(k.keywordVn(), 100);
                jdbc.sql("UPDATE tarot_keywords SET keyword_vn = ? WHERE id = ? AND card_id = ?")
                        .params(k.keywordVn() == null || k.keywordVn().isBlank() ? null : k.keywordVn().strip(), k.id(), id).update();
            }
        }
        if (in.faqs() != null) {
            for (FaqEdit f : in.faqs()) {
                check(f.questionVn(), MAX_TEXT);
                check(f.answerVn(), MAX_TEXT);
                jdbc.sql("UPDATE tarot_faqs SET question_vn = ?, answer_vn = ? WHERE id = ? AND card_id = ?")
                        .params(f.questionVn(), f.answerVn(), f.id(), id).update();
            }
        }
        jdbc.sql("UPDATE tarot_cards SET edited_at = NOW() WHERE id = ?").param(id).update();
        cardCache.evict();   // trang công khai đọc lại từ DB ở lần gọi /api/cards kế tiếp
        return Map.of("ok", true);
    }

    // ---------- Góp ý ----------

    @GetMapping("/feedback")
    public List<Map<String, Object>> feedback() {
        return jdbc.sql("SELECT id, name, email, message, UNIX_TIMESTAMP(created_at) * 1000 AS created_at FROM feedback ORDER BY id DESC LIMIT 300").query().listOfRows();
    }

    @DeleteMapping("/feedback/{id}")
    public Map<String, Object> deleteFeedback(@PathVariable int id) {
        return Map.of("deleted", jdbc.sql("DELETE FROM feedback WHERE id = ?").param(id).update());
    }

    // ---------- Ý nghĩa can chi ----------

    @GetMapping("/meanings")
    public Map<String, Object> meanings(@RequestParam(defaultValue = "") String category) {
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("categories", jdbc.sql("SELECT category, COUNT(*) AS n FROM astro_meanings GROUP BY category ORDER BY category").query().listOfRows());
        out.put("items", category.isBlank() ? List.of()
                : jdbc.sql("SELECT id, category, meaning_key, label, meaning FROM astro_meanings WHERE category = ? ORDER BY sort_order, id")
                        .param(category).query().listOfRows());
        return out;
    }

    public record MeaningEdit(String label, String meaning) { }

    @PutMapping("/meanings/{id}")
    public Map<String, Object> saveMeaning(@PathVariable int id, @RequestBody MeaningEdit in) {
        check(in.label(), 150);
        check(in.meaning(), 5000);
        if (in.meaning() == null || in.meaning().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Nội dung không được để trống.");
        }
        int n = jdbc.sql("UPDATE astro_meanings SET label = ?, meaning = ? WHERE id = ?")
                .params(in.label() == null || in.label().isBlank() ? null : in.label().strip(), in.meaning(), id).update();
        if (n == 0) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        }
        return Map.of("ok", true);
    }

    // ---------- Prompt luận giải ----------

    @GetMapping("/prompts")
    public List<Map<String, Object>> prompts() {
        return jdbc.sql("SELECT kind, system_prompt, max_tokens, temperature FROM reading_prompt ORDER BY kind").query().listOfRows();
    }

    public record PromptEdit(String systemPrompt, Integer maxTokens, Double temperature) { }

    @PutMapping("/prompts/{kind}")
    public Map<String, Object> savePrompt(@PathVariable String kind, @RequestBody PromptEdit in) {
        if (in.systemPrompt() == null || in.systemPrompt().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Prompt không được để trống.");
        }
        check(in.systemPrompt(), 8000);
        if (in.maxTokens() == null || in.maxTokens() < 100 || in.maxTokens() > 4000) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "max_tokens phải từ 100 đến 4000.");
        }
        if (in.temperature() == null || in.temperature() < 0 || in.temperature() > 1.5) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "temperature phải từ 0 đến 1,5.");
        }
        int n = jdbc.sql("UPDATE reading_prompt SET system_prompt = ?, max_tokens = ?, temperature = ? WHERE kind = ?")
                .params(in.systemPrompt(), in.maxTokens(), in.temperature(), kind).update();
        if (n == 0) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        }
        return Map.of("ok", true);
    }

    /** Trả lời nhắn lỗi tiếng Việt cho giao diện, thay vì trang lỗi mặc định không có nội dung. */
    @ExceptionHandler(ResponseStatusException.class)
    public ResponseEntity<Map<String, Object>> onStatus(ResponseStatusException e) {
        String msg = e.getReason() != null ? e.getReason() : e.getStatusCode().value() == 404 ? "Không tìm thấy." : "Yêu cầu không hợp lệ.";
        return ResponseEntity.status(e.getStatusCode()).body(Map.of("error", msg));
    }

    private static void check(String s, int max) {
        if (s != null && s.length() > max) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Nội dung quá dài (tối đa " + max + " ký tự).");
        }
    }
}
