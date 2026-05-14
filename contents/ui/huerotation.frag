// SPDX-License-Identifier: LGPL-2.0-or-later
// SPDX-FileCopyrightText: 2026 Janis Blechert <janis@blechert.at>

#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float hueRotation;
};

layout(binding = 1) uniform sampler2D source;

void main() {
    vec4 c = texture(source, qt_TexCoord0);

    if (c.a == 0.0) {
        fragColor = vec4(0.0);
        return;
    }

    // Un-premultiply alpha before colour manipulation
    vec3 rgb = c.rgb / c.a;

    // Hue rotation: Rodrigues' rotation around the neutral-grey axis (1,1,1)/sqrt(3)
    // hueRotation is in [-1, 1], mapped to [-π, π] radians
    float angle = hueRotation * 3.14159265358979323846;
    float cosA  = cos(angle);
    float sinA  = sin(angle);
    const vec3 k = vec3(0.57735026918962576);   // 1/sqrt(3)
    rgb = rgb * cosA + cross(k, rgb) * sinA + k * dot(k, rgb) * (1.0 - cosA);
    rgb = clamp(rgb, 0.0, 1.0);

    // Re-premultiply
    fragColor = vec4(rgb * c.a, c.a) * qt_Opacity;
}
