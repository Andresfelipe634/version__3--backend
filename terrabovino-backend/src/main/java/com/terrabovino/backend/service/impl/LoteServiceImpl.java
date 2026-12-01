package com.terrabovino.backend.service.impl;

import com.terrabovino.backend.dto.request.LoteRequestDTO;
import com.terrabovino.backend.dto.response.LoteResponseDTO;
import com.terrabovino.backend.exception.ResourceNotFoundException;
import com.terrabovino.backend.model.Finca;
import com.terrabovino.backend.model.Lote;
import com.terrabovino.backend.repository.FincaRepository;
import com.terrabovino.backend.repository.LoteRepository;
import com.terrabovino.backend.service.LoteService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class LoteServiceImpl implements LoteService {

    private final LoteRepository loteRepository;
    private final FincaRepository fincaRepository;

    @Override
    @Transactional(readOnly = true)
    public List<LoteResponseDTO> obtenerTodos() {
        return loteRepository.findAll().stream()
                .map(this::convertirAResponseDTO)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<LoteResponseDTO> obtenerPorFinca(Long fincaId) {
        return loteRepository.findByFincaId(fincaId).stream()
                .map(this::convertirAResponseDTO)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional
    public LoteResponseDTO crear(LoteRequestDTO request) {
        Finca finca = fincaRepository.findById(request.getFincaId())
                .orElseThrow(() -> new ResourceNotFoundException("Finca no encontrada con ID: " + request.getFincaId()));

        Lote lote = Lote.builder()
                .finca(finca)
                .nombre(request.getNombre())
                .codigoLote(request.getCodigoLote())
                .categoria(request.getCategoria())
                .observaciones(request.getObservaciones())
                .build();

        Lote guardado = loteRepository.save(lote);
        return convertirAResponseDTO(guardado);
    }

    private LoteResponseDTO convertirAResponseDTO(Lote l) {
        return LoteResponseDTO.builder()
                .id(l.getId())
                .fincaId(l.getFinca() != null ? l.getFinca().getId() : null)
                .nombre(l.getNombre())
                .codigoLote(l.getCodigoLote())
                .categoria(l.getCategoria())
                .observaciones(l.getObservaciones())
                .createdAt(l.getCreatedAt())
                .updatedAt(l.getUpdatedAt())
                .build();
    }
}
