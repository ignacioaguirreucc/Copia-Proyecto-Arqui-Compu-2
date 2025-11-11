.equ SCREEN_WIDTH, 640
.equ SCREEN_HEIGH, 480

.globl main

main:
	mov x20, x0          // guardamos framebuffer base en x20 (lo vamos a usar todo el tiempo)
	
	// Dibujamos la escena de fondo una sola vez
	// Cielo
	mov x0, x20
	movz x10, 0x87DB, lsl 0
	movk x10, 0xFF87, lsl 16
	mov x2, 240
	mov x1, SCREEN_WIDTH
	bl fill_rect
	
	// Pasto - necesitamos calcular el offset para arrancar desde la mitad
	mov x0, x20
	mov x3, 240
	mov x4, SCREEN_WIDTH
	mul x3, x3, x4
	mov x4, 4
	mul x3, x3, x4
	add x0, x0, x3
	
	movz x10, 0x6B22, lsl 0
	movk x10, 0xFF22, lsl 16
	mov x2, 240
	mov x1, SCREEN_WIDTH
	bl fill_rect
	
	// Nubes
	movz x10, 0xFFFF, lsl 0
	movk x10, 0xFFFF, lsl 16
	mov x11, 80
	mov x12, 45
	mov x13, 100
	mov x14, 40
	bl draw_rect
	
	movz x10, 0xFFFF, lsl 0
	movk x10, 0xFFFF, lsl 16
	mov x11, 380
	mov x12, 70
	mov x13, 120
	mov x14, 35
	bl draw_rect
	
	// Casa
	movz x10, 0x8C00, lsl 0
	movk x10, 0xFFFF, lsl 16
	mov x11, 220
	mov x12, 300
	mov x13, 200
	mov x14, 120
	bl draw_rect
	
	// Techo
	movz x10, 0x1414, lsl 0
	movk x10, 0xFFCD, lsl 16
	mov x11, 320
	mov x12, 250
	mov x13, 200
	mov x14, 300
	mov x15, 440
	bl draw_triangle
	
	// Puerta
	movz x10, 0x4513, lsl 0
	movk x10, 0xFF8B, lsl 16
	mov x11, 300
	mov x12, 340
	mov x13, 40
	mov x14, 80
	bl draw_rect
	
	// Ventana
	movz x10, 0x87DB, lsl 0
	movk x10, 0xFFB0, lsl 16
	mov x11, 250
	mov x12, 310
	mov x13, 40
	mov x14, 40
	bl draw_rect
	
	// Árboles
	movz x10, 0x00FF, lsl 0
	movk x10, 0xFF00, lsl 16
	mov x11, 70
	mov x12, 230
	mov x13, 100
	mov x14, 120
	bl draw_rect
	
	movz x10, 0x4513, lsl 0
	movk x10, 0xFF8B, lsl 16
	mov x11, 105
	mov x12, 350
	mov x13, 30
	mov x14, 80
	bl draw_rect
	
	movz x10, 0x00FF, lsl 0
	movk x10, 0xFF00, lsl 16
	mov x11, 520
	mov x12, 240
	mov x13, 100
	mov x14, 120
	bl draw_rect
	
	movz x10, 0x4513, lsl 0
	movk x10, 0xFF8B, lsl 16
	mov x11, 555
	mov x12, 360
	mov x13, 30
	mov x14, 70
	bl draw_rect
	
	// Variables para la animación: x21=posX, x22=posY, x23=dirección
	mov x21, 50
	mov x22, 95
	mov x23, 1
	
animation_loop:
	// Borramos el sol dibujando un cuadrado del color del cielo
	sub x11, x21, 40
	sub x12, x22, 40
	
	movz x10, 0x87DB, lsl 0
	movk x10, 0xFF87, lsl 16
	mov x13, 81
	mov x14, 81
	bl draw_rect
	
	// Si el sol tapa las nubes, las redibujamos
	sub x4, x21, 40
	mov x5, 180
	cmp x4, x5
	b.gt skip_cloud1
	
	add x4, x21, 40
	mov x5, 80
	cmp x4, x5
	b.lt skip_cloud1
	
	movz x10, 0xFFFF, lsl 0
	movk x10, 0xFFFF, lsl 16
	mov x11, 80
	mov x12, 45
	mov x13, 100
	mov x14, 40
	bl draw_rect
	
