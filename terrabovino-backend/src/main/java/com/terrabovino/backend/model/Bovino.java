package com.terrabovino.backend.model;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "bovinos")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Bovino {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "finca_id", nullable = false)
    private Finca finca;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "lote_id")
    private Lote lote;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "potrero_id")
    private Potrero potrero;

    @Column(name = "numero_arete", nullable = false, unique = true, length = 30)
    private String numeroArete;

    @Column(length = 50)
    private String nombre;

    @Column(nullable = false)
    private String sexo;

    @Column(nullable = false, length = 50)
    private String raza;

    @Column(name = "fecha_nacimiento", nullable = false)
    private LocalDate fechaNacimiento;

    @Column(name = "peso_nacimiento_kg", precision = 6, scale = 2)
    private BigDecimal pesoNacimientoKg;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "padre_id")
    private Bovino padre;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "madre_id")
    private Bovino madre;

    @Column(nullable = false, length = 50)
    private String proposito;

    @Column(name = "estado_salud", nullable = false, length = 30)
    private String estadoSalud;

    @Column(name = "estado_productivo", nullable = false, length = 30)
    private String estadoProductivo;

    @Column(name = "foto_url", length = 255)
    private String fotoUrl;

    @Column(columnDefinition = "TEXT")
    private String observaciones;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;
}
