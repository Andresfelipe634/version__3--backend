package com.terrabovino.backend.repository;

import com.terrabovino.backend.model.Bovino;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;
import java.util.Optional;

@Repository
public interface BovinoRepository extends JpaRepository<Bovino, Long> {
    Optional<Bovino> findByNumeroArete(String numeroArete);
    List<Bovino> findByFincaId(Long fincaId);
    List<Bovino> findByLoteId(Long loteId);
    List<Bovino> findByPotreroId(Long potreroId);
    List<Bovino> findByEstadoProductivo(String estadoProductivo);
}
