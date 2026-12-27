' 05_text.bas — 字体、UTF-8 中文、文本测量与字符回显
#include once "egefb.bi"

const W = 640
const H = 400

xge_initgraph(W, H, INIT_DEFAULT)
xge_setcaption("XeGE :: Text")
xge_setbkcolor(EGERGB(28, 30, 40))
xge_cleardevice()

' 不同字体/字号渲染同一句 UTF-8 文本
dim as string s = "你好, XeGE! ABC 0123"
dim as long sizes(4) = { 16, 22, 28, 36, 48 }
dim as string faces(4) = {"SimSun", "SimHei", "Microsoft YaHei", "Arial", "Consolas"}
dim as long i, y
y = 20
for i = 0 to 4
	xge_setfont(sizes(i), 0, faces(i))
	xge_settextcolor(EGERGB(120 + i * 30, 220 - i * 20, 255))
	xge_outtextxy(30, y, s)
	' 用 textwidth/textheight 画基线框
	dim as long tw = xge_textwidth(s), th = xge_textheight(s)
	xge_setcolor(EGERGB(90, 90, 110))
	xge_rectangle(29, y - 1, 29 + tw + 1, y + th + 1)
	y += th + 14
next i

' 粗体 + 下划线
xge_setfont_full(30, 0, "Microsoft YaHei", 0, 0, 700, 0, 1, 0)
xge_settextcolor(XYELLOW)
xge_outtextxy(30, y + 10, "bold + underline (weight=700)")

xge_flushwindow()

' 字符回显: 输入什么显示什么, 退格删字符, ESC 退出
#ifndef FBEGE_SMOKE
dim as string buf
do
	if xge_kbmsg() then
		dim as long k, m, f
		xge_getkey(@k, @m, @f)
		if m = KEYMSG_DOWN andalso k = XKEY_ESC then exit do
		if m = KEYMSG_CHAR then
			if k = 8 andalso len(buf) > 0 then
				buf = left(buf, len(buf) - 1)
			elseif k >= 32 andalso k < 127 then
				buf = buf & chr(k)
			end if
			xge_setfont(22, 0, "Microsoft YaHei")
			xge_setbkmode(XTRANSPARENT)
			xge_setcolor(XBLACK)
			xge_rectangle(29, 219, W - 29, 259)          ' 擦旧行(近似底色)
			xge_settextcolor(XCYAN)
			xge_outtextxy(30, 222, ">" & buf)
			xge_flushwindow()
		end if
	end if
	xge_delay(20)
loop while xge_isrun()
#else
	xge_delay(200)
#endif
xge_closegraph()
