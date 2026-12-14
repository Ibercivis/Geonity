# Integración pendiente del mapa — propuesta de contrato

Actualización de producto, 13/12/2026: se aprueba el [modelo futuro de varias representaciones](../../docs/PRODUCT.md#scientific-map-product-model--approved-2026-12-13) y se aplaza su implementación. El esquema de una vista que sigue es una propuesta V1 histórica, no una API desplegada ni el límite del modelo futuro. [Las tres tareas de relevo](../../docs/tasks/SCIENTIFIC_MAPS_HANDOFF.md) conservan los componentes y especifican la evolución contractual pendiente; no se implementa ni simula persistencia durante este cierre.

Esta propuesta **no está implementada en el servidor**. La revisión de los modelos/serializadores y vistas actuales de `Ibercivis/citsci-api` no encontró persistencia de configuración visual. El frontend no intenta enviarla mediante campos desconocidos ni reutiliza el guardado estructural del formulario.

## Configuración

Añadir de forma compatible un `map_config` nullable/versionado al proyecto y devolverlo en su lectura. Usar el esquema `MapConfiguration` de `src/components/map/mapConfiguration.ts` como base:

```ts
{
  version: 1,
  initialView: 'general' | 'science',
  basemaps: ('light' | 'dark' | 'terrain' | 'satellite')[],
  initialBasemap: 'light' | 'dark' | 'terrain' | 'satellite',
  science: null | {
    fieldId: string, kind: 'numeric' | 'category', title: string,
    unit: string, palette: string,
    bands: { upper: number | null, color: string, label: string }[],
    categories: { value: string, color: string, label: string }[],
    missingColor: string
  }
}
```

`null` conserva el mapa general existente. Proponer un endpoint dedicado, por ejemplo `PATCH /api/project/{id}/map-config/`, con permisos de creador/administrador, validación estricta y control de concurrencia por revisión/ETag. Cambiar colores, límites o fondos no debe reenviar ni alterar preguntas o respuestas. Confirmar persistencia antes de comunicar «Publicado»; después invalidar las consultas pertinentes.

Validaciones en servidor: una sola vista científica, pregunta existente y perteneciente al formulario correcto, tipo compatible y acceso público, ausencia de columnas administrativas/privadas, límites finitos estrictamente crecientes y último abierto, colores admitidos y límites de tamaño. Rechazar vista científica para datos/ubicaciones cuya política no permita servirla. Reevaluar también al cambiar permisos o estructura del formulario; no basta validarla una vez al guardar.

En la primera creación, enlazar la pregunta después de recibir su ID persistido. No resolver referencias por nombre o posición.

## Datos para participantes

El endpoint ligero actual `/api/field_form/{id}/observations/map/` devuelve posiciones/identificadores, no respuestas científicas. Proponer una ampliación aditiva para entregar **solo la variable pública configurada**, por ejemplo:

```json
{ "id": 123, "latitude": 41.0, "longitude": -1.0,
  "is_mine": false, "values": { "901": 0 } }
```

El adaptador cliente ya admite `values`. Nunca incluir `admin_values`, respuestas privadas ni el formulario completo para colorear puntos. No aceptar un parámetro arbitrario de pregunta que eluda permisos. Preservar ceros, ausentes y valores originales sin inferir unidades.

Mantener autorización de proyectos privados y restricciones de `private_data`, autenticación cuando corresponda y límites del mapa público. Las cachés deben distinguir proyecto, revisión de configuración, permisos y usuario si contienen `is_mine`. La configuración pública no debe filtrar títulos de preguntas privadas.

## Ubicación difusa y escala

El endpoint H3 existente devuelve conteos/geometrías agregadas, sin distribución científica. No recuperar puntos exactos para simularla. Diseñar primero una agregación científica segura con umbrales, categorías/estadísticos explícitos y política de resolución antes de habilitarla en proyectos difusos.

Para el editor, ofrecer valores muestreados o paginados con mínimos/máximos autorizados; el endpoint completo actual no es adecuado para precargar grandes proyectos. Los cortes automáticos son una sugerencia visual y no una validación científica. Agrupaciones multicolor, medias, densidad o mapas de calor requieren una semántica definida, no valores inferidos del color.

## Aceptación de la integración

### Resultados añadidos desde Geonity Admin

Caso de uso confirmado: el equipo registra el resultado de laboratorio (por ejemplo, NO₃ en mg/L) en una columna numérica administrativa vinculada a cada observación. Ese resultado debe poder ser el dato de una vista, aunque no lo haya introducido el participante. **La primera versión del selector todavía no admite esas columnas.**

El servidor ya distingue definiciones y valores administrativos, dispone de una consulta reservada a creadores/administradores y expone en determinadas lecturas únicamente valores de columnas marcadas públicas. Para incorporarlos al mapa, ampliar el contrato con un origen explícito (`form` o `admin`) y el identificador estable del campo; no mezclar claves administrativas con IDs de preguntas ni buscarlas por nombre. La exclusión actual de columnas administrativas se mantiene hasta implementar esta integración.

Una columna privada solo podrá alimentar una vista del equipo autorizado. Publicar sus colores, intervalos o filtros también puede revelar resultados: requiere permiso público explícito y entrega del dato autorizada por el servidor. Las observaciones aún sin análisis deben aparecer como «Sin resultado», sin convertirlas en cero. Al actualizar resultados, invalidar consultas/cachés para que el mapa refleje los cambios. Esta ampliación queda documentada, sin cambios actuales en Admin ni en sus datos.

Probar creador, administrador, participante, visitante sin acceso, proyecto privado/datos privados, pregunta retirada, cambios de permisos, dos ediciones concurrentes, publicación y recarga en otro navegador. Añadir pruebas de servidor contra peticiones directas no autorizadas. La prueba de navegador incluida simula este contrato para revisar la interfaz; no demuestra que exista en producción.
