// A frame presented without the transaction, the mode switched on and off right after it, then PRESSES frames 60 ms apart: which reach the display. MEND waits for the frame's buffer to be scheduled before the switch.
#import <Cocoa/Cocoa.h>
#import <Metal/Metal.h>
#import <QuartzCore/QuartzCore.h>
#include <pthread.h>
static CAMetalLayer*L; static id<MTLCommandQueue> Q; static id<MTLCommandBuffer> last; static _Atomic int shown[64]; static double held, waitedSched; static int nheld;
static double now(void){return CACurrentMediaTime();}
static void draw(int slot){ @autoreleasepool{ double t=now(); id<CAMetalDrawable> d=[L nextDrawable]; double ms=(now()-t)*1e3; if(ms>100){nheld++;held+=ms;} if(!d)return; [d addPresentedHandler:^(id<MTLDrawable> x){ if(slot>=0)shown[slot]=x.presentedTime>0?1:-1; }];
  MTLRenderPassDescriptor*p=[MTLRenderPassDescriptor renderPassDescriptor]; p.colorAttachments[0].texture=d.texture; p.colorAttachments[0].loadAction=MTLLoadActionClear; p.colorAttachments[0].storeAction=MTLStoreActionStore; id<MTLCommandBuffer> b=[Q commandBuffer]; [[b renderCommandEncoderWithDescriptor:p] endEncoding]; [b presentDrawable:d]; [b commit]; [last release]; last=[b retain]; } }
static void*run(void*_){ int rounds=atoi(getenv("ROUNDS")?:"100"), mend=atoi(getenv("MEND")?:"0"), n=atoi(getenv("PRESSES")?:"2"), jam=0; double still=atof(getenv("STILL")?:"0"); usleep(900000); int lost=0, late=0;
  for(int r=0;r<rounds;r++){ for(int i=0;i<64;i++)shown[i]=0;
    dispatch_sync(dispatch_get_main_queue(),^{ draw(0); if(mend){ double t=now(); [last waitUntilScheduled]; waitedSched=MAX(waitedSched,(now()-t)*1e3);} L.presentsWithTransaction=YES; { static int on=-1; if(on<0)on=atoi(getenv("ON")?:"0"); usleep(on); } L.presentsWithTransaction=NO; });
    for(int i=1;i<n;i++){ usleep(60000); dispatch_sync(dispatch_get_main_queue(),^{ draw(i); }); }
    usleep(100000+still*1e6); int up=0; for(int i=0;i<n;i++)up+=shown[i]==1; if(up<n)jam++; if(up==0)lost++;
    // Let whatever is stuck time out before the next round.
    if(up<n){ for(int i=0;i<4;i++){ dispatch_sync(dispatch_get_main_queue(),^{ draw(-1); }); usleep(30000);} } usleep(40000); }
  printf("%s, %d frames, looked at %.1f s after the last: %d rounds, frames missing from the display in %d, none of them there in %d; main thread held %d times, %.0f ms in all; longest wait for scheduling %.2f ms\n",mend?"scheduled before the switch":"as it is",n,0.1+still,rounds,jam,lost,nheld,held,waitedSched); fflush(stdout); _exit(0); }
int main(){ [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyProhibited]; NSWindow*W=[[NSWindow alloc]initWithContentRect:NSMakeRect(900,360,120,90) styleMask:0 backing:NSBackingStoreBuffered defer:NO]; W.level=3; W.ignoresMouseEvents=YES;
  id<MTLDevice> D=MTLCreateSystemDefaultDevice(); Q=[D newCommandQueue]; L=[CAMetalLayer new]; L.device=D; L.pixelFormat=MTLPixelFormatBGRA8Unorm; L.maximumDrawableCount=3; L.opaque=YES; L.drawableSize=CGSizeMake(240,180); W.contentView.layer=L; W.contentView.wantsLayer=YES; [W orderFrontRegardless]; pthread_t t; pthread_create(&t,0,run,0); [NSApp run]; }
