---
name: create-weather-widget-theme
description: Create and integrate a new visual theme for the repository's Rainmeter weather widget from user-provided sample images or sprite sheets. Use this whenever the user asks for a new weather-widget skin/theme, wants sample artwork converted into a theme, or asks to add weather icons while keeping Clasic and Tick interchangeable.
---

# Create a weather-widget theme from sample images

Use the supplied images as visual references and build a complete theme for the existing Rainmeter weather widget. A theme is a resource folder under `@Resources/Skins/`, not a separate widget implementation, unless the user explicitly asks for a standalone skin.

## Workflow

1. **Inspect before editing.** Confirm the repository root from `Weather.ini`, inspect `git status`, the existing `@Resources/Skins/` folders, `Weather.ini`, the theme selector/configuration Lua, language files, and README. Preserve unrelated work and never overwrite an existing theme without permission.
2. **Inventory the sample art.** Accept individual images, a sprite sheet, or both. Inspect dimensions, transparency, cell layout, and style before cropping or resizing. Do not assume a sprite's cell order or infer weather meanings from appearance alone. Ask for the theme name or sprite layout only when it cannot be determined safely.
   - If a referenced image is missing or unreadable, name the exact path and say it was not used. Do not describe a substitute as if it came from that sample; use other available assets only as an explicitly reported fallback.
3. **Research the API taxonomy.** Read the widget's actual endpoint and weather-code fields. Verify the provider's current condition codes from its official documentation before assigning artwork. For the current Open-Meteo widget, use its WMO `weather_code` and `is_day`; do not invent conditions such as blowing snow, mixed rain/snow, or sunny showers unless the API exposes those states. Use a generic, semantically correct image when several API descriptions share one visual; retain exact intensity/condition descriptions in the text measure.
4. **Create the semantic asset set.**
   - Use descriptive English filenames, such as `clear_day.png` and `freezing_rain.png`.
   - Reuse the sample images where they genuinely match. Crop a sprite only after confirming its grid and cell meanings; preserve transparency and keep the result legible at the widget's rendered size.
   - When artwork is generated as a sprite sheet, save that generated sheet as the new theme's `preview.png` and derive the individual semantic icons from the same sheet. Do not spend another image-generation step making a separate contact sheet. If the sheet has a temporary matte/background, remove it for the individual icons; the preview may retain a clean, legible background.
   - Create missing artwork only when needed. Keep the new images faithful to the sample style, with transparent backgrounds and no labels, badges, or unrelated weather elements.
   - Avoid duplicate artwork within a theme. Do not copy shared icons into every theme.
5. **Keep the theme contract interchangeable.** The new theme and every existing theme must expose the same set of semantic weather filenames. Keep one shared WMO-to-filename mapping and select the image through `#WeatherTheme#`; do not add separate numeric mappings or theme-specific code paths.
6. **Integrate the theme.** Add only the new theme's images. Ensure the selector discovers theme folders from `@Resources/Skins` instead of maintaining a per-theme allowlist, and preserve theme persistence. Update directly related documentation following repository patterns. Translate newly added explanatory/status text; a proper-name theme label may keep the same name in both languages when that matches the existing UI. Leave the existing default theme and user-local `WeatherLocation.inc` unchanged unless the user asks otherwise.
7. **Use shared resources with fallback.** Keep identical non-weather assets (for example maximum/minimum temperature and wind) under `@Resources/Common/`. Resolve a theme-specific copy first if one exists, otherwise use the common resource. Refresh those meters when the selected theme changes.
8. **Validate the exact contract.**
   - Confirm every filename returned by the shared icon mapping exists in every theme, with matching filename sets, and that the selector discovers folders without a hardcoded theme list.
   - Verify every documented API code is mapped, both day/night values are tested where relevant, and no unsupported conditions were introduced.
   - Check that common icons exist only in the common folder and that themes contain no byte-identical duplicate images.
   - Keep `preview.png` out of the semantic icon filename contract and image-duplication checks.
   - Run `git diff --check` and the smallest available repository checks. If Rainmeter is unavailable, state that live rendering was not tested.

## Output

Summarize the theme name, the API-to-icon decisions, integration changes, and validation results in the user's language. Link to changed workspace files. Call out any image that could not be matched or any live Rainmeter check that was unavailable.
