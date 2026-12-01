package com.terrabovino.backend.controller;

import com.terrabovino.backend.model.ProduccionLeche;
import com.terrabovino.backend.repository.ProduccionLecheRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/v1/produccion-leche")
@CrossOrigin(origins = "*")
@RequiredArgsConstructor
public class ProduccionLecheController {

    private final ProduccionLecheRepository produccionLecheRepository;

    @GetMapping
    public ResponseEntity<List<ProduccionLeche>> listarTodas() {
        return ResponseEntity.ok(produccionLecheRepository.findAll());
    }

    @GetMapping("/bovino/{bovinoId}")
    public ResponseEntity<List<ProduccionLeche>> listarPorBovino(@PathVariable Long bovinoId) {
        return ResponseEntity.ok(produccionLecheRepository.findByBovinoId(bovinoId));
    }

    @PostMapping
    public ResponseEntity<ProduccionLeche> registrar(@RequestBody ProduccionLeche registro) {
        if (registro.getLitrosTotal() == null && registro.getLitrosManana() != null && registro.getLitrosTarde() != null) {
            registro.setLitrosTotal(registro.getLitrosManana().add(registro.getLitrosTarde()));
        }
        return ResponseEntity.status(HttpStatus.CREATED).body(produccionLecheRepository.save(registro));
    }
}
