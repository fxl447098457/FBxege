/*
 * ege_fbapi.cpp — XeGE (x-ege/xege) FreeBASIC 互操作 C shim
 *
 * 编译进 libgraphics.a，把 ege:: C++ API 以 extern "C" 的 C-ABI 暴露给
 * FreeBASIC（fbc32/fbc64, winlibs gcc-9.3.0 版）。
 *
 * 设计约定：
 * - 图像对象统一用不透明指针 void*（内部是 ege::IMAGE*），FB 侧只见句柄。
 * - 维护一个"当前绘制目标" xge_set_target()：NULL = 主窗口。
 *   所有绘制/颜色/文本函数作用于当前目标，避免每个调用都传 pimg。
 * - 所有 const char* 字符串参数按 UTF-8 处理，shim 内部转 UTF-16
 *   后调用 EGE 的 wchar_t 重载，与系统 ANSI 代码页无关。
 * - 结构体（mouse_msg/key_msg）不出 ABI，改为出参指针逐个回填。
 * - 颜色为 32 位 ARGB: 0xAARRGGBB（与 EGERGBA 宏一致）。
 *
 * ABI：仅使用 C 基础类型（int/long/float/double/指针）。bool 不外露。
 */
#include <ege.h>
#include <string>

/* ------------------------------------------------------------------ */
/* 内部工具                                                            */
/* ------------------------------------------------------------------ */
namespace {

std::wstring u8_to_w(const char* s)
{
    if (s == NULL || s[0] == '\0') return std::wstring();
    int n = ::MultiByteToWideChar(CP_UTF8, 0, s, -1, NULL, 0);
    std::wstring w(static_cast<size_t>(n > 0 ? n - 1 : 0), L'\0');
    if (n > 1)
        ::MultiByteToWideChar(CP_UTF8, 0, s, -1, &w[0], n);
    return w;
}

/* 当前绘制目标：NULL = 主窗口 */
ege::PIMAGE g_target = NULL;

inline ege::PIMAGE tgt() { return g_target; }

} /* anonymous namespace */

