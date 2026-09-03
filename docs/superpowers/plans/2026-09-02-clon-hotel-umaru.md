# Clon Visual Hotel Umaru Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Construir un clon visual 100% idéntico y responsive del sitio web https://hotelumaru.com/es/ utilizando HTML5 semántico, CSS3 modular y JS ligero bajo el entorno Vite del repositorio, sirviendo assets locales de alta calidad.

**Architecture:** La solución reemplaza el `index.html` monolítico y pesado por una estructura limpia y modular. Los estilos se descomponen en submódulos CSS por sección dentro de `src/styles/` (`variables.css`, `base.css`, `header.css`, `hero.css`, `booking.css`, `rooms.css`, `experiences.css`, `amenities.css`, `footer.css`, `responsive.css`), unificados en `src/style.css`. La interactividad de la UI (menú móvil, header sticky, scroll suave) se gestiona en `src/js/ui-interactions.js`.

**Tech Stack:** HTML5 Semántico, CSS3 (CSS Variables, Flexbox, CSS Grid), Vanilla JavaScript (ES6+), Vite v7.

## Global Constraints

- Fidelidad visual total a https://hotelumaru.com/es/.
- Cero dependencias pesadas de runtime o WordPress/Elementor.
- Assets de imagen tomados de las fotos originales existentes en `public/assets/original/` o `public/wp-clone/`.
- Tipografías: Playfair Display (encabezados elegantes) y Montserrat/Inter (cuerpo y botones) vía Google Fonts.
- Totalmente responsive en Desktop (>992px), Tablet (768px-991px) y Móvil (<768px).

---

### Task 1: Sistema de Diseño y Tokens CSS Base

**Files:**
- Create: `src/styles/variables.css`
- Create: `src/styles/base.css`
- Create: `src/style.css`

**Interfaces:**
- Produces: Variables CSS (`--color-primary`, `--font-heading`, etc.) y estilos globales compartidos por todas las secciones.

