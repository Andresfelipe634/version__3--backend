package com.terrabovino.backend.service;

import com.terrabovino.backend.dto.request.PotreroRequestDTO;
import com.terrabovino.backend.dto.response.PotreroResponseDTO;
import java.util.List;

public interface PotreroService {
    List<PotreroResponseDTO> obtenerTodos();
    List<PotreroResponseDTO> obtenerPorFinca(Long fincaId);
    PotreroResponseDTO crear(PotreroRequestDTO request);
}
