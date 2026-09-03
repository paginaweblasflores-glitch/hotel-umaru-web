# Especificación de Diseño: Clon Visual Fiel de Hotel Umaru

**Fecha:** 2026-09-02  
**Proyecto:** Hotel Umaru Web  
**Objetivo:** Clonar idénticamente a nivel visual la página web principal de [Hotel Umaru](https://hotelumaru.com/es/) utilizando una arquitectura limpia y moderna en Vite (HTML5 semántico, CSS3 modular y JS ligero), garantizando máxima fidelidad estética, responsive design y carga ultrarrápida sin dependencias de WordPress ni Elementor.

---

## 1. Contexto y Objetivos

El cliente requiere replicar la presencia digital de Hotel Umaru (Ayacucho, Perú) con una fidelidad visual del 100% respecto al sitio de producción actual (`https://hotelumaru.com/es/`). 

### Objetivos Clave
- **Fidelidad Estética Total:** Reproducir exactamente la paleta de colores (dorados, tierra, blanco y negro boutique), tipografías clásicas y modernas (Playfair Display / Montserrat), espaciados, tarjetas y elementos visuales.
- **Código Limpio y Mantenible:** Eliminar la sobrecarga de WordPress/Elementor (cientos de scripts pesados, CSS inflado y telemetría innecesaria), sustituyéndolos por HTML5 estructurado y CSS3 modular.
- **Enfoque Puramente Visual e Interactivo en Fase 1:** La página reflejará la interfaz completa, navegación responsive, selector de disponibilidad y tarjetas de habitaciones sin lógica compleja de backend o transacciones en este hito.
- **Assets Locales y Confiables:** Alojar imágenes, logotipos y recursos fotográficos de forma local para garantizar que la web cargue instantáneamente y sin depender de servidores externos.

---

## 2. Arquitectura de Archivos

El proyecto se estructurará bajo el entorno Vite existente:

```
hotel-umaru/
├── index.html                   # Documento principal con estructura semántica completa
├── vite.config.js               # Configuración Vite
├── package.json                 # Scripts de desarrollo y dependencias
├── public/
│   ├── assets/
│   │   ├── images/              # Fotografías de habitaciones, fachada, galería y experiencias
│   │   ├── icons/               # Iconografía SVG limpia para servicios y comodidades
│   │   └── logo.png             # Logotipo corporativo de Hotel Umaru
│   └── favicon.ico
└── src/
    ├── styles/
    │   ├── variables.css        # Variables CSS: colores, tipografía, sombras, radios de borde
    │   ├── base.css             # Resets globales, normalizaciones y utilidades
    │   ├── header.css           # Top bar informativo, navegación fija (sticky) y menú móvil
    │   ├── hero.css             # Portada principal y barra de disponibilidad flotante
    │   ├── rooms.css            # Grilla y tarjetas de habitaciones con precios y detalles
    │   ├── experiences.css      # Módulos de turismo y cultura ayacuchana
    │   ├── amenities.css        # Sección de servicios e instalaciones
    │   ├── gallery.css          # Galería de imágenes y testimonios
    │   ├── footer.css           # Pie de página con enlaces, datos de contacto y copyright
    │   └── responsive.css       # Media queries para tablet y móvil (breakpoints 992px, 768px, 480px)
    ├── js/
    │   ├── main.js              # Inicialización de la aplicación
    │   └── ui-interactions.js   # Manejo de menú móvil hamburguesa, sticky header y smooth scroll
    └── style.css                # Importador principal de todos los módulos CSS
```

---

## 3. Especificación de Secciones y Componentes

### 3.1 Top Bar Superior
- **Contenido:** Teléfono (+51 966 612 000 / contacto oficial), correo electrónico (`reservas@hotelumaru.com`), dirección (`Jr. Bellido / Ayacucho, Perú`) y selector de idioma (ES / EN).
- **Estilo:** Fondo oscuro (#1A1A1A), texto en color marfil/blanco suave (#EEEEEE), tipografía compacta (13px Montserrat).

### 3.2 Header & Navegación (Sticky Navbar)
- **Logotipo:** Logo oficial de Hotel Umaru con alineación izquierda.
- **Menú Principal:** Enlaces a `#inicio`, `#nosotros`, `#habitaciones`, `#experiencias`, `#servicios`, `#galeria`, `#contacto`.
- **Botón CTA:** "Reservar Ahora" con estilo botón dorado (`background: #C5A880; color: #FFF`).
- **Responsive:** En pantallas menores a 992px, se muestra botón hamburguesa que abre un cajón lateral animado con los mismos enlaces.

### 3.3 Hero Section (Portada)
- **Fondo:** Imagen panorámica del hotel con overlay oscuro degradado para asegurar contraste y legibilidad.
- **Títulos:**
  - `h1`: *"Descubre Ayacucho con confort y elegancia"* (Playfair Display, 48px en desktop, 32px en móvil).
  - Subtítulo: *"A minutos del centro histórico — Un lugar para descansar y reconectar"*.
- **Acciones:** Botón principal *"Ver Habitaciones"* (scroll suave) y botón secundario transparente *"Conocer el Hotel"*.

### 3.4 Barra de Disponibilidad Flotante (Booking Bar)
- **Disposición:** Tarjeta flotante superpuesta entre el final del hero y el inicio de la siguiente sección.
- **Campos:**
  - Fecha de Llegada (Check-in) con selector de fecha.
  - Fecha de Salida (Check-out) con selector de fecha.
  - Huéspedes (Adultos / Niños) con selector numérico.
  - Botón *"Consultar Disponibilidad"* estilizado en dorado.
- **Responsive:** En pantallas móviles, los campos se apilan verticalmente de manera ergonómica.

### 3.5 Sección "Un Lugar para Descansar y Reconectar" (Sobre el Hotel)
- **Layout:** Grid de 2 columnas (imagen con borde estilizado a la izquierda + texto descriptivo a la derecha).
- **Destacados:** 3 tarjetas con iconos (Ubicación privilegiada, confort superior, hospitalidad ayacuchana).

### 3.6 Catálogo de Habitaciones (Rooms Showcase)
- **Tarjetas de Habitación:**
  1. *Habitación Simple Estándar* (S/ 150.00 / noche)
  2. *Habitación Doble Clásica* (S/ 180.00 / noche)
  3. *Habitación Matrimonial Superior* (S/ 210.00 / noche)
  4. *Suite Familiar Umaru* (S/ 240.00 / noche)
- **Elementos de cada tarjeta:** Fotografía en alta resolución, nombre de habitación, precio por noche destacado, iconos de amenidades (cama, baño privado, WiFi, TV, desayuno) y botón *"Reservar"*.

### 3.7 Experiencias Umaru & Ayacucho
- Grilla de tarjetas con fotografías y etiquetas:
  - *Destinos & Rutas Históricas*
  - *Arte & Cultura Ayacuchana*
  - *Festividades Tradicionales*
  - *Naturaleza Andina*
  - *Ruta Gastronómica*
- Efecto hover: Zoom suave en imagen y elevación sutil.

### 3.8 Servicios & Comodidades (Amenities)
- Grilla de 6 servicios principales con iconos limpios y descripciones breves:
  - Desayuno Buffet Andino
  - Recepción 24 horas
  - Wi-Fi de alta velocidad
  - Custodia de equipaje
  - Asistencia en tours y traslados
  - Servicio a la habitación

### 3.9 Galería & Testimonios
- Galería con fotos seleccionadas del hotel (fachada, patio interior, habitaciones, detalles).
- Carrusel/tarjetas con reseñas y puntuaciones de huéspedes satisfechos.

### 3.10 Pie de Página (Footer) & Botón WhatsApp Flotante
- **Footer:** Fondo oscuro (#141414) con columnas: información corporativa, enlaces rápidos de navegación, políticas y libro de reclamaciones, y copyright.
- **Botón Flotante:** Botón circular de WhatsApp en la esquina inferior derecha (`#25D366`), fijo durante el desplazamiento.

---

## 4. Tokens de Diseño (Design System)

```css
:root {
  /* Paleta Cromática */
  --color-primary: #C5A880;
  --color-primary-dark: #A38459;
  --color-primary-light: #E0CEB5;
  --color-dark: #1A1A1A;
  --color-dark-alt: #141414;
  --color-gray-dark: #333333;
  --color-gray-medium: #666666;
  --color-gray-light: #F9F9F8;
  --color-border: #E8E5DF;
  --color-white: #FFFFFF;

  /* Tipografía */
  --font-heading: 'Playfair Display', Georgia, serif;
  --font-body: 'Montserrat', -apple-system, BlinkMacSystemFont, sans-serif;

  /* Elevación y Sombras */
  --shadow-sm: 0 2px 8px rgba(0, 0, 0, 0.06);
  --shadow-md: 0 6px 20px rgba(0, 0, 0, 0.08);
  --shadow-lg: 0 12px 32px rgba(0, 0, 0, 0.12);

  /* Bordes */
  --radius-sm: 4px;
  --radius-md: 8px;
  --radius-lg: 16px;
  --radius-pill: 9999px;
}
```

---

## 5. Plan de Verificación

1. **Compilación y Build:**
   - Ejecutar `npm run build` para asegurar cero errores de empaquetado y optimización de assets.
2. **Servidor Local de Pruebas:**
   - Servir con `npm run dev` y verificar que no haya errores de consola o 404 en imágenes.
3. **Pruebas de Fidelidad Visual y Responsive:**
   - Pantallas grandes (Desktop 1920x1080 / 1440x900).
   - Tablets (768px a 1024px) comprobando el ajuste de columnas y el menú adaptable.
   - Dispositivos móviles (375px a 480px) verificando el menú móvil, la barra de disponibilidad apilada y el botón flotante de WhatsApp.
