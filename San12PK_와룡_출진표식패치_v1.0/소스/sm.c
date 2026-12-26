/* 출진 편성 화면 총대장·부대장 표식.
   직책 그림(칸 위젯+0x60)의 "매 프레임 그리기"(vtable+0x2C)를 대신 받아
   카드 위에 테두리·빛줄기·별·글자 표를 그린 뒤 원래 그리기를 부른다.
   마우스가 얼굴 위에 있으면 능력 값을 적어 두었다가, 화면 전체를 다 그린 바로 뒤
   (0x1d8d4d0 끝)에 능력 창을 그려 옆 카드·단추에 가려지지 않게 한다. */
typedef unsigned char u8; typedef unsigned short u16; typedef unsigned int u32;
#define D(p,o) (*(u32*)((u8*)(p)+(o)))
#define I(p,o) (*(int*)((u8*)(p)+(o)))
#include "bmp.h"
typedef struct { u32*px; int w,h,pitch; } T;
static T t;                       /* 그리는 동안만 쓰는 칸 */
static int X,Y;                   /* 그리는 기준점(칸 위젯 또는 능력 창) */
static int XB;                    /* X 단추 가운데 x (능력 창에서는 아주 먼 곳) */
static struct { volatile u32 on; int v[3]; u32 g[3]; int mx,my,chief,pos,lim; } tip;

static inline int f_lead(void*o){int r;__asm__ volatile("call *%1":"=a"(r):"r"(0x59ad10),"0"(o):"ecx","edx","memory","cc");return r;}
static __attribute__((noinline)) int f_push(int f,void*o){int r;__asm__ volatile("push %2; call *%1":"=a"(r):"r"(f),"r"(o):"ecx","edx","memory","cc");return r;}
static inline int f_adj(void*o){int r;__asm__ volatile("call *%1":"=a"(r):"r"(0x59ab70),"D"(o):"ecx","edx","memory","cc");return r;}
static inline void f_mouse(int*o){__asm__ volatile("call *%0"::"r"(0x450d90),"S"(o):"eax","ecx","edx","memory","cc");}
static inline void f_pos(void*sp,int*o){__asm__ volatile("call *%0"::"r"(0x40b2b0),"S"(sp),"D"(o):"eax","ecx","edx","memory","cc");}

/* 색 c 를 a(0~256)만큼 섞는다. add 면 더한다. x,y 는 칸 안 자리 */
static void __attribute__((noinline,regparm(3))) dot(int x,int y,int a,u32 c,int add){
    int dx=x-XB,dy=y-14;
    if(dx*dx+dy*dy<=240) return;              /* X 단추는 가리지 않는다 */
    x+=X; y+=Y;
    if((u32)x>=(u32)t.w||(u32)y>=(u32)t.h||a<=0) return;
    u32*p=t.px+y*t.pitch+x; u32 o=*p,r=0; int s;
    for(s=0;s<24;s+=8){
        int v=(o>>s)&255,k=(c>>s)&255;
        v+= ((add?k:k-v)*a)>>8;
        if(v>255)v=255;
        r|=(u32)v<<s;
    }
    *p=(o&0xff000000)|r;
}
static void __attribute__((noinline)) box(int x,int y,int w,int h,int a,u32 c){
    int i,j; for(j=0;j<h;j++)for(i=0;i<w;i++)dot(x+i,y+j,a,c,0);
}
static int wid(int k){return bx[k+1]-bx[k];}
static int __attribute__((noinline)) text(int k,int x,int y,u32 c){
    int i,j,n=wid(k);
    for(j=0;j<16;j++)for(i=0;i<n;i++){int q=bx[k]+i;dot(x+i,y+j,((bm[j*BP+(q>>2)]>>((q&3)*2))&3)*85,c,0);}
    return n;
}
/* 오른쪽 끝 x 에서 왼쪽으로 숫자 */
static int __attribute__((noinline)) num(int v,int x,int y,u32 c){
    do{int k=N0+(u32)v%10;x-=wid(k);text(k,x,y,c);v=(u32)v/10;}while(v);
    return x;
}
static int iabs(int a){return a<0?-a:a;}

