package vn.anhstarot.admin;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.time.Duration;
import java.util.concurrent.ConcurrentHashMap;

/** Chặn đoán mật khẩu: quá MAX lần sai từ một địa chỉ trong WINDOW thì từ chối đăng nhập đến hết thời gian đó. */
@Component
@org.springframework.boot.autoconfigure.condition.ConditionalOnWebApplication
public class LoginThrottle extends OncePerRequestFilter {

    static final int MAX = 8;
    static final Duration WINDOW = Duration.ofMinutes(15);

    private record Entry(int count, long since) { }

    private final ConcurrentHashMap<String, Entry> hits = new ConcurrentHashMap<>();

    boolean blocked(String ip) {
        Entry e = hits.get(ip);
        if (e == null) {
            return false;
        }
        if (System.currentTimeMillis() - e.since() > WINDOW.toMillis()) {
            hits.remove(ip);
            return false;
        }
        return e.count() >= MAX;
    }

    void fail(String ip) {
        long now = System.currentTimeMillis();
        hits.merge(ip, new Entry(1, now), (old, n) ->
                now - old.since() > WINDOW.toMillis() ? n : new Entry(old.count() + 1, old.since()));
    }

    void reset(String ip) {
        hits.remove(ip);
    }

    @Override
    protected void doFilterInternal(HttpServletRequest req, HttpServletResponse res, FilterChain chain)
            throws ServletException, IOException {
        if ("POST".equals(req.getMethod()) && "/admin/login".equals(req.getRequestURI()) && blocked(req.getRemoteAddr())) {
            res.sendRedirect("/admin/login?locked");
            return;
        }
        chain.doFilter(req, res);
    }
}
