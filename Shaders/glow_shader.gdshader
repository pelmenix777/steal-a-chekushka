shader_type canvas_item;

// Параметры отображения в инспекторе Godot
uniform vec4 rect_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 glow_color : source_color = vec4(0.0, 0.6, 1.0, 1.0);
uniform float glow_padding : hint_range(0.0, 0.5) = 0.15;   // Отступ от краев (сжимает квадрат внутрь)
uniform float glow_intensity : hint_range(0.01, 5.0) = 1.0; // Мягкость/радиус свечения
uniform float glow_strength : hint_range(0.0, 5.0) = 1.5;   // Яркость свечения

void fragment() {
    // 1. Рассчитываем сглаженные границы внутреннего прямоугольника
    float factor_x = smoothstep(glow_padding, glow_padding + 0.005, UV.x) * smoothstep(glow_padding, glow_padding + 0.005, 1.0 - UV.x);
    float factor_y = smoothstep(glow_padding, glow_padding + 0.005, UV.y) * smoothstep(glow_padding, glow_padding + 0.005, 1.0 - UV.y);
    float base_rect = factor_x * factor_y;

    // 2. Рассчитываем чистое экспоненциальное свечение от краев центрального прямоугольника
    float dist = length(max(abs(UV - 0.5) - (0.5 - glow_padding), 0.0));
    float glow = exp(-dist * (10.0 / glow_intensity));

    // 3. Избавляемся от серого цвета: разделяем логику цвета и прозрачности
    vec3 rect_rgb = rect_color.rgb;
    vec3 glow_rgb = glow_color.rgb * glow * glow_strength;
    
    // Плавно смешиваем цвета без переходов в черный/серый
    vec3 final_rgb = mix(glow_rgb, rect_rgb, base_rect);
    
    // Рассчитываем правильную прозрачность, чтобы края оставались чистыми
    float final_alpha = max(base_rect * rect_color.a, glow * glow_strength * glow_color.a);

    // Выводим итоговый пиксель
    COLOR = vec4(final_rgb, final_alpha);
}
