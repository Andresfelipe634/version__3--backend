package com.terrabovino.backend.dto.response;

import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class BovinoResponseDTO {

    private Long id;
    private Long fincaId;
    private String fincaNombre;
    private Long loteId;
    private String loteNombre;
    private Long potreroId;
    private String potreroNombre;
    private String numeroArete;
    private String nombre;
    private String sexo;
    private String raza;
    private LocalDate fechaNacimiento;
    private BigDecimal pesoNacimientoKg;
    private String proposito;
    private String estadoSalud;
    private String estadoProductivo;
    private String fotoUrl;
    private String observaciones;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
