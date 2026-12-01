package com.terrabovino.backend.dto.response;

import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ProduccionLecheResponseDTO {
    private Long id;
    private Long bovinoId;
    private String numeroArete;
    private String nombreBovino;
    private LocalDate fechaOrdeno;
    private BigDecimal litrosManana;
    private BigDecimal litrosTarde;
    private BigDecimal litrosTotal;
    private BigDecimal grasaPorcentaje;
    private BigDecimal proteinaPorcentaje;
    private Integer conteoCelulasSomaticas;
}
