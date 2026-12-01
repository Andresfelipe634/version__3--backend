package com.terrabovino.backend.repository;

import com.terrabovino.backend.model.Potrero;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface PotreroRepository extends JpaRepository<Potrero, Long> {
    List<Potrero> findByFincaId(Long fincaId);
}
