package vn.anhstarot.admin;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.context.ConfigurableApplicationContext;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

/**
 * Tạo hoặc đổi mật khẩu admin từ dòng lệnh, xem create-admin.sh.
 * Mật khẩu chỉ đi qua biến môi trường ADMIN_PASSWORD, không nằm trong code, file cấu hình hay log.
 */
@Component
public class AdminCreateRunner implements ApplicationRunner {

    private final JdbcClient jdbc;
    private final PasswordEncoder encoder;
    private final ConfigurableApplicationContext ctx;
    private final String username;
    private final String email;

    public AdminCreateRunner(JdbcClient jdbc, PasswordEncoder encoder, ConfigurableApplicationContext ctx,
                             @Value("${admin.create:}") String username, @Value("${admin.email:}") String email) {
        this.jdbc = jdbc;
        this.encoder = encoder;
        this.ctx = ctx;
        this.username = username.strip();
        this.email = email.strip();
    }

    @Override
    public void run(ApplicationArguments args) {
        if (username.isEmpty()) {
            return;
        }
        String password = System.getenv("ADMIN_PASSWORD");
        if (!username.matches("[A-Za-z0-9._-]{3,64}")) {
            fail("Tên đăng nhập chỉ gồm chữ, số, dấu chấm, gạch dưới, gạch ngang (3 đến 64 ký tự).");
        }
        if (password == null || password.length() < 10) {
            fail("Mật khẩu phải có ít nhất 10 ký tự (truyền qua biến môi trường ADMIN_PASSWORD).");
        }
        String mail = email.isEmpty() ? username + "@admin.local" : email;
        jdbc.sql("""
                INSERT INTO admins (username, email, name, password_hash) VALUES (?, ?, ?, ?)
                ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash)
                """).params(username, mail, username, encoder.encode(password)).update();
        System.out.println("Đã tạo hoặc cập nhật admin: " + username);
        ctx.close();
        System.exit(0);
    }

    private void fail(String msg) {
        System.err.println(msg);
        ctx.close();
        System.exit(2);
    }
}
