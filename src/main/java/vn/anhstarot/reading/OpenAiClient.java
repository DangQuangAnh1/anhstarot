package vn.anhstarot.reading;

import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;
import org.springframework.stereotype.Component;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.List;
import java.util.Map;

/** Gọi Chat Completions của OpenAI. Lỗi được gói thành thông báo tiếng Việt ngắn, không kèm khóa. */
@Component
public class OpenAiClient {

    private static final URI URL = URI.create("https://api.openai.com/v1/chat/completions");
    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(10)).build();
    private final ObjectMapper json = new ObjectMapper();

    public static class AiException extends RuntimeException {
        public AiException(String msg) { super(msg); }
    }

    public String chat(String apiKey, String model, String system, String user, int maxTokens, double temperature) {
        try {
            String body = json.writeValueAsString(Map.of(
                    "model", model,
                    "messages", List.of(Map.of("role", "system", "content", system), Map.of("role", "user", "content", user)),
                    "max_tokens", maxTokens,
                    "temperature", temperature));
            HttpRequest req = HttpRequest.newBuilder(URL).timeout(Duration.ofSeconds(60))
                    .header("Authorization", "Bearer " + apiKey).header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(body)).build();
            HttpResponse<String> res = http.send(req, HttpResponse.BodyHandlers.ofString());
            JsonNode root = json.readTree(res.body());
            if (res.statusCode() != 200) {
                String m = root.path("error").path("message").asText("");
                throw new AiException(switch (res.statusCode()) {
                    case 401 -> "Khóa API không hợp lệ hoặc đã bị thu hồi.";
                    case 404 -> "Không tìm thấy model \"" + model + "\" hoặc tài khoản chưa được dùng model này.";
                    case 429 -> "Đã hết hạn mức hoặc hết tiền trong tài khoản OpenAI.";
                    default -> "OpenAI báo lỗi " + res.statusCode() + (m.isBlank() ? "" : ": " + m);
                });
            }
            String text = root.path("choices").path(0).path("message").path("content").asText("");
            if (text.isBlank()) {
                throw new AiException("OpenAI trả về nội dung rỗng.");
            }
            return text.strip();
        } catch (AiException e) {
            throw e;
        } catch (java.net.http.HttpTimeoutException e) {
            throw new AiException("Hết thời gian chờ phản hồi từ OpenAI.");
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new AiException("Yêu cầu bị gián đoạn.");
        } catch (Exception e) {
            throw new AiException("Không kết nối được OpenAI.");
        }
    }
}
