# Proyecto: Portal de Gestión — Estudio Pérez Arias

## Contexto general

Se está desarrollando un sistema de gestión contable para el **Estudio Pérez Arias** (estudioperezarias.com.ar), un estudio contable-tributario-laboral de Córdoba, Argentina, con 65 años de trayectoria.

El sistema tiene **dos portales diferenciados**:
- **Portal del contador**: panel de gestión de todos los clientes del estudio
- **Portal del cliente**: vista propia de su situación fiscal

---

## Stack de fuentes de datos

### ARCA (ex AFIP) — Web Services oficiales (SOAP/XML)

La autenticación con ARCA requiere:
1. **Certificado digital** (.crt) + **clave privada** (.key) generados con OpenSSL
2. El CSR se sube al portal ARCA (WSASS para testing, "Administración de Certificados Digitales" para producción) con clave fiscal
3. El certificado se usa para llamar al **WSAA** y obtener un Ticket de Acceso (token + sign)
4. Con el TA se consumen los Web Services de negocio

**Certificado de testing ya generado:**
- Alias: `ESTUDIOPACERT`
- CUIT: `20467087100`
- Vence: junio 2028
- El .crt fue descargado del WSASS de ARCA

**Web Services de ARCA relevantes para este proyecto:**

| Requerimiento | Web Service |
|---|---|
| Facturación / libro digital | `wsfe` / `wsfex` |
| IVA compras y ventas digital | `wsfev1` |
| Resumen compras/ventas | `wsfe` |
| Aviso límite facturación monotributo | Calculado desde datos de `wsfe` |
| Proyección responsable inscripto | Calculado desde datos de `wsfe` |
| Domicilio Fiscal Electrónico (notificaciones) | `wdféd` — requiere scraping del portal (no tiene WS oficial) |
| Deudas / cuentas tributarias | Sin WS oficial — evaluar alternativas |
| Vencimientos | Sin WS oficial — evaluar alternativas |
| F931 (SUSS) | Sin WS oficial — evaluar alternativas |

**Para los ítems sin WS oficial**, la decisión fue NO hacer scraping. Se evaluará:
- Ingreso manual por parte del contador para esos datos
- O consulta directa al portal por el propio usuario
- O contacto con ARCA para accesos especiales

### IIBB Córdoba — Rentas Córdoba

Rentas Córdoba **no tiene API pública para desarrolladores**. Solo ofrece portal web con login por CiDi o Clave Fiscal de ARCA. Opciones:

1. Consultar a Rentas Córdoba si existe convenio especial para software contable
2. Dejar IIBB Córdoba para una segunda etapa
3. El contador ingresa manualmente para esa parte

**Foco actual: solo Córdoba** (no otras provincias por ahora).

---

## Requerimientos funcionales

Listado original del cliente (a profundizar):

- Revisar deudas y avisar
- Revisar facturaciones y alertar si está pasado el límite
- Mostrar vencimientos y avisar
- Bajar notificaciones (domicilio electrónico)
- Poder descargar la información
- Bajar facturas / libro digital
- F931
- IVA compras y ventas digital
- IIBB
- Notificaciones (domicilio electrónico)
- Resumen de compras y ventas
- Aviso si se pasó la facturación (monotributo o proyecciones de responsable inscripto)
- Aviso de deudas

---

## Diseño visual

### Identidad del estudio
- **Logo**: https://estudioperezarias.com.ar/img/logo-simple.png
- **Paleta**: dorado `#c9a84c`, negro `#1a1a1a`, blanco `#fff`, gris claro `#f7f4ee`
- **Tipografía**: Montserrat (weights 300, 400, 600, 700, 800, 900)
- **Estilo**: profesional moderno, similar a Fiscalink (arca-panel.onrender.com)

### Referencias visuales
- **Fiscalink**: https://arca-panel.onrender.com — referencia directa de funcionalidad y estilo
- **Punto Fiscal**: https://puntofiscal.com.ar — referencia adicional

### Lo que ya está diseñado

#### Landing page (estudioperezarias.com.ar)
Réplica de la página actual con agregado del acceso al portal:
- Top bar oscuro: teléfono + redes + **botón "Portal clientes"** + botón "Consultanos"
- Navbar blanca: logo + links de navegación
- Hero con foto, título "ADMINISTRACIÓN INTEGRAL", subtítulo y botón "Conocé más"
- Sección about con logo y descripción del estudio
- **Sección nueva de acceso al portal** con dos tarjetas:
  - "Soy cliente" → portal del cliente
  - "Soy contador" → panel del estudio
- Footer oscuro

---

## Pantallas pendientes de diseñar (en orden)

1. **Login** — pantalla de ingreso (con selector de rol: contador / cliente)
2. **Dashboard del contador** — vista general de todos los clientes, alertas, vencimientos de la semana
3. **Vista detalle de un cliente** (desde el panel del contador)
4. **Portal del cliente** — su propia vista: facturación, IVA, vencimientos, notificaciones

---

## Notas técnicas para Claude Code

- Usar **HTML + Tailwind CSS** para los mockups/pantallas
- Íconos: **Tabler Icons** (`https://cdn.jsdelivr.net/npm/@tabler/icons-webfont@latest/tabler-icons.min.css`)
- Fuente: Google Fonts Montserrat
- No usar frameworks JS por ahora, solo HTML/CSS estático para los diseños
- Los archivos de pantallas deben ser independientes (un HTML por pantalla)
- Mantener consistencia de paleta: dorado `#c9a84c`, negro `#1a1a1a`, gris `#f7f4ee`

### Estructura de archivos sugerida
```
/
├── index.html          # Landing page (ya diseñada)
├── login.html          # Pantalla de login
├── contador/
│   ├── dashboard.html  # Panel principal del contador
│   └── cliente.html    # Vista detalle de un cliente
└── cliente/
    └── portal.html     # Portal del cliente
```

---

## Comandos útiles para recordar (ARCA / OpenSSL)

```bash
# Generar clave privada
openssl genrsa -out mi_clave.key 4096

# Generar CSR
openssl req -new -key mi_clave.key \
  -subj "/C=AR/O=ESTUDIO_PEREZ_ARIAS/CN=ESTUDIOPACERT/serialNumber=CUIT 20467087100" \
  -out mi_pedido.csr
```

El flujo de autenticación ARCA:
1. Clave privada + certificado → firmar XML de login
2. Enviar al WSAA → recibir token + sign (Ticket de Acceso, válido ~12hs)
3. Usar token + sign en cada llamada a los WS de negocio (wsfe, etc.)
