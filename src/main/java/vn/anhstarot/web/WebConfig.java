package vn.anhstarot.web;

import org.springframework.boot.web.servlet.FilterRegistrationBean;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.filter.ShallowEtagHeaderFilter;

@Configuration
public class WebConfig {

    /**
     * ETag theo nội dung cho file tĩnh và /api/cards: trình duyệt hỏi lại mỗi lần và nhận 304 khi chưa đổi.
     * Cần thiết vì mọi file trong jar có cùng Last-Modified (1980), nên không thể dựa vào ngày sửa.
     */
    @Bean
    FilterRegistrationBean<ShallowEtagHeaderFilter> cardsEtag() {
        FilterRegistrationBean<ShallowEtagHeaderFilter> r = new FilterRegistrationBean<>(new ShallowEtagHeaderFilter());
        r.addUrlPatterns("/api/cards", "/css/*", "/js/*", "/fonts/*", "/deck/*", "/deck/thumb/*", "/vendor/*", "/vendor/three/*", "/vendor/three/addons/*");
        return r;
    }
}
