# Mapa web de Geonity — primera iteración

Fecha: 13 de noviembre de 2026. Alcance: React; sin despliegue ni cambios en Flutter o en datos de producción.

Revisión del 14 de noviembre: la interfaz utiliza «Vista de resultados» y ofrece «Nombre de la vista» entre los controles esenciales. Ese nombre se usa en el selector del mapa, la leyenda y la vista inicial. Se ha reducido el tamaño máximo de la previsualización, ampliado el panel de controles y separado ambos con un espacio de 24 px y más margen exterior. Los identificadores internos del contrato se conservan para no invalidar borradores.

## Estado de entrega

El editor y la representación están implementados. **La configuración se guarda únicamente como borrador en este navegador y para este usuario/proyecto. No se publica ni se sincroniza.** El backend actual no tiene un campo para ella ni entrega los valores científicos en el endpoint ligero del mapa. El aviso y el botón «Guardar borrador del mapa» lo explicitan; guardar el proyecto conserva su funcionamiento anterior.

El mapa de participantes puede consumir una configuración publicada validada, pero esa integración se ha probado con un contrato simulado. Con la API actual continúa mostrando la vista general. No se presenta una simulación como una configuración publicada.

## Cambios e interacción

- Nueva pestaña **Mapa** al crear/editar proyectos, sin modificar la estructura del formulario ni sus operaciones de guardado. Panel lateral con desplazamiento propio y cartografía amplia; la previsualización permanece visible en escritorio.
- Vista general permanente y como máximo una científica opcional. Selección entre preguntas numéricas, de opción única y booleanas compatibles; se excluyen campos privados y columnas administrativas.
- Cuatro paletas, intervalos automáticos orientativos, categorías y ausentes diferenciados. Personalización plegable de colores, límites, etiquetas y unidades. Los intervalos usan límite inferior inclusivo y superior exclusivo; el último no tiene límite superior.
- Vista inicial configurable y modo «Vista participante» que oculta herramientas de edición. Los filtros de la leyenda seleccionan intervalos/categorías, no modifican datos ni la configuración.
- Cartografía avanzada plegada: claro, oscuro, relieve y satélite. Solo fondos habilitados y uno inicial; se mantienen logo y atribuciones de Mapbox. Requieren token, acceso al proveedor y sus condiciones de uso; la resolución/fecha del satélite dependen de la zona. No se afirma cobertura uniforme de ortofoto.
- Marcadores circulares, azul general y morado para observaciones propias identificadas. En la vista científica el morado es un contorno: conserva el color de la variable. Las agrupaciones representan cantidades, no medias científicas inventadas.

Se reutilizan Mapbox GL/react-map-gl, fuentes GeoJSON, agrupaciones, H3, consultas TanStack Query, componentes de formulario y navegación existentes. No se incorpora Kepler.gl ni otra biblioteca de mapas. Agua, vegetación, capas temáticas, seguimiento de lugares, mapas de calor y agrupaciones multicolor quedan pendientes de fuentes/contratos apropiados.

## Datos reales, demostración y privacidad

En un proyecto existente la vista general utiliza el endpoint ligero actual. La previsualización científica del editor puede leer observaciones completas con los permisos de creador/administrador, únicamente sin ubicación difusa, y representa hasta 1.000. El endpoint actual descarga la respuesta completa antes de limitar la representación: esto no es todavía una solución escalable para proyectos grandes.

Para proyectos sin datos se ofrece una muestra determinista, identificada como **datos simulados**, con identificadores negativos y sin llamadas de escritura. Nunca se envía como observaciones. La previsualización de detalle es de consulta.

La configuración local contiene ajustes visuales, no observaciones ni credenciales. Se valida al cargar y se separa por usuario y proyecto. Los proyectos privados no solicitan formulario/observaciones antes de obtener acceso. Las configuraciones científicas deben referenciar una pregunta pública compatible. Los proyectos difusos conservan únicamente los agregados H3 del servidor y deshabilitan la vista científica mientras no exista agregación segura; no se solicitan coordenadas exactas para recrearla. El filtro existente de observaciones propias mantiene su comportamiento autorizado.

Estas comprobaciones de cliente complementan los permisos de servidor; no los sustituyen. No se prueba ninguna exportación o envío sobre datos reales.

## Cómo probar

1. En `react`, instalar las dependencias habituales y configurar las variables de `.env.example` para el entorno autorizado. No incluir secretos en documentación o commits.
2. Ejecutar `npm.cmd run dev -- --host 127.0.0.1 --port 5181 --strictPort` (en otros shells, `npm`). Se ha dejado el servidor local disponible en <http://127.0.0.1:5181>.
3. Iniciar sesión, editar un proyecto propio y abrir **Mapa**. Seleccionar una pregunta, alternar vistas y probar personalización, leyenda y fondos. Para una revisión sin datos reales, ejecutar la prueba aislada descrita en [MAP_V1_QA.md](MAP_V1_QA.md).
4. Guardar el borrador, recargar y comprobar su restauración con el mismo usuario/navegador/proyecto. El botón de guardar proyecto no publica estos ajustes.
5. En «Vista participante», comprobar que no se pueden editar paletas/límites. En el mapa normal, conservar selección de observaciones y el flujo existente de participación.

## Limitaciones y siguiente iteración

Prioridad: persistencia y publicación segura según [MAP_BACKEND_CONTRACT.md](MAP_BACKEND_CONTRACT.md), seguida de una prueba integral con un proyecto de ensayo y usuarios con distintos permisos. También hacen falta valores científicos ligeros y una previsualización paginada o muestreada.

En proyectos nuevos las preguntas aún tienen identificadores locales: después del primer guardado debe confirmarse/reseleccionarse la variable con su ID persistente; no se empareja por título u orden. Las paletas repiten colores a partir de cuatro categorías y permiten personalizarlos. La nueva interfaz se centra en español; falta incorporar estas cadenas al catálogo multilingüe. El mapa público incrustado no recibe todavía la nueva configuración científica. No se ha realizado una auditoría completa de accesibilidad o carga masiva.

## Archivos de implementación

- Nuevos: `src/components/map/mapConfiguration.ts`, `mapDraftStorage.ts`, `MapConfigurationEditor.tsx`.
- Adaptados: `src/components/map/ProjectMap.tsx`, `mapHelpers.ts`, `src/pages/ProjectFormPage.tsx`, `ProjectDetailPage.tsx`, `src/api/projects.ts`, `src/types/index.ts`.
- Verificación: script `test:map` en `package.json`, `tests/map-configuration.test.mjs`, `scripts/map-v1-browser-qa.mjs` y esta documentación/capturas.

Los cambios anteriores del repositorio, incluido Flutter, no forman parte de esta entrega.
