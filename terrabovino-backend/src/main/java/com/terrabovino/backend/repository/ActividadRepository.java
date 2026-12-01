package com.terrabovino.backend.repository;

import com.terrabovino.backend.model.Actividad;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface ActividadRepository extends JpaRepository<Actividad, Long> {
    List<Actividad> findByFincaId(Long fincaId);
    List<Actividad> findByEstado(String estado);
}
