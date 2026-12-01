package com.terrabovino.backend.repository;

import com.terrabovino.backend.model.Finca;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface FincaRepository extends JpaRepository<Finca, Long> {
    List<Finca> findByEstado(String estado);
}
