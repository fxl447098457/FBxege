/' =====================================================================
   egefb.bi — XeGE (x-ege/xege) 的 FreeBASIC 绑定
   目标: FreeBASIC-1.10.1 winlibs-gcc-9.3.0 版 (fbc32 / fbc64)
   依赖: libgraphics.a (内含 ege_fbapi.cpp C shim, xge_* 导出)

   约定:
   - 颜色为 32 位 ARGB 0xAARRGGBB: EGERGB(r,g,b) / EGERGBA(a,r,g,b)
   - XIMAGE 为不透明句柄: xge_newimage / xge_loadimage 创建, xge_delimage 释放
   - xge_set_target(@img) 切离屏绘制, xge_set_target(0) 回主窗口
   - 字符串参数一律 UTF-8 (源文件建议存为 UTF-8, fbc 按字节传递)

   链接 (64 位示例):
     fbc64 ex.bas -i inc -L lib\64 -lgraphics -lstdc++ -lpthread ^
       -lgdiplus -lgdi32 -limm32 -lole32 -loleaut32 -luuid -lwinmm -lmsimg32
   ===================================================================== '/
#ifndef __EGEFB_BI__
#define __EGEFB_BI__

/' ---------- 不透明图像句柄 ---------- '/
type XIMAGE
	__opaque as long
end type

/' ---------- 颜色 ---------- '/
#define EGERGBA(r, g, b, a) _
	(cuint(a) shl 24) or (cuint(r) shl 16) or (cuint(g) shl 8) or cuint(b)
#define EGERGB(r, g, b)     EGERGBA(r, g, b, 255)
#define EGET_A(c)           (cuint(c) shr 24) and 255
#define EGET_R(c)           (cuint(c) shr 16) and 255
#define EGET_G(c)           (cuint(c) shr 8) and 255
#define EGET_B(c)           cuint(c) and 255

#define XWHITE     EGERGB(255, 255, 255)
#define XBLACK     EGERGB(0, 0, 0)
#define XRED       EGERGB(255, 0, 0)
#define XGREEN     EGERGB(0, 255, 0)
#define XBLUE      EGERGB(0, 0, 255)
#define XYELLOW    EGERGB(255, 255, 0)
#define XCYAN      EGERGB(0, 255, 255)
#define XMAGENTA   EGERGB(255, 0, 255)
#define XGRAY      EGERGB(128, 128, 128)

/' ---------- initgraph 模式 (initmode_flag) ---------- '/
#define INIT_DEFAULT        0
#define INIT_NOBORDER       &H01
#define INIT_CHILD          &H02
#define INIT_TOPMOST        &H04
#define INIT_RENDERMANUAL   &H08
#define INIT_NOFORCEEXIT    &H10
#define INIT_UNICODE        &H20
#define INIT_HIDE           &H40
#define INIT_WITHLOGO       &H100
#define INIT_ANIMATION      (0 or &H08 or &H10)

/' ---------- 键盘消息 ---------- '/
#define KEYMSG_DOWN       1
#define KEYMSG_UP         2
#define KEYMSG_CHAR       4
#define KEYFLAG_SHIFT     &H100
#define KEYFLAG_CTRL      &H200
#define KEYFLAG_FIRSTDOWN &H80000

/' 常用键码 (key_msg.key = 虚拟键码; 字母数字为 ASCII) '/
#define XKEY_BACK    &H08
#define XKEY_TAB     &H09
#define XKEY_ENTER   &H0D
#define XKEY_SHIFT   &H10
#define XKEY_CTRL    &H11
#define XKEY_ALT     &H12
#define XKEY_ESC     &H1B
#define XKEY_SPACE   &H20
#define XKEY_PRIOR   &H21
#define XKEY_NEXT    &H22
#define XKEY_END     &H23
#define XKEY_HOME    &H24
#define XKEY_LEFT    &H25
#define XKEY_UP      &H26
#define XKEY_RIGHT   &H27
#define XKEY_DOWN    &H28
#define XKEY_INSERT  &H2D
#define XKEY_DELETE  &H2E
#define XKEY_F1      &H70
#define XKEY_F12     &H7B

