.equ SCREEN_WIDTH, 640
.equ SCREEN_HEIGH, 480

.globl main

main:
	mov x20, x0          // x20 = dirección base del framebuffer
	
	// ========== FONDO ==========
	// Cielo azul (mitad superior)
	mov x0, x20
	movz x10, 0x87DB, lsl 0
	movk x10, 0xFF87, lsl 16
	mov x2, 240
	mov x1, SCREEN_WIDTH
	bl fill_rect
	
	// Pasto verde (mitad inferior)
	mov x0, x20
	mov x3, 240
	mov x4, SCREEN_WIDTH
	mul x3, x3, x4
	mov x4, 4
	mul x3, x3, x4
	add x0, x0, x3      // Mover puntero a la mitad de la pantalla
	
	movz x10, 0x6B22, lsl 0
	movk x10, 0xFF22, lsl 16
	mov x2, 240
	mov x1, SCREEN_WIDTH
	bl fill_rect
	
	// ========== ELEMENTOS DEL CIELO ==========
	// Sol amarillo (círculo en esquina superior derecha)
	movz x10, 0xFF00, lsl 0
	movk x10, 0xFFFF, lsl 16
	mov x11, 565         // x centro
	mov x12, 95          // y centro
	mov x13, 40          // radio
	bl draw_circle_simple
	
	// Nube 1
	movz x10, 0xFFFF, lsl 0
	movk x10, 0xFFFF, lsl 16
	mov x11, 80          // x
	mov x12, 45          // y
	mov x13, 100         // ancho
	mov x14, 40          // alto
	bl draw_rect
	
	// Nube 2
	movz x10, 0xFFFF, lsl 0
	movk x10, 0xFFFF, lsl 16
	mov x11, 380
	mov x12, 70
	mov x13, 120
	mov x14, 35
	bl draw_rect
	 
	// ========== CASA PRINCIPAL ==========
	// Cuerpo de la casa (naranja)
	movz x10, 0x8C00, lsl 0
	movk x10, 0xFFFF, lsl 16
	mov x11, 220
	mov x12, 300
	mov x13, 200
	mov x14, 120
	bl draw_rect
	
	// Techo triangular (rojo)
	movz x10, 0x1414, lsl 0
	movk x10, 0xFFCD, lsl 16
	mov x11, 320          // x vértice superior
	mov x12, 250          // y vértice superior
	mov x13, 200          // x izquierda base
	mov x14, 300          // y base
	mov x15, 440          // x derecha base
	bl draw_triangle
	
	// Puerta (marrón)
	movz x10, 0x4513, lsl 0
	movk x10, 0xFF8B, lsl 16
	mov x11, 300
	mov x12, 340
	mov x13, 40
	mov x14, 80
	bl draw_rect
	
	// Ventana (celeste)
	movz x10, 0x87DB, lsl 0
	movk x10, 0xFFB0, lsl 16
	mov x11, 250
	mov x12, 310
	mov x13, 40
	mov x14, 40
	bl draw_rect
	
	// ========== ÁRBOL IZQUIERDO ==========
	// Copa (verde claro)
	movz x10, 0x00FF, lsl 0
	movk x10, 0xFF00, lsl 16
	mov x11, 70
	mov x12, 230
	mov x13, 100
	mov x14, 120
	bl draw_rect
	
	// Tronco (marrón)
	movz x10, 0x4513, lsl 0
	movk x10, 0xFF8B, lsl 16
	mov x11, 105
	mov x12, 350
	mov x13, 30
	mov x14, 80
	bl draw_rect
	
	// ========== ÁRBOL DERECHO ==========
	// Copa
	movz x10, 0x00FF, lsl 0
	movk x10, 0xFF00, lsl 16
	mov x11, 520
	mov x12, 240
	mov x13, 100
	mov x14, 120
	bl draw_rect
	
	// Tronco
	movz x10, 0x4513, lsl 0
	movk x10, 0xFF8B, lsl 16
	mov x11, 555
	mov x12, 360
	mov x13, 30
	mov x14, 70
	bl draw_rect
	
	b InfLoop

// ========== FUNCIONES DE DIBUJO ==========

// Rellena un rectángulo desde la dirección actual
// Parámetros:
//   x0 = dirección inicial en framebuffer
//   x10 = color (32 bits)
//   x1 = ancho en píxeles
//   x2 = alto en píxeles
fill_rect:
	mov x3, x2
loop_y:
	cmp x3, xzr
	b.le end_fill
	
	mov x4, x1
loop_x:
	cmp x4, xzr
	b.le next_y
	
	stur w10, [x0]
	add x0, x0, 4        // Siguiente píxel (4 bytes)
	sub x4, x4, 1
	b loop_x
	
next_y:
	sub x3, x3, 1
	b loop_y
end_fill:
	br x30

// Dibuja un rectángulo en coordenadas específicas
// Parámetros:
//   x10 = color
//   x11 = x inicio, x12 = y inicio
//   x13 = ancho, x14 = alto
draw_rect:
	mov x15, x14
	mov x2, x12
	
loop_rect_y:
	cmp x15, xzr
	b.le end_rect
	
	mov x16, x13
	mov x3, x11
	
