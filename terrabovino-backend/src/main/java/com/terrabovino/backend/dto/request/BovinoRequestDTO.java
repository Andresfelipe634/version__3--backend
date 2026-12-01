package com.terrabovino.backend.dto.request;

import jakarta.validation.constraints.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class BovinoRequestDTO {

    @NotNull(message = "El ID de la finca es obligatorio")
    private Long fincaId;

    private Long loteId;
    private Long potreroId;

    @NotBlank(message = "El número de arete es obligatorio")
    @Size(max = 30, message = "El número de arete no debe superar 30 caracteres")
    private String numeroArete;

    private String nombre;

    @NotBlank(message = "El sexo es obligatorio")
    private String sexo;

    @NotBlank(message = "La raza es obligatoria")
    private String raza;

    @NotNull(message = "La fecha de nacimiento es obligatoria")
    private LocalDate fechaNacimiento;

    private BigDecimal pesoNacimientoKg;
    private Long padreId;
    private Long madreId;

    @NotBlank(message = "El propósito es obligatorio")
    private String proposito;

    private String estadoSalud;
    private String estadoProductivo;
    private String fotoUrl;
    private String observaciones;
}
