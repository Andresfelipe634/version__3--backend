package com.terrabovino.backend.service;

import com.terrabovino.backend.dto.request.LoteRequestDTO;
import com.terrabovino.backend.dto.response.LoteResponseDTO;
import java.util.List;

public interface LoteService {
    List<LoteResponseDTO> obtenerTodos();
    List<LoteResponseDTO> obtenerPorFinca(Long fincaId);
    LoteResponseDTO crear(LoteRequestDTO request);
}
