-- ============================================================================
-- SCRIPT DE CREACIÓN DE BASE DE DATOS Y TABLAS (MYSQL 8.0+ / MARIADB)
-- PROYECTO: TERRABOVINO — Sistema de Gestión Ganadera
-- ============================================================================

CREATE DATABASE IF NOT EXISTS `terrabovino_db` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `terrabovino_db`;

SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------------------------------------------------------
-- 1. MÓDULO DE ADMINISTRACIÓN, SEGURIDAD Y CONFIGURACIÓN
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `roles` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `nombre` VARCHAR(50) NOT NULL UNIQUE,
    `descripcion` VARCHAR(255) NULL,
    `estado` VARCHAR(20) NOT NULL DEFAULT 'Activo',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `fincas` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `nombre` VARCHAR(100) NOT NULL,
    `municipio` VARCHAR(100) NOT NULL,
    `area_hectareas` DECIMAL(10,2) NOT NULL,
    `proposito` VARCHAR(50) NOT NULL,
    `responsable` VARCHAR(100) NOT NULL,
    `estado` VARCHAR(20) NOT NULL DEFAULT 'Activa',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `usuarios` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `nombre_completo` VARCHAR(100) NOT NULL,
    `correo` VARCHAR(100) NOT NULL UNIQUE,
    `documento_identidad` VARCHAR(30) NOT NULL UNIQUE,
    `telefono` VARCHAR(20) NULL,
    `rol_id` BIGINT NOT NULL,
    `finca_id` BIGINT NULL,
    `estado` VARCHAR(20) NOT NULL DEFAULT 'Activo',
    `password_hash` VARCHAR(255) NOT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_usuarios_rol` (`rol_id`),
    INDEX `idx_usuarios_finca` (`finca_id`),
    CONSTRAINT `fk_usuarios_rol` FOREIGN KEY (`rol_id`) REFERENCES `roles` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `fk_usuarios_finca` FOREIGN KEY (`finca_id`) REFERENCES `fincas` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `permisos` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `modulo` VARCHAR(50) NOT NULL,
    `clave` VARCHAR(50) NOT NULL UNIQUE,
    `accion` VARCHAR(50) NOT NULL,
    `descripcion` VARCHAR(255) NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `roles_permisos` (
    `rol_id` BIGINT NOT NULL,
    `permiso_id` BIGINT NOT NULL,
    `consultar` TINYINT(1) NOT NULL DEFAULT 0,
    `registrar` TINYINT(1) NOT NULL DEFAULT 0,
    `editar` TINYINT(1) NOT NULL DEFAULT 0,
    `aprobar_exportar` TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (`rol_id`, `permiso_id`),
    CONSTRAINT `fk_rp_rol` FOREIGN KEY (`rol_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_rp_permiso` FOREIGN KEY (`permiso_id`) REFERENCES `permisos` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `auditoria_sistema` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `usuario_id` BIGINT NULL,
    `fecha_hora` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `evento` VARCHAR(100) NOT NULL,
    `modulo` VARCHAR(50) NOT NULL,
    `origen_ip` VARCHAR(45) NULL,
    `detalles` TEXT NULL,
    INDEX `idx_auditoria_usuario` (`usuario_id`),
    CONSTRAINT `fk_auditoria_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `configuracion_sistema` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `finca_id` BIGINT NOT NULL,
    `nombre_sistema` VARCHAR(100) NOT NULL DEFAULT 'TERRABOVINO',
    `zona_horaria` VARCHAR(50) NOT NULL DEFAULT 'America/Bogota',
    `moneda` VARCHAR(10) NOT NULL DEFAULT 'COP',
    `unidad_peso` VARCHAR(10) NOT NULL DEFAULT 'kg',
    `unidad_leche` VARCHAR(10) NOT NULL DEFAULT 'L',
    `unidad_area` VARCHAR(10) NOT NULL DEFAULT 'ha',
    `dias_descanso_potrero` INT NOT NULL DEFAULT 30,
    `dias_gestacion_esperada` INT NOT NULL DEFAULT 283,
    `dias_alerta_vencimiento` INT NOT NULL DEFAULT 15,
    `minutos_inactividad_sesion` INT NOT NULL DEFAULT 30,
    `alerta_retiro_medicamento` TINYINT(1) NOT NULL DEFAULT 1,
    `copias_seguridad_auto` TINYINT(1) NOT NULL DEFAULT 1,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT `fk_config_finca` FOREIGN KEY (`finca_id`) REFERENCES `fincas` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 2. MÓDULO DE INFRAESTRUCTURA Y GESTIÓN DE GANADO
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `potreros` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `finca_id` BIGINT NOT NULL,
    `nombre` VARCHAR(50) NOT NULL,
    `codigo_potrero` VARCHAR(30) NOT NULL UNIQUE,
    `area_hectareas` DECIMAL(8,2) NOT NULL,
    `tipo_pasto` VARCHAR(50) NOT NULL,
    `capacidad_bovinos` INT NOT NULL,
    `estado` VARCHAR(30) NOT NULL DEFAULT 'Disponible',
    `observaciones` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_potreros_finca` (`finca_id`),
    CONSTRAINT `fk_potreros_finca` FOREIGN KEY (`finca_id`) REFERENCES `fincas` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `lotes` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `finca_id` BIGINT NOT NULL,
    `nombre` VARCHAR(50) NOT NULL,
    `codigo_lote` VARCHAR(30) NOT NULL UNIQUE,
    `categoria` VARCHAR(50) NOT NULL,
    `observaciones` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_lotes_finca` (`finca_id`),
    CONSTRAINT `fk_lotes_finca` FOREIGN KEY (`finca_id`) REFERENCES `fincas` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `bovinos` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `finca_id` BIGINT NOT NULL,
    `lote_id` BIGINT NULL,
    `potrero_id` BIGINT NULL,
    `numero_arete` VARCHAR(30) NOT NULL UNIQUE,
    `nombre` VARCHAR(50) NULL,
    `sexo` ENUM('Macho', 'Hembra') NOT NULL,
    `raza` VARCHAR(50) NOT NULL,
    `fecha_nacimiento` DATE NOT NULL,
    `peso_nacimiento_kg` DECIMAL(6,2) NULL,
    `padre_id` BIGINT NULL,
    `madre_id` BIGINT NULL,
    `proposito` VARCHAR(50) NOT NULL,
    `estado_salud` VARCHAR(30) NOT NULL DEFAULT 'Sano',
    `estado_productivo` VARCHAR(30) NOT NULL DEFAULT 'Activo',
    `foto_url` VARCHAR(255) NULL,
    `observaciones` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_bovinos_finca` (`finca_id`),
    INDEX `idx_bovinos_lote` (`lote_id`),
    INDEX `idx_bovinos_potrero` (`potrero_id`),
    CONSTRAINT `fk_bovinos_finca` FOREIGN KEY (`finca_id`) REFERENCES `fincas` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_bovinos_lote` FOREIGN KEY (`lote_id`) REFERENCES `lotes` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_bovinos_potrero` FOREIGN KEY (`potrero_id`) REFERENCES `potreros` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_bovinos_padre` FOREIGN KEY (`padre_id`) REFERENCES `bovinos` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_bovinos_madre` FOREIGN KEY (`madre_id`) REFERENCES `bovinos` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `pesajes` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `bovino_id` BIGINT NOT NULL,
    `fecha_pesaje` DATE NOT NULL,
    `peso_kg` DECIMAL(6,2) NOT NULL,
    `ganancia_diaria_kg` DECIMAL(5,3) NULL,
    `condicion_corporal` DECIMAL(3,1) NULL,
    `responsable_id` BIGINT NULL,
    `observaciones` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_pesajes_bovino` (`bovino_id`),
    CONSTRAINT `fk_pesajes_bovino` FOREIGN KEY (`bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_pesajes_responsable` FOREIGN KEY (`responsable_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `movimientos_ganado` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `bovino_id` BIGINT NOT NULL,
    `tipo_movimiento` VARCHAR(50) NOT NULL,
    `potrero_origen_id` BIGINT NULL,
    `potrero_destino_id` BIGINT NULL,
    `lote_origen_id` BIGINT NULL,
    `lote_destino_id` BIGINT NULL,
    `fecha_movimiento` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `motivo` VARCHAR(255) NOT NULL,
    `responsable_id` BIGINT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_mov_bovino` (`bovino_id`),
    CONSTRAINT `fk_mov_bovino` FOREIGN KEY (`bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_mov_potrero_orig` FOREIGN KEY (`potrero_origen_id`) REFERENCES `potreros` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_mov_potrero_dest` FOREIGN KEY (`potrero_destino_id`) REFERENCES `potreros` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_mov_lote_orig` FOREIGN KEY (`lote_origen_id`) REFERENCES `lotes` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_mov_lote_dest` FOREIGN KEY (`lote_destino_id`) REFERENCES `lotes` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_mov_responsable` FOREIGN KEY (`responsable_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `destetes` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `bovino_id` BIGINT NOT NULL,
    `madre_id` BIGINT NULL,
    `fecha_destete` DATE NOT NULL,
    `peso_destete_kg` DECIMAL(6,2) NOT NULL,
    `edad_meses` INT NOT NULL,
    `lote_destino_id` BIGINT NULL,
    `observaciones` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_destetes_bovino` (`bovino_id`),
    CONSTRAINT `fk_destetes_bovino` FOREIGN KEY (`bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_destetes_madre` FOREIGN KEY (`madre_id`) REFERENCES `bovinos` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_destetes_lote` FOREIGN KEY (`lote_destino_id`) REFERENCES `lotes` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `mortalidad` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `bovino_id` BIGINT NOT NULL,
    `fecha_muerte` DATE NOT NULL,
    `causa_principal` VARCHAR(100) NOT NULL,
    `diagnostico_veterinario` TEXT NULL,
    `acta_disposicion_url` VARCHAR(255) NULL,
    `responsable_id` BIGINT NULL,
    `observaciones` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_mortalidad_bovino` (`bovino_id`),
    CONSTRAINT `fk_mortalidad_bovino` FOREIGN KEY (`bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_mortalidad_responsable` FOREIGN KEY (`responsable_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `seguimiento_crecimiento` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `bovino_id` BIGINT NOT NULL,
    `fecha_evaluacion` DATE NOT NULL,
    `altura_cruz_cm` DECIMAL(5,2) NOT NULL,
    `perimetro_toracico_cm` DECIMAL(5,2) NOT NULL,
    `peso_estimado_kg` DECIMAL(6,2) NOT NULL,
    `evaluador_id` BIGINT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_crecimiento_bovino` (`bovino_id`),
    CONSTRAINT `fk_crecimiento_bovino` FOREIGN KEY (`bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_crecimiento_evaluador` FOREIGN KEY (`evaluador_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 3. MÓDULO DE POTREROS Y ROTACIONES
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `rotaciones_potrero` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `potrero_id` BIGINT NOT NULL,
    `lote_id` BIGINT NOT NULL,
    `fecha_entrada` DATE NOT NULL,
    `fecha_salida_programada` DATE NOT NULL,
    `fecha_salida_real` DATE NULL,
    `dias_ocupacion` INT NULL,
    `dias_descanso_requeridos` INT NOT NULL DEFAULT 30,
    `estado_pasto_entrada` VARCHAR(50) NOT NULL,
    `estado_pasto_salida` VARCHAR(50) NULL,
    `responsable_id` BIGINT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_rot_potrero` (`potrero_id`),
    INDEX `idx_rot_lote` (`lote_id`),
    CONSTRAINT `fk_rot_potrero` FOREIGN KEY (`potrero_id`) REFERENCES `potreros` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_rot_lote` FOREIGN KEY (`lote_id`) REFERENCES `lotes` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_rot_responsable` FOREIGN KEY (`responsable_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 4. MÓDULO DE ACTIVIDADES Y CALENDARIO
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `actividades` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `finca_id` BIGINT NOT NULL,
    `codigo_identificador` VARCHAR(30) NOT NULL UNIQUE,
    `titulo` VARCHAR(100) NOT NULL,
    `categoria` VARCHAR(50) NOT NULL,
    `prioridad` ENUM('Baja', 'Media', 'Alta', 'Urgente') NOT NULL DEFAULT 'Media',
    `fecha_programada` DATE NOT NULL,
    `hora_inicio` TIME NULL,
    `hora_fin` TIME NULL,
    `ubicacion` VARCHAR(100) NULL,
    `potrero_id` BIGINT NULL,
    `lote_id` BIGINT NULL,
    `responsable_id` BIGINT NULL,
    `estado` ENUM('Pendiente', 'En Proceso', 'Completada', 'Cancelada') NOT NULL DEFAULT 'Pendiente',
    `observaciones` TEXT NULL,
    `fecha_completada` TIMESTAMP NULL DEFAULT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_actividades_finca` (`finca_id`),
    CONSTRAINT `fk_actividades_finca` FOREIGN KEY (`finca_id`) REFERENCES `fincas` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_actividades_potrero` FOREIGN KEY (`potrero_id`) REFERENCES `potreros` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_actividades_lote` FOREIGN KEY (`lote_id`) REFERENCES `lotes` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_actividades_resp` FOREIGN KEY (`responsable_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `eventos_calendario` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `finca_id` BIGINT NOT NULL,
    `tipo_evento` VARCHAR(50) NOT NULL,
    `titulo` VARCHAR(100) NOT NULL,
    `fecha_evento` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `bovino_id` BIGINT NULL,
    `lote_id` BIGINT NULL,
    `responsable_id` BIGINT NULL,
    `estado_recordatorio` VARCHAR(20) NOT NULL DEFAULT 'Pendiente',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_eventos_finca` (`finca_id`),
    CONSTRAINT `fk_eventos_finca` FOREIGN KEY (`finca_id`) REFERENCES `fincas` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_eventos_bovino` FOREIGN KEY (`bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_eventos_lote` FOREIGN KEY (`lote_id`) REFERENCES `lotes` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_eventos_resp` FOREIGN KEY (`responsable_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 5. MÓDULO DE ALIMENTACIÓN E INSUMOS
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `insumos` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `finca_id` BIGINT NOT NULL,
    `codigo_insumo` VARCHAR(30) NOT NULL UNIQUE,
    `nombre` VARCHAR(100) NOT NULL,
    `categoria` ENUM('Alimentos', 'Medicamentos', 'Vitaminas', 'Suplementos', 'Equipos') NOT NULL,
    `unidad_medida` VARCHAR(20) NOT NULL,
    `stock_actual` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    `stock_minimo` DECIMAL(10,2) NOT NULL DEFAULT 5.00,
    `precio_unitario` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    `fecha_vencimiento` DATE NULL,
    `lote_fabricante` VARCHAR(50) NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_insumos_finca` (`finca_id`),
    CONSTRAINT `fk_insumos_finca` FOREIGN KEY (`finca_id`) REFERENCES `fincas` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `registro_alimentacion` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `finca_id` BIGINT NOT NULL,
    `lote_id` BIGINT NULL,
    `potrero_id` BIGINT NULL,
    `insumo_id` BIGINT NOT NULL,
    `fecha_suministro` DATE NOT NULL,
    `cantidad_suministrada` DECIMAL(10,2) NOT NULL,
    `unidad_medida` VARCHAR(20) NOT NULL,
    `costo_total` DECIMAL(10,2) NOT NULL,
    `responsable_id` BIGINT NULL,
    `observaciones` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_reg_alim_insumo` (`insumo_id`),
    CONSTRAINT `fk_reg_alim_finca` FOREIGN KEY (`finca_id`) REFERENCES `fincas` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_reg_alim_lote` FOREIGN KEY (`lote_id`) REFERENCES `lotes` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_reg_alim_potrero` FOREIGN KEY (`potrero_id`) REFERENCES `potreros` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_reg_alim_insumo` FOREIGN KEY (`insumo_id`) REFERENCES `insumos` (`id`) ON DELETE RESTRICT,
    CONSTRAINT `fk_reg_alim_resp` FOREIGN KEY (`responsable_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `consumo_agua` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `finca_id` BIGINT NOT NULL,
    `potrero_id` BIGINT NULL,
    `lote_id` BIGINT NULL,
    `fecha_registro` DATE NOT NULL,
    `lectura_medidor_m3` DECIMAL(10,2) NOT NULL,
    `consumo_diario_litros` DECIMAL(10,2) NOT NULL,
    `calidad_agua` VARCHAR(50) NOT NULL DEFAULT 'Optima',
    `observaciones` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_agua_finca` FOREIGN KEY (`finca_id`) REFERENCES `fincas` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_agua_potrero` FOREIGN KEY (`potrero_id`) REFERENCES `potreros` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_agua_lote` FOREIGN KEY (`lote_id`) REFERENCES `lotes` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 6. MÓDULO DE SANIDAD Y CONTROL VETERINARIO
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `vacunaciones` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `bovino_id` BIGINT NOT NULL,
    `biologico_vacuna` VARCHAR(100) NOT NULL,
    `lote_vacuna` VARCHAR(50) NOT NULL,
    `dosis_ml` DECIMAL(5,2) NOT NULL,
    `fecha_aplicacion` DATE NOT NULL,
    `fecha_refuerzo` DATE NULL,
    `responsable_id` BIGINT NULL,
    `observaciones` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_vacunas_bovino` (`bovino_id`),
    CONSTRAINT `fk_vacunas_bovino` FOREIGN KEY (`bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_vacunas_resp` FOREIGN KEY (`responsable_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `desparasitaciones` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `bovino_id` BIGINT NOT NULL,
    `producto` VARCHAR(100) NOT NULL,
    `dosis_ml` DECIMAL(5,2) NOT NULL,
    `via_administracion` VARCHAR(50) NOT NULL,
    `fecha_aplicacion` DATE NOT NULL,
    `proxima_fecha` DATE NULL,
    `responsable_id` BIGINT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_desparasitacion_bovino` (`bovino_id`),
    CONSTRAINT `fk_desp_bovino` FOREIGN KEY (`bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_desp_resp` FOREIGN KEY (`responsable_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aplicacion_vitaminas` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `bovino_id` BIGINT NOT NULL,
    `producto_vitamina` VARCHAR(100) NOT NULL,
    `dosis_ml` DECIMAL(5,2) NOT NULL,
    `fecha_aplicacion` DATE NOT NULL,
    `responsable_id` BIGINT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_vit_bovino` FOREIGN KEY (`bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_vit_resp` FOREIGN KEY (`responsable_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `tratamientos_medicos` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `bovino_id` BIGINT NOT NULL,
    `diagnostico` VARCHAR(150) NOT NULL,
    `insumo_medicamento_id` BIGINT NULL,
    `dosis` VARCHAR(50) NOT NULL,
    `duracion_dias` INT NOT NULL,
    `fecha_inicio` DATE NOT NULL,
    `dias_retiro_leche` INT NOT NULL DEFAULT 0,
    `dias_retiro_carne` INT NOT NULL DEFAULT 0,
    `veterinario_id` BIGINT NULL,
    `observaciones` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_tratamiento_bovino` (`bovino_id`),
    CONSTRAINT `fk_trat_bovino` FOREIGN KEY (`bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_trat_med` FOREIGN KEY (`insumo_medicamento_id`) REFERENCES `insumos` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_trat_vet` FOREIGN KEY (`veterinario_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `registro_enfermedades` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `bovino_id` BIGINT NOT NULL,
    `enfermedad_nombre` VARCHAR(100) NOT NULL,
    `fecha_deteccion` DATE NOT NULL,
    `severidad` ENUM('Leve', 'Moderada', 'Grave', 'Critica') NOT NULL DEFAULT 'Moderada',
    `requiere_aislamiento` TINYINT(1) NOT NULL DEFAULT 0,
    `signos_clinicos` TEXT NOT NULL,
    `reportado_por_id` BIGINT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_enf_bovino` FOREIGN KEY (`bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_enf_reporta` FOREIGN KEY (`reportado_por_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `controles_veterinarios` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `bovino_id` BIGINT NOT NULL,
    `fecha_control` DATE NOT NULL,
    `tipo_control` VARCHAR(50) NOT NULL,
    `hallazgos_clinicos` TEXT NOT NULL,
    `recomendaciones` TEXT NULL,
    `veterinario_id` BIGINT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_ctrl_vet_bovino` FOREIGN KEY (`bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_ctrl_vet_user` FOREIGN KEY (`veterinario_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `cuarentena` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `bovino_id` BIGINT NOT NULL,
    `fecha_ingreso` DATE NOT NULL,
    `fecha_salida_prevista` DATE NOT NULL,
    `fecha_salida_real` DATE NULL,
    `motivo_cuarentena` VARCHAR(150) NOT NULL,
    `estado_sanitario` VARCHAR(50) NOT NULL DEFAULT 'En Observacion',
    `responsable_id` BIGINT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_cuarentena_bovino` FOREIGN KEY (`bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_cuarentena_resp` FOREIGN KEY (`responsable_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `analisis_laboratorio` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `bovino_id` BIGINT NOT NULL,
    `tipo_analisis` VARCHAR(100) NOT NULL,
    `fecha_muestreo` DATE NOT NULL,
    `laboratorio_nombre` VARCHAR(100) NOT NULL,
    `resultado_diagnostico` TEXT NOT NULL,
    `archivo_resultado_url` VARCHAR(255) NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_lab_bovino` FOREIGN KEY (`bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `certificados_sanitarios` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `bovino_id` BIGINT NOT NULL,
    `numero_certificado` VARCHAR(50) NOT NULL UNIQUE,
    `entidad_emisora` VARCHAR(100) NOT NULL DEFAULT 'ICA',
    `fecha_emision` DATE NOT NULL,
    `fecha_vencimiento` DATE NOT NULL,
    `finalidad` VARCHAR(100) NOT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_cert_bovino` FOREIGN KEY (`bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 7. MÓDULO DE PRODUCCIÓN
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `produccion_leche` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `bovino_id` BIGINT NOT NULL,
    `fecha_ordeno` DATE NOT NULL,
    `litros_manana` DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    `litros_tarde` DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    `litros_total` DECIMAL(5,2) NOT NULL,
    `grasa_porcentaje` DECIMAL(4,2) NULL,
    `proteina_porcentaje` DECIMAL(4,2) NULL,
    `conteo_celulas_somaticas` INT NULL,
    `responsable_id` BIGINT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_prod_leche_bovino` (`bovino_id`),
    CONSTRAINT `fk_leche_bovino` FOREIGN KEY (`bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_leche_resp` FOREIGN KEY (`responsable_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `produccion_carne` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `bovino_id` BIGINT NOT NULL,
    `lote_id` BIGINT NULL,
    `fecha_evaluacion` DATE NOT NULL,
    `peso_actual_kg` DECIMAL(6,2) NOT NULL,
    `peso_objetivo_kg` DECIMAL(6,2) NOT NULL,
    `ganancia_media_diaria_g` DECIMAL(6,2) NOT NULL,
    `rendimiento_canal_estimado_pct` DECIMAL(4,2) NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_carne_bovino` FOREIGN KEY (`bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_carne_lote` FOREIGN KEY (`lote_id`) REFERENCES `lotes` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `otros_productos` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `finca_id` BIGINT NOT NULL,
    `producto_nombre` VARCHAR(100) NOT NULL,
    `fecha_recoleccion` DATE NOT NULL,
    `cantidad` DECIMAL(10,2) NOT NULL,
    `unidad_medida` VARCHAR(20) NOT NULL,
    `destino_uso` VARCHAR(100) NOT NULL,
    `observaciones` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_otros_finca` FOREIGN KEY (`finca_id`) REFERENCES `fincas` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 8. MÓDULO DE REPRODUCCIÓN Y GENÉTICA
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `montas` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `hembra_id` BIGINT NOT NULL,
    `toro_id` BIGINT NOT NULL,
    `fecha_monta` DATE NOT NULL,
    `tipo_monta` ENUM('Directa', 'Controlada') NOT NULL DEFAULT 'Controlada',
    `responsable_id` BIGINT NULL,
    `observaciones` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_monta_hembra` (`hembra_id`),
    CONSTRAINT `fk_monta_hembra` FOREIGN KEY (`hembra_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_monta_toro` FOREIGN KEY (`toro_id`) REFERENCES `bovinos` (`id`) ON DELETE RESTRICT,
    CONSTRAINT `fk_monta_resp` FOREIGN KEY (`responsable_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `inseminaciones` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `hembra_id` BIGINT NOT NULL,
    `codigo_pajilla_toro` VARCHAR(50) NOT NULL,
    `raza_toro` VARCHAR(50) NOT NULL,
    `fecha_inseminacion` DATE NOT NULL,
    `tecnico_inseminador_id` BIGINT NULL,
    `observaciones` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_insem_hembra` (`hembra_id`),
    CONSTRAINT `fk_insem_hembra` FOREIGN KEY (`hembra_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_insem_tec` FOREIGN KEY (`tecnico_inseminador_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `gestaciones` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `hembra_id` BIGINT NOT NULL,
    `fecha_confirmacion` DATE NOT NULL,
    `metodo_diagnostico` ENUM('Palpacion', 'Ecografia', 'Analisis Sanguineo') NOT NULL,
    `dias_gestacion_estimados` INT NOT NULL,
    `fecha_probable_parto` DATE NOT NULL,
    `veterinario_id` BIGINT NULL,
    `estado_gestacion` ENUM('En Curso', 'Parto Normal', 'Aborto', 'Interrumpida') NOT NULL DEFAULT 'En Curso',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_gestacion_hembra` (`hembra_id`),
    CONSTRAINT `fk_gest_hembra` FOREIGN KEY (`hembra_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_gest_vet` FOREIGN KEY (`veterinario_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `partos` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `hembra_id` BIGINT NOT NULL,
    `fecha_parto` DATE NOT NULL,
    `tipo_parto` ENUM('Eutocico', 'Distocico', 'Cesarea') NOT NULL DEFAULT 'Eutocico',
    `numero_crias` INT NOT NULL DEFAULT 1,
    `condicion_madre` VARCHAR(50) NOT NULL DEFAULT 'Buena',
    `asistencia_veterinaria` TINYINT(1) NOT NULL DEFAULT 0,
    `observaciones` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_parto_hembra` (`hembra_id`),
    CONSTRAINT `fk_parto_hembra` FOREIGN KEY (`hembra_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `nacimientos` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `parto_id` BIGINT NOT NULL,
    `cria_bovino_id` BIGINT NOT NULL UNIQUE,
    `sexo_cria` ENUM('Macho', 'Hembra') NOT NULL,
    `peso_nacimiento_kg` DECIMAL(6,2) NOT NULL,
    `vigor_cria` VARCHAR(50) NOT NULL DEFAULT 'Vigoroso',
    `estado_cria` ENUM('Viviendo', 'Nacido Muerto', 'Fallecido Postparto') NOT NULL DEFAULT 'Viviendo',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_nac_parto` FOREIGN KEY (`parto_id`) REFERENCES `partos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_nac_bovino` FOREIGN KEY (`cria_bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `control_fertilidad` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `hembra_id` BIGINT NOT NULL,
    `fecha_evaluacion` DATE NOT NULL,
    `condicion_uterina` VARCHAR(100) NOT NULL,
    `estado_ovario` VARCHAR(100) NOT NULL,
    `apta_reproduccion` TINYINT(1) NOT NULL DEFAULT 1,
    `veterinario_id` BIGINT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_fert_hembra` FOREIGN KEY (`hembra_id`) REFERENCES `bovinos` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_fert_vet` FOREIGN KEY (`veterinario_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 9. MÓDULO COMERCIAL Y FINANCIERO
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `clientes` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `nombre_razon_social` VARCHAR(150) NOT NULL,
    `nit_cedula` VARCHAR(30) NOT NULL UNIQUE,
    `telefono` VARCHAR(20) NULL,
    `correo` VARCHAR(100) NULL,
    `direccion` VARCHAR(150) NULL,
    `municipio` VARCHAR(100) NOT NULL,
    `tipo_cliente` ENUM('Frigorifico', 'Ganadero', 'Particular', 'Empresa') NOT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `proveedores` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `nombre_empresa` VARCHAR(150) NOT NULL,
    `nit_cedula` VARCHAR(30) NOT NULL UNIQUE,
    `contacto_principal` VARCHAR(100) NOT NULL,
    `telefono` VARCHAR(20) NOT NULL,
    `correo` VARCHAR(100) NULL,
    `direccion` VARCHAR(150) NULL,
    `tipo_insumos_servicios` VARCHAR(100) NOT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `compras_ganado` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `proveedor_id` BIGINT NOT NULL,
    `fecha_compra` DATE NOT NULL,
    `cantidad_cabezas` INT NOT NULL,
    `peso_total_kg` DECIMAL(10,2) NOT NULL,
    `precio_por_kg` DECIMAL(10,2) NOT NULL,
    `valor_total` DECIMAL(12,2) NOT NULL,
    `guia_sanitaria_ica` VARCHAR(50) NOT NULL,
    `comprador_id` BIGINT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_comp_gan_prov` FOREIGN KEY (`proveedor_id`) REFERENCES `proveedores` (`id`) ON DELETE RESTRICT,
    CONSTRAINT `fk_comp_gan_user` FOREIGN KEY (`comprador_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `ventas_ganado` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `cliente_id` BIGINT NOT NULL,
    `fecha_salida` DATE NOT NULL,
    `cantidad_cabezas` INT NOT NULL,
    `peso_bascula_kg` DECIMAL(10,2) NOT NULL,
    `precio_pactado_kg` DECIMAL(10,2) NOT NULL,
    `valor_total_liquidado` DECIMAL(12,2) NOT NULL,
    `guia_sanitaria_ica` VARCHAR(50) NOT NULL,
    `estado_pago` ENUM('Pagado', 'Pendiente') NOT NULL DEFAULT 'Pagado',
    `vendedor_id` BIGINT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_venta_cliente` (`cliente_id`),
    CONSTRAINT `fk_vta_gan_cli` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE RESTRICT,
    CONSTRAINT `fk_vta_gan_user` FOREIGN KEY (`vendedor_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `ventas_productos` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `cliente_id` BIGINT NOT NULL,
    `producto` VARCHAR(100) NOT NULL,
    `fecha_venta` DATE NOT NULL,
    `cantidad` DECIMAL(10,2) NOT NULL,
    `unidad_medida` VARCHAR(20) NOT NULL,
    `precio_unitario` DECIMAL(10,2) NOT NULL,
    `total_facturado` DECIMAL(12,2) NOT NULL,
    `estado_pago` ENUM('Pagado', 'Pendiente') NOT NULL DEFAULT 'Pagado',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_vta_prod_cli` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `compras_insumos` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `proveedor_id` BIGINT NOT NULL,
    `insumo_id` BIGINT NOT NULL,
    `fecha_compra` DATE NOT NULL,
    `cantidad` DECIMAL(10,2) NOT NULL,
    `precio_unitario` DECIMAL(10,2) NOT NULL,
    `costo_total` DECIMAL(12,2) NOT NULL,
    `numero_factura` VARCHAR(50) NOT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_comp_ins_prov` FOREIGN KEY (`proveedor_id`) REFERENCES `proveedores` (`id`) ON DELETE RESTRICT,
    CONSTRAINT `fk_comp_ins_item` FOREIGN KEY (`insumo_id`) REFERENCES `insumos` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `registro_ingresos` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `finca_id` BIGINT NOT NULL,
    `concepto` VARCHAR(150) NOT NULL,
    `categoria` ENUM('Venta Ganado', 'Venta Leche', 'Venta Productos', 'Servicios', 'Otros') NOT NULL,
    `fecha_ingreso` DATE NOT NULL,
    `monto` DECIMAL(12,2) NOT NULL,
    `metodo_pago` VARCHAR(50) NOT NULL DEFAULT 'Transferencia',
    `referencia_comprobante` VARCHAR(50) NULL,
    `observaciones` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_ing_finca` FOREIGN KEY (`finca_id`) REFERENCES `fincas` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `registro_gastos` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `finca_id` BIGINT NOT NULL,
    `concepto` VARCHAR(150) NOT NULL,
    `categoria` ENUM('Alimentacion', 'Sanidad', 'Nomina', 'Mantenimiento', 'Servicios Publicos', 'Otros') NOT NULL,
    `fecha_gasto` DATE NOT NULL,
    `monto` DECIMAL(12,2) NOT NULL,
    `proveedor_id` BIGINT NULL,
    `metodo_pago` VARCHAR(50) NOT NULL DEFAULT 'Efectivo',
    `referencia_comprobante` VARCHAR(50) NULL,
    `observaciones` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_gast_finca` FOREIGN KEY (`finca_id`) REFERENCES `fincas` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_gast_prov` FOREIGN KEY (`proveedor_id`) REFERENCES `proveedores` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `costos_veterinarios` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `finca_id` BIGINT NOT NULL,
    `bovino_id` BIGINT NULL,
    `concepto_servicio` VARCHAR(150) NOT NULL,
    `veterinario_id` BIGINT NULL,
    `fecha_servicio` DATE NOT NULL,
    `costo_total` DECIMAL(10,2) NOT NULL,
    `factura_numero` VARCHAR(50) NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_cost_vet_finca` FOREIGN KEY (`finca_id`) REFERENCES `fincas` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_cost_vet_bovino` FOREIGN KEY (`bovino_id`) REFERENCES `bovinos` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_cost_vet_user` FOREIGN KEY (`veterinario_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 10. MÓDULO DE SERVICIOS Y COMPLEMENTARIOS
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `servicios_catalogo` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `nombre_servicio` VARCHAR(100) NOT NULL,
    `categoria_area` VARCHAR(50) NOT NULL,
    `descripcion` TEXT NULL,
    `tarifa_estimada` DECIMAL(10,2) NULL,
    `disponibilidad` TINYINT(1) NOT NULL DEFAULT 1,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `solicitudes_servicio` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `finca_id` BIGINT NOT NULL,
    `servicio_id` BIGINT NOT NULL,
    `lote_id` BIGINT NULL,
    `prioridad` ENUM('Baja', 'Normal', 'Alta', 'Urgente') NOT NULL DEFAULT 'Normal',
    `fecha_solicitada` DATE NOT NULL,
    `franja_horaria` VARCHAR(50) NOT NULL,
    `profesional_asignado_id` BIGINT NULL,
    `estado_solicitud` ENUM('Solicitada', 'Asignada', 'En Proceso', 'Finalizada', 'Cancelada') NOT NULL DEFAULT 'Solicitada',
    `notas` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_sol_finca` FOREIGN KEY (`finca_id`) REFERENCES `fincas` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_sol_serv` FOREIGN KEY (`servicio_id`) REFERENCES `servicios_catalogo` (`id`) ON DELETE RESTRICT,
    CONSTRAINT `fk_sol_lote` FOREIGN KEY (`lote_id`) REFERENCES `lotes` (`id`) ON DELETE SET NULL,
    CONSTRAINT `fk_sol_prof` FOREIGN KEY (`profesional_asignado_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `prestamo_reproductores` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `toro_id` BIGINT NOT NULL,
    `modalidad_prestamo` ENUM('Alquiler Diario', 'Por Servicio', 'Convenio Cria') NOT NULL,
    `numero_hembras_aprox` INT NOT NULL,
    `fecha_inicio` DATE NOT NULL,
    `fecha_fin` DATE NOT NULL,
    `guia_movilizacion` VARCHAR(50) NOT NULL,
    `condiciones_acordadas` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_pres_toro` FOREIGN KEY (`toro_id`) REFERENCES `bovinos` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `centro_notificaciones` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `usuario_id` BIGINT NOT NULL,
    `titulo` VARCHAR(100) NOT NULL,
    `mensaje` TEXT NOT NULL,
    `tipo_alerta` ENUM('Informativa', 'Advertencia', 'Critica', 'Exito') NOT NULL DEFAULT 'Informativa',
    `leida` TINYINT(1) NOT NULL DEFAULT 0,
    `fecha_envio` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_notif_user` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `gestion_documentos` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `finca_id` BIGINT NOT NULL,
    `titulo_documento` VARCHAR(100) NOT NULL,
    `categoria` VARCHAR(50) NOT NULL,
    `archivo_url` VARCHAR(255) NOT NULL,
    `fecha_carga` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `subido_por_id` BIGINT NULL,
    CONSTRAINT `fk_doc_finca` FOREIGN KEY (`finca_id`) REFERENCES `fincas` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_doc_user` FOREIGN KEY (`subido_por_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `maquinaria_equipos` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `finca_id` BIGINT NOT NULL,
    `nombre_equipo` VARCHAR(100) NOT NULL,
    `marca_modelo` VARCHAR(100) NOT NULL,
    `numero_serie` VARCHAR(50) NULL,
    `fecha_adquisicion` DATE NOT NULL,
    `estado_operativo` ENUM('Operativo', 'En Mantenimiento', 'Fuera de Servicio') NOT NULL DEFAULT 'Operativo',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_eq_finca` FOREIGN KEY (`finca_id`) REFERENCES `fincas` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `mantenimiento_equipos` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `equipo_id` BIGINT NOT NULL,
    `tipo_mantenimiento` ENUM('Preventivo', 'Correctivo') NOT NULL,
    `fecha_mantenimiento` DATE NOT NULL,
    `descripcion_trabajo` TEXT NOT NULL,
    `costo_mantenimiento` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    `tecnico_responsable` VARCHAR(100) NOT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_maint_eq` FOREIGN KEY (`equipo_id`) REFERENCES `maquinaria_equipos` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `condiciones_climaticas` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `finca_id` BIGINT NOT NULL,
    `fecha_registro` DATE NOT NULL,
    `temperatura_c` DECIMAL(4,1) NOT NULL,
    `precipitacion_mm` DECIMAL(5,1) NOT NULL,
    `humedad_relativa_pct` DECIMAL(4,1) NULL,
    `velocidad_viento_kmh` DECIMAL(4,1) NULL,
    `observaciones` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_clima_finca` FOREIGN KEY (`finca_id`) REFERENCES `fincas` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `copias_seguridad` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `nombre_archivo` VARCHAR(150) NOT NULL,
    `tamano_mb` DECIMAL(8,2) NOT NULL,
    `fecha_generacion` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `tipo_copia` ENUM('Automatica', 'Manual') NOT NULL DEFAULT 'Automatica',
    `estado` ENUM('Exitosa', 'Fallida', 'En Proceso') NOT NULL DEFAULT 'Exitosa',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `sesiones_activas` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `usuario_id` BIGINT NOT NULL,
    `ip_origen` VARCHAR(45) NOT NULL,
    `dispositivo_navegador` VARCHAR(255) NOT NULL,
    `fecha_inicio_sesion` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `ultima_actividad` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `estado_sesion` ENUM('Activa', 'Cerrada', 'Expirada') NOT NULL DEFAULT 'Activa',
    CONSTRAINT `fk_sesion_user` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;

-- ----------------------------------------------------------------------------
-- VISTAS DE APOYO PARA REPORTES Y DASHBOARDS
-- ----------------------------------------------------------------------------

CREATE OR REPLACE VIEW `v_resumen_ganado_activo` AS
SELECT 
    `f`.`nombre` AS `finca_nombre`,
    `b`.`sexo`,
    `b`.`proposito`,
    COUNT(`b`.`id`) AS `total_cabezas`,
    ROUND(AVG(`p`.`peso_kg`), 2) AS `peso_promedio_kg`
FROM `bovinos` `b`
JOIN `fincas` `f` ON `b`.`finca_id` = `f`.`id`
LEFT JOIN (
    SELECT `p1`.`bovino_id`, `p1`.`peso_kg`
    FROM `pesajes` `p1`
    INNER JOIN (
        SELECT `bovino_id`, MAX(`fecha_pesaje`) AS `max_fecha`
        FROM `pesajes` GROUP BY `bovino_id`
    ) `p2` ON `p1`.`bovino_id` = `p2`.`bovino_id` AND `p1`.`fecha_pesaje` = `p2`.`max_fecha`
) `p` ON `b`.`id` = `p`.`bovino_id`
WHERE `b`.`estado_productivo` = 'Activo'
GROUP BY `f`.`nombre`, `b`.`sexo`, `b`.`proposito`;

CREATE OR REPLACE VIEW `v_produccion_diaria_leche` AS
SELECT 
    `b`.`finca_id`,
    `pl`.`fecha_ordeno`,
    COUNT(DISTINCT `pl`.`bovino_id`) AS `vacas_ordenadas`,
    SUM(`pl`.`litros_total`) AS `total_litros`,
    ROUND(AVG(`pl`.`litros_total`), 2) AS `promedio_litros_vaca`
FROM `produccion_leche` `pl`
JOIN `bovinos` `b` ON `pl`.`bovino_id` = `b`.`id`
GROUP BY `b`.`finca_id`, `pl`.`fecha_ordeno`;
