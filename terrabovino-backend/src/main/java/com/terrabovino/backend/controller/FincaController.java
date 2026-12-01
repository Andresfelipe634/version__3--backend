package com.terrabovino.backend.controller;

import com.terrabovino.backend.dto.request.FincaRequestDTO;
import com.terrabovino.backend.dto.response.FincaResponseDTO;
import com.terrabovino.backend.service.FincaService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/v1/fincas")
@CrossOrigin(origins = "*")
@RequiredArgsConstructor
public class FincaController {

    private final FincaService fincaService;

    @GetMapping
    public ResponseEntity<List<FincaResponseDTO>> listarTodas() {
        return ResponseEntity.ok(fincaService.obtenerTodas());
    }

    @GetMapping("/{id}")
    public ResponseEntity<FincaResponseDTO> obtenerPorId(@PathVariable Long id) {
        return ResponseEntity.ok(fincaService.obtenerPorId(id));
    }

    @PostMapping
    public ResponseEntity<FincaResponseDTO> crear(@Valid @RequestBody FincaRequestDTO request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(fincaService.guardar(request));
    }

    @PutMapping("/{id}")
    public ResponseEntity<FincaResponseDTO> actualizar(@PathVariable Long id, @Valid @RequestBody FincaRequestDTO request) {
        return ResponseEntity.ok(fincaService.actualizar(id, request));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> eliminar(@PathVariable Long id) {
        fincaService.eliminar(id);
        return ResponseEntity.noContent().build();
    }
}
