' 03_image.bas — 离屏绘制 / 双缓冲 / 图像保存与载入
' 无外部资源: 程序自绘一张 logo 图, 保存为 png, 再重新载入贴图。
#include once "egefb.bi"

const W = 640
const H = 400

xge_initgraph(W, H, INIT_DEFAULT)
xge_setcaption("XeGE :: Image & Double Buffer")
xge_setbkcolor(EGERGB(20, 22, 30))
xge_cleardevice()

' --- 离屏绘制一张 256x256 的渐变圆 ---
dim as XIMAGE ptr logo = xge_newimage2(256, 256)
xge_set_target(logo)
xge_setbkcolor(0)              : xge_cleardevice()   ' 透明背景
dim as long i, r
xge_enable_aa(1)
for i = 0 to 128 step 1
	r = 128 - i
	xge_setcolor(EGERGBA(255, i * 2, 80, 255 - i * 2))
	xge_fillcircle(128, 128, i)
next i
xge_setfont(28, 0, "Microsoft YaHei")
xge_settextcolor(XWHITE)
dim as string s = "EGE"
xge_outtextxy((256 - xge_textwidth(s)) \ 2, (256 - xge_textheight(s)) \ 2, s)
xge_set_target(0)

' --- 保存到磁盘再载入, 验证文件 IO ---
xge_saveimage(logo, "logo.png", 1)
dim as XIMAGE ptr loaded = xge_loadimage("logo.png")
if loaded = 0 then
	loaded = logo   ' 载入失败则直接用内存中的图
	print "load failed, use in-memory image"
end if

' --- 主界面: 平铺 + 旋转位置动画 (简单来回) ---
dim as long x, t
t = 0
#ifdef FBEGE_SMOKE
	xge_putimage(20, 20, loaded)
	xge_putimage_ex(300, 100, 128, 128, loaded, 0, 0, 0, 0)
	xge_flushwindow()
	xge_delay(200)
#else
	do
		xge_cleardevice()
		xge_settextcolor(XGRAY)
		xge_setfont(16, 0, "Consolas")
		xge_outtextxy(20, H - 30, "double-buffered putimage, ESC to quit")
		' 缩放贴图 + 平移
		x = 40 + (t mod 100)
		xge_putimage(20, 20, loaded)
		xge_putimage_ex(x + 300, 60, 256 - (t mod 128), 256 - (t mod 128), loaded, 0, 0, 0, 0)
		xge_flushwindow()
		xge_delay(30)
		t += 1
		if xge_kbmsg() then
			dim as long k, m, f
			xge_getkey(@k, @m, @f)
			if m = KEYMSG_DOWN andalso k = XKEY_ESC then exit do
		end if
	loop while xge_isrun()
#endif

if loaded <> logo then xge_delimage(loaded)
xge_delimage(logo)
xge_closegraph()
