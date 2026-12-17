/* NOMAD Constellation — the NOMAD system card with a rounded single-line frame
 * in the Constellation palette (adapted from the Orbital Console card).
 *
 * One full-width framed card: a mono9 "nomad" wordmark on the left, a labeled
 * system readout with dotted leaders on the right, the title baked into the
 * top border, and a tagline + live clock in the bottom border.
 *
 * Pure escape codes. Build:  cc -O2 -std=c11 -o banner_card banner_card.c
 *   AMBER_CARD_PLAIN=1   (reserved) — currently always static
 */
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <stdarg.h>
#include <string.h>
#include <unistd.h>
#include <time.h>
#include <sys/ioctl.h>
#include <sys/statvfs.h>

#define ESC "\x1b"

/* ---- Constellation palette: ivory, amber, instrument green, cool slate ---- */
#define C_BORDER 106,122,135
#define C_LOGO   220,224,212
#define C_TITLE  230,177,105
#define C_READY  154,175,154
#define C_LABEL  148,161,170
#define C_DOT    66,80,94
#define C_VAL    220,224,212
#define C_DIM    148,161,170
#define C_HOT    209,134,114
#define C_EMPTY  44,56,68

/* rounded single-line box + half-line tab caps, all single display columns */
static const char *BTL="╭",*BTR="╮",*BBL="╰",*BBR="╯",*BH="─",*BV="│",*TL="╴",*TR="╶";

/* "nomad" — toilet -f mono9 (dot-matrix). 5 rows. */
static const char *LOGO[5] = {
"                                 █",
" ▄ ▄▄    ▄▄▄   ▄▄▄▄▄   ▄▄▄    ▄▄▄█",
" █▀  █  █▀ ▀█  █ █ █  ▀   █  █▀ ▀█",
" █   █  █   █  █ █ █  ▄▀▀▀█  █   █",
" █   █  ▀█▄█▀  █ █ █  ▀▄▄▀█  ▀█▄██",
};

/* ---- output buffer ---- */
static char OB[1<<16]; static size_t OL;
static void ob_s(const char *s){ size_t n=strlen(s); if(OL+n<sizeof OB){ memcpy(OB+OL,s,n); OL+=n; } }
static void ob_f(const char *fmt,...){ va_list ap; va_start(ap,fmt);
    int n=vsnprintf(OB+OL,sizeof OB-OL,fmt,ap); va_end(ap); if(n>0) OL+=(size_t)n; }
static void ob_flush(void){ if(OL){ ssize_t r=write(1,OB,OL); (void)r; OL=0; } }

static void fg(int r,int g,int b){ ob_f(ESC "[38;2;%d;%d;%dm",r,g,b); }
static void reset(void){ ob_s(ESC "[0m"); }

/* display width in columns (== code points for our BMP glyphs) */
static int dw(const char *s){ int n=0; for(; *s; s++) if((*s & 0xC0) != 0x80) n++; return n; }

/* running column tracker across one line (interior columns, or full line for borders) */
static int col;
static void put(const char *s){ ob_s(s); col += dw(s); }
static void putn(const char *s,int t){ while(t-- > 0){ ob_s(s); col++; } }
static void spaces(int n){ while(n-- > 0){ ob_s(" "); col++; } }
static void padto(int target){ if(target>col) spaces(target-col); }

/* ---- geometry (set in main) ---- */
static int cols=80, interior, MR=3, ML=3, LOGOW=34, GAP=3, SW, stats_start, logo_on=1;

/* ---- system data (static facts — meaningful as a login snapshot) ---- */
static char d_user[64], d_host[64], d_os[64], d_up[48], d_disk[32];
static int  disk_pct;

static void read_os(char *o,size_t n){ FILE *f=fopen("/etc/os-release","r"); o[0]=0;
    if(f){ char l[256]; while(fgets(l,sizeof l,f)){ if(!strncmp(l,"PRETTY_NAME=",12)){
        char *p=l+12; if(*p=='"')p++; char *e=strchr(p,'"'); if(!e)e=strchr(p,'\n'); if(e)*e=0;
        snprintf(o,n,"%.*s",(int)n-1,p); break; } } fclose(f); }
    if(!o[0]) snprintf(o,n,"Linux"); }

static void fmt_up(double s,char *o,size_t n){ long t=(long)s,d=t/86400; t%=86400; long h=t/3600; t%=3600; long m=t/60;
    if(d>0) snprintf(o,n,"%ldd %ldh %ldm",d,h,m);
    else if(h>0) snprintf(o,n,"%ldh %ldm",h,m);
    else snprintf(o,n,"%ldm",m); }

