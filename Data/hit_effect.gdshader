shader_type canvas_item;

uniform float flash_amount = 0.0;

void fragment() {
    vec4 tex_color = texture(TEXTURE, UV);

    // Bílé zesvětlení jako průhledný překryv
    vec3 flash_color = vec3(1.0); // bílá
    float overlay_strength = flash_amount; // např. 0.0 až 1.0

    // Lineární interpolace (míchání) — jemnější než plná bílá
    tex_color.rgb = mix(tex_color.rgb, flash_color, overlay_strength);

    COLOR = vec4(tex_color.rgb, tex_color.a); // zachová průhlednost
}
