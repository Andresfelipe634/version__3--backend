package com.terrabovino.backend.dto.request;

import jakarta.validation.constraints.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ProduccionLecheRequestDTO {

    @NotNull(message = "El ID del bovino es obligatorio")
    private Long bovinoId;

    @NotNull(message = "La fecha de ordeño es obligatoria")
    private LocalDate fechaOrdeno;

    @NotNull(message = "Los litros de la mañana son obligatorios")
    @PositiveOrZero(message = "Los litros deben ser mayor o igual a 0")
    private BigDecimal litrosManana;

    @NotNull(message = "Los litros de la tarde son obligatorios")
    @PositiveOrZero(message = "Los litros deben ser mayor o igual a 0")
    private BigDecimal litrosTarde;

    private BigDecimal grasaPorcentaje;
    private BigDecimal proteinaPorcentaje;
    private Integer conteoCelulasSomaticas;
    private Long responsableId;
}