static void gather(void){
    const char *u=getenv("USER"); snprintf(d_user,sizeof d_user,"%s",u?u:"user");
    if(gethostname(d_host,sizeof d_host)!=0) snprintf(d_host,sizeof d_host,"nomad");
    read_os(d_os,sizeof d_os);

    double up=0; FILE *f=fopen("/proc/uptime","r"); if(f){ if(fscanf(f,"%lf",&up)!=1)up=0; fclose(f); }
    fmt_up(up,d_up,sizeof d_up);

    /* root filesystem usage (matches df's used/(used+avail)) */
    struct statvfs vfs;
    if(statvfs("/",&vfs)==0){
        double bs=(double)vfs.f_frsize, gib=1073741824.0;
        double total=vfs.f_blocks*bs, avail=vfs.f_bavail*bs, freeb=vfs.f_bfree*bs;
        double used=total-freeb, denom=used+avail;
        disk_pct = denom>0 ? (int)(used*100.0/denom+0.5) : 0;
        snprintf(d_disk,sizeof d_disk,"%.0f/%.0fG", used/gib, total/gib);
    } else { disk_pct=0; snprintf(d_disk,sizeof d_disk,"?"); }
}

/* ---- rows ---- */
static void top_border(void){
    col=0;
    fg(C_BORDER); put(BTL); putn(BH,2);
    put(TL); fg(C_TITLE); put("nomad"); fg(C_BORDER); put(TR);
    const char *rt="ready";
    int rchunk = 1+dw(rt)+1, tail = 2+1;
    int fill = cols - col - rchunk - tail; if(fill<0)fill=0;
    putn(BH,fill);
    put(TL); fg(C_READY); put(rt); fg(C_BORDER); put(TR);
    putn(BH,2); put(BTR);
    reset(); ob_s("\n");
}

static void bottom_border(void){
    char a[16],b[16],clk[48];
    time_t now=time(NULL); struct tm *lt=localtime(&now);
    strftime(a,sizeof a,"%H:%M",lt); strftime(b,sizeof b,"%d %b",lt);
    snprintf(clk,sizeof clk,"%s · %s",a,b);
    col=0;
    fg(C_BORDER); put(BBL); putn(BH,2);
    int cchunk = 1+dw(clk)+1, tail = 2+1;
    int fill = cols - col - cchunk - tail; if(fill<0)fill=0;
    putn(BH,fill);
    put(TL); fg(C_TITLE); put(clk); fg(C_BORDER); put(TR);
    putn(BH,2); put(BBR);
    reset(); ob_s("\n");
}

static void stat_text(const char *label,const char *val){
    fg(C_LABEL); put(label); put(" ");
    int val_end=interior-MR, vw=dw(val), val_start=val_end-vw;
    int dots=val_start-1-col; if(dots<1)dots=1;
    fg(C_DOT); putn("·",dots); put(" ");
    fg(C_VAL); put(val);
}

static void stat_meter(const char *label,int pct,const char *trail){
    int hot = pct>=90;
    fg(C_LABEL); put(label); put(" ");
    int blockw = 1+10+1 + 1 + dw(trail);              /* [ + 10 cells + ] + space + trailing text */
    int block_start = (interior-MR) - blockw;
    int dots = block_start-1-col; if(dots<1)dots=1;
    fg(C_DOT); putn("·",dots); put(" ");
    fg(C_DIM); put("[");
    int fill=(pct*10+50)/100; if(fill>10)fill=10; if(fill<0)fill=0;
    for(int i=0;i<10;i++){ if(i<fill){ if(hot)fg(C_HOT); else fg(C_VAL); put("█"); } else { fg(C_EMPTY); put("░"); } }
    fg(C_DIM); put("]"); put(" ");
    if(hot)fg(C_HOT); else fg(C_VAL); put(trail);
}

static void interior_row(int r){
    col=0;
    fg(C_BORDER); ob_s(BV);
    if(logo_on){ padto(ML); if(r>=0 && r<=4){ fg(C_LOGO); put(LOGO[r]); } }
    padto(stats_start);
    switch(r){
        case 0: stat_text("user  ", d_user); break;
        case 1: stat_text("host  ", d_host); break;
        case 2: stat_text("os    ", d_os);   break;
        case 3: stat_text("uptime", d_up);   break;
        case 4: stat_meter("disk  ", disk_pct, d_disk); break;
    }
    padto(interior);
    fg(C_BORDER); ob_s(BV);
    reset(); ob_s("\n");
}

int main(void){
    struct winsize ws;
    if(ioctl(1,TIOCGWINSZ,&ws)==0 && ws.ws_col) cols=ws.ws_col;
    if(cols<24) cols=24;
    interior = cols-2;

    SW = 44;
    int room = interior - ML - LOGOW - GAP - MR;
    if(SW > room) SW = room;
    if(SW < 22){ logo_on=0; SW = interior - ML - MR; if(SW>58)SW=58; }
    stats_start = interior - MR - SW;

    gather();

    ob_s("\n");
    top_border();
    for(int r=0;r<5;r++) interior_row(r);
    bottom_border();
    reset(); ob_s("\n");
    ob_flush();
    return 0;
}
