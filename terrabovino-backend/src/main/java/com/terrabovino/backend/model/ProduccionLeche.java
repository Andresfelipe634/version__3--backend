package com.terrabovino.backend.model;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "produccion_leche")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ProduccionLeche {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "bovino_id", nullable = false)
    private Bovino bovino;

    @Column(name = "fecha_ordeno", nullable = false)
    private LocalDate fechaOrdeno;

    @Column(name = "litros_manana", nullable = false, precision = 5, scale = 2)
    private BigDecimal litrosManana;

    @Column(name = "litros_tarde", nullable = false, precision = 5, scale = 2)
    private BigDecimal litrosTarde;

    @Column(name = "litros_total", nullable = false, precision = 5, scale = 2)
    private BigDecimal litrosTotal;

    @Column(name = "grasa_porcentaje", precision = 4, scale = 2)
    private BigDecimal grasaPorcentaje;

    @Column(name = "proteina_porcentaje", precision = 4, scale = 2)
    private BigDecimal proteinaPorcentaje;

    @Column(name = "conteo_celulas_somaticas")
    private Integer conteoCelulasSomaticas;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "responsable_id")
    private Usuario responsable;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;
}