loop_rect_x:
	cmp x16, xzr
	b.le next_rect_y
	
	// Calcular dirección del píxel: base + (x + y*WIDTH)*4
	mov x4, x2
	mov x5, SCREEN_WIDTH
	mul x4, x4, x5
	add x4, x4, x3
	mov x5, 4
	mul x4, x4, x5
	add x4, x20, x4
	
	stur w10, [x4]
	
	add x3, x3, 1
	sub x16, x16, 1
	b loop_rect_x
	
next_rect_y:
	add x2, x2, 1
	sub x15, x15, 1
	b loop_rect_y
end_rect:
	br x30

// Dibuja un triángulo usando interpolación lineal
// Parámetros:
//   x10 = color
//   x11 = x vértice superior, x12 = y vértice superior
//   x13 = x izquierda base, x14 = y base
//   x15 = x derecha base
draw_triangle:
	// Guardar parámetros en registros seguros
	mov x21, x11          // x_top
	mov x22, x12          // y_top
	mov x23, x13          // x_left
	mov x24, x14          // y_base
	mov x25, x15          // x_right
	mov x26, x30          // Guardar link register
	
	mov x27, x22          // y actual = y_top
	
loop_triangle_y:
	cmp x27, x24
	b.gt end_triangle
	
	// Calcular límites izquierdo y derecho para esta fila
	// Usando interpolación: proporción = dy / height
	sub x4, x27, x22      // dy = y_actual - y_top
	sub x5, x24, x22      // height = y_base - y_top
	
	// Límite izquierdo
	sub x6, x21, x23      // ancho_izq = x_top - x_left
	mul x6, x6, x4
	udiv x6, x6, x5       // Dividir para obtener proporción
	sub x28, x21, x6      // x_inicio
	
	// Límite derecho
	sub x6, x25, x21      // ancho_der = x_right - x_top
	mul x6, x6, x4
	udiv x6, x6, x5
	add x29, x21, x6      // x_fin
	
	// Dibujar línea horizontal
	mov x3, x28
loop_triangle_x:
	cmp x3, x29
	b.gt next_triangle_y
	
	// Calcular dirección y pintar píxel
	mov x4, x27
	mov x5, SCREEN_WIDTH
	mul x4, x4, x5
	add x4, x4, x3
	mov x5, 4
	mul x4, x4, x5
	add x4, x20, x4
	stur w10, [x4]
	
	add x3, x3, 1
	b loop_triangle_x
	
next_triangle_y:
	add x27, x27, 1
	b loop_triangle_y
	
end_triangle:
	mov x30, x26
	br x30

// Dibuja un círculo usando el algoritmo de los 4 cuadrantes
// Parámetros:
//   x10 = color
//   x11 = x centro, x12 = y centro
//   x13 = radio
draw_circle_simple:
	mov x15, 0
	
loop_circle_y:
	cmp x15, x13
	b.ge end_circle_simple
	
	mov x16, 0
	
loop_circle_x:
	cmp x16, x13
	b.ge next_circle_y_simple
	
	// Verificar si el punto está dentro del círculo: dx² + dy² <= r²
	mov x4, x16
	mul x4, x4, x16
	mov x5, x15
	mul x5, x5, x15
	add x4, x4, x5
	
	mov x5, x13
	mul x5, x5, x13
	cmp x4, x5
	b.gt skip_circle_pixel
	
	// Dibujar en los 4 cuadrantes (aprovechando simetría)
	// Cuadrante 1: (+dx, +dy)
	mov x3, x11
	add x3, x3, x16
	mov x4, x12
	add x4, x4, x15
	mov x5, SCREEN_WIDTH
	mul x4, x4, x5
	add x4, x4, x3
	mov x5, 4
	mul x4, x4, x5
	add x4, x20, x4
	stur w10, [x4]
	
	// Cuadrante 2: (-dx, +dy)
	mov x3, x11
	sub x3, x3, x16
	mov x4, x12
	add x4, x4, x15
	mov x5, SCREEN_WIDTH
	mul x4, x4, x5
	add x4, x4, x3
	mov x5, 4
	mul x4, x4, x5
	add x4, x20, x4
	stur w10, [x4]
	
	// Cuadrante 3: (+dx, -dy)
	mov x3, x11
	add x3, x3, x16
	mov x4, x12
	sub x4, x4, x15
	mov x5, SCREEN_WIDTH
	mul x4, x4, x5
	add x4, x4, x3
	mov x5, 4
	mul x4, x4, x5
	add x4, x20, x4
	stur w10, [x4]
	
	// Cuadrante 4: (-dx, -dy)
	mov x3, x11
	sub x3, x3, x16
	mov x4, x12
	sub x4, x4, x15
	mov x5, SCREEN_WIDTH
	mul x4, x4, x5
	add x4, x4, x3
	mov x5, 4
	mul x4, x4, x5
	add x4, x20, x4
	stur w10, [x4]
	
skip_circle_pixel:
	add x16, x16, 1
	b loop_circle_x
	
next_circle_y_simple:
	add x15, x15, 1
	b loop_circle_y
end_circle_simple:
	br x30

InfLoop:
	b InfLoop
