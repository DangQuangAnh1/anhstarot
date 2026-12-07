package vn.anhstarot.tarot;

import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
import jakarta.persistence.OrderBy;
import jakarta.persistence.Table;

import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "tarot_cards")
public class TarotCard {

    @Id
    private Short id;
    private String slug;
    private String name;
    private String nameVn;
    private String arcanaType;
    private String arcanaTypeVn;
    private String suit;
    private String suitVn;
    private String cardNumber;
    private String cardNumberVn;
    private String astrologyVn;
    private String elementVn;
    private String imageUrl;
    private String descriptionVn;

    private String uprightGeneralVn;
    private String uprightLoveVn;
    private String uprightCareerVn;
    private String uprightFinancesVn;
    private String reversedGeneralVn;
    private String reversedLoveVn;
    private String reversedCareerVn;
    private String reversedFinancesVn;

    private String yesNoAnswerVn;
    private String yesNoExplanationVn;
    private String timePastVn;
    private String timePresentVn;
    private String timeFutureVn;

    @OneToMany(mappedBy = "card", fetch = FetchType.LAZY)
    @OrderBy("sortOrder ASC")
    private List<TarotKeyword> keywords = new ArrayList<>();

    @OneToMany(mappedBy = "card", fetch = FetchType.LAZY)
    @OrderBy("sortOrder ASC")
    private List<TarotFaq> faqs = new ArrayList<>();

    public boolean isMajor() {
        return "Major".equals(arcanaType);
    }

    /** Ý nghĩa theo chủ đề (general/love/career/finances) và chiều lá. */
    public String meaning(String theme, boolean reversed) {
        String value = switch (theme == null ? "general" : theme) {
            case "love" -> reversed ? reversedLoveVn : uprightLoveVn;
            case "career" -> reversed ? reversedCareerVn : uprightCareerVn;
            case "finances" -> reversed ? reversedFinancesVn : uprightFinancesVn;
            default -> reversed ? reversedGeneralVn : uprightGeneralVn;
        };
        if (value == null || value.isBlank()) {
            return reversed ? reversedGeneralVn : uprightGeneralVn;
        }
        return value;
    }

    public List<String> keywordsVn(boolean reversed) {
        String type = reversed ? "reversed" : "upright";
        return keywords.stream()
                .filter(k -> type.equals(k.getType()) && k.getKeywordVn() != null && !k.getKeywordVn().isBlank())
                .map(TarotKeyword::getKeywordVn)
                .toList();
    }

    /** Ảnh nhỏ 300px cho lưới bộ bài (static/deck/thumb). */
    public String getThumbUrl() {
        return imageUrl == null ? null : imageUrl.replace("/deck/", "/deck/thumb/");
    }

    /** Số La Mã của lá Ẩn chính (0 = "0"), rỗng với Ẩn phụ. */
    public String getRoman() {
        if (!isMajor() || id == null) {
            return "";
        }
        String[] r = {"0", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII",
            "XIV", "XV", "XVI", "XVII", "XVIII", "XIX", "XX", "XXI"};
        return id < r.length ? r[id] : "";
    }

    public Short getId() { return id; }
    public String getSlug() { return slug; }
    public String getName() { return name; }
    public String getNameVn() { return nameVn; }
    public String getArcanaType() { return arcanaType; }
    public String getArcanaTypeVn() { return arcanaTypeVn; }
    public String getSuit() { return suit; }
    public String getSuitVn() { return suitVn; }
    public String getCardNumber() { return cardNumber; }
    public String getCardNumberVn() { return cardNumberVn; }
    public String getAstrologyVn() { return astrologyVn; }
    public String getElementVn() { return elementVn; }
    public String getImageUrl() { return imageUrl; }
    public String getDescriptionVn() { return descriptionVn; }
    public String getUprightGeneralVn() { return uprightGeneralVn; }
    public String getUprightLoveVn() { return uprightLoveVn; }
    public String getUprightCareerVn() { return uprightCareerVn; }
    public String getUprightFinancesVn() { return uprightFinancesVn; }
    public String getReversedGeneralVn() { return reversedGeneralVn; }
    public String getReversedLoveVn() { return reversedLoveVn; }
    public String getReversedCareerVn() { return reversedCareerVn; }
    public String getReversedFinancesVn() { return reversedFinancesVn; }
    public String getYesNoAnswerVn() { return yesNoAnswerVn; }
    public String getYesNoExplanationVn() { return yesNoExplanationVn; }
    public String getTimePastVn() { return timePastVn; }
    public String getTimePresentVn() { return timePresentVn; }
    public String getTimeFutureVn() { return timeFutureVn; }
    public List<TarotKeyword> getKeywords() { return keywords; }
    public List<TarotFaq> getFaqs() { return faqs; }
}
