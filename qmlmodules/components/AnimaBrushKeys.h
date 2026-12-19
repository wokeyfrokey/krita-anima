/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#ifndef ANIMA_BRUSH_KEYS_H
#define ANIMA_BRUSH_KEYS_H

/**
 * @brief Reserved namespaced @c KisPropertiesConfiguration keys for @c krita-anima
 * brush extensions.
 *
 * Desktop Krita builds ignore unknown XML properties inside @c .kpp brush presets
 * gracefully, so presets authored or tuned in @c krita-anima remain safely
 * loadable on standard desktop Krita installations with fallback defaults.
 */
namespace AnimaBrushKeys
{

/** @brief Normalized stroke start taper length (0.0–1.0). */
inline constexpr const char *TaperStartLength = "anima/taperStartLength";

/** @brief Normalized stroke end taper length (0.0–1.0). */
inline constexpr const char *TaperEndLength = "anima/taperEndLength";

/** @brief Anti-aliasing softness/step index for mobile stroke rendering. */
inline constexpr const char *AntiAliasingStep = "anima/antiAliasingStep";

/** @brief Post-stroke stabilization/correction amount (0.0–1.0). */
inline constexpr const char *PostCorrection = "anima/postCorrection";

} // namespace AnimaBrushKeys

#endif // ANIMA_BRUSH_KEYS_H
