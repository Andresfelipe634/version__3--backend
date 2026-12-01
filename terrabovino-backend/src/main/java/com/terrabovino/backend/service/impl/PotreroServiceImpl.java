package com.terrabovino.backend.service.impl;

import com.terrabovino.backend.dto.request.PotreroRequestDTO;
import com.terrabovino.backend.dto.response.PotreroResponseDTO;
import com.terrabovino.backend.exception.ResourceNotFoundException;
import com.terrabovino.backend.model.Finca;
import com.terrabovino.backend.model.Potrero;
import com.terrabovino.backend.repository.FincaRepository;
import com.terrabovino.backend.repository.PotreroRepository;
import com.terrabovino.backend.service.PotreroService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class PotreroServiceImpl implements PotreroService {

    private final PotreroRepository potreroRepository;
    private final FincaRepository fincaRepository;

    @Override
    @Transactional(readOnly = true)
    public List<PotreroResponseDTO> obtenerTodos() {
        return potreroRepository.findAll().stream()
                .map(this::convertirAResponseDTO)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<PotreroResponseDTO> obtenerPorFinca(Long fincaId) {
        return potreroRepository.findByFincaId(fincaId).stream()
                .map(this::convertirAResponseDTO)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional
    public PotreroResponseDTO crear(PotreroRequestDTO request) {
        Finca finca = fincaRepository.findById(request.getFincaId())
                .orElseThrow(() -> new ResourceNotFoundException("Finca no encontrada con ID: " + request.getFincaId()));

        Potrero potrero = Potrero.builder()
                .finca(finca)
                .nombre(request.getNombre())
                .codigoPotrero(request.getCodigoPotrero())
                .areaHectareas(request.getAreaHectareas())
                .tipoPasto(request.getTipoPasto())
                .capacidadBovinos(request.getCapacidadBovinos())
                .estado(request.getEstado() != null ? request.getEstado() : "Disponible")
                .observaciones(request.getObservaciones())
                .build();

        Potrero guardado = potreroRepository.save(potrero);
        return convertirAResponseDTO(guardado);
    }

    private PotreroResponseDTO convertirAResponseDTO(Potrero p) {
        return PotreroResponseDTO.builder()
                .id(p.getId())
                .fincaId(p.getFinca() != null ? p.getFinca().getId() : null)
                .nombre(p.getNombre())
                .codigoPotrero(p.getCodigoPotrero())
                .areaHectareas(p.getAreaHectareas())
                .tipoPasto(p.getTipoPasto())
                .capacidadBovinos(p.getCapacidadBovinos())
                .estado(p.getEstado())
                .observaciones(p.getObservaciones())
                .createdAt(p.getCreatedAt())
                .updatedAt(p.getUpdatedAt())
                .build();
    }
}
