package vn.anhstarot.reading;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentLinkedDeque;

@RestController
public class ReadingController {

    public record CardIn(Integer id, Boolean reversed) { }
    public record ReadingIn(String question, String theme, List<CardIn> cards) { }

    private final ReadingService readings;
    private final JdbcClient jdbc;
    private final ConcurrentHashMap<String, ConcurrentLinkedDeque<Long>> hits = new ConcurrentHashMap<>();

    public ReadingController(ReadingService readings, JdbcClient jdbc) {
        this.readings = readings;
        this.jdbc = jdbc;
    }

    @PostMapping("/api/reading")
    public ResponseEntity<Map<String, Object>> tarot(@RequestBody ReadingIn in, HttpServletRequest req) {
        String q = in.question() == null ? "" : in.question().strip();
        if (q.length() < 5 || q.length() > 500) {
            return bad("Câu hỏi cần từ 5 đến 500 ký tự.");
        }
        String theme = in.theme() == null ? "general" : in.theme();
        if (jdbc.sql("SELECT COUNT(*) FROM tarot_theme WHERE code = ?").param(theme).query(Integer.class).single() == 0) {
            return bad("Chủ đề không hợp lệ.");
        }
        List<CardIn> cards = in.cards() == null ? List.of() : in.cards();
        if (!List.of(1, 3, 5).contains(cards.size())) {
            return bad("Số lá phải là 1, 3 hoặc 5.");
        }
        var ids = new HashSet<Integer>();
        for (CardIn c : cards) {
            if (c.id() == null || c.id() < 0 || c.id() > 77 || !ids.add(c.id())) {
                return bad("Danh sách lá bài không hợp lệ.");
            }
        }
        if (!allow(req.getRemoteAddr())) {
            return ResponseEntity.status(429).body(Map.of("error", "Bạn đã xem khá nhiều lượt trong một giờ qua. Vui lòng thử lại sau."));
        }
        var r = readings.tarot(q, theme, cards.stream().map(c -> new ReadingService.PickedCard(c.id(), Boolean.TRUE.equals(c.reversed()))).toList());
        // Không cho người xem biết nguồn luận giải; chỉ báo khi đang dùng bản rút gọn.
        return ResponseEntity.ok(Map.of("text", r.text(), "full", r.fromModel()));
    }

    /** Giới hạn lượt theo địa chỉ IP, đọc từ app_param (guest.rate_max trong guest.rate_window_seconds). */
    private boolean allow(String ip) {
        int max = param("guest.rate_max", 8), window = param("guest.rate_window_seconds", 3600);
        long now = System.currentTimeMillis(), from = now - window * 1000L;
        var q = hits.computeIfAbsent(ip, k -> new ConcurrentLinkedDeque<>());
        synchronized (q) {
            while (!q.isEmpty() && q.peekFirst() < from) q.pollFirst();
            if (q.size() >= max) return false;
            q.addLast(now);
            return true;
        }
    }

    private int param(String k, int def) {
        return jdbc.sql("SELECT param_value FROM app_param WHERE param_key = ?").param(k).query(String.class).optional()
                .map(v -> { try { return Integer.parseInt(v.strip()); } catch (NumberFormatException e) { return def; } }).orElse(def);
    }

    private static ResponseEntity<Map<String, Object>> bad(String msg) {
        return ResponseEntity.badRequest().body(Map.of("error", msg));
    }
}