skip_cloud1:
	sub x4, x21, 40
	mov x5, 500
	cmp x4, x5
	b.gt skip_cloud2
	
	add x4, x21, 40
	mov x5, 380
	cmp x4, x5
	b.lt skip_cloud2
	
	movz x10, 0xFFFF, lsl 0
	movk x10, 0xFFFF, lsl 16
	mov x11, 380
	mov x12, 70
	mov x13, 120
	mov x14, 35
	bl draw_rect
	
skip_cloud2:
	// Movemos el sol y chequeamos si llegó a los bordes
	add x21, x21, x23
	
	mov x4, 50
	cmp x21, x4
	b.ge check_right_limit
	mov x23, 1
	mov x21, 50
	
check_right_limit:
	mov x4, 590
	cmp x21, x4
	b.le draw_sun
	mov x23, -1
	mov x21, 590
	
draw_sun:
	movz x10, 0xFF00, lsl 0
	movk x10, 0xFFFF, lsl 16
	mov x11, x21
	mov x12, x22
	mov x13, 40
	bl draw_circle_simple
	
	// Delay para que no vaya tan rápido
	mov x4, 0x600000
delay_loop:
	sub x4, x4, 1
	cmp x4, xzr
	b.ne delay_loop
	
	b animation_loop

// fill_rect: rellena desde x0 con color x10, ancho x1, alto x2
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
	add x0, x0, 4
	sub x4, x4, 1
	b loop_x
	
next_y:
	sub x3, x3, 1
	b loop_y
end_fill:
	br x30

// draw_rect: dibuja rectangulo en coordenadas x11,x12 con tamaño x13,x14
// usamos x20 para calcular la posicion en el framebuffer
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
	
	// calculo de offset: (y * 640 + x) * 4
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

// draw_triangle: x11=centro_x, x12=vertice_y, x13=base_izq, x14=base_y, x15=base_der
draw_triangle:
	// guardamos los parametros porque vamos a usar los registros
	mov x24, x11
	mov x25, x12
	mov x26, x13
	mov x27, x14
	mov x28, x15
	mov x29, x30
	
	mov x15, x25
	
loop_triangle_y:
	cmp x15, x27
	b.gt end_triangle
	
	// calculamos cuanto avanzamos desde el vertice hasta la base
	sub x4, x15, x25
	sub x5, x27, x25
	
	// interpolamos el borde izquierdo
	sub x6, x24, x26
	mul x6, x6, x4
	udiv x6, x6, x5    // aca usamos udiv porque no hay otra forma de dividir
	sub x16, x24, x6
	
	// interpolamos el borde derecho
	sub x6, x28, x24
	mul x6, x6, x4
	udiv x6, x6, x5
	add x17, x24, x6
	
	// dibujamos la linea horizontal
	mov x3, x16
loop_triangle_x:
	cmp x3, x17
	b.gt next_triangle_y
	
	mov x4, x15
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
	add x15, x15, 1
	b loop_triangle_y
	
end_triangle:
	mov x30, x29
	br x30

// draw_circle_simple: dibuja circulo en x11,x12 con radio x13
// usa simetria de 4 cuadrantes para ser mas eficiente
draw_circle_simple:
	mov x15, 0
	
loop_circle_y:
	cmp x15, x13
	b.ge end_circle_simple
	
	mov x16, 0
	
loop_circle_x:
	cmp x16, x13
	b.ge next_circle_y_simple
	
	// chequeamos si el punto esta dentro del circulo: x^2 + y^2 <= r^2
	mov x4, x16
	mul x4, x4, x16
	mov x5, x15
	mul x5, x5, x15
	add x4, x4, x5
	
	mov x5, x13
	mul x5, x5, x13
	cmp x4, x5
	b.gt skip_circle_pixel
	
	// cuadrante 1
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
	
	// cuadrante 2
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
	
	// cuadrante 3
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
	
	// cuadrante 4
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
	
