package com.terrabovino.backend.service;

import com.terrabovino.backend.dto.request.ProduccionLecheRequestDTO;
import com.terrabovino.backend.dto.response.ProduccionLecheResponseDTO;
import java.util.List;

public interface ProduccionLecheService {
    List<ProduccionLecheResponseDTO> obtenerTodas();
    List<ProduccionLecheResponseDTO> obtenerPorBovino(Long bovinoId);
    ProduccionLecheResponseDTO registrarProduccion(ProduccionLecheRequestDTO request);
}
