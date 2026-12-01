package com.terrabovino.backend.service.impl;

import com.terrabovino.backend.dto.request.ActividadRequestDTO;
import com.terrabovino.backend.dto.response.ActividadResponseDTO;
import com.terrabovino.backend.exception.ResourceNotFoundException;
import com.terrabovino.backend.model.Actividad;
import com.terrabovino.backend.model.Finca;
import com.terrabovino.backend.repository.ActividadRepository;
import com.terrabovino.backend.repository.FincaRepository;
import com.terrabovino.backend.service.ActividadService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ActividadServiceImpl implements ActividadService {

    private final ActividadRepository actividadRepository;
    private final FincaRepository fincaRepository;

    @Override
    @Transactional(readOnly = true)
    public List<ActividadResponseDTO> obtenerTodas() {
        return actividadRepository.findAll().stream()
                .map(this::convertirAResponseDTO)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<ActividadResponseDTO> obtenerPorFinca(Long fincaId) {
        return actividadRepository.findByFincaId(fincaId).stream()
                .map(this::convertirAResponseDTO)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional
    public ActividadResponseDTO crear(ActividadRequestDTO request) {
        Finca finca = fincaRepository.findById(request.getFincaId())
                .orElseThrow(() -> new ResourceNotFoundException("Finca no encontrada con ID: " + request.getFincaId()));

        Actividad actividad = Actividad.builder()
                .finca(finca)
                .codigoIdentificador(request.getCodigoIdentificador())
                .titulo(request.getTitulo())
                .categoria(request.getCategoria())
                .prioridad(request.getPrioridad() != null ? request.getPrioridad() : "Media")
                .fechaProgramada(request.getFechaProgramada())
                .horaInicio(request.getHoraInicio())
                .horaFin(request.getHoraFin())
                .ubicacion(request.getUbicacion())
                .estado(request.getEstado() != null ? request.getEstado() : "Pendiente")
                .observaciones(request.getObservaciones())
                .build();

        Actividad guardada = actividadRepository.save(actividad);
        return convertirAResponseDTO(guardada);
    }

    private ActividadResponseDTO convertirAResponseDTO(Actividad a) {
        return ActividadResponseDTO.builder()
                .id(a.getId())
                .fincaId(a.getFinca() != null ? a.getFinca().getId() : null)
                .codigoIdentificador(a.getCodigoIdentificador())
                .titulo(a.getTitulo())
                .categoria(a.getCategoria())
                .prioridad(a.getPrioridad())
                .fechaProgramada(a.getFechaProgramada())
                .horaInicio(a.getHoraInicio())
                .horaFin(a.getHoraFin())
                .ubicacion(a.getUbicacion())
                .estado(a.getEstado())
                .observaciones(a.getObservaciones())
                .fechaCompletada(a.getFechaCompletada())
                .createdAt(a.getCreatedAt())
                .build();
    }
}
