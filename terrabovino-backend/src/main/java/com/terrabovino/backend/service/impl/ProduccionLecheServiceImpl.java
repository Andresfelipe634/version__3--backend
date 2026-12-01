package com.terrabovino.backend.service.impl;

import com.terrabovino.backend.dto.request.ProduccionLecheRequestDTO;
import com.terrabovino.backend.dto.response.ProduccionLecheResponseDTO;
import com.terrabovino.backend.exception.ResourceNotFoundException;
import com.terrabovino.backend.model.Bovino;
import com.terrabovino.backend.model.ProduccionLeche;
import com.terrabovino.backend.repository.BovinoRepository;
import com.terrabovino.backend.repository.ProduccionLecheRepository;
import com.terrabovino.backend.service.ProduccionLecheService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ProduccionLecheServiceImpl implements ProduccionLecheService {

    private final ProduccionLecheRepository produccionLecheRepository;
    private final BovinoRepository bovinoRepository;

    @Override
    @Transactional(readOnly = true)
    public List<ProduccionLecheResponseDTO> obtenerTodas() {
        return produccionLecheRepository.findAll().stream()
                .map(this::convertirAResponseDTO)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<ProduccionLecheResponseDTO> obtenerPorBovino(Long bovinoId) {
        return produccionLecheRepository.findByBovinoId(bovinoId).stream()
                .map(this::convertirAResponseDTO)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional
    public ProduccionLecheResponseDTO registrarProduccion(ProduccionLecheRequestDTO request) {
        Bovino bovino = bovinoRepository.findById(request.getBovinoId())
                .orElseThrow(() -> new ResourceNotFoundException("Bovino no encontrado con ID: " + request.getBovinoId()));

        BigDecimal litrosManana = request.getLitrosManana() != null ? request.getLitrosManana() : BigDecimal.ZERO;
        BigDecimal litrosTarde = request.getLitrosTarde() != null ? request.getLitrosTarde() : BigDecimal.ZERO;
        BigDecimal litrosTotal = request.getLitrosTotal() != null ? request.getLitrosTotal() : litrosManana.add(litrosTarde);

        ProduccionLeche registro = ProduccionLeche.builder()
                .bovino(bovino)
                .fechaOrdeno(request.getFechaOrdeno())
                .litrosManana(litrosManana)
                .litrosTarde(litrosTarde)
                .litrosTotal(litrosTotal)
                .grasaPorcentaje(request.getGrasaPorcentaje())
                .proteinaPorcentaje(request.getProteinaPorcentaje())
                .conteoCelulasSomaticas(request.getConteoCelulasSomaticas())
                .build();

        ProduccionLeche guardado = produccionLecheRepository.save(registro);
        return convertirAResponseDTO(guardado);
    }

    private ProduccionLecheResponseDTO convertirAResponseDTO(ProduccionLeche p) {
        return ProduccionLecheResponseDTO.builder()
                .id(p.getId())
                .bovinoId(p.getBovino() != null ? p.getBovino().getId() : null)
                .bovinoArete(p.getBovino() != null ? p.getBovino().getNumeroArete() : null)
                .fechaOrdeno(p.getFechaOrdeno())
                .litrosManana(p.getLitrosManana())
                .litrosTarde(p.getLitrosTarde())
                .litrosTotal(p.getLitrosTotal())
                .grasaPorcentaje(p.getGrasaPorcentaje())
                .proteinaPorcentaje(p.getProteinaPorcentaje())
                .conteoCelulasSomaticas(p.getConteoCelulasSomaticas())
                .createdAt(p.getCreatedAt())
                .build();
    }
}
