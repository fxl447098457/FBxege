' 01_hello.bas — XeGE for FreeBASIC 最小示例
' 打开窗口, 绘制背景/文字, 按任意键退出。
' 编译: 见同目录 build32.bat / build64.bat
#include once "egefb.bi"

const W = 640
const H = 480

xge_initgraph(W, H, INIT_DEFAULT)
xge_setcaption("XeGE :: Hello FreeBASIC")

' 背景渐变
dim as long i, y
for y = 0 to H - 1
	xge_setcolor(EGERGB(30 + (y * 100 / H), 40, 90 + (y * 120 / H)))
	xge_line(0, y, W, y)
next y

' 标题文字
xge_setfont(40, 0, "Microsoft YaHei")
xge_settextcolor(XWHITE)
xge_outtextxy((W - xge_textwidth("Hello, XeGE!")) \ 2, 120, "Hello, XeGE!")

xge_setfont(20, 0, "Microsoft YaHei")
xge_settextcolor(XYELLOW)
xge_outtextxy((W - xge_textwidth("按任意键退出 / press any key")) \ 2, 220, "按任意键退出 / press any key")

xge_flushwindow()

#ifdef FBEGE_SMOKE
	' 冒烟测试: 不等待输入, 直接收尾
	xge_delay(200)
#else
	do
		if xge_kbmsg() then
			dim as long k, m, f
			xge_getkey(@k, @m, @f)
			exit do
		end if
		xge_delay(16)
	loop while xge_isrun()
#endif

xge_closegraph()
print "bye"
