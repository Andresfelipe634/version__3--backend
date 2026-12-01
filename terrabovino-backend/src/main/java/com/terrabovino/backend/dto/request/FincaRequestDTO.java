package com.terrabovino.backend.dto.request;

import jakarta.validation.constraints.*;
import lombok.*;
import java.math.BigDecimal;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class FincaRequestDTO {

    @NotBlank(message = "El nombre de la finca es obligatorio")
    private String nombre;

    @NotBlank(message = "El municipio es obligatorio")
    private String municipio;

    @NotNull(message = "El área en hectáreas es obligatoria")
    @Positive(message = "El área debe ser mayor a 0")
    private BigDecimal areaHectareas;

    @NotBlank(message = "El propósito es obligatorio")
    private String proposito;

    @NotBlank(message = "El nombre del responsable es obligatorio")
    private String responsable;

    private String estado;
}
