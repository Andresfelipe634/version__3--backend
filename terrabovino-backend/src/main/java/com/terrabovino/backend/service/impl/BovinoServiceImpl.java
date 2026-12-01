package com.terrabovino.backend.service.impl;

import com.terrabovino.backend.dto.request.BovinoRequestDTO;
import com.terrabovino.backend.dto.response.BovinoResponseDTO;
import com.terrabovino.backend.model.Bovino;
import com.terrabovino.backend.model.Finca;
import com.terrabovino.backend.model.Lote;
import com.terrabovino.backend.model.Potrero;
import com.terrabovino.backend.repository.BovinoRepository;
import com.terrabovino.backend.repository.FincaRepository;
import com.terrabovino.backend.repository.LoteRepository;
import com.terrabovino.backend.repository.PotreroRepository;
import com.terrabovino.backend.service.BovinoService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional
public class BovinoServiceImpl implements BovinoService {

    private final BovinoRepository bovinoRepository;
    private final FincaRepository fincaRepository;
    private final LoteRepository loteRepository;
    private final PotreroRepository potreroRepository;

    @Override
    @Transactional(readOnly = true)
    public List<BovinoResponseDTO> obtenerTodos() {
        return bovinoRepository.findAll().stream()
                .map(this::convertirAResponseDTO)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<BovinoResponseDTO> obtenerPorFinca(Long fincaId) {
        return bovinoRepository.findByFincaId(fincaId).stream()
                .map(this::convertirAResponseDTO)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public BovinoResponseDTO obtenerPorId(Long id) {
        Bovino bovino = bovinoRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Bovino no encontrado con ID: " + id));
        return convertirAResponseDTO(bovino);
    }

    @Override
    public BovinoResponseDTO guardar(BovinoRequestDTO request) {
        Finca finca = fincaRepository.findById(request.getFincaId())
                .orElseThrow(() -> new RuntimeException("Finca no encontrada"));

        Lote lote = request.getLoteId() != null ? loteRepository.findById(request.getLoteId()).orElse(null) : null;
        Potrero potrero = request.getPotreroId() != null ? potreroRepository.findById(request.getPotreroId()).orElse(null) : null;

        Bovino bovino = Bovino.builder()
                .finca(finca)
                .lote(lote)
                .potrero(potrero)
                .numeroArete(request.getNumeroArete())
                .nombre(request.getNombre())
                .sexo(request.getSexo())
                .raza(request.getRaza())
                .fechaNacimiento(request.getFechaNacimiento())
                .pesoNacimientoKg(request.getPesoNacimientoKg())
                .proposito(request.getProposito())
                .estadoSalud(request.getEstadoSalud() != null ? request.getEstadoSalud() : "Sano")
                .estadoProductivo(request.getEstadoProductivo() != null ? request.getEstadoProductivo() : "Activo")
                .fotoUrl(request.getFotoUrl())
                .observaciones(request.getObservaciones())
                .build();

        Bovino guardado = bovinoRepository.save(bovino);
        return convertirAResponseDTO(guardado);
    }

    @Override
    public BovinoResponseDTO actualizar(Long id, BovinoRequestDTO request) {
        Bovino bovino = bovinoRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Bovino no encontrado con ID: " + id));

        if (request.getNombre() != null) bovino.setNombre(request.getNombre());
        if (request.getRaza() != null) bovino.setRaza(request.getRaza());
        if (request.getProposito() != null) bovino.setProposito(request.getProposito());
        if (request.getEstadoSalud() != null) bovino.setEstadoSalud(request.getEstadoSalud());
        if (request.getEstadoProductivo() != null) bovino.setEstadoProductivo(request.getEstadoProductivo());

        Bovino actualizado = bovinoRepository.save(bovino);
        return convertirAResponseDTO(actualizado);
    }

    @Override
    public void eliminar(Long id) {
        bovinoRepository.deleteById(id);
    }

    private BovinoResponseDTO convertirAResponseDTO(Bovino b) {
        return BovinoResponseDTO.builder()
                .id(b.getId())
                .fincaId(b.getFinca() != null ? b.getFinca().getId() : null)
                .fincaNombre(b.getFinca() != null ? b.getFinca().getNombre() : null)
                .loteId(b.getLote() != null ? b.getLote().getId() : null)
                .loteNombre(b.getLote() != null ? b.getLote().getNombre() : null)
                .potreroId(b.getPotrero() != null ? b.getPotrero().getId() : null)
                .potreroNombre(b.getPotrero() != null ? b.getPotrero().getNombre() : null)
                .numeroArete(b.getNumeroArete())
                .nombre(b.getNombre())
                .sexo(b.getSexo())
                .raza(b.getRaza())
                .fechaNacimiento(b.getFechaNacimiento())
                .pesoNacimientoKg(b.getPesoNacimientoKg())
                .proposito(b.getProposito())
                .estadoSalud(b.getEstadoSalud())
                .estadoProductivo(b.getEstadoProductivo())
                .fotoUrl(b.getFotoUrl())
                .observaciones(b.getObservaciones())
                .createdAt(b.getCreatedAt())
                .updatedAt(b.getUpdatedAt())
                .build();
    }
}