/' ---------- 鼠标消息 ---------- '/
#define MOUSEMSG_DOWN   &H10
#define MOUSEMSG_UP     &H20
#define MOUSEMSG_MOVE   &H40
#define MOUSEMSG_WHEEL  &H80
#define MOUSEFLAG_LEFT        &H01
#define MOUSEFLAG_RIGHT       &H02
#define MOUSEFLAG_MID         &H04
#define MOUSEFLAG_X1          &H08
#define MOUSEFLAG_X2          &H10
#define MOUSEFLAG_SHIFT       &H100
#define MOUSEFLAG_CTRL        &H200
#define MOUSEFLAG_DOUBLECLICK &H1000

/' ---------- 线型 / 填充 (BGI 兼容) ---------- '/
#define SOLID_LINE    0
#define DOTTED_LINE   1
#define CENTER_LINE   2
#define DASHED_LINE   3
#define USERLINE      4
#define EMPTY_FILL    0
#define SOLID_FILL    1

/' ---------- 背景模式 ---------- '/
#define XTRANSPARENT  1
#define XOPAQUE       2

extern "C"

/' ===== 生命周期 / 窗口 ===== '/
declare sub      xge_initgraph(byval w as long, byval h as long, byval mode as long = INIT_DEFAULT)
declare sub      xge_closegraph()
declare function xge_isrun() as long
declare sub      xge_setcaption(byval caption as zstring ptr)
declare sub      xge_flushwindow()

/' ===== 绘制目标 ===== '/
declare sub      xge_set_target(byval img as XIMAGE ptr)
declare function xge_get_target() as XIMAGE ptr
declare function xge_width() as long
declare function xge_height() as long
declare function xge_width_of(byval img as XIMAGE ptr) as long
declare function xge_height_of(byval img as XIMAGE ptr) as long

/' ===== 颜色 / 属性 ===== '/
declare function xge_argb(byval a as long, byval r as long, byval g as long, byval b as long) as ulong
declare sub      xge_setcolor(byval c as ulong)
declare function xge_getcolor() as ulong
declare sub      xge_setbkcolor(byval c as ulong)
declare function xge_getbkcolor() as ulong
declare sub      xge_setbkmode(byval mode as long)
declare sub      xge_setfillcolor(byval c as ulong)
declare sub      xge_settextcolor(byval c as ulong)
declare sub      xge_setfontbkcolor(byval c as ulong)
declare sub      xge_setlinestyle(byval style as long, byval pattern as long = 0, byval thickness as long = 1)
declare sub      xge_setlinewidth(byval width as single)
declare sub      xge_setfillstyle(byval pattern as long, byval c as ulong)
declare sub      xge_setwritemode(byval mode as long)
declare sub      xge_enable_aa(byval enable as long)
declare sub      xge_setviewport(byval l as long, byval t as long, byval r as long, byval b as long, byval clip as long = 1)
declare sub      xge_cleardevice()
declare sub      xge_clearviewport()

/' ===== 图元 ===== '/
declare function xge_getpixel(byval x as long, byval y as long) as ulong
declare sub      xge_putpixel(byval x as long, byval y as long, byval c as ulong)
declare sub      xge_line(byval x1 as long, byval y1 as long, byval x2 as long, byval y2 as long)
declare sub      xge_lineto(byval x as long, byval y as long)
declare sub      xge_moveto(byval x as long, byval y as long)
declare sub      xge_circle(byval x as long, byval y as long, byval r as long)
declare sub      xge_fillcircle(byval x as long, byval y as long, byval r as long)
declare sub      xge_solidcircle(byval x as long, byval y as long, byval r as long)
declare sub      xge_ellipse(byval x as long, byval y as long, byval rx as long, byval ry as long)
declare sub      xge_fillellipse(byval x as long, byval y as long, byval rx as long, byval ry as long)
declare sub      xge_arc(byval x as long, byval y as long, byval ast as long, byval aen as long, byval r as long)
declare sub      xge_pie(byval x as long, byval y as long, byval ast as long, byval aen as long, byval rx as long, byval ry as long)
declare sub      xge_fillpie(byval x as long, byval y as long, byval ast as long, byval aen as long, byval rx as long, byval ry as long)
declare sub      xge_bar(byval l as long, byval t as long, byval r as long, byval b as long)
declare sub      xge_rectangle(byval l as long, byval t as long, byval r as long, byval b as long)
declare sub      xge_fillrect(byval l as long, byval t as long, byval r as long, byval b as long)
declare sub      xge_roundrect(byval l as long, byval t as long, byval r as long, byval b as long, byval rx as long, byval ry as long)
declare sub      xge_fillroundrect(byval l as long, byval t as long, byval r as long, byval b as long, byval rx as long, byval ry as long)
/' points 为 x0,y0,x1,y1,... 数组, numpoints 为点数 '/
declare sub      xge_polyline(byval points as long ptr, byval numpoints as long)
declare sub      xge_polygon(byval points as long ptr, byval numpoints as long)
declare sub      xge_fillpoly(byval points as long ptr, byval numpoints as long)
declare sub      xge_floodfill(byval x as long, byval y as long, byval border as ulong)

