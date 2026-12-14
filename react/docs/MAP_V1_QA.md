# Verificación de la primera iteración del mapa

Fecha: 13/11/2026. Pruebas locales; sin despliegue ni escrituras de datos reales.

Revisión del 14/11/2026: compilación y las 8 pruebas siguen pasando, con ESLint limpio en los tres módulos modificados. El recorrido de navegador comprueba además que «Nombre de la vista» se refleja en el botón del mapa y se conserva después de guardar/recargar. Las capturas del editor muestran el mapa reducido, el panel separado y la nueva denominación «Vista de resultados».

## Resultado

- `npm.cmd run test:map`: 8 pruebas correctas. Conversión numérica (incluido cero), intervalos abiertos/cerrados, ausencia/constantes/rangos pequeños y 150.000 valores, categorías, preguntas privadas/no compatibles, configuraciones malformadas y borradores aislados por usuario/proyecto.
- `npm.cmd run build`: TypeScript y Vite correctos. Persiste la advertencia de tamaño de bundle; no se modifica la estrategia global de empaquetado en esta iteración.
- ESLint limpio en los tres módulos nuevos del editor/modelo/almacenamiento y en `ProjectMap`, `mapHelpers`, `ProjectDetailPage`, `api/projects` y `types/index`. `ProjectFormPage` mantiene sus 7 errores y 2 avisos preexistentes: se comparó el contenido de HEAD con el actual por las mismas reglas. No se afirma que el lint global del repositorio pase.
- Chrome headless, 1440 × 1050, renderizado WebGL por software y cartografía Mapbox: **0 excepciones, 0 errores de consola, 0 respuestas HTTP de error de Mapbox y 0 mutaciones de API** en la pasada final.

La prueba intercepta las lecturas de Geonity y responde con datos sintéticos. Bloquea todas las mutaciones. Solo la cartografía se solicita al proveedor. No utiliza una sesión o credenciales reales ni demuestra comportamiento del servidor ante todas las condiciones de producción.

## Recorrido automatizado

Abrir el editor → pestaña Mapa → comprobar variables públicas compatibles → activar vista científica y esperar datos asíncronos → revisar intervalos/leyenda → desplegar opciones → cambiar fondo inicial → guardar borrador sin escritura API → recargar → comprobar restauración → modo participante. Se verifica también el filtro por intervalo con recuento, la exclusión de una pregunta privada, el bloqueo de peticiones de observaciones antes de acceder a un proyecto privado y la ausencia de peticiones de puntos exactos en un proyecto difuso.

El mapa científico fuera del editor utiliza en esta prueba un **contrato futuro simulado** (`map_config` y `values`), no una funcionalidad ya publicada por el backend actual.

## Capturas de la pasada final

Todas las observaciones y nombres de proyecto de estas capturas son de prueba. Mapbox representa cartografía real.

| Evidencia | Captura |
| --- | --- |
| Editor: configuración esencial y vista científica | editor-scientific.png (local historical reference) |
| Personalización desplegada y fondo oscuro | editor-dark.png (local historical reference) |
| Previsualización sin controles de edición | editor-participant.png (local historical reference) |
| Participante, filtro científico (contrato simulado) | participant-filter.png (local historical reference) |
| Proyecto difuso, solo agregación H3 | fuzzy-participant.png (local historical reference) |

La referencia suministrada se renderizó desde una copia temporal. Su `app.js` usa hooks, pero sus vendors son React 16.0; únicamente en esa copia se sustituyeron por React/ReactDOM 18.3.1 para poder visualizarla. Los archivos originales permanecen intactos. Se conserva la idea de panel lateral, mapa amplio y opciones progresivas, integrando los componentes de Geonity y cartografía real en lugar del SVG de demostración. Durante la revisión se corrigieron el cálculo de intervalos al llegar datos asíncronos y el desplazamiento del panel para mantener visible el mapa; las capturas corresponden a la versión corregida.

## Reproducir

Con el servidor Vite y token Mapbox autorizado disponibles:

```powershell
cd react
npm.cmd run test:map
npm.cmd run build
node scripts/map-v1-browser-qa.mjs http://127.0.0.1:5181
```

Requiere Node con soporte de `--experimental-strip-types`, `fetch` y `WebSocket`, y Chrome. Puede indicarse su ejecutable mediante `CHROME_PATH`. La prueba usa un perfil separado y el puerto de depuración 9333; guarda capturas y resultados en `node_modules/.cache/geonity-map-v1`. El argumento opcional `--reference=<directorio>` compara también una copia ejecutable del prototipo.

Pendiente para la siguiente fase: publicación real y pruebas entre usuarios/navegadores, carga de proyectos grandes, agregación científica H3, mapa público incrustado y auditoría completa de accesibilidad. El borrador local actual no sustituye esa integración.
