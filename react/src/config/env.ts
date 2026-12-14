export const config = {
  adminUrl:
    (import.meta.env.VITE_ADMIN_URL as string | undefined)?.trim() ||
    'https://geonity-admin.ibercivis.es',
  // Same-origin development proxy avoids requiring localhost in the API's CORS policy.
  apiUrl: import.meta.env.DEV ? '/api-proxy' : (import.meta.env.VITE_API_URL as string),
  mediaUrl: import.meta.env.VITE_MEDIA_URL as string,
  mapboxToken: (import.meta.env.VITE_MAPBOX_TOKEN as string | undefined)?.trim() ?? '',
  observationsApiKey: import.meta.env.VITE_OBSERVATIONS_API_KEY as string,
}
