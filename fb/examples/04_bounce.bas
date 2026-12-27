' 04_bounce.bas — 弹跳小球动画 + 鼠标跟随 + FPS
#include once "egefb.bi"

const W = 640
const H = 480

type Ball
	x as single
	y as single
	vx as single
	vy as single
	r as long
	col as ulong
end type

xge_initgraph(W, H, INIT_RENDERMANUAL)
xge_setcaption("XeGE :: Bounce")
xge_randomize(0)

dim as Ball b(9)
dim as long i
for i = 0 to 9
	b(i).r = 12 + xge_random(20)
	b(i).x = b(i).r + xge_random(W - 2 * b(i).r)
	b(i).y = b(i).r + xge_random(H - 2 * b(i).r)
	b(i).vx = (xge_random(400) / 100.0) - 2.0
	b(i).vy = (xge_random(400) / 100.0) - 2.0
	b(i).col = EGERGB(xge_random(200) + 55, xge_random(200) + 55, xge_random(200) + 55)
next i

dim as long mx, my, k, m, f, running
running = 1

#ifdef FBEGE_SMOKE
	' 冒烟: 只跑 20 帧
	dim as long frames : frames = 0
	do
		frames += 1
#else
	do
#endif
	xge_cleardevice()

	' 鼠标位置画准星
	xge_mousepos(@mx, @my)
	xge_setcolor(XWHITE)
	xge_line(mx - 10, my, mx + 10, my)
	xge_line(mx, my - 10, mx, my + 10)

	for i = 0 to 9
		b(i).x += b(i).vx
		b(i).y += b(i).vy
		if b(i).x < b(i).r orelse b(i).x > W - b(i).r then b(i).vx = -b(i).vx
		if b(i).y < b(i).r orelse b(i).y > H - b(i).r then b(i).vy = -b(i).vy
		xge_setfillcolor(b(i).col)
		xge_setcolor(0)
		xge_fillcircle(CInt(b(i).x), CInt(b(i).y), b(i).r)
	next i

	xge_setfont(18, 0, "Consolas")
	xge_settextcolor(XYELLOW)
	xge_outtextxy(10, 10, "FPS: " & xge_getfps())

	xge_flushwindow()
	xge_delay_fps(60)

	' 处理输入
	do while xge_kbmsg()
		xge_getkey(@k, @m, @f)
		if m = KEYMSG_DOWN andalso (k = XKEY_ESC orelse k = Asc("q")) then running = 0
	loop
	#ifdef FBEGE_SMOKE
		if frames >= 20 then running = 0
	#endif
	loop while running andalso xge_isrun()

xge_closegraph()
