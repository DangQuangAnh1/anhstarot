package vn.anhstarot.tarot;

import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "tarot_faqs")
public class TarotFaq {

    @Id
    private Integer id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "card_id")
    private TarotCard card;

    private String questionVn;
    private String answerVn;
    private Short sortOrder;

    public Integer getId() { return id; }
    public String getQuestionVn() { return questionVn; }
    public String getAnswerVn() { return answerVn; }
    public Short getSortOrder() { return sortOrder; }
}
