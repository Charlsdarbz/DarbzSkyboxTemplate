// Handles the rendering (raymarching) of the sphere

#include <minecraft:skyboxes/darbz/sphere/basic_sphere_scene.glsl>

int maxRaySteps = 100;
float maxDist = 100.;
float maxSurfDist = .01;
vec3 sunPos = vec3(12.0, 40.0, 0.0);


float getBasicSphereRayMarch(in vec3 rayOrigin, in vec3 rayDirection, 
/* Just performance settings ->*/
in int MAX_RAYMARCH_STEPS, in float MAX_SURFACE_DISTANCE, in float MAX_DISTANCE)
{
    float distanceOrigin = 0.;

    for (int i = 0; i < MAX_RAYMARCH_STEPS; i++) {
        vec3 point = rayOrigin + rayDirection * distanceOrigin;
        float distanceToSurface = sphereDistance(point);
        
        
        if (distanceToSurface < MAX_SURFACE_DISTANCE || distanceOrigin > MAX_DISTANCE) break;

        distanceOrigin += distanceToSurface;
    }

    return distanceOrigin;
}

vec3 getSphereNormal(vec3 point) {
    float distance = sphereDistance(point);

    vec2 epsilon = vec2(0.01, 0.0);

    vec3 normalVal = distance - vec3(
        sphereDistance(point - epsilon.xyy),
        sphereDistance(point - epsilon.yxy),
        sphereDistance(point - epsilon.yyx)
    );
    return normalize(normalVal);
}

float getSphereLight(vec3 point) {
    vec3 lightPos = sunPos;
    float seconds = GameTime*1200.0;
    lightPos.xz += vec2(sin(seconds), cos(seconds)*4.);
    vec3 lightVec = normalize(lightPos-point);
    vec3 normal = getSphereNormal(point);
    

    float disfussedLighting = clamp(dot(normal, lightVec), 0., 1.);
    float distance = getBasicSphereRayMarch(point+normal*maxSurfDist*2., lightVec, maxRaySteps, maxSurfDist, maxDist);
    if (distance<length(lightPos-point)) disfussedLighting *= .1;

    return disfussedLighting;
}

vec4 basicSphereRaymarch(vec3 worldDirection) 
{
    vec3 rayDirection = normalize(worldDirection);
    float distance = getBasicSphereRayMarch(vec3(0.0), rayDirection, maxRaySteps, maxSurfDist, maxDist);
    if (distance > maxDist) discard;

    vec3 point = rayDirection * distance;
    vec4 clipSpace = ProjMat * ModelViewMat * vec4(point, 1.0);
    writeDepth(clipSpace.z / clipSpace.w);

    vec3 color = vec3(getSphereLight(point)) + vec3(1.0, 0.0, 0.0) - vec3(1.0);
    return vec4(color, 1.0);
}
