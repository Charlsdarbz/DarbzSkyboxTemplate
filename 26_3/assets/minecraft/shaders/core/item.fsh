#version 330
#extension GL_ARB_separate_shader_objects : require

#include <minecraft:fog.glsl>
#include <minecraft:dynamictransforms.glsl>
#include <minecraft:globals.glsl>
#include <minecraft:projection.glsl>
#include <minecraft:oit.glsl>

uniform sampler2D Sampler0;

#ifdef GLINT
uniform sampler2D GlintSampler;
#endif

#ifndef OIT_ALPHA_ONLY
layout(location = 0) in float sphericalVertexDistance;
layout(location = 1) in float cylindricalVertexDistance;
#endif
layout(location = 2) in vec4 vertexColor;
#ifndef OIT_ALPHA_ONLY
layout(location = 3) in vec4 lightMapColor;
layout(location = 4) in vec4 overlayColor;
#endif
layout(location = 5) in vec2 texCoord0;
#ifdef GLINT
layout(location = 6) in vec2 texCoordGlint;
#endif
layout(location = 7) in vec4 baseColor;
layout(location = 8) in vec3 vertexPosition;

#ifndef OIT_ALPHA_ONLY
layout(location = 0) out vec4 outColor;
#endif

vec4 surfaceColor;
#define fragColor surfaceColor

vec4 applyFog(vec4 inColor,float modifier) {
    #ifdef OIT_ALPHA_ONLY
    return inColor;
    #else
    return apply_fog(inColor, sphericalVertexDistance * modifier, cylindricalVertexDistance * modifier, FogEnvironmentalStart, FogEnvironmentalEnd, FogRenderDistanceStart, FogRenderDistanceEnd, FogColor);
    #endif
}

void writeDepth(float depth) {
    gl_FragDepth = depth;
}

#include <minecraft:utils.glsl>
#include <minecraft:model_effects.glsl>
#include <minecraft:raymarching.glsl>

// my sphere rendering shit
#include <minecraft:skyboxes/darbz/sphere/basic_sphere_render.glsl>

#include <minecraft:skybox_functions.glsl>

void renderSurface() {
    vec2 screenPosNormalized = gl_FragCoord.xy / ScreenSize;
    vec3 worldDirection = normalize(vertexPosition);

    #include <minecraft:skybox_config.glsl>

    vec4 color = texture(Sampler0, texCoord0);
    #ifdef ALPHA_CUTOUT
    if (color.a < ALPHA_CUTOUT) {
        discard;
    }
    #endif

    color *= vertexColor * ColorModulator;

    #ifdef GLINT
    color.a = max(color.a, GlintAlpha);
    #endif

    #ifndef OIT_ALPHA_ONLY
    color.rgb = mix(overlayColor.rgb, color.rgb, overlayColor.a);
    color *= lightMapColor;

    #ifdef GLINT
    vec4 glintColor = GlintAlpha * texture(GlintSampler, texCoordGlint);
    color.rgb += glintColor.rgb * glintColor.rgb;
    #endif
    #endif

    fragColor = applyFog(color,1);
}

void main() {
    writeDepth(gl_FragCoord.z);
    renderSurface();

    #ifdef OIT_ALPHA_ONLY
    executeAlphaOnlyPhase(gl_FragCoord.z, surfaceColor.a);
    #elif defined(OIT_ACCUMULATE)
    outColor = sampleColorForAccumulation(surfaceColor);
    #else
    outColor = surfaceColor;
    #endif
}
