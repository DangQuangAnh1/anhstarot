package vn.anhstarot.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import vn.anhstarot.tarot.CardApiService;

import java.util.List;
import java.util.Map;

@RestController
public class ApiController {

    private final CardApiService cards;
    private final JdbcClient jdbc;

    public ApiController(CardApiService cards, JdbcClient jdbc) {
        this.cards = cards;
        this.jdbc = jdbc;
    }

    @GetMapping("/api/cards")
    public ResponseEntity<List<Map<String, Object>>> cards() {
        // Luôn hỏi lại server (ETag trả 304 nếu chưa đổi) để nội dung admin vừa sửa hiện ngay cho người dùng
        return ResponseEntity.ok().cacheControl(CacheControl.noCache()).body(cards.all());
    }

    public record FeedbackIn(@Size(max = 40) String type, @NotBlank @Size(min = 10, max = 1000) String message, @Size(max = 190) String email) { }

    @PostMapping("/api/feedback")
    public ResponseEntity<Map<String, Object>> feedback(@Valid @RequestBody FeedbackIn in) {
        String email = in.email() == null ? "" : in.email().strip();
        if (!email.isEmpty() && !email.matches("^\\S+@\\S+\\.\\S+$")) {
            return ResponseEntity.badRequest().body(Map.of("error", "Email chưa đúng định dạng."));
        }
        String type = in.type() == null || in.type().isBlank() ? "Khác" : in.type().strip();
        jdbc.sql("INSERT INTO feedback (email, message) VALUES (?, ?)")
                .params(email.isEmpty() ? null : email, "[" + type + "] " + in.message().strip()).update();
        return ResponseEntity.ok(Map.of("ok", true));
    }
}
