package com.terrabovino.backend.controller;

import com.terrabovino.backend.model.Lote;
import com.terrabovino.backend.repository.LoteRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/v1/lotes")
@CrossOrigin(origins = "*")
@RequiredArgsConstructor
public class LoteController {

    private final LoteRepository loteRepository;

    @GetMapping
    public ResponseEntity<List<Lote>> listarTodos() {
        return ResponseEntity.ok(loteRepository.findAll());
    }

    @GetMapping("/finca/{fincaId}")
    public ResponseEntity<List<Lote>> listarPorFinca(@PathVariable Long fincaId) {
        return ResponseEntity.ok(loteRepository.findByFincaId(fincaId));
    }

    @PostMapping
    public ResponseEntity<Lote> crear(@RequestBody Lote lote) {
        return ResponseEntity.status(HttpStatus.CREATED).body(loteRepository.save(lote));
    }
}
