package com.terrabovino.backend.model;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "vacunaciones")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Vacunacion {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "bovino_id", nullable = false)
    private Bovino bovino;

    @Column(name = "biologico_vacuna", nullable = false, length = 100)
    private String biologicoVacuna;

    @Column(name = "lote_vacuna", nullable = false, length = 50)
    private String loteVacuna;

    @Column(name = "dosis_ml", nullable = false, precision = 5, scale = 2)
    private BigDecimal dosisMl;

    @Column(name = "fecha_aplicacion", nullable = false)
    private LocalDate fechaAplicacion;

    @Column(name = "fecha_refuerzo")
    private LocalDate fechaRefuerzo;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "responsable_id")
    private Usuario responsable;

    @Column(columnDefinition = "TEXT")
    private String observaciones;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;
}
