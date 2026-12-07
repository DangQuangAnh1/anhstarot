package vn.anhstarot.tarot;

import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "tarot_keywords")
public class TarotKeyword {

    @Id
    private Integer id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "card_id")
    private TarotCard card;

    private String type;
    private String keyword;
    private String keywordVn;
    private Short sortOrder;

    public Integer getId() { return id; }
    public String getType() { return type; }
    public String getKeyword() { return keyword; }
    public String getKeywordVn() { return keywordVn; }
    public Short getSortOrder() { return sortOrder; }
}