- [ ] **Step 1: Crear `src/styles/variables.css` con la paleta y tipografías oficiales**
  Definir colores (#C5A880 dorado, #1A1A1A carbón, #333333 textos, #F9F9F8 fondos alternados), fuentes Playfair Display y Montserrat, espaciados y sombras.

- [ ] **Step 2: Crear `src/styles/base.css` con reset y normalización**
  Box-sizing, márgenes cero, tipografía base, utilidades de contenedor (`.container`, `.section-title`, `.btn-primary`, `.btn-outline`).

- [ ] **Step 3: Crear `src/style.css` que importe los módulos**
  Importar `@import './styles/variables.css';` y `@import './styles/base.css';`.

- [ ] **Step 4: Verificar carga en Vite**
  Comprobar que Vite procesa los archivos CSS sin advertencias ni errores de sintaxis.

---

### Task 2: Top Bar, Header y Navegación Responsive (Sticky & Menú Móvil)

**Files:**
- Create: `src/styles/header.css`
- Create: `src/js/ui-interactions.js`
- Modify: `index.html`

**Interfaces:**
- Consumes: Tokens de `variables.css`.
- Produces: Header fijo con logo oficial, enlaces de navegación, botón "Reservar Ahora" y cajón desplegable móvil.

- [ ] **Step 1: Diseñar el Top Bar y Header en `index.html`**
  Estructura semántica de `<div class="topbar">` y `<header class="site-header">` con logo, enlaces a secciones, selector de idioma y botón CTA.

- [ ] **Step 2: Implementar estilos en `src/styles/header.css`**
  Topbar oscuro con enlaces e iconos, navbar sticky con fondo blanco/glassmorphism, transiciones suaves y botón dorado.

- [ ] **Step 3: Implementar interacción del menú móvil y scroll en `src/js/ui-interactions.js`**
  Apertura y cierre del drawer móvil mediante botón hamburguesa, cierre al hacer clic en enlace y cambio de sombra en scroll.

- [ ] **Step 4: Verificar navegación en desktop y móvil**
  Comprobar comportamiento del header y menú responsive.

---

### Task 3: Portada Hero y Barra Flotante de Disponibilidad (Booking Bar)

**Files:**
- Create: `src/styles/hero.css`
- Create: `src/styles/booking.css`
- Modify: `index.html`

**Interfaces:**
- Consumes: Variables CSS y assets fotográficos de portada.
- Produces: Hero visual impactante con título *"Descubre Ayacucho con confort y elegancia"* y barra de reserva flotante.

- [ ] **Step 1: Estructurar sección Hero y Barra de Reserva en `index.html`**
  Hero con imagen de fondo, overlay sutil, títulos `h1`/`p` y barra con Llegada, Salida, Huéspedes y botón "Consultar Disponibilidad".

- [ ] **Step 2: Aplicar estilos en `src/styles/hero.css`**
  Altura 85vh+, centrado de contenido, tipografía serif dorada/blanca y botones de acción.

- [ ] **Step 3: Aplicar estilos en `src/styles/booking.css`**
  Tarjeta flotante superpuesta con sombra profunda (`--shadow-lg`), inputs de fecha estilizados, controles de huéspedes y botón de disponibilidad.

- [ ] **Step 4: Verificar visualización y responsive**
  Comprobar que en pantallas pequeñas la barra de reserva se organice de forma apilada y legible.

---

### Task 4: Sección "Sobre el Hotel" y Catálogo de Habitaciones (Room Showcase)

**Files:**
- Create: `src/styles/rooms.css`
- Modify: `index.html`

**Interfaces:**
- Consumes: Fotografías de habitaciones de `public/assets/original/`.
- Produces: Showcase de las 4 habitaciones principales con precios, comodidades y botón de reserva.

- [ ] **Step 1: Estructurar sección Sobre el Hotel y Habitaciones en `index.html`**
  Bloque "Un Lugar para Descansar y Reconectar" y catálogo de habitaciones (Simple Estándar S/ 150, Doble Clásica S/ 180, Matrimonial Superior S/ 210, Suite Familiar S/ 240).

- [ ] **Step 2: Aplicar estilos en `src/styles/rooms.css`**
  Grid de tarjetas con relación de aspecto cuidada en imágenes, badges de precio con acento dorado, listas de servicios (WiFi, TV, desayuno, baño privado) y botones interactivos.

- [ ] **Step 3: Verificar ajuste de tarjetas**
  Verificar cuadrícula de 3-4 columnas en desktop, 2 en tablet y 1 en móvil.

---

### Task 5: Experiencias Umaru, Servicios (Amenities) y Galería

**Files:**
- Create: `src/styles/experiences.css`
- Create: `src/styles/amenities.css`
- Create: `src/styles/gallery.css`
- Modify: `index.html`

**Interfaces:**
- Consumes: Fotografías de experiencias ayacuchanas y galería.
- Produces: Grilla interactiva de turismo, tarjetas de servicios del hotel y mosaico de fotos.

- [ ] **Step 1: Estructurar secciones de Experiencias, Servicios y Galería en `index.html`**
  Tarjetas con fotos de destinos (Plaza de Huamanga, Wari, Naturaleza, Gastronomía, Festividades) y cuadrícula de comodidades con iconos SVG.

- [ ] **Step 2: Estilizar Experiencias en `src/styles/experiences.css`**
  Efecto zoom sutil en hover (`transform: scale(1.05)`), degradados oscuros sobre imagen para texto blanco nítido.

- [ ] **Step 3: Estilizar Servicios e Instalaciones en `src/styles/amenities.css`**
  Tarjetas limpias con icono SVG dorado, título y descripción concisa de cada amenidad.

- [ ] **Step 4: Estilizar Galería en `src/styles/gallery.css`**
  Mosaico fotográfico estético de las instalaciones y detalles del hotel.

---

### Task 6: Sección de Contacto, Footer Oficial y Botón WhatsApp Flotante

**Files:**
- Create: `src/styles/footer.css`
- Create: `src/styles/responsive.css`
- Modify: `index.html`

**Interfaces:**
- Consumes: Datos de contacto oficiales y enlaces de navegación.
- Produces: Pie de página corporativo, mapa/información de ubicación y botón WhatsApp persistente.

- [ ] **Step 1: Estructurar Footer, Ubicación y Botón WhatsApp en `index.html`**
  Footer con 4 columnas (identidad del hotel, enlaces directos, contacto y dirección, libro de reclamaciones / legal) y widget flotante de WhatsApp.

- [ ] **Step 2: Aplicar estilos en `src/styles/footer.css`**
  Fondo oscuro premium (`#141414`), tipografía fina, enlaces con hover dorado y botón WhatsApp circular fijo (`bottom: 24px; right: 24px`).

- [ ] **Step 3: Unificar reglas responsive finales en `src/styles/responsive.css`**
  Ajustes de márgenes, paddings y jerarquías tipográficas para resoluciones <992px y <576px.

- [ ] **Step 4: Validar build de producción completo**
  Ejecutar `npm run build` y verificar que la compilación se complete sin ningún error.

---

### Task 7: Verificación Visual Integral y Pruebas en Navegador

**Files:**
- Inspect: `dist/index.html`
- Test: Local preview con Vite

- [ ] **Step 1: Iniciar servidor local de desarrollo o preview**
  Ejecutar `npm run preview` o `npm run dev`.

- [ ] **Step 2: Validar carga de todos los assets de imágenes locales**
  Asegurar que ninguna imagen muestre icono roto (404).

- [ ] **Step 3: Validar responsive en resoluciones estándar (Desktop, Tablet, Móvil)**
  Comprobar layout en 1440px, 768px y 375px.
