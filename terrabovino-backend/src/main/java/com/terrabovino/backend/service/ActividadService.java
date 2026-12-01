package com.terrabovino.backend.service;

import com.terrabovino.backend.dto.request.ActividadRequestDTO;
import com.terrabovino.backend.dto.response.ActividadResponseDTO;
import java.util.List;

public interface ActividadService {
    List<ActividadResponseDTO> obtenerTodas();
    List<ActividadResponseDTO> obtenerPorFinca(Long fincaId);
    ActividadResponseDTO crear(ActividadRequestDTO request);
}
