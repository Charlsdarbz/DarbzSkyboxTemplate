#version 150

uniform sampler2D Sampler0;

in vec4 vertexColor;
in vec2 texCoord0;
in vec2 texCoord1;
in vec4 baseColor;

in vec3 vertexPosition;

#moj_import <minecraft:fog.glsl>
#moj_import <minecraft:dynamictransforms.glsl>
#moj_import <minecraft:globals.glsl>
#moj_import <minecraft:projection.glsl>

in float sphericalVertexDistance;
in float cylindricalVertexDistance;

vec4 applyFog(vec4 inColor,float modifier) {
    return apply_fog(inColor, sphericalVertexDistance * modifier, cylindricalVertexDistance * modifier, FogEnvironmentalStart, FogEnvironmentalEnd, FogRenderDistanceStart, FogRenderDistanceEnd, FogColor);
}

void writeDepth(float depth) {
    gl_FragDepth = depth;
}

#moj_import <utils.glsl>
#moj_import <model_effects.glsl>
#moj_import <raymarching.glsl>

out vec4 fragColor;

#moj_import <skybox_functions.glsl>

void main() {
    vec2 screenPosNormalized = gl_FragCoord.xy / ScreenSize;
    vec3 worldDirection = normalize(vertexPosition);
    writeDepth(gl_FragCoord.z);

    #moj_import <skybox_config.glsl>

    vec4 color = texture(Sampler0, texCoord0) * vertexColor * ColorModulator;
    if (color.a < 0.1) {
        discard;
    }
    fragColor = applyFog(color,1);
}
