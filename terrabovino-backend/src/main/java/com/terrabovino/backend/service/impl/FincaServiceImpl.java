package com.terrabovino.backend.service.impl;

import com.terrabovino.backend.dto.request.FincaRequestDTO;
import com.terrabovino.backend.dto.response.FincaResponseDTO;
import com.terrabovino.backend.model.Finca;
import com.terrabovino.backend.repository.FincaRepository;
import com.terrabovino.backend.service.FincaService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional
public class FincaServiceImpl implements FincaService {

    private final FincaRepository fincaRepository;

    @Override
    @Transactional(readOnly = true)
    public List<FincaResponseDTO> obtenerTodas() {
        return fincaRepository.findAll().stream()
                .map(this::convertirAResponseDTO)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public FincaResponseDTO obtenerPorId(Long id) {
        Finca finca = fincaRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Finca no encontrada con ID: " + id));
        return convertirAResponseDTO(finca);
    }

    @Override
    public FincaResponseDTO guardar(FincaRequestDTO request) {
        Finca finca = Finca.builder()
                .nombre(request.getNombre())
                .municipio(request.getMunicipio())
                .areaHectareas(request.getAreaHectareas())
                .proposito(request.getProposito())
                .responsable(request.getResponsable())
                .estado(request.getEstado() != null ? request.getEstado() : "Activa")
                .build();
        return convertirAResponseDTO(fincaRepository.save(finca));
    }

    @Override
    public FincaResponseDTO actualizar(Long id, FincaRequestDTO request) {
        Finca finca = fincaRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Finca no encontrada con ID: " + id));
        finca.setNombre(request.getNombre());
        finca.setMunicipio(request.getMunicipio());
        finca.setAreaHectareas(request.getAreaHectareas());
        finca.setProposito(request.getProposito());
        finca.setResponsable(request.getResponsable());
        if (request.getEstado() != null) finca.setEstado(request.getEstado());
        return convertirAResponseDTO(fincaRepository.save(finca));
    }

    @Override
    public void eliminar(Long id) {
        fincaRepository.deleteById(id);
    }

    private FincaResponseDTO convertirAResponseDTO(Finca f) {
        return FincaResponseDTO.builder()
                .id(f.getId())
                .nombre(f.getNombre())
                .municipio(f.getMunicipio())
                .areaHectareas(f.getAreaHectareas())
                .proposito(f.getProposito())
                .responsable(f.getResponsable())
                .estado(f.getEstado())
                .createdAt(f.getCreatedAt())
                .updatedAt(f.getUpdatedAt())
                .build();
    }
}
