# Rainmeter My Weather

Skin de Rainmeter que muestra el tiempo actual y el pronóstico del día para una
localidad configurable. Incluye una ventana de configuración para buscar una
localidad, elegir Celsius o Fahrenheit y cambiar entre inglés y español.

## Características

- Temperatura actual, sensación térmica y descripción del tiempo.
- Temperaturas máximas y mínimas del día.
- Probabilidad de precipitación y velocidad y dirección del viento.
- Iconos meteorológicos y color de temperatura gradual.
- Búsqueda de localidades con resultados seleccionables en un desplegable
  paginado (hasta diez coincidencias).
- Interfaz y descripciones meteorológicas en inglés y español.
- No requiere una clave API; sí conexión a Internet.

Los datos meteorológicos y la búsqueda de localidades se obtienen mediante
[Open-Meteo](https://open-meteo.com/).

Los iconos usan los códigos WMO de Open-Meteo y `is_day`: 0–3 eligen variantes
de día/noche; 45 y 48 representan niebla; 51, 53, 55, 61, 63, 65, 80, 81 y 82 usan lluvia;
56 y 57, llovizna engelante; 66 y 67, lluvia engelante; 71, 73, 75, 77, 85 y
86, nieve; 95 y 97, tormenta; y 96 y 99, tormenta con
granizo. La intensidad se mantiene en la descripción meteorológica. No se
asignan iconos de nieve con viento ni de lluvia mezclada con nieve, porque esos
estados no forman parte de los códigos WMO que devuelve esta skin.

## Instalación

1. Copia la carpeta completa `Weather` en la carpeta `Skins` de Rainmeter.
   Conserva `Weather.ini` y las carpetas `@Resources`, `Button` y `Config`.
2. En Rainmeter, selecciona **Refresh all**.
3. Carga `Weather.ini` desde la carpeta `Weather`.

## Configuración

1. Pasa el cursor por el widget para mostrar el engranaje y púlsalo.
2. Escribe una ciudad, localidad o código postal y pulsa **SEARCH/BUSCAR**.
3. Abre la lista de coincidencias y elige la localidad exacta; las opciones
   muestran municipio, región y país. La lista presenta cinco resultados por
   página y no cambia el tamaño de la ventana.
4. Elige el idioma y °C o °F. El selector de tema detecta automáticamente las
   carpetas dentro de `@Resources/Skins`; el tema se aplica al instante. Pulsa
   **Save location/Guardar ubicación** para guardar la localidad seleccionada.

El idioma y la localidad iniciales son inglés y Londres, Reino Unido. Si
`@Resources/WeatherLocation.inc` no existe, la skin lo crea con Londres,
Celsius e inglés. Las preferencias se guardan localmente en ese archivo y no
se incluyen en el repositorio.

## Archivos

- `Weather.ini`: widget principal.
- `Button/WeatherGear.ini`: botón de configuración.
- `Config/WeatherConfig.ini`: interfaz de búsqueda y configuración.
- `@Resources/WeatherConfig.lua`: selección, paginación y guardado de resultados.
- `@Resources/WeatherGeocoding.inc`: medidas para leer hasta diez coincidencias.
- `@Resources/Languages/`: traducciones del clima y de la configuración.
- `@Resources/Skins/`: iconos meteorológicos con nombres descriptivos en inglés. El selector descubre automáticamente las carpetas de temas; cada una debe exponer el mismo contrato semántico de 16 imágenes. Cada tema incluye `preview.png`; en **Realistic** conserva la hoja de sprites generada y los iconos individuales se recortan de ella, mientras que **Schematic** usa trazos blancos sobre fondo transparente.
- `@Resources/Common/`: iconos compartidos de temperaturas máxima/mínima y viento, fuera de las carpetas temáticas para evitar duplicados.
- `@Resources/`: medidas, traducciones y valores locales de configuración.

## Licencia

Este proyecto se distribuye bajo
[Creative Commons BY-NC-SA 3.0](https://creativecommons.org/licenses/by-nc-sa/3.0/),
según los metadatos de las skins.
