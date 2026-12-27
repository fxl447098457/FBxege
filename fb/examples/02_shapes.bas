' 02_shapes.bas — 基础图元演示
' line / rectangle / fillrect / roundrect / circle / ellipse / arc / pie / polygon / floodfill
#include once "egefb.bi"

const W = 640
const H = 480

xge_initgraph(W, H, INIT_DEFAULT)
xge_setcaption("XeGE :: Shapes")
xge_setbkcolor(EGERGB(24, 26, 34))
xge_cleardevice()

' 网格背景
dim as long i
xge_setcolor(EGERGB(50, 55, 70))
for i = 0 to W step 40
	xge_line(i, 0, i, H)
next
for i = 0 to H step 40
	xge_line(0, i, W, i)
next

' 线型与线宽
xge_setlinestyle(SOLID_LINE, 0, 3)  : xge_setcolor(XRED)     : xge_line(30,  40, 220, 40)
xge_setlinestyle(DOTTED_LINE, 0, 3) : xge_setcolor(XGREEN)   : xge_line(30,  70, 220, 70)
xge_setlinestyle(DASHED_LINE, 0, 3) : xge_setcolor(XBLUE)    : xge_line(30, 100, 220, 100)
xge_setlinewidth(6.0f)              : xge_setcolor(XYELLOW)  : xge_line(30, 130, 220, 130)
xge_setlinewidth(1.0f)              : xge_setlinestyle(SOLID_LINE, 0, 1)

' 矩形 / 圆角矩形
xge_setcolor(XCYAN)                    : xge_rectangle(260, 40, 400, 120)
xge_setfillcolor(EGERGB(180, 60, 200))  : xge_setcolor(XMAGENTA) : xge_fillroundrect(430, 40, 590, 130, 18, 18)

' 圆 / 椭圆 / 扇形 / 弧
xge_setcolor(XWHITE)      : xge_circle(90, 250, 45)
xge_setfillcolor(XRED)    : xge_setcolor(XWHITE) : xge_fillcircle(210, 250, 45)
xge_setcolor(XGREEN)      : xge_ellipse(340, 250, 60, 35)
xge_setfillcolor(XBLUE)   : xge_setcolor(XWHITE) : xge_fillpie(480, 250, 0, 120, 50, 50)
xge_setcolor(XYELLOW)     : xge_setlinewidth(3.0f) : xge_arc(480, 250, 150, 300, 65)
xge_setlinewidth(1.0f)

' 多边形
dim as long star(19) = { 600,380, 612,420, 655,420, 620,447, 633,490, 600,462, 567,490, 580,447, 545,420, 588,420 }
xge_setfillcolor(EGERGB(255, 210, 0))
xge_setcolor(XWHITE)
xge_fillpoly(@star(0), 10)

' 文字标注
xge_setfont(18, 0, "Consolas")
xge_settextcolor(XWHITE)
xge_outtextxy(30, 160, "line styles / width")
xge_outtextxy(260, 160, "rect / roundrect")
xge_outtextxy(30, 320, "circle / ellipse / pie / arc")
xge_outtextxy(540, 320, "fillpoly (star)")

xge_flushwindow()

#ifdef FBEGE_SMOKE
	xge_delay(200)
#else
	do
		xge_delay(50)
	loop while xge_isrun()
#endif
xge_closegraph()
