package vn.anhstarot.web;

import org.springframework.core.io.ClassPathResource;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RestController;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.HexFormat;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Các trang giao diện là file HTML tĩnh trong static/pages. Controller trả nội dung kèm ETag theo nội dung,
 * để trình duyệt luôn hỏi lại và nhận 304 khi chưa đổi (file trong jar đều mang Last-Modified 1980 nên không dựa vào ngày sửa được).
 * Khu /admin/** được SecurityConfig yêu cầu đăng nhập, trừ trang đăng nhập.
 */
@RestController
public class PageController {

    private record Page(byte[] body, String etag) { }

    private final Map<String, Page> pages = new ConcurrentHashMap<>();

    @GetMapping("/")
    public ResponseEntity<byte[]> home(@RequestHeader(value = "If-None-Match", required = false) String inm) { return serve("index", inm); }

    @GetMapping("/tarot")
    public ResponseEntity<byte[]> tarot(@RequestHeader(value = "If-None-Match", required = false) String inm) { return serve("tarot", inm); }

    @GetMapping("/cards")
    public ResponseEntity<byte[]> cards(@RequestHeader(value = "If-None-Match", required = false) String inm) { return serve("cards", inm); }

    /** /card?id=18 và /cards/the-moon cùng dùng một trang; script đọc id hoặc slug. */
    @GetMapping({"/card", "/cards/{slug}"})
    public ResponseEntity<byte[]> card(@RequestHeader(value = "If-None-Match", required = false) String inm) { return serve("card", inm); }

    @GetMapping("/phuong-dong")
    public ResponseEntity<byte[]> east(@RequestHeader(value = "If-None-Match", required = false) String inm) { return serve("phuong-dong", inm); }

    @GetMapping("/lich-su")
    public ResponseEntity<byte[]> history(@RequestHeader(value = "If-None-Match", required = false) String inm) { return serve("lich-su", inm); }

    @GetMapping("/login")
    public ResponseEntity<byte[]> login(@RequestHeader(value = "If-None-Match", required = false) String inm) { return serve("login", inm); }

    @GetMapping("/thong-tin")
    public ResponseEntity<byte[]> info(@RequestHeader(value = "If-None-Match", required = false) String inm) { return serve("info", inm); }

    @GetMapping("/admin")
    public ResponseEntity<byte[]> adminHome(@RequestHeader(value = "If-None-Match", required = false) String inm) { return serve("admin-index", inm); }

    @GetMapping("/admin/login")
    public ResponseEntity<byte[]> adminLogin(@RequestHeader(value = "If-None-Match", required = false) String inm) { return serve("admin-login", inm); }

    @GetMapping("/admin/cards")
    public ResponseEntity<byte[]> adminCards(@RequestHeader(value = "If-None-Match", required = false) String inm) { return serve("admin-cards", inm); }

    @GetMapping("/admin/feedback")
    public ResponseEntity<byte[]> adminFeedback(@RequestHeader(value = "If-None-Match", required = false) String inm) { return serve("admin-feedback", inm); }

    @GetMapping("/admin/content")
    public ResponseEntity<byte[]> adminContent(@RequestHeader(value = "If-None-Match", required = false) String inm) { return serve("admin-content", inm); }

    @GetMapping("/admin/settings")
    public ResponseEntity<byte[]> adminSettings(@RequestHeader(value = "If-None-Match", required = false) String inm) { return serve("admin-settings", inm); }

    private ResponseEntity<byte[]> serve(String name, String ifNoneMatch) {
        Page p = pages.computeIfAbsent(name, PageController::load);
        if (p.etag().equals(ifNoneMatch)) {
            return ResponseEntity.status(HttpStatus.NOT_MODIFIED).eTag(p.etag()).cacheControl(CacheControl.noCache()).build();
        }
        return ResponseEntity.ok().contentType(new MediaType("text", "html", StandardCharsets.UTF_8))
                .cacheControl(CacheControl.noCache()).eTag(p.etag()).body(p.body());
    }

    private static Page load(String name) {
        try (var in = new ClassPathResource("static/pages/" + name + ".html").getInputStream()) {
            byte[] body = in.readAllBytes();
            String hash = HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(body), 0, 12);
            return new Page(body, "\"" + hash + "\"");
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        } catch (java.security.NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }
}