/' ===== 文本 ===== '/
declare sub      xge_outtext(byval text as zstring ptr)
declare sub      xge_outtextxy(byval x as long, byval y as long, byval text as zstring ptr)
declare function xge_textwidth(byval text as zstring ptr) as long
declare function xge_textheight(byval text as zstring ptr) as long
declare sub      xge_setfont(byval height as long, byval width as long, byval face as zstring ptr)
declare sub      xge_setfont_full(byval height as long, byval width as long, byval face as zstring ptr, _
                                  byval escapement as long, byval orientation as long, byval weight as long, _
                                  byval italic as long, byval underline as long, byval strike as long)

/' ===== 图像 ===== '/
declare function xge_newimage() as XIMAGE ptr
declare function xge_newimage2(byval w as long, byval h as long) as XIMAGE ptr
declare sub      xge_delimage(byval img as XIMAGE ptr)
declare function xge_loadimage(byval path as zstring ptr) as XIMAGE ptr
declare function xge_getimage_file(byval img as XIMAGE ptr, byval path as zstring ptr) as long
declare function xge_getimage_region(byval img as XIMAGE ptr, byval x as long, byval y as long, byval w as long, byval h as long) as long
declare sub      xge_putimage(byval x as long, byval y as long, byval img as XIMAGE ptr)
declare sub      xge_putimage_ex(byval xd as long, byval yd as long, byval wd as long, byval hd as long, _
                                 byval img as XIMAGE ptr, byval xs as long, byval ys as long, byval ws as long, byval hs as long)
declare sub      xge_putimage_transparent(byval x as long, byval y as long, byval img as XIMAGE ptr, byval transparent as ulong)
declare function xge_saveimage(byval img as XIMAGE ptr, byval path as zstring ptr, byval withalpha as long = 0) as long

/' ===== 键盘 / 鼠标 ===== '/
declare function xge_kbmsg() as long
declare sub      xge_getkey(byval key as long ptr, byval msg as long ptr, byval flags as long ptr)
declare sub      xge_flushkey()
declare function xge_mousemsg() as long
declare sub      xge_getmouse(byval x as long ptr, byval y as long ptr, byval msg as long ptr, _
                              byval flags as long ptr, byval wheel as long ptr)
declare sub      xge_flushmouse()
declare function xge_showmouse(byval show as long) as long
declare sub      xge_mousepos(byval x as long ptr, byval y as long ptr)

/' ===== 计时 / 随机 ===== '/
declare sub      xge_delay(byval ms as long)
declare sub      xge_delay_fps(byval fps as double)
declare sub      xge_delay_jfps(byval fps as double)
declare function xge_getfps() as single
declare function xge_randomize(byval seed as ulong = 0) as ulong
declare function xge_random(byval n as ulong = 0) as ulong

end extern

/' ---------- 便捷宏 ---------- '/
#define delimg(i)    xge_delimage(i)
#define imgw(i)      xge_width_of(i)
#define imgh(i)      xge_height_of(i)

#endif '/ __EGEFB_BI__ '/
