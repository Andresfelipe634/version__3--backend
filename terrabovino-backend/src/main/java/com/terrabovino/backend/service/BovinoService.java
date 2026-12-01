package com.terrabovino.backend.service;

import com.terrabovino.backend.dto.request.BovinoRequestDTO;
import com.terrabovino.backend.dto.response.BovinoResponseDTO;
import java.util.List;

public interface BovinoService {
    List<BovinoResponseDTO> obtenerTodos();
    List<BovinoResponseDTO> obtenerPorFinca(Long fincaId);
    BovinoResponseDTO obtenerPorId(Long id);
    BovinoResponseDTO guardar(BovinoRequestDTO request);
    BovinoResponseDTO actualizar(Long id, BovinoRequestDTO request);
    void eliminar(Long id);
}
