package vn.anhstarot.admin;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;

import javax.crypto.Cipher;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.Optional;

/**
 * Cài đặt chỉnh từ trang quản trị, lưu ở bảng app_settings.
 * Giá trị bí mật (khóa API) được mã hóa AES-GCM bằng APP_SECRET trong .env, nên lộ DB không lộ khóa.
 */
@Service
public class SettingsService {

    public static final String OPENAI_KEY = "openai_api_key";
    public static final String OPENAI_MODEL = "openai_model";
    public static final String DEFAULT_MODEL = "gpt-4o";
    private static final String ENC = "enc:v1:";

    private final JdbcClient jdbc;
    private final SecretKeySpec key;
    private final SecureRandom random = new SecureRandom();

    public SettingsService(JdbcClient jdbc, @Value("${app.secret:}") String secret) {
        this.jdbc = jdbc;
        this.key = secret.isBlank() ? null : new SecretKeySpec(sha256(secret), "AES");
    }

    public boolean canStoreSecrets() { return key != null; }

    public Optional<String> get(String k) {
        return jdbc.sql("SELECT value FROM app_settings WHERE `key` = ?").param(k).query(String.class).optional()
                .filter(v -> !v.isBlank());
    }

    public void set(String k, String value) {
        jdbc.sql("INSERT INTO app_settings (`key`, value) VALUES (?, ?) ON DUPLICATE KEY UPDATE value = VALUES(value)")
                .params(k, value).update();
    }

    public void delete(String k) { jdbc.sql("DELETE FROM app_settings WHERE `key` = ?").param(k).update(); }

    public void setSecret(String k, String plain) {
        if (key == null) {
            throw new IllegalStateException("Chưa cấu hình APP_SECRET trong .env nên không thể lưu khóa bí mật.");
        }
        set(k, encrypt(plain));
    }

    /** Trả khóa đã giải mã. Giá trị cũ chưa mã hóa (nếu có) vẫn đọc được. */
    public Optional<String> getSecret(String k) {
        return get(k).map(v -> v.startsWith(ENC) ? decrypt(v) : v).filter(v -> !v.isBlank());
    }

    public String model() { return get(OPENAI_MODEL).orElse(DEFAULT_MODEL); }

    private String encrypt(String plain) {
        try {
            byte[] iv = new byte[12];
            random.nextBytes(iv);
            Cipher c = Cipher.getInstance("AES/GCM/NoPadding");
            c.init(Cipher.ENCRYPT_MODE, key, new GCMParameterSpec(128, iv));
            byte[] ct = c.doFinal(plain.getBytes(StandardCharsets.UTF_8));
            return ENC + Base64.getEncoder().encodeToString(ByteBuffer.allocate(iv.length + ct.length).put(iv).put(ct).array());
        } catch (Exception e) {
            throw new IllegalStateException("Không mã hóa được.", e);
        }
    }

    private String decrypt(String stored) {
        if (key == null) {
            return "";
        }
        try {
            byte[] all = Base64.getDecoder().decode(stored.substring(ENC.length()));
            Cipher c = Cipher.getInstance("AES/GCM/NoPadding");
            c.init(Cipher.DECRYPT_MODE, key, new GCMParameterSpec(128, all, 0, 12));
            return new String(c.doFinal(all, 12, all.length - 12), StandardCharsets.UTF_8);
        } catch (Exception e) {
            return "";   // APP_SECRET đã đổi: coi như chưa có khóa, admin nhập lại
        }
    }

    private static byte[] sha256(String s) {
        try {
            return MessageDigest.getInstance("SHA-256").digest(s.getBytes(StandardCharsets.UTF_8));
        } catch (Exception e) {
            throw new IllegalStateException(e);
        }
    }
}
