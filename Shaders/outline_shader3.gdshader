shader_type canvas_item;

uniform vec4 outline_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float outline_width : hint_range(0.0, 20.0, 0.5) = 2.0;
uniform int smoothness : hint_range(8, 64) = 32; // Увеличено для лучшего кругового сэмплирования
// Настройка мягкости края обводки (сглаживания)
uniform float aa_threshold : hint_range(0.01, 0.5) = 0.1;

void fragment() {
    // Безопасный отступ для предотвращения обрезания краев
    vec2 padding = TEXTURE_PIXEL_SIZE * outline_width * 1.5;
    vec2 scaled_uv = UV * (1.0 + padding * 2.0) - padding;
    
    vec4 current_color = vec4(0.0);
    if (scaled_uv.x >= 0.0 && scaled_uv.x <= 1.0 && scaled_uv.y >= 0.0 && scaled_uv.y <= 1.0) {
        current_color = texture(TEXTURE, scaled_uv);
    }
    
    float total_alpha = 0.0;
    vec2 size = TEXTURE_PIXEL_SIZE * outline_width;
    
    // Собираем среднее значение альфы по кругу
    for (int i = 0; i < smoothness; i++) {
        float angle = float(i) * (6.2831853 / float(smoothness));
        vec2 offset = vec2(cos(angle), sin(angle)) * size;
        vec2 sample_uv = scaled_uv + offset;
        
        if (sample_uv.x >= 0.0 && sample_uv.x <= 1.0 && sample_uv.y >= 0.0 && sample_uv.y <= 1.0) {
            total_alpha += texture(TEXTURE, sample_uv).a;
        }
    }
    
    // Вычисляем среднюю плотность альфа-канала вокруг пикселя
    float average_alpha = total_alpha / float(smoothness);
    
    // Плавное размытие края шейдера с помощью smoothstep (убирает пиксельные стыки)
    float outline_mask = smoothstep(0.0, aa_threshold, average_alpha);
    
    if (current_color.a < 0.1) {
        // Применяем сглаженную маску к цвету обводки
        COLOR = vec4(outline_color.rgb, outline_mask * outline_color.a);
    } else {
        // Сглаживаем переход между самой стрелкой и обводкой
        float blend = smoothstep(0.1, 0.9, current_color.a);
        COLOR = mix(vec4(outline_color.rgb, outline_mask * outline_color.a), current_color, blend);
    }
}
