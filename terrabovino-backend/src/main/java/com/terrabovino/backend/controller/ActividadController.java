package com.terrabovino.backend.controller;

import com.terrabovino.backend.model.Actividad;
import com.terrabovino.backend.repository.ActividadRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/v1/actividades")
@CrossOrigin(origins = "*")
@RequiredArgsConstructor
public class ActividadController {

    private final ActividadRepository actividadRepository;

    @GetMapping
    public ResponseEntity<List<Actividad>> listarTodas() {
        return ResponseEntity.ok(actividadRepository.findAll());
    }

    @GetMapping("/finca/{fincaId}")
    public ResponseEntity<List<Actividad>> listarPorFinca(@PathVariable Long fincaId) {
        return ResponseEntity.ok(actividadRepository.findByFincaId(fincaId));
    }

    @PostMapping
    public ResponseEntity<Actividad> crear(@RequestBody Actividad actividad) {
        return ResponseEntity.status(HttpStatus.CREATED).body(actividadRepository.save(actividad));
    }
}
