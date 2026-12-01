package com.terrabovino.backend.service;

import com.terrabovino.backend.dto.request.FincaRequestDTO;
import com.terrabovino.backend.dto.response.FincaResponseDTO;
import java.util.List;

public interface FincaService {
    List<FincaResponseDTO> obtenerTodas();
    FincaResponseDTO obtenerPorId(Long id);
    FincaResponseDTO guardar(FincaRequestDTO request);
    FincaResponseDTO actualizar(Long id, FincaRequestDTO request);
    void eliminar(Long id);
}
