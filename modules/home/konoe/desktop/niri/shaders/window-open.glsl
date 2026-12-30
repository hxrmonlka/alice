// Tanuki window-open animation: the window is revealed through an expanding
// five-lobed star-shaped radial boundary. Based on the "polar-function"
// shader published by liixini (https://github.com/liixini/shaders,
// polar-function/open.glsl, pinned repo state 01dd774). MIT License,
// Copyright (c) 2026 liixini; see LICENSE.third-party in this directory.
// Recommended animation: duration-ms 500, curve "ease-out-cubic".

// Ported from skwd-wall polar-function transition

vec4 open_color(vec3 coords_geo, vec3 size_geo) {
    float p = niri_clamped_progress;
    vec2 uv = coords_geo.xy;
    vec3 tc = niri_geo_to_tex * vec3(uv, 1.0);
    vec4 win = texture2D(niri_tex, tc.st);

    int segments = 5;
    float angle = atan(uv.y - 0.5, uv.x - 0.5);
    float radius = (cos(float(segments) * angle) + 4.0) / 4.0;
    float difference = length(uv - vec2(0.5, 0.5));
    float reveal = step(difference, radius * p);

    return win * reveal;
}
