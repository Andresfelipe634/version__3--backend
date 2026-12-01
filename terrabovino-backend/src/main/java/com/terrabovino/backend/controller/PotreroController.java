package com.terrabovino.backend.controller;

import com.terrabovino.backend.model.Potrero;
import com.terrabovino.backend.repository.PotreroRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/v1/potreros")
@CrossOrigin(origins = "*")
@RequiredArgsConstructor
public class PotreroController {

    private final PotreroRepository potreroRepository;

    @GetMapping
    public ResponseEntity<List<Potrero>> listarTodos() {
        return ResponseEntity.ok(potreroRepository.findAll());
    }

    @GetMapping("/finca/{fincaId}")
    public ResponseEntity<List<Potrero>> listarPorFinca(@PathVariable Long fincaId) {
        return ResponseEntity.ok(potreroRepository.findByFincaId(fincaId));
    }

    @PostMapping
    public ResponseEntity<Potrero> crear(@RequestBody Potrero potrero) {
        return ResponseEntity.status(HttpStatus.CREATED).body(potreroRepository.save(potrero));
    }
}
