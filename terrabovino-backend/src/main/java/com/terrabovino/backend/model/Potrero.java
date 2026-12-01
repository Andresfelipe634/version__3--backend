package com.terrabovino.backend.model;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "potreros")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Potrero {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "finca_id", nullable = false)
    private Finca finca;

    @Column(nullable = false, length = 50)
    private String nombre;

    @Column(name = "codigo_potrero", nullable = false, unique = true, length = 30)
    private String codigoPotrero;

    @Column(name = "area_hectareas", nullable = false, precision = 8, scale = 2)
    private BigDecimal areaHectareas;

    @Column(name = "tipo_pasto", nullable = false, length = 50)
    private String tipoPasto;

    @Column(name = "capacidad_bovinos", nullable = false)
    private Integer capacidadBovinos;

    @Column(nullable = false, length = 30)
    private String estado;

    @Column(columnDefinition = "TEXT")
    private String observaciones;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;
}