/* ------------------------------------------------------------------ */
/* 生命周期 / 窗口                                                     */
/* ------------------------------------------------------------------ */
extern "C" {

void xge_initgraph(int width, int height, int mode)
{
    g_target = NULL;
    ege::initgraph(width, height, static_cast<ege::initmode_flag>(mode));
}

void xge_closegraph(void)        { ege::closegraph(); }
int  xge_isrun(void)             { return ege::is_run() ? 1 : 0; }

void xge_setcaption(const char* caption)
{
    std::wstring w = u8_to_w(caption);
    ege::setcaption(w.c_str());
}

void xge_flushwindow(void)       { ege::flushwindow(); }

/* ------------------------------------------------------------------ */
/* 绘制目标                                                            */
/* ------------------------------------------------------------------ */
void  xge_set_target(void* img)  { g_target = static_cast<ege::PIMAGE>(img); }
void* xge_get_target(void)       { return static_cast<void*>(g_target); }
int   xge_width(void)            { return ege::getwidth(tgt()); }
int   xge_height(void)           { return ege::getheight(tgt()); }
int   xge_width_of(void* img)    { return ege::getwidth(static_cast<ege::PCIMAGE>(img)); }
int   xge_height_of(void* img)   { return ege::getheight(static_cast<ege::PCIMAGE>(img)); }

/* ------------------------------------------------------------------ */
/* 颜色 / 绘制属性                                                     */
/* ------------------------------------------------------------------ */
unsigned xge_argb(int a, int r, int g, int b)
{
    return (unsigned)(((unsigned)(a & 0xFF) << 24) | ((unsigned)(r & 0xFF) << 16)
                   | ((unsigned)(g & 0xFF) << 8) | (unsigned)(b & 0xFF));
}

void     xge_setcolor(unsigned c)      { ege::setcolor(c, tgt()); }
unsigned xge_getcolor(void)            { return (unsigned)ege::getcolor(tgt()); }
void     xge_setbkcolor(unsigned c)    { ege::setbkcolor(c, tgt()); }
unsigned xge_getbkcolor(void)          { return (unsigned)ege::getbkcolor(tgt()); }
void     xge_setbkmode(int mode)       { ege::setbkmode(mode, tgt()); }
void     xge_setfillcolor(unsigned c)  { ege::setfillcolor(c, tgt()); }
void     xge_settextcolor(unsigned c)  { ege::settextcolor(c, tgt()); }
void     xge_setfontbkcolor(unsigned c){ ege::setfontbkcolor(c, tgt()); }

void xge_setlinestyle(int style, int pattern, int thickness)
{
    ege::setlinestyle(style, (unsigned short)pattern, thickness, tgt());
}
void xge_setlinewidth(float width)     { ege::setlinewidth(width, tgt()); }
void xge_setfillstyle(int pattern, unsigned color)
{
    ege::setfillstyle(pattern, color, tgt());
}
void xge_setwritemode(int mode)        { ege::setwritemode(mode, tgt()); }
void xge_enable_aa(int enable)         { ege::ege_enable_aa(enable != 0, tgt()); }

void xge_setviewport(int left, int top, int right, int bottom, int clip)
{
    ege::setviewport(left, top, right, bottom, clip, tgt());
}
void xge_cleardevice(void)             { ege::cleardevice(tgt()); }
void xge_clearviewport(void)           { ege::clearviewport(tgt()); }

/* ------------------------------------------------------------------ */
/* 绘图图元                                                            */
/* ------------------------------------------------------------------ */
unsigned xge_getpixel(int x, int y)    { return (unsigned)ege::getpixel(x, y, tgt()); }
void xge_putpixel(int x, int y, unsigned c) { ege::putpixel(x, y, c, tgt()); }

void xge_line(int x1, int y1, int x2, int y2)      { ege::line(x1, y1, x2, y2, tgt()); }
void xge_lineto(int x, int y)                      { ege::lineto(x, y, tgt()); }
void xge_moveto(int x, int y)                      { ege::moveto(x, y, tgt()); }
void xge_circle(int x, int y, int r)                { ege::circle(x, y, r, tgt()); }
void xge_fillcircle(int x, int y, int r)            { ege::fillcircle(x, y, r, tgt()); }
void xge_solidcircle(int x, int y, int r)           { ege::solidcircle(x, y, r, tgt()); }
void xge_ellipse(int x, int y, int rx, int ry)
{
    ege::ellipse(x, y, 0, 360, rx, ry, tgt());
}
void xge_fillellipse(int x, int y, int rx, int ry)
{
    ege::fillellipse(x, y, rx, ry, tgt());
}
void xge_arc(int x, int y, int ast, int aen, int r) { ege::arc(x, y, ast, aen, r, tgt()); }
void xge_pie(int x, int y, int ast, int aen, int rx, int ry)
{
    ege::pie(x, y, ast, aen, rx, ry, tgt());
}
void xge_fillpie(int x, int y, int ast, int aen, int rx, int ry)
{
    ege::fillpie(x, y, ast, aen, rx, ry, tgt());
}
void xge_bar(int left, int top, int right, int bottom)
{
    ege::bar(left, top, right, bottom, tgt());
}
void xge_rectangle(int left, int top, int right, int bottom)
{
    ege::rectangle(left, top, right, bottom, tgt());
}
void xge_fillrect(int left, int top, int right, int bottom)
{
    ege::fillrect(left, top, right, bottom, tgt());
}
void xge_roundrect(int left, int top, int right, int bottom, int rx, int ry)
{
    ege::roundrect(left, top, right, bottom, rx, ry, tgt());
}
void xge_fillroundrect(int left, int top, int right, int bottom, int rx, int ry)
{
    ege::fillroundrect(left, top, right, bottom, rx, ry, tgt());
}
/* points: x0,y0,x1,y1,... 共 numpoints 个点 */
void xge_polyline(const int* points, int numpoints)
{
    ege::polyline(numpoints, points, tgt());
}
void xge_polygon(const int* points, int numpoints)
{
    ege::polygon(numpoints, points, tgt());
}
void xge_fillpoly(const int* points, int numpoints)
{
    ege::fillpoly(numpoints, points, tgt());
}
void xge_floodfill(int x, int y, unsigned border)
{
    ege::floodfill(x, y, (int)border, tgt());
}

/* ------------------------------------------------------------------ */
/* 文本                                                                */
/* ------------------------------------------------------------------ */
void xge_outtext(const char* text)
{
    std::wstring w = u8_to_w(text);
    ege::outtext(w.c_str(), tgt());
}
void xge_outtextxy(int x, int y, const char* text)
{
    std::wstring w = u8_to_w(text);
    ege::outtextxy(x, y, w.c_str(), tgt());
}
int xge_textwidth(const char* text)
{
    std::wstring w = u8_to_w(text);
    return ege::textwidth(w.c_str(), tgt());
}
int xge_textheight(const char* text)
{
    std::wstring w = u8_to_w(text);
    return ege::textheight(w.c_str(), tgt());
}

/* 简易字体：高度/宽度(0=自动)/字体名(UTF-8) */
void xge_setfont(int height, int width, const char* typeface)
{
    std::wstring w = u8_to_w(typeface);
    ege::setfont(height, width, w.c_str(), tgt());
}
/* 完整字体参数：weight 100~900(400 常规,700 粗)，italic/underline/strike 0/1 */
void xge_setfont_full(int height, int width, const char* typeface,
                      int escapement, int orientation, int weight,
                      int italic, int underline, int strike)
{
    std::wstring w = u8_to_w(typeface);
    ege::setfont(height, width, w.c_str(), escapement, orientation, weight,
                 italic != 0, underline != 0, strike != 0, tgt());
}

/* ------------------------------------------------------------------ */
/* 图像对象（不透明句柄）                                              */
/* ------------------------------------------------------------------ */
void* xge_newimage(void)                      { return (void*)ege::newimage(); }
void* xge_newimage2(int w, int h)             { return (void*)ege::newimage(w, h); }
void  xge_delimage(void* img)                 { ege::delimage((ege::PCIMAGE)img); }

/* 从文件载入到新 IMAGE，失败返回 NULL。path 为 UTF-8。*/
void* xge_loadimage(const char* path)
{
    std::wstring p = u8_to_w(path);
    ege::PIMAGE img = ege::newimage();
    if (ege::getimage(img, p.c_str(), 0, 0) != 0) {
        ege::delimage(img);
        return NULL;
    }
    return (void*)img;
}

/* 从文件载入到已有 IMAGE（尺寸自动匹配），返回 0 成功 */
int xge_getimage_file(void* imgDest, const char* path)
{
    std::wstring p = u8_to_w(path);
    return ege::getimage((ege::PIMAGE)imgDest, p.c_str(), 0, 0);
}

/* 从当前目标的 (x,y) 区域抓取到 imgDest */
int xge_getimage_region(void* imgDest, int x, int y, int w, int h)
{
    if (tgt() == NULL)
        return ege::getimage((ege::PIMAGE)imgDest, x, y, w, h);
    return ege::getimage((ege::PIMAGE)imgDest, tgt(), x, y, w, h);
}

/* 把 imgSrc 画到当前目标 (x,y) 处，1:1 */
void xge_putimage(int x, int y, void* imgSrc)
{
    if (tgt() == NULL)
        ege::putimage(x, y, (ege::PCIMAGE)imgSrc, SRCCOPY);
    else
        ege::putimage(tgt(), x, y, (ege::PCIMAGE)imgSrc, SRCCOPY);
}

/* 拉伸绘制：目标矩形 (xd,yd,wd,hd)，源矩形 (xs,ys,ws,hs)。
 * ws 或 hs 传 0 表示整个源图。 */
void xge_putimage_ex(int xd, int yd, int wd, int hd, void* imgSrc,
                     int xs, int ys, int ws, int hs)
{
    if (tgt() == NULL)
        ege::putimage(xd, yd, wd, hd, (ege::PCIMAGE)imgSrc, xs, ys, ws, hs, SRCCOPY);
    else
        ege::putimage(tgt(), xd, yd, wd, hd, (ege::PCIMAGE)imgSrc, xs, ys, ws, hs, SRCCOPY);
}

/* 带 alpha 通道保存为 png，返回 0 成功 */
int xge_saveimage(void* img, const char* path, int withAlpha)
{
    std::wstring p = u8_to_w(path);
    return ege::saveimage((ege::PCIMAGE)img, p.c_str(), withAlpha != 0);
}

/* 透明色贴图：颜色等于 transparent 的像素跳过 */
int xge_putimage_transparent(int x, int y, void* imgSrc, unsigned transparent)
{
    return ege::putimage_transparent(tgt(), (ege::PCIMAGE)imgSrc, x, y,
                                     (ege::color_t)transparent, 0, 0, 0, 0);
}

/* ------------------------------------------------------------------ */
/* 键盘 / 鼠标消息                                                     */
/* ------------------------------------------------------------------ */
int xge_kbmsg(void)              { return ege::kbmsg(); }
/* 取一条键盘消息（无消息则阻塞）。msg: 1=down 2=up 4=char */
void xge_getkey(int* key, int* msg, int* flags)
{
    ege::key_msg m = ege::getkey();
    *key   = m.key;
    *msg   = (int)m.msg;
    *flags = (int)m.flags;
}
void xge_flushkey(void)          { ege::flushkey(); }

int xge_mousemsg(void)           { return ege::mousemsg(); }
/* 取一条鼠标消息（无消息则阻塞）。msg: 0x10=down 0x20=up 0x40=move 0x80=wheel */
void xge_getmouse(int* x, int* y, int* msg, int* flags, int* wheel)
{
    ege::mouse_msg m = ege::getmouse();
    *x     = m.x;
    *y     = m.y;
    *msg   = (int)m.msg;
    *flags = (int)m.flags;
    *wheel = m.wheel;
}
void xge_flushmouse(void)        { ege::flushmouse(); }
int  xge_showmouse(int show)     { return ege::showmouse(show); }
void xge_mousepos(int* x, int* y){ ege::mousepos(x, y); }

/* ------------------------------------------------------------------ */
/* 计时 / 随机                                                         */
/* ------------------------------------------------------------------ */
void    xge_delay(long ms)       { ege::delay(ms); }
void    xge_delay_fps(double fps){ ege::delay_fps(fps); }
void    xge_delay_jfps(double fps){ ege::delay_jfps(fps); }
float   xge_getfps(void)         { return ege::getfps(); }
unsigned xge_randomize(unsigned seed) { return (unsigned)ege::randomize(seed); }
unsigned xge_random(unsigned n)  { return (unsigned)ege::random(n); }

} /* extern "C" */
