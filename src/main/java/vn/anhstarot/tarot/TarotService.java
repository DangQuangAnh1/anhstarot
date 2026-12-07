package vn.anhstarot.tarot;

import org.hibernate.Hibernate;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.concurrent.ThreadLocalRandom;
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
@Transactional(readOnly = true)
public class TarotService {

    /** Thứ tự nhóm lá trong thư viện. */
    public static final List<String> SUIT_ORDER = List.of("Major", "Wands", "Cups", "Swords", "Pentacles");

    private static final Set<String> HERO_MINOR_NUMBERS = Set.of("Ace", "King");
    private static final Set<String> HERO_EXTRA = Set.of("queen-of-cups", "queen-of-swords");

    private final TarotCardRepository cards;
    private final JdbcClient jdbc;

    public TarotService(TarotCardRepository cards, JdbcClient jdbc) {
        this.cards = cards;
        this.jdbc = jdbc;
    }

    public record HeroCard(String slug, String nameVn, String imageUrl, String roman) { }

    public record Theme(String code, String label) { }

    public record DrawnCard(TarotCard card, String position, boolean reversed, String meaning, List<String> keywords) { }

    /** 32 lá cho dãy bài 3D ở trang chủ: 22 Ẩn chính + 4 Ace + 4 King + 2 Queen, xen kẽ cố định. */
    public List<HeroCard> heroCards() {
        List<TarotCard> all = cards.findAllByOrderByIdAsc();
        List<TarotCard> major = all.stream().filter(TarotCard::isMajor).toList();
        List<TarotCard> minor = all.stream()
                .filter(c -> !c.isMajor()
                        && (HERO_MINOR_NUMBERS.contains(c.getCardNumber()) || HERO_EXTRA.contains(c.getSlug())))
                .toList();
        List<TarotCard> mixed = new ArrayList<>();
        int m = 0;
        for (int i = 0; i < major.size(); i++) {
            mixed.add(major.get(i));
            if (i % 2 == 1 && m < minor.size()) {
                mixed.add(minor.get(m++));
            }
        }
        while (m < minor.size()) {
            mixed.add(minor.get(m++));
        }
        return mixed.stream().map(c -> new HeroCard(c.getSlug(), c.getNameVn(), c.getImageUrl(), c.getRoman())).toList();
    }

    /** Toàn bộ 78 lá, nhóm theo Ẩn chính và 4 bộ. */
    public Map<String, List<TarotCard>> library() {
        Map<String, List<TarotCard>> grouped = new LinkedHashMap<>();
        SUIT_ORDER.forEach(s -> grouped.put(s, new ArrayList<>()));
        for (TarotCard c : cards.findAllByOrderByIdAsc()) {
            grouped.get(c.isMajor() ? "Major" : c.getSuit()).add(c);
        }
        return grouped;
    }

    public Optional<TarotCard> detail(String slug) {
        Optional<TarotCard> card = cards.findBySlug(slug);
        card.ifPresent(c -> Hibernate.initialize(c.getFaqs()));
        return card;
    }

    public List<Theme> themes() {
        return jdbc.sql("SELECT code, label FROM tarot_theme ORDER BY sort_order")
                .query(Theme.class).list();
    }

    public boolean isValidTheme(String code) {
        return themes().stream().anyMatch(t -> t.code().equals(code));
    }

    public List<Integer> spreadSizes() {
        return jdbc.sql("SELECT DISTINCT spread_size FROM tarot_spread_position ORDER BY spread_size")
                .query(Integer.class).list();
    }

    public List<String> positions(int spreadSize) {
        return jdbc.sql("SELECT label FROM tarot_spread_position WHERE spread_size = ? ORDER BY position_idx")
                .param(spreadSize).query(String.class).list();
    }

    /** Rút ngẫu nhiên n lá khác nhau, mỗi lá xuôi hoặc ngược 50/50. */
    public List<DrawnCard> draw(int spreadSize, String theme) {
        List<String> labels = positions(spreadSize);
        if (labels.isEmpty()) {
            throw new IllegalArgumentException("Kiểu trải bài không tồn tại: " + spreadSize);
        }
        List<Short> ids = new ArrayList<>(cards.findAllByOrderByIdAsc().stream().map(TarotCard::getId).toList());
        Collections.shuffle(ids, ThreadLocalRandom.current());
        List<Short> picked = ids.subList(0, labels.size());

        Map<Short, TarotCard> byId = cards.findByIdIn(picked).stream()
                .collect(Collectors.toMap(TarotCard::getId, Function.identity()));
        List<DrawnCard> result = new ArrayList<>();
        for (int i = 0; i < picked.size(); i++) {
            TarotCard card = byId.get(picked.get(i));
            boolean reversed = ThreadLocalRandom.current().nextBoolean();
            result.add(new DrawnCard(card, labels.get(i), reversed,
                    card.meaning(theme, reversed), card.keywordsVn(reversed)));
        }
        return result;
    }
}
