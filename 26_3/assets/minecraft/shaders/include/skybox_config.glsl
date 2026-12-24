    MODEL_SHADER(1) {
        vec4 color = basicSphereRaymarch(worldDirection);

        fragColor = color;
        fragColor = applyFog(fragColor, 0.25);
        return;
    }
    MODEL_SHADER(2) {
        #include <minecraft:skyboxes/noise.glsl>
        return;
    }

    MODEL_SHADER(3) {
        #include <minecraft:skyboxes/animation.glsl>
        return;
    }
    MODEL_SHADER(4) {
        #include <minecraft:skyboxes/raymarching/render.glsl>
        return;
    }

    MODEL_SHADER(5) {
        fragColor = mainImageOcean(worldDirection);
        fragColor = applyFog(fragColor,0.25);
        return;
    }
    MODEL_SHADER(6) {
        #include <minecraft:skyboxes/vortex.glsl>
        return;
    }

    MODEL_SHADER(9) {
        // Original From https://polyhaven.com/a/kloofendal_48d_partly_cloudy_puresky licensed under CC0
        // Downscaled to reduce files size, however an 8k texture would also work
        vec2 textureSize = vec2(1024,512);
        
        vec2 sphericalUV = normalToSpherical(worldDirection);
        vec2 atlasUV = localTextureUV(textureSize,sphericalUV);
        fragColor = texture(Sampler0,atlasUV);

        fragColor.a = 1;
        fragColor = applyFog(fragColor,0.25);
        return; 
    }