/**
 * ==========================================================================
 * TERRABOVINO — Sistema de Gestión Ganadera
 * JavaScript Principal de Aplicación Frontend
 * Preparado para Integración con API REST (JSON / fetch)
 * ==========================================================================
 */

(() => {
  "use strict";

  // Configuración de API REST
  const API_CONFIG = {
    baseUrl: "http://localhost:8080/api/v1", // URL base para despliegue backend futuro
    timeout: 10000,
    headers: {
      "Content-Type": "application/json",
      "Accept": "application/json"
    }
  };

  /**
   * Módulo Auxiliar para Llamadas a la API REST
   */
  const TerrabovinoAPI = {
    /**
     * Obtiene el token de autenticación (JWT) almacenado
     */
    getToken() {
      return localStorage.getItem("tb_auth_token") || "";
    },

    /**
     * Realiza peticiones HTTP genéricas con fetch()
     */
    async request(endpoint, options = {}) {
      const url = `${API_CONFIG.baseUrl}${endpoint}`;
      const headers = {
        ...API_CONFIG.headers,
        ...options.headers
      };

      const token = this.getToken();
      if (token) {
        headers["Authorization"] = `Bearer ${token}`;
      }

      const config = {
        ...options,
        headers
      };

      try {
        /* 
         * TODO [API REST]: Activar esta sección al conectar con el backend real:
         * const response = await fetch(url, config);
         * if (!response.ok) {
         *   const errorData = await response.json().catch(() => ({}));
         *   throw new Error(errorData.mensaje || `Error HTTP: ${response.status}`);
         * }
         * return await response.json();
         */

        // Simulación frontend para pruebas sin servidor backend
        return new Promise((resolve) => {
          setTimeout(() => {
            resolve({ ok: true, timestamp: new Date().toISOString() });
          }, 300);
        });
      } catch (error) {
        console.error(`[TerrabovinoAPI Error] ${options.method || 'GET'} ${url}:`, error);
        throw error;
      }
    },

    // Métodos REST Helper
    get(endpoint) {
      return this.request(endpoint, { method: "GET" });
    },

    post(endpoint, data) {
      return this.request(endpoint, {
        method: "POST",
        body: JSON.stringify(data)
      });
    },

    put(endpoint, data) {
      return this.request(endpoint, {
        method: "PUT",
        body: JSON.stringify(data)
      });
    },

    delete(endpoint) {
      return this.request(endpoint, { method: "DELETE" });
    }
  };

  /**
   * Módulo de Notificaciones Toast (Feedback al usuario)
   */
  function showToast(message, variant = "success") {
    let container = document.getElementById("tb-toast-container");
    if (!container) {
      container = document.createElement("div");
      container.id = "tb-toast-container";
      container.className = "position-fixed bottom-0 end-0 p-3";
      container.style.zIndex = "1090";
      document.body.appendChild(container);
    }

    const toastEl = document.createElement("div");
    toastEl.className = `alert alert-${variant} alert-dismissible fade show shadow-sm mb-2`;
    toastEl.setAttribute("role", "alert");
    toastEl.innerHTML = `
      <div class="d-flex align-items-center gap-2">
        <span>${message}</span>
      </div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
    `;

    container.appendChild(toastEl);

    setTimeout(() => {
      toastEl.classList.remove("show");
      setTimeout(() => toastEl.remove(), 250);
    }, 4000);
  }

  /**
   * Convierte los datos de cualquier formulario HTML en un Objeto JSON
   */
  function formToJSON(form) {
    const formData = new FormData(form);
    const json = {};

    formData.forEach((value, key) => {
      // Manejo de valores numéricos, booleanos o múltiples
      if (json[key] !== undefined) {
        if (!Array.isArray(json[key])) {
          json[key] = [json[key]];
        }
        json[key].push(value);
      } else {
        if (value === "true") json[key] = true;
        else if (value === "false") json[key] = false;
        else if (!isNaN(value) && value.trim() !== "" && !key.includes("fecha") && !key.includes("codigo") && !key.includes("arete") && !key.includes("telefono")) {
          json[key] = Number(value);
        } else {
          json[key] = value;
        }
      }
    });

    return json;
  }

  /**
   * Captura e Intercepta los envíos de formularios para procesamiento dinámico / API REST
   */
  function setupFormSubmissions() {
    const forms = document.querySelectorAll("form");

    forms.forEach((form) => {
      form.addEventListener("submit", async (event) => {
        // Intercepta siempre para evitar la recarga predeterminada de página
        event.preventDefault();

        // Validaciones nativas HTML5
        if (!form.checkValidity()) {
          event.stopPropagation();
          form.classList.add("was-validated");
          showToast("Por favor completa todos los campos requeridos correctamente.", "warning");
          return;
        }

        form.classList.add("was-validated");

        // Construir objeto payload JSON estandarizado
        const payload = formToJSON(form);
        const endpoint = form.getAttribute("data-api-endpoint") || form.getAttribute("action") || "/api/v1/recurso";
        const method = form.getAttribute("method") ? form.getAttribute("method").toUpperCase() : "POST";

        console.log(`[Form Submit] Método: ${method} | Endpoint: ${endpoint}`, payload);

        try {
          /* 
           * PUNTO DE INTEGRACIÓN CON API REST:
           * Descomentar para conectar con servidor real:
           * const result = await TerrabovinoAPI.request(endpoint, { method, body: JSON.stringify(payload) });
           */

          // Respuesta simulada para pruebas locales de UI
          const formName = form.getAttribute("id") || "Formulario";
          showToast(`<strong>Operación exitosa:</strong> Registro procesado correctamente.`, "success");

          // Cerrar modal asociado si el formulario estaba dentro de uno
          const modalParent = form.closest(".modal");
          if (modalParent && window.bootstrap) {
            const modalInstance = window.bootstrap.Modal.getInstance(modalParent);
            if (modalInstance) {
              modalInstance.hide();
            }
          }

          // Reiniciar formulario salvo que sea de búsqueda
          if (!form.classList.contains("form-busqueda")) {
            form.reset();
            form.classList.remove("was-validated");
          }

        } catch (error) {
          showToast(`Error al procesar la solicitud: ${error.message}`, "danger");
        }
      });
    });
  }

  /**
   * Búsqueda y Filtrado Dinámico de Registros en Tablas HTML
   */
  function setupTableFiltering() {
    const tables = document.querySelectorAll("table.app-table");

    tables.forEach((table, index) => {
      const tbody = table.querySelector("tbody");
      if (!tbody) return;

      // Buscar si la vista ya tiene una barra de búsqueda dedicada
      const existingFilterInput = document.querySelector(`input[data-table-target="#${table.id}"]`) ||
                                  document.querySelector("input[type='search']");

      if (existingFilterInput) {
        existingFilterInput.addEventListener("input", () => {
          filterTable(table, existingFilterInput.value);
        });
      }
    });
  }

  /**
   * Función auxiliar para filtrar filas de una tabla según un texto de búsqueda
   */
  function filterTable(table, queryText) {
    const tbody = table.querySelector("tbody");
    if (!tbody) return;

    const query = queryText.toLowerCase().trim();
    const rows = Array.from(tbody.querySelectorAll("tr:not(.empty-state-row)"));
    let visibleCount = 0;

    rows.forEach((row) => {
      const text = row.textContent.toLowerCase();
      const isMatch = !query || text.includes(query);
      row.style.display = isMatch ? "" : "none";
      if (isMatch) visibleCount++;
    });

    // Controlar estado vacío (empty state)
    let emptyRow = tbody.querySelector(".empty-state-row");
    if (visibleCount === 0 && query !== "") {
      if (!emptyRow) {
        emptyRow = document.createElement("tr");
        emptyRow.className = "empty-state-row";
        const colCount = table.querySelectorAll("th").length || 6;
        emptyRow.innerHTML = `
          <td colspan="${colCount}" class="text-center py-4 muted">
            <div class="py-2">
              <i class="bi bi-search display-6 d-block mb-2 text-muted"></i>
              <span>No se encontraron registros que coincidan con "<strong>${queryText}</strong>"</span>
            </div>
          </td>
        `;
        tbody.appendChild(emptyRow);
      } else {
        emptyRow.classList.remove("d-none");
      }
    } else if (emptyRow) {
      emptyRow.classList.add("d-none");
    }

    // Actualizar indicador de contador de registros si existe en la vista
    const countBadge = document.querySelector(`[data-table-count="#${table.id}"]`);
    if (countBadge) {
      countBadge.textContent = `${visibleCount} registro(s)`;
    }
  }

  /**
   * Manejador de Modales CRUD (Carga dinámica de datos para Ver/Editar/Eliminar)
   */
  function setupCRUDModalHandlers() {
    // Captura clicks en botones de acción dentro de tablas
    document.addEventListener("click", async (event) => {
      const btn = event.target.closest("button[data-bs-toggle='modal'], a[data-bs-toggle='modal']");
      if (!btn) return;

      const recordId = btn.getAttribute("data-id");
      const targetModalId = btn.getAttribute("data-bs-target");
      if (!targetModalId) return;

      const modalEl = document.querySelector(targetModalId);
      if (!modalEl) return;

      // Modal de Confirmación de Eliminación
      if (targetModalId.includes("Eliminar")) {
        const confirmBtn = modalEl.querySelector("[data-action='confirm-delete']");
        const idLabel = modalEl.querySelector("[data-field='record-id']");
        if (idLabel) idLabel.textContent = recordId || "#--";
        if (confirmBtn) {
          confirmBtn.setAttribute("data-record-id", recordId || "");
        }
      }

      // Modal de Edición (Carga datos en el formulario)
      if (targetModalId.includes("Editar") && recordId) {
        /*
         * TODO [API REST]: Obtener datos actualizados del registro vía GET:
         * const recordData = await TerrabovinoAPI.get(`/recurso/${recordId}`);
         * populateForm(modalEl.querySelector("form"), recordData);
         */
        const row = btn.closest("tr");
        if (row) {
          const cells = row.querySelectorAll("td");
          const form = modalEl.querySelector("form");
          if (form && cells.length > 0) {
            // Asigna los primeros valores visibles al formulario como demostración frontend
            const inputs = form.querySelectorAll("input:not([type='hidden']), select, textarea");
            inputs.forEach((input, i) => {
              if (cells[i] && input.type !== "file" && input.type !== "password") {
                input.value = cells[i].textContent.trim();
              }
            });
          }
        }
      }

      // Modal de Ver Detalle
      if (targetModalId.includes("Ver") || targetModalId.includes("Detalle")) {
        const row = btn.closest("tr");
        if (row) {
          const cells = row.querySelectorAll("td");
          const detailContainer = modalEl.querySelector(".modal-detail-content");
          if (detailContainer && cells.length > 0) {
            let html = "<ul class='list-group list-group-flush'>";
            cells.forEach((cell, idx) => {
              const tableTh = cell.closest("table")?.querySelectorAll("th")[idx];
              const headerText = tableTh ? tableTh.textContent.trim() : `Campo ${idx + 1}`;
              if (headerText.toLowerCase() !== "acciones" && headerText.toLowerCase() !== "opciones") {
                html += `<li class='list-group-item d-flex justify-content-between align-items-center'>
                  <strong class='text-muted small'>${headerText}:</strong>
                  <span>${cell.innerHTML.trim()}</span>
                </li>`;
              }
            });
            html += "</ul>";
            detailContainer.innerHTML = html;
          }
        }
      }
    });

    // Delegación para el botón de confirmar eliminación
    document.addEventListener("click", async (event) => {
      const confirmDeleteBtn = event.target.closest("[data-action='confirm-delete']");
      if (!confirmDeleteBtn) return;

      const recordId = confirmDeleteBtn.getAttribute("data-record-id");
      console.log(`[API DELETE] Eliminando registro ID: ${recordId}`);

      try {
        /*
         * TODO [API REST]: Activar petición de borrado:
         * await TerrabovinoAPI.delete(`/recurso/${recordId}`);
         */

        showToast(`Registro #${recordId || ''} eliminado correctamente.`, "success");

        const modalEl = confirmDeleteBtn.closest(".modal");
        if (modalEl && window.bootstrap) {
          const modalInstance = window.bootstrap.Modal.getInstance(modalEl);
          if (modalInstance) modalInstance.hide();
        }
      } catch (error) {
        showToast(`Error al eliminar registro: ${error.message}`, "danger");
      }
    });
  }

  /**
   * Resaltado automático de enlace activo en la barra lateral según la URL actual
   */
  function highlightActiveNavLink() {
    const currentPath = window.location.pathname;
    const currentFile = currentPath.split("/").pop() || "index.html";

    const navLinks = document.querySelectorAll(".app-sidebar nav a[href], .app-mobile-nav nav a[href]");
    navLinks.forEach((link) => {
      const href = link.getAttribute("href");
      if (!href) return;
      const hrefFile = href.split("/").pop();

      if (hrefFile === currentFile) {
        link.setAttribute("aria-current", "page");
        link.classList.add("active");
        
        // Abrir el contenedor desplegable <details> padre
        const parentDetails = link.closest("details");
        if (parentDetails) {
          parentDetails.setAttribute("open", "");
        }
      }
    });
  }

  // Inicialización global al cargar el DOM
  document.addEventListener("DOMContentLoaded", () => {
    highlightActiveNavLink();
    setupFormSubmissions();
    setupTableFiltering();
    setupCRUDModalHandlers();
  });

  // Exponer API globalmente en el scope window para uso avanzado
  window.TerrabovinoApp = {
    API: TerrabovinoAPI,
    showToast,
    filterTable
  };
})();
