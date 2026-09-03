# Hotel Umaru — nueva base web

Landing responsive independiente de WordPress y Elementor. Está pensada como una base ligera para migrar después el contenido, reservas y campañas a integraciones propias.

## Ejecutar

```bash
npm install
npm run dev
```

Para preparar los archivos de publicación:

```bash
npm run build
```

El resultado queda en `dist/` y puede publicarse en Vercel, Netlify, Cloudflare Pages o cualquier hosting estático.

## Dónde editar

- `index.html`: textos, enlaces, secciones y datos de contacto.
- `src/style.css`: identidad visual, disposición y adaptación móvil.
- `public/assets/`: fotografías y logotipo locales, ya sin dependencias de WordPress.

## Siguiente evolución recomendada

Conectar el bloque de disponibilidad a un motor de reservas real o a una API propia. Cuando haya precios, inventario y pagos definidos, esta base puede evolucionar a React/Next.js con un panel de contenido y un backend de reservas sin rehacer su diseño.
