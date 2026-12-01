package com.terrabovino.backend.repository;

import com.terrabovino.backend.model.ProduccionLeche;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.time.LocalDate;
import java.util.List;

@Repository
public interface ProduccionLecheRepository extends JpaRepository<ProduccionLeche, Long> {
    List<ProduccionLeche> findByBovinoId(Long bovinoId);
    List<ProduccionLeche> findByFechaOrdenoBetween(LocalDate inicio, LocalDate fin);
}