static void shine(u32 a,u32 b,int ms){
    int x,y,i;
    int u=ms*512/2200; if(u>256)u=512-u;      /* 0~256~0 숨쉬기 */
    int k=26+(u*128>>8);
    int p=ms*(126+2*138)/900-138;             /* 빛줄기 */
    for(y=-6;y<150;y++)for(x=-1;x<141;x++){
        int d=x-7,e=132-x; if(e<d)d=e; e=y-3; if(e<d)d=e; e=140-y; if(e<d)d=e;  /* 테두리에서의 거리, 안쪽이 + */
        if(d>=-1&&d<=2) dot(x,y,256,d==0||d==1?a:b,0);
        else { e=d<0?-1-d:d-2; if(e<8) dot(x,y,k*(8-e)>>3,a,0); }
        if(d>=0&&ms<900){ e=22-iabs(x-7+((y-72)*115>>8)-p); if(e>0) dot(x,y,e*9,0xfffad7,1); }
    }
    for(i=0;i<3;i++){
        static const u8 sx[3]={12,129,115},sy[3]={131,65,137};
        static const u16 st[3]={700,1000,1300};
        int v=ms-st[i]; if((u32)v>=700) continue;
        v=v*256/700; v=v*(256-v)>>6;          /* 0~256~0 */
        int r=13*v>>8;
        for(y=-r;y<=r;y++)for(x=-r;x<=r;x++){
            int m=iabs(x),n=iabs(y); if(n>m){int z=m;m=n;n=z;}
            int s=(r-m-5*n)*70, g=(r*r-x*x-y*y)*150/(r*r+1);
            if(g>0) dot(sx[i]+x,sy[i]+y,g,0xffe8b0,1);
            if(s>0) dot(sx[i]+x,sy[i]+y,s>256?256:s,0xffffff,0);
        }
    }
}

