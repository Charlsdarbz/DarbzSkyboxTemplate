float sphereDistance(vec3 point) {
    float sphereRadius = 2.0;

    ivec3 blockPosition = ivec3(0, 115, 0); // in-world block center
    
    vec3 center = vec3(blockPosition - CameraBlockPos) + CameraOffset;


    float seconds = GameTime * 1200.0;
    float rotation = GameTime * 1200.0;

    
    vec3 cubeOnePosition = center + vec3(0.0, 0.0, -5.0);
    
    vec3 sphereOnePosition = center + 
    vec3(cos(rotation) * 2.0, 0.0, sin(rotation) * 4.0);

    vec3 sphereTwoPosition = center + 
    vec3(cos(rotation + PI) * 4.0, 0.0,sin(rotation + PI) * 4.0);

    float sphereOne = sphereSDF(point - sphereOnePosition+vec3(0.0, 0.0, -2.0), sphereRadius);
    
    vec3 localPoint = point - sphereTwoPosition;
    float sphereTwo = sphereSDF(localPoint, sphereRadius);
    vec3 wobble = sin(point * 3.0 + seconds * 2.0);
    
    sphereTwo = (sphereTwo - sin(wobble.x + wobble.z) * 0.09) * 0.6;

    
    
    
    float line = capsuleSDF(point - center + sin(wobble.x + wobble.z) * 0.09, vec3(0.), vec3(0.0, 10.0, 12.0) + sin(wobble.y) * 0.02, 0.2);
    
    float spheres = min(sphereOne, sphereTwo);
    

    

    return smin(spheres,line, 1.0);
}