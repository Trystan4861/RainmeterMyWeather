# Rainmeter My Weather

Skin de Rainmeter que muestra el tiempo actual y el pronóstico del día para una
localidad configurable. Incluye una ventana de configuración para buscar una
localidad, elegir Celsius o Fahrenheit y cambiar entre inglés y español.

## Características

- Temperatura actual, sensación térmica y descripción del tiempo.
- Temperaturas máximas y mínimas del día.
- Probabilidad de precipitación y velocidad y dirección del viento.
- Iconos meteorológicos y color de temperatura gradual.
- Búsqueda y configuración de la localidad desde el propio widget.
- Interfaz y descripciones meteorológicas en inglés y español.
- No requiere una clave API; sí conexión a Internet.

Los datos meteorológicos y la búsqueda de localidades se obtienen mediante
[Open-Meteo](https://open-meteo.com/).

## Instalación

1. Copia la carpeta completa `Weather` en la carpeta `Skins` de Rainmeter.
   Conserva `Weather.ini` y las carpetas `@Resources`, `Button` y `Config`.
2. En Rainmeter, selecciona **Refresh all**.
3. Carga `Weather.ini` desde la carpeta `Weather`.

## Configuración

1. Pulsa el engranaje del widget.
2. Escribe una ciudad, localidad o código postal y pulsa **BUSCAR**.
3. Revisa el resultado. Si hay localidades con el mismo nombre, añade una
   región o país a la búsqueda.
4. Elige el idioma y °C o °F; pulsa **GUARDAR UBICACIÓN**.

El idioma y la localidad iniciales son inglés y Londres, Reino Unido. Si
`@Resources/WeatherLocation.inc` no existe, la skin lo crea con Londres,
Celsius e inglés. Las preferencias se guardan localmente en ese archivo y no
se incluyen en el repositorio.

## Archivos

- `Weather.ini`: widget principal.
- `Button/WeatherGear.ini`: botón de configuración.
- `Config/WeatherConfig.ini`: interfaz de búsqueda y configuración.
- `@Resources/`: iconos, traducciones y valores locales de configuración.

## Licencia

Este proyecto se distribuye bajo
[Creative Commons BY-NC-SA 3.0](https://creativecommons.org/licenses/by-nc-sa/3.0/),
según los metadatos de las skins.