#define OKC 0xc8ffb0
#define BAD 0xff7a66
#define LAB 0xe8c878
static void card(u8*sp){
    int rc[4],m[2],v[3],i,pos,ok;
    u8*w=*(u8**)(sp+0x1c);
    if(!D(sp,0x30)||!w||D(w,0)!=0x1e3b13c||!(D(w,0x18)&1)) return;
    u8*c=*(u8**)(w+0x70),*win=*(u8**)(w+0x74);
    if(!c||!win) return;
    u8*o=*(u8**)c; if(!o) return;
    u8*b; u32 aj;
    if(D(win,0)==0x1e3ae9c){b=win+0x24c;aj=D(win,0x2dc);}
    else if(D(win,0)==0x1e3b2bc){b=win+0x200;aj=D(win,0x28c);}
    else return;
    int me=(int)(c-b)>>4; if((u32)me>5) return;
    u32 id=**(u32**)(o+4)&0xfff; if(id>=1536) return;
    u8*s=(u8*)0x3736c500+id*0x300;
    if(s[0]!=2||s[5]>2) return;
    /* 첫째 등짝 글이 「총대장」「부대장」으로 시작하는가(7.91 과 와롵특기 모두 이렇게 적혀 있음) */
    u8*n=(u8*)0x374b2650+id*64; int chief;
    if(D(n,2)!=0xb5fb5de8) return;
    if(*(u16*)n==0xcafa) chief=1; else if(*(u16*)n==0xe8fa) chief=0; else return;

    for(i=pos=0;i<me;i++) if(D(b,i*16)&&I(b,i*16+8)>0) pos++;
    v[0]=f_lead(o);
    if(aj<0x5dc) v[0]+=f_adj((void*)(0x38d0f84+4+aj*12));
    v[1]=f_push(0x59ae20,o); v[2]=f_push(0x59aec0,o);
    u32*g=(u32*)(s+6);
    ok=pos<=s[5]&&I(b,me*16+8)>0;
    for(i=0;i<3;i++) if((u32)v[i]<g[i]) ok=0;

    u8*sc=*(u8**)0x3b4f4ec; if(!sc) return;
    u8*tx=sc+0xc+D(sp,0x8c)*0x90;
    t.px=*(u32**)(tx+0x2c); if(!t.px) return;
    t.w=I(tx,0x38); t.h=I(tx,0x3c); t.pitch=I(tx,0x40);
    f_pos(sp,rc); X=rc[0]-0x3e; Y=rc[1]-2; XB=126;

    u32 A=chief?0xffe9a0:0xd8f2ff,B=chief?0xe0a020:0x4aa6e0,C=chief?0xfff3c4:0xeaf8ff;
    if(ok){
        u32 ms=(*(u32(**)(void))0x1e05460)();
        shine(A,B,(ms+me*1900)%2200);
    } else B=0x666666,C=0xbbbbbb;
    box(10,6,48,22,256,B); box(11,7,46,20,225,0x140c06);
    text(2,14+text(!chief,14,8,C),8,C);
    *(u16*)(tx+4)&=0xfffe;

    /* 마우스가 이 칸 얼굴 위인가. 게임이 정한 "마우스 밑 창"이 이 칸(또는 그 단추)이거나
       출진 창 바탕일 때만 → 다른 창이 위에 떠 있으면 안 뜬다 */
    f_mouse(m);
    if((u32)(m[0]-X-4)>=132||(u32)(m[1]-Y)>=144) return;
    u8*p=*(u8**)(sc+0x2d05a0);
    if(p!=win) for(i=0;p!=w;p=*(u8**)(p+0x1c)) if(!p||++i>4) return;
    for(i=0;i<3;i++) tip.v[i]=v[i],tip.g[i]=g[i];
    tip.mx=m[0]; tip.my=m[1]; tip.chief=chief; tip.pos=pos; tip.lim=s[5]; tip.on=1;
}
void __attribute__((used,section(".tipc"))) tipdraw(void){
    int i,n=0,x,y; if(!tip.on) return;
    for(i=0;i<3;i++) if(tip.g[i]) n++;
    int h=28+18*(n?n:1);
    X=tip.mx+16; if(X+152>t.w) X=tip.mx-156;
    Y=tip.my+4;  if(Y+h>t.h) Y=t.h-h;
    XB=9999;
    box(0,0,152,h,256,0xb08a4a); box(1,1,150,h-2,256,0x120c08);
    x=9+text(!tip.chief,9,6,0xffe9a0); text(2,x,6,0xffe9a0);
    if(tip.pos<=tip.lim){                 /* "1번 자리 ○" */
        x=text(N0+1+tip.pos,62,6,0xffe9a0)+62; x+=text(9,x,6,0xffe9a0)+4;
        x+=text(6,x,6,0xffe9a0)+3; text(N0+12,x,6,OKC);
    } else {                              /* "자리 1·2번만" */
        x=66+text(6,62,6,LAB); x+=text(N0+1,x,6,BAD);
        if(tip.lim) x+=text(9+tip.lim,x,6,BAD);
        x+=text(9,x,6,BAD); text(N0+11,x,6,BAD);
    }
    y=25;
    if(!n){ text(7,9,y,LAB); text(8,143-wid(8),y,OKC); }
    for(i=0;i<3;i++) if(tip.g[i]){
        u32 q=(u32)tip.v[i]<tip.g[i]?BAD:OKC;
        text(3+i,9,y,LAB);
        x=num(tip.g[i],143,y,q)-4-wid(N0+10); text(N0+10,x,y,q);
        num(tip.v[i],x-4,y,q); y+=18;
    }
}
/* 진입점 1: ecx = 직책 그림. 원래 그리기 0x1d8c890 으로 끝낸다 */
void __attribute__((fastcall,section(".entry"))) draw(u8*sp){
    card(sp);
    ((void(__attribute__((fastcall))*)(u8*))0x1d8c890)(sp);
}
/* 진입점 2: 화면 전체 그리기 0x1d8d4d0(eax=화면 목록)의 첫 6바이트 자리에서 옴 */
__asm__(".section .tipc,\"ax\"\n.globl scene\nscene:\n"
 "andl $0, tip\n call 1f\n jmp tipdraw\n"
 "1: movl 4(%eax),%eax\n movl 8(%eax),%ecx\n push $0x1d8d4d6\n ret\n");
