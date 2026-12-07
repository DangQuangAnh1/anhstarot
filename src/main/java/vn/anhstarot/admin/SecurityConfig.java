package vn.anhstarot.admin;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.boot.autoconfigure.condition.ConditionalOnWebApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.security.web.csrf.CookieCsrfTokenRepository;
import org.springframework.security.web.csrf.CsrfFilter;
import org.springframework.security.web.csrf.CsrfToken;
import org.springframework.security.web.csrf.CsrfTokenRequestAttributeHandler;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;

/**
 * Chỉ khu quản trị cần đăng nhập. Phần còn lại của site mở công khai như trước.
 * Giao diện admin là trang tĩnh gọi API /api/admin/**, nên CSRF dùng cookie XSRF-TOKEN gửi lại qua header X-XSRF-TOKEN.
 */
@Configuration
public class SecurityConfig {

    @Bean
    PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    UserDetailsService adminUsers(JdbcClient jdbc) {
        return login -> jdbc.sql("SELECT COALESCE(username, email) AS username, password_hash FROM admins WHERE username = :u OR email = :u")
                .param("u", login)
                .query((rs, n) -> User.withUsername(rs.getString("username")).password(rs.getString("password_hash")).roles("ADMIN").build())
                .optional()
                .orElseThrow(() -> new UsernameNotFoundException("Không có tài khoản"));
    }

    @Bean
    @ConditionalOnWebApplication
    SecurityFilterChain chain(HttpSecurity http, LoginThrottle throttle) throws Exception {
        http
            .csrf(c -> c.csrfTokenRepository(CookieCsrfTokenRepository.withHttpOnlyFalse())
                    .csrfTokenRequestHandler(new CsrfTokenRequestAttributeHandler())
                    .ignoringRequestMatchers("/api/feedback", "/api/reading"))
            .addFilterAfter(new CsrfCookieFilter(), CsrfFilter.class)
            .addFilterBefore(throttle, UsernamePasswordAuthenticationFilter.class)
            .addFilterAfter(new AdminNoStoreFilter(), CsrfFilter.class)
            .authorizeHttpRequests(a -> a
                    .requestMatchers("/admin/login", "/pages/admin-login.html", "/css/**", "/js/**", "/fonts/**", "/deck/**", "/vendor/**", "/error").permitAll()
                    .requestMatchers("/admin", "/admin/**", "/api/admin/**", "/pages/admin-*.html").hasRole("ADMIN")
                    .anyRequest().permitAll())
            .formLogin(f -> f
                    .loginPage("/admin/login")
                    .loginProcessingUrl("/admin/login")
                    .successHandler((req, res, auth) -> { throttle.reset(req.getRemoteAddr()); res.sendRedirect("/admin"); })
                    .failureHandler((req, res, ex) -> { throttle.fail(req.getRemoteAddr()); res.sendRedirect("/admin/login?error"); }))
            .logout(l -> l.logoutUrl("/admin/logout").logoutSuccessUrl("/admin/login"))
            // API trả 401 để giao diện tự chuyển về trang đăng nhập; trang HTML thì chuyển hướng thẳng
            .exceptionHandling(e -> e.authenticationEntryPoint((req, res, ex) -> {
                if (req.getRequestURI().startsWith("/api/")) {
                    res.sendError(HttpStatus.UNAUTHORIZED.value());
                } else {
                    res.sendRedirect("/admin/login");
                }
            }))
            // Tắt Cache-Control mặc định của Spring Security để ảnh, CSS, JS và /api/cards còn được trình duyệt lưu đệm
            .headers(h -> h.cacheControl(c -> c.disable()));
        return http.build();
    }

    /** Ép Spring ghi cookie XSRF-TOKEN (mặc định chỉ ghi khi token được đọc). */
    static class CsrfCookieFilter extends OncePerRequestFilter {
        @Override
        protected void doFilterInternal(HttpServletRequest req, HttpServletResponse res, FilterChain chain)
                throws ServletException, IOException {
            CsrfToken token = (CsrfToken) req.getAttribute(CsrfToken.class.getName());
            if (token != null) {
                token.getToken();
            }
            chain.doFilter(req, res);
        }
    }

    /** Dữ liệu quản trị không được lưu đệm. */
    static class AdminNoStoreFilter extends OncePerRequestFilter {
        @Override
        protected void doFilterInternal(HttpServletRequest req, HttpServletResponse res, FilterChain chain)
                throws ServletException, IOException {
            String uri = req.getRequestURI();
            if (uri.startsWith("/admin") || uri.startsWith("/api/admin") || uri.startsWith("/pages/admin-")) {
                res.setHeader("Cache-Control", "no-store");
            }
            chain.doFilter(req, res);
        }
    }
}
