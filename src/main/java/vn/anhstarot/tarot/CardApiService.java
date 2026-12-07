package vn.anhstarot.tarot;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** Dựng dữ liệu 78 lá cho giao diện. Dữ liệu chỉ đổi khi migration hoặc admin sửa, nên giữ trong bộ nhớ sau lần đầu. */
@Service
public class CardApiService {

    private final TarotCardRepository cards;
    private volatile List<Map<String, Object>> cache;

    public CardApiService(TarotCardRepository cards) {
        this.cards = cards;
    }

    @Transactional(readOnly = true)
    public List<Map<String, Object>> all() {
        List<Map<String, Object>> c = cache;
        if (c == null) {
            c = build();
            cache = c;
        }
        return c;
    }

    public void evict() { cache = null; }

    List<Map<String, Object>> build() {
        return cards.findAllByOrderByIdAsc().stream().map(this::toMap).toList();
    }

    private Map<String, Object> toMap(TarotCard c) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("id", c.getId());
        m.put("slug", c.getSlug());
        m.put("file", c.getImageUrl() == null ? "" : c.getImageUrl().substring(c.getImageUrl().lastIndexOf('/') + 1));
        m.put("en", c.getName());
        m.put("name", c.getNameVn());
        m.put("group", c.isMajor() || c.getSuitVn() == null || c.getSuitVn().isBlank() ? c.getArcanaTypeVn() : c.getSuitVn());
        m.put("arcana", c.getArcanaTypeVn());
        m.put("element", c.getElementVn());
        m.put("astro", c.getAstrologyVn());
        m.put("desc", c.getDescriptionVn());
        m.put("up", theme(c.getUprightGeneralVn(), c.getUprightLoveVn(), c.getUprightCareerVn(), c.getUprightFinancesVn()));
        m.put("rev", theme(c.getReversedGeneralVn(), c.getReversedLoveVn(), c.getReversedCareerVn(), c.getReversedFinancesVn()));
        m.put("kwUp", c.keywordsVn(false));
        m.put("kwRev", c.keywordsVn(true));
        m.put("yn", c.getYesNoAnswerVn());
        m.put("ynx", c.getYesNoExplanationVn());
        Map<String, Object> t = new LinkedHashMap<>();
        t.put("past", c.getTimePastVn());
        t.put("present", c.getTimePresentVn());
        t.put("future", c.getTimeFutureVn());
        m.put("time", t);
        m.put("faq", c.getFaqs().stream().map(f -> Map.of("q", nz(f.getQuestionVn()), "a", nz(f.getAnswerVn()))).toList());
        return m;
    }

    private static Map<String, Object> theme(String general, String love, String career, String finances) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("general", general);
        m.put("love", love);
        m.put("career", career);
        m.put("finances", finances);
        return m;
    }

    private static String nz(String s) { return s == null ? "" : s; }
}
