package vn.anhstarot.tarot;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface TarotCardRepository extends JpaRepository<TarotCard, Short> {

    List<TarotCard> findAllByOrderByIdAsc();

    @EntityGraph(attributePaths = {"keywords"})
    Optional<TarotCard> findBySlug(String slug);

    @EntityGraph(attributePaths = {"keywords"})
    List<TarotCard> findByIdIn(List<Short> ids);
}
