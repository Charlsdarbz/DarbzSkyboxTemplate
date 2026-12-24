#version 330

uniform sampler2D Sampler0;

in float vertexDistance;
in vec4 vertexColor;
in vec2 texCoord0;
in vec2 texCoord1;
in vec4 baseColor;

in vec3 vertexPosition;

#moj_import <fog.glsl>

uniform vec4 ColorModulator;
uniform float FogStart;
uniform float FogEnd;
uniform vec4 FogColor;
uniform float GameTime;
uniform vec2 ScreenSize;

vec4 applyFog(vec4 inColor,float modifier) {
    return linear_fog(inColor, vertexDistance * modifier, FogStart, FogEnd, FogColor);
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
