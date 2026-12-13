#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <math.h>
#import <CoreText/CoreText.h>
#include <execinfo.h>
#include <signal.h>
#include <fcntl.h>
#include <unistd.h>
#include <string.h>
#include <limits.h>
#include <stdint.h>
#include <stdlib.h>
#include <dlfcn.h>
#import <objc/message.h>
#include <notify.h>
#include <os/lock.h>
#include <mach-o/dyld.h>
#include <mach-o/getsect.h>
#include <mach/mach.h>
#include <mach-o/loader.h>
#include <CommonCrypto/CommonDigest.h>
#if defined(__arm64e__) && __has_include(<ptrauth.h>)
#include <ptrauth.h>
#endif
#if __has_include(<substrate.h>)
#import <substrate.h>
#endif

typedef NS_ENUM(int, AACCat) { AACFill = 0, AACText = 0, AACIcon = 0, AACCount = 1 };

static NSString *const kMasterKey  = @"AccentColorAll_Enabled";
static NSString *const kHexKey     = @"AccentColorAll_Hex";
static NSString *const kDefaultHex = @"B8A8FF";
static NSString *const kCrashKey   = @"AccentColorAll_LastCrash";
static NSString *const kLastKillKey = @"AccentColorAll_BgKills";     // lần bị iOS đóng khi đang chạy nền
static NSString *const kRunStateKey = @"AccentColorAll_RunState";
static NSString *const kKbBarKey   = @"AccentColorAll_KbShortcuts";
static NSString *const kKbTopKey   = @"AccentColorAll_KbTopMode";
static NSString *const kKeepAliveKey = @"AccentColorAll_KeepAlive";
static NSString *const kKeepLockKey  = @"AccentColorAll_KeepOnLock";     // vẫn chạy khi tắt / khoá màn hình
static NSString *const kPanelFontKey = @"AccentColorAll_PanelFont";
static NSString *const kTrigTap2Key   = @"AccentColorAll_TrigTap2";      // nhấn 2 lần bằng 2 ngón
static NSString *const kTrigHold3Key  = @"AccentColorAll_TrigHold3";     // giữ bằng ba ngón
static NSString *const kTrigTap3Key   = @"AccentColorAll_TrigTap3";      // nhấn 2 lần bằng 3 ngón
static NSString *const kTrigSwDownKey = @"AccentColorAll_TrigSwipeDown"; // vuốt xuống bằng 3 ngón
static NSString *const kTrigSwUpKey   = @"AccentColorAll_TrigSwipeUp";
static NSString *const kTrigHold2Key  = @"AccentColorAll_TrigHold2";     // giữ bằng hai ngón
static NSString *const kTrigSw2DownKey  = @"AccentColorAll_TrigSwipe2Down";
static NSString *const kTrigSw2UpKey    = @"AccentColorAll_TrigSwipe2Up";
static NSString *const kTrigSw2LeftKey  = @"AccentColorAll_TrigSwipe2Left";
static NSString *const kTrigSw2RightKey = @"AccentColorAll_TrigSwipe2Right";
static NSString *const kTrigRot2Key     = @"AccentColorAll_TrigRotate2";   // xoay bằng hai ngón
static NSString *const kTrigSw3LeftKey  = @"AccentColorAll_TrigSwipe3Left";
static NSString *const kTrigSw3RightKey = @"AccentColorAll_TrigSwipe3Right";   // vuốt lên bằng 3 ngón      // 0 đậm (SF Rounded) · 1 thường (phông gốc iOS)
static NSString *const kClipKey      = @"AccentColorAll_Clipboard";
static NSString *const kCopyLogKey   = @"AccentColorAll_CopyLog";
static NSString *const kClipAutoKey  = @"AccentColorAll_ClipAutoPaste";
static NSString *const kClipImgKey   = @"AccentColorAll_ClipImages";
static NSString *const kBgDeclareKey = @"AccentColorAll_BgDeclare";
static NSString *const kHideSBKey    = @"AccentColorAll_HideStatusBar";
static NSString *const kHideHomeKey  = @"AccentColorAll_HideHomeBar";
static NSString *const kFontOnKey    = @"AccentColorAll_FontEnabled";
static NSString *const kFontFileKey  = @"AccentColorAll_FontFile";
static NSString *const kFontScaleKey = @"AccentColorAll_FontScale";
static NSString *const kFontPSKey    = @"AccentColorAll_FontPS";
static NSString *const kTouchOnKey      = @"AccentColorAll_TouchOn";
static NSString *const kTouchRecKey     = @"AccentColorAll_TouchRecOnly";
static NSString *const kTouchSizeKey    = @"AccentColorAll_TouchSize";
static NSString *const kTouchBorderWKey = @"AccentColorAll_TouchBorderWidth";
static NSString *const kTouchCornerKey  = @"AccentColorAll_TouchCorner";
static NSString *const kTouchDurKey     = @"AccentColorAll_TouchFade";
static NSString *const kTouchMorphKey   = @"AccentColorAll_TouchMorph";
static NSString *const kTouchCometKey   = @"AccentColorAll_TouchComet";
static NSString *const kTouchFillKey    = @"AccentColorAll_TouchFill";
static NSString *const kTouchBorderKey  = @"AccentColorAll_TouchBorder";
static NSString *const kTouchUseImgKey  = @"AccentColorAll_TouchUseImage";
static NSString *const kTouchUseEmojiKey = @"AccentColorAll_TouchUseEmoji";
static NSString *const kTouchEmojiKey   = @"AccentColorAll_TouchEmoji";
static NSString *const kTouchUseTextKey = @"AccentColorAll_TouchUseText";
static NSString *const kTouchTextKey    = @"AccentColorAll_TouchText";
static NSString *const kTouchAlphaKey   = @"AccentColorAll_TouchAlpha";
static NSString *const kTouchLiftKey    = @"AccentColorAll_TouchLift";
static NSString *const kTouchTrackKey   = @"AccentColorAll_TouchTracking";
static NSString *const kTouchTrackFillKey   = @"AccentColorAll_TouchTrackFill";
static NSString *const kTouchTrackBorderKey = @"AccentColorAll_TouchTrackBorder";
static NSString *const kTouchQuickKey   = @"AccentColorAll_TouchQuickPath";
static NSString *const kTouchQuickFillKey   = @"AccentColorAll_TouchQuickFill";
static NSString *const kTouchRotateKey  = @"AccentColorAll_TouchAutoRotate";
static NSString *const kFontFolderTipKey = @"AccentColorAll_FontFolderTip";
static NSString *const kFontFamKey   = @"AccentColorAll_FontFamily";       // tên họ khi dùng "tất cả kiểu"
static NSString *const kFontFacesKey = @"AccentColorAll_FontFamilyFaces";  // [{ps, file, rank}]

#define KEY(n) static const void *n = &n;
KEY(kFill) KEY(kOurGR) KEY(kGestureFlag) KEY(kTintVer) KEY(kIconShape) KEY(kMonoBlack)
KEY(kAccentSrc) KEY(kAccentStamp) KEY(kBlueState) KEY(kBlueOut) KEY(kBlueStamp) KEY(kBlueSrc)
KEY(kDualSrc) KEY(kDualState) KEY(kDualOut) KEY(kDualStamp)
KEY(kContentsSrc) KEY(kCtl) KEY(kImgView) KEY(kOwner) KEY(kNoShadow)
KEY(kStripSrc) KEY(kStripState) KEY(kStripOut)
KEY(kKbSrc) KEY(kKbImg) KEY(kKbBlue) KEY(kKbTried) KEY(kKbTries)
KEY(kInkTint) KEY(kInkImg) KEY(kArrowDone) KEY(kAttempts) KEY(kPendShape)
KEY(kTintWhite)
KEY(kOrigTint) KEY(kInkOrig) KEY(kInkBase) KEY(kInkMode)
KEY(kNoTouch) KEY(kKbBase) KEY(kKbStyle) KEY(kKbClipBtn) KEY(kKbLogBtn)

#define RATE_LIMIT(max) ({ static CFAbsoluteTime _ws; static int _wc; \
    CFAbsoluteTime _n = CFAbsoluteTimeGetCurrent(); \
    if (_n - _ws > 1.0) { _ws = _n; _wc = 0; } \
    ++_wc <= (max); })

@interface AACWeak : NSObject
@property (nonatomic, weak) id obj;
@end
@implementation AACWeak
@end

static BOOL        gMaster = YES;
static BOOL        gOn[AACCount];
static UIColor    *gColor[AACCount];
static CGColorRef  gCGLight[AACCount], gCGDark[AACCount], gCGSoftLight[AACCount], gCGSoftDark[AACCount];
static CGColorRef  gCGWhite;
static CGFloat     gRGBL[3], gRGBD[3];
static BOOL        gDark = NO;
static int         gFillCount = 0;
static int         gVersion = 0;
static NSMutableArray *gKeep;
static NSCache    *gKbCache;
static __thread BOOL gRaw;

#define AAC_MAXDEPTH 12
static __thread int gDepth;
static inline int  AACDepthEnter(void)      { gDepth++; return 0; }
static inline void AACDepthLeave(int *p)    { gDepth--; }
#define AAC_DEPTH_SCOPE int _aacScope __attribute__((cleanup(AACDepthLeave))) = AACDepthEnter()
static BOOL        gInTry;
static BOOL        gInTabFix;
static BOOL        gInContents;
static BOOL        gInKbFix;
static volatile int32_t gPending;
static BOOL        gSafe;
static BOOL        gKbBarOn;
static BOOL        gKbTopOn;
static BOOL        gClipOn, gCopyLogOn;
static BOOL        gClipAutoPaste, gClipSaveImg;
static BOOL        gBgDeclare, gHideSB, gHideHome;
static const BOOL  gClipOver = YES;
static const BOOL  gForceSug = YES;
static int         gOwnUI;
static __thread BOOL gTintBypass;

@interface CALayer (AACPrivate)
- (void)setContentsMultiplyColor:(CGColorRef)c;
@end

static inline BOOL OnMain(void) { return [NSThread isMainThread]; }
static inline const CGFloat *AccRGB(void) { return gDark ? gRGBD : gRGBL; }

// ---- Thanh trượt cỡ chữ: nhả tay = viên trắng nhỏ; chạm vào = viên kính tối to bung ra (lò xo).
// Có chấm nhỏ dưới thanh đánh dấu 100%, kéo gần mốc thì khựng lại kèm rung nhẹ.
static UIImage *AACPillImage(CGSize sz, CGFloat r, UIColor *c) {
    UIGraphicsImageRendererFormat *fmt = [UIGraphicsImageRendererFormat preferredFormat];
    fmt.opaque = NO;
    return [[[UIGraphicsImageRenderer alloc] initWithSize:sz format:fmt] imageWithActions:^(UIGraphicsImageRendererContext *rc) {
        [c setFill];
        [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, sz.width, sz.height) cornerRadius:r] fill];
    }];
}

@interface AACGradView : UIView
@end
@implementation AACGradView
+ (Class)layerClass { return CAGradientLayer.class; }
@end

#define AAC_THUMB_IDLE   CGSizeMake(38, 24)
#define AAC_THUMB_GLASS  CGSizeMake(60, 37)

@interface AACScaleSlider : UISlider
@property (nonatomic, strong) UIView *aacDot;
@property (nonatomic, strong) UIView *aacThumb;
@property (nonatomic, strong) AACGradView *aacShine;
@property (nonatomic, assign) BOOL aacInZone;
@property (nonatomic, assign) BOOL aacPressed;
@property (nonatomic, strong) UIImpactFeedbackGenerator *aacHaptic;
@property (nonatomic, assign) NSInteger aacStyle;
@property (nonatomic, weak) UIColor *aacAccent;
@end
@implementation AACScaleSlider
- (BOOL)aacNative {
    static BOOL n; static dispatch_once_t once;
    dispatch_once(&once, ^{ n = [NSProcessInfo.processInfo isOperatingSystemAtLeastVersion:(NSOperatingSystemVersion){26, 0, 0}]; });
    return n;
}
- (BOOL)aacIsDark { return self.traitCollection.userInterfaceStyle != UIUserInterfaceStyleLight; }

- (void)aacApplyPressed:(BOOL)p animated:(BOOL)anim {
    if (!self.aacThumb) return;
    BOOL dark = [self aacIsDark];
    CGSize sz = p ? AAC_THUMB_GLASS : AAC_THUMB_IDLE;
    CGFloat r = p ? 17 : 12;
    UIColor *fill = p ? (dark ? [UIColor colorWithRed:0.14 green:0.14 blue:0.16 alpha:0.55] : [UIColor colorWithWhite:1 alpha:0.5])
                      : UIColor.whiteColor;
    UIView *th = self.aacThumb;
    AACGradView *sh = self.aacShine;
    void (^apply)(void) = ^{
        th.bounds = CGRectMake(0, 0, sz.width, sz.height);
        th.layer.cornerRadius = r;
        th.backgroundColor = fill;
        sh.layer.cornerRadius = r;
        sh.alpha = p ? 1.0 : 0.0;
    };
    if (!anim) { apply(); return; }
    [UIView animateWithDuration:0.5 delay:0 usingSpringWithDamping:0.58 initialSpringVelocity:0.6
                        options:UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionAllowUserInteraction
                     animations:apply completion:nil];
}

- (void)aacPlaceThumb {
    if (!self.aacThumb) return;
    CGRect tr = [self trackRectForBounds:self.bounds];
    CGRect th = [self thumbRectForBounds:self.bounds trackRect:tr value:self.value];
    self.aacThumb.center = CGPointMake(CGRectGetMidX(th), CGRectGetMidY(tr));
}

- (void)aacRebuildLook {
    BOOL dark = [self aacIsDark];
    UIColor *acc = gColor[AACFill] ?: [UIColor colorWithRed:(CGFloat)(0xB8 / 255.0) green:(CGFloat)(0xA8 / 255.0) blue:1.0 alpha:1.0];
    UIColor *accR = [acc resolvedColorWithTraitCollection:self.traitCollection];
    if ([self aacNative]) {
        // iOS 26+: giữ nguyên viên kéo Liquid Glass có sẵn của UISlider (trắng khi nghỉ, kính khi chạm), chỉ đổi màu thanh.
        self.minimumTrackTintColor = accR;
        self.aacStyle = (NSInteger)self.traitCollection.userInterfaceStyle;
        self.aacAccent = gColor[AACFill];
        return;
    }
    UIColor *maxC = [UIColor colorWithWhite:dark ? 1 : 0 alpha:dark ? 0.17 : 0.12];
    const CGSize ts = CGSizeMake(7, 6);
    UIEdgeInsets caps = UIEdgeInsetsMake(0, 3, 0, 3);
    [self setMinimumTrackImage:[AACPillImage(ts, 3, accR) resizableImageWithCapInsets:caps] forState:UIControlStateNormal];
    [self setMaximumTrackImage:[AACPillImage(ts, 3, maxC) resizableImageWithCapInsets:caps] forState:UIControlStateNormal];
    // Viên kéo thật là aacThumb; viên mặc định của UISlider để trong suốt (chỉ giữ kích thước để căn vị trí).
    UIImage *clear = AACPillImage(AAC_THUMB_IDLE, 12, UIColor.clearColor);
    [self setThumbImage:clear forState:UIControlStateNormal];
    [self setThumbImage:clear forState:UIControlStateHighlighted];
    self.aacStyle = (NSInteger)self.traitCollection.userInterfaceStyle;
    self.aacAccent = gColor[AACFill];
    [self aacApplyPressed:self.aacPressed animated:NO];
}

- (void)layoutSubviews {
    if (!self.aacDot || self.aacStyle != (NSInteger)self.traitCollection.userInterfaceStyle || self.aacAccent != gColor[AACFill]) {
        [self aacRebuildLook];
    }
    [super layoutSubviews];
    if (!self.aacDot) {
        UIView *d = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 3, 3)];
        d.userInteractionEnabled = NO;
        d.layer.cornerRadius = 1.5;
        d.backgroundColor = [UIColor colorWithRed:(CGFloat)(0x6C / 255.0) green:(CGFloat)(0x6C / 255.0) blue:(CGFloat)(0x6C / 255.0) alpha:1.0];
        [self insertSubview:d atIndex:0];
        self.aacDot = d;

        if (![self aacNative]) {
        UIView *t = [[UIView alloc] initWithFrame:CGRectMake(0, 0, AAC_THUMB_IDLE.width, AAC_THUMB_IDLE.height)];
        t.userInteractionEnabled = NO;
        t.backgroundColor = UIColor.whiteColor;
        t.layer.cornerRadius = 12;
        t.layer.shadowColor = UIColor.blackColor.CGColor;
        t.layer.shadowOpacity = 0.22;
        t.layer.shadowRadius = 4;
        t.layer.shadowOffset = CGSizeMake(0, 2);
        AACGradView *sh = [[AACGradView alloc] initWithFrame:t.bounds];
        sh.userInteractionEnabled = NO;
        sh.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        sh.alpha = 0;
        CAGradientLayer *gl = (CAGradientLayer *)sh.layer;
        gl.colors = @[ (id)[UIColor colorWithWhite:1 alpha:0.28].CGColor, (id)[UIColor colorWithWhite:1 alpha:0.04].CGColor ];
        gl.startPoint = CGPointMake(0.5, 0);
        gl.endPoint = CGPointMake(0.5, 1);
        gl.cornerRadius = 12;
        gl.borderWidth = 1.0;
        gl.borderColor = [UIColor colorWithWhite:1 alpha:0.30].CGColor;
        [t addSubview:sh];
        [self addSubview:t];
        self.aacThumb = t;
        self.aacShine = sh;
        [self aacApplyPressed:self.aacPressed animated:NO];
        }
    }
    CGRect tr = [self trackRectForBounds:self.bounds];
    CGRect th = [self thumbRectForBounds:self.bounds trackRect:tr value:1.0f];
    self.aacDot.center = CGPointMake(CGRectGetMidX(th), CGRectGetMidY(tr) + 7.5);
    [self aacPlaceThumb];
}

- (void)setValue:(float)v { [super setValue:v]; [self aacPlaceThumb]; }
- (void)setValue:(float)v animated:(BOOL)a { [super setValue:v animated:a]; [self aacPlaceThumb]; }

- (BOOL)beginTrackingWithTouch:(UITouch *)t withEvent:(UIEvent *)e {
    BOOL r = [super beginTrackingWithTouch:t withEvent:e];
    if (r) { self.aacPressed = YES; [self aacApplyPressed:YES animated:YES]; }
    return r;
}
- (BOOL)continueTrackingWithTouch:(UITouch *)t withEvent:(UIEvent *)e {
    BOOL r = [super continueTrackingWithTouch:t withEvent:e];
    [self aacPlaceThumb];
    return r;
}
- (void)endTrackingWithTouch:(UITouch *)t withEvent:(UIEvent *)e {
    [super endTrackingWithTouch:t withEvent:e];
    self.aacPressed = NO;
    [self aacApplyPressed:NO animated:YES];
    [self aacPlaceThumb];
}
- (void)cancelTrackingWithEvent:(UIEvent *)e {
    [super cancelTrackingWithEvent:e];
    self.aacPressed = NO;
    [self aacApplyPressed:NO animated:YES];
    [self aacPlaceThumb];
}
@end

// ---- Cache cờ theo Class: tránh NSStringFromClass + containsString lặp lại trong các đường nóng (layout/scroll).
enum { AACCN_KB = 1, AACCN_BAD = 2, AACCN_GLASS = 4, AACCN_SHADOW = 8, AACCN_BACKDROP = 16, AACCN_CONTROL = 32 };
#define AAC_CN_SLOTS 2048
typedef struct { __unsafe_unretained Class cls; uint8_t flags; } AACCNSlot;
static AACCNSlot gCNTable[AAC_CN_SLOTS];
static int gCNUsed;
static os_unfair_lock gCNLock = OS_UNFAIR_LOCK_INIT;

static uint8_t AACClassFlagsSlow(Class c) {
    NSString *cn = NSStringFromClass(c);
    if (!cn.length) return 0;
    uint8_t f = 0;
    if ([cn hasPrefix:@"UIKB"] || [cn containsString:@"Keyboard"] || [cn containsString:@"UIInputWindow"]) f |= AACCN_KB;
    if ([cn containsString:@"Candidate"] || [cn containsString:@"Prediction"] || [cn containsString:@"Suggestion"] ||
        [cn containsString:@"Autocorrect"] || [cn containsString:@"QuickType"]) f |= AACCN_BAD;
    if ([cn containsString:@"Glass"] || [cn containsString:@"Backdrop"] || [cn containsString:@"Material"] ||
        [cn containsString:@"VisualEffect"] || [cn containsString:@"UISwitch"]) f |= AACCN_GLASS;
    if ([cn containsString:@"Shadow"]) f |= AACCN_SHADOW;
    if ([cn containsString:@"Backdrop"] || [cn containsString:@"UISwitch"]) f |= AACCN_BACKDROP;
    if ([cn containsString:@"UISwitch"] || [cn containsString:@"Slider"]) f |= AACCN_CONTROL;
    return f;
}

static uint8_t AACClassFlags(Class c) {
    if (!c) return 0;
    uintptr_t h = (uintptr_t)(__bridge void *)c;
    uint32_t idx = (uint32_t)((h >> 4) * 2654435761u) & (AAC_CN_SLOTS - 1);
    os_unfair_lock_lock(&gCNLock);
    for (int i = 0; i < 16; i++) {
        AACCNSlot *sl = &gCNTable[(idx + (uint32_t)i) & (AAC_CN_SLOTS - 1)];
        if (sl->cls == c) { uint8_t f = sl->flags; os_unfair_lock_unlock(&gCNLock); return f; }
        if (!sl->cls) break;
    }
    os_unfair_lock_unlock(&gCNLock);
    uint8_t f = AACClassFlagsSlow(c);
    os_unfair_lock_lock(&gCNLock);
    if (gCNUsed < 1500) {
        for (int i = 0; i < 16; i++) {
            AACCNSlot *sl = &gCNTable[(idx + (uint32_t)i) & (AAC_CN_SLOTS - 1)];
            if (sl->cls == c) break;
            if (!sl->cls) { sl->cls = c; sl->flags = f; gCNUsed++; break; }
        }
    }
    os_unfair_lock_unlock(&gCNLock);
    return f;
}
#define AAC_CLS_KB(c)      ((AACClassFlags(c) & AACCN_KB) != 0)
#define AAC_CLS_BAD(c)     ((AACClassFlags(c) & AACCN_BAD) != 0)
#define AAC_CLS_GLASS(c)   ((AACClassFlags(c) & AACCN_GLASS) != 0)
#define AAC_CLS_SHADOW(c)  ((AACClassFlags(c) & AACCN_SHADOW) != 0)
#define AAC_CLS_BACKDROP(c)((AACClassFlags(c) & AACCN_BACKDROP) != 0)
#define AAC_CLS_CONTROL(c) ((AACClassFlags(c) & AACCN_CONTROL) != 0)

static char gSigPath[1024];
static char gSigHead[512];
static char gCrumb[160];
static void Crumb(const char *s) { if (s) strlcpy(gCrumb, s, sizeof gCrumb); }

static void AACSignalHandler(int sig) {
    if (gSigPath[0]) {
        int fd = open(gSigPath, O_WRONLY | O_CREAT | O_TRUNC, 0644);
        if (fd >= 0) {
            char head[320];
            if (gSigHead[0]) write(fd, gSigHead, strlen(gSigHead));
            int n = snprintf(head, sizeof head, "signal %d\nbuoc cuoi: %s\n", sig, gCrumb);
            if (n > 0) write(fd, head, (size_t)n);
            void *bt[64];
            int c = backtrace(bt, 64);
            backtrace_symbols_fd(bt, c, fd);
            // Danh sách thư viện đã nạp (ứng dụng + mọi tweak/dylib) để biết lỗi nằm ở đâu.
            const char *hdr = "Binary images:\n";
            write(fd, hdr, strlen(hdr));
            uint32_t ic = _dyld_image_count();
            for (uint32_t i = 0; i < ic && i < 600; i++) {
                const char *nm = _dyld_get_image_name(i);
                const struct mach_header *mh = _dyld_get_image_header(i);
                if (!nm) continue;
                char line[600];
                int ln = snprintf(line, sizeof line, "%p %s\n", (const void *)mh, nm);
                if (ln > 0) write(fd, line, (size_t)MIN(ln, (int)sizeof line - 1));
            }
            close(fd);
        }
    }
    signal(sig, SIG_DFL);
    raise(sig);
}

static void InstallSignals(void) {
    NSString *dir = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject ?: NSTemporaryDirectory();
    const char *path = [dir stringByAppendingPathComponent:@"aac_signal.txt"].fileSystemRepresentation;
    if (path) strlcpy(gSigPath, path, sizeof gSigPath);
    @try {
        NSBundle *b = NSBundle.mainBundle;
        NSString *h = [NSString stringWithFormat:@"%@ %@ (%@) · iOS %@\n", [b objectForInfoDictionaryKey:@"CFBundleName"] ?: @"?",
                       [b objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"?", b.bundleIdentifier ?: @"?",
                       NSProcessInfo.processInfo.operatingSystemVersionString];
        strlcpy(gSigHead, h.UTF8String ?: "", sizeof gSigHead);
    } @catch (__unused id x) {}
    static stack_t ss;
    ss.ss_size = 64 * 1024;
    ss.ss_sp = malloc(ss.ss_size);
    ss.ss_flags = 0;
    if (ss.ss_sp) sigaltstack(&ss, NULL);
    struct sigaction sa;
    memset(&sa, 0, sizeof sa);
    sa.sa_handler = AACSignalHandler;
    sigemptyset(&sa.sa_mask);
    sa.sa_flags = SA_ONSTACK;
    int sigs[] = { SIGSEGV, SIGBUS, SIGABRT, SIGILL, SIGTRAP, SIGFPE };
    for (size_t i = 0; i < sizeof sigs / sizeof sigs[0]; i++) sigaction(sigs[i], &sa, NULL);
}

static void ReinstallSignals(void) {
    struct sigaction sa;
    memset(&sa, 0, sizeof sa);
    sa.sa_handler = AACSignalHandler;
    sigemptyset(&sa.sa_mask);
    sa.sa_flags = SA_ONSTACK;
    int sigs[] = { SIGSEGV, SIGBUS, SIGABRT, SIGILL, SIGTRAP, SIGFPE };
    for (size_t i = 0; i < sizeof sigs / sizeof sigs[0]; i++) {
        struct sigaction cur;
        if (sigaction(sigs[i], NULL, &cur) == 0 && cur.sa_handler != AACSignalHandler) sigaction(sigs[i], &sa, NULL);
    }
}

static void TabBarFix(UITabBar *bar);

static NSString *gFontName;

// Tỉ lệ cỡ chữ (1.0 = mặc định). Chỉ đọc một lần lúc nạp để toàn bộ giao diện nhất quán; đổi bằng thanh kéo trong Cài đặt, áp dụng sau khi mở lại.
static CGFloat gFontScale = 1.0;
static __thread BOOL gFontInner;
static inline CGFloat AACScaled(CGFloat sz) { return (gFontScale != 1.0 && sz > 0) ? (CGFloat)(round(sz * gFontScale * 2.0) / 2.0) : sz; }
static inline void AACFontInnerLeave(BOOL *prev) { gFontInner = *prev; }
#define AAC_FONT_INNER_SCOPE BOOL _aacFI __attribute__((cleanup(AACFontInnerLeave))) = gFontInner; gFontInner = YES

static void AACFontScaleInit(void) {
    float v = [NSUserDefaults.standardUserDefaults floatForKey:kFontScaleKey];
    if (v < 0.5f || v > 2.0f) v = 1.0f;
    v = roundf(v * 100.0f) / 100.0f;
    gFontScale = (fabsf(v - 1.0f) <= 0.04f) ? 1.0 : (CGFloat)v;
}

typedef CFArrayRef (*AACCTDescFn)(CFURLRef);
typedef bool (*AACCTRegFn)(CFURLRef, uint32_t, CFErrorRef *);

static NSString *AACFontsDir(void) {
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES);
    NSString *base = paths.firstObject;
    if (!base.length) base = NSTemporaryDirectory();
    NSString *dir = [[base stringByAppendingPathComponent:@"AccentColorAll"] stringByAppendingPathComponent:@"Fonts"];
    [NSFileManager.defaultManager createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
    return dir;
}

static NSArray<NSString *> *AACFontFiles(void) {
    NSArray *all = [NSFileManager.defaultManager contentsOfDirectoryAtPath:AACFontsDir() error:nil];
    NSMutableArray<NSString *> *r = [NSMutableArray array];
    for (NSString *f in all) {
        NSString *e = f.pathExtension.lowercaseString;
        if ([e isEqualToString:@"ttf"] || [e isEqualToString:@"otf"] || [e isEqualToString:@"ttc"] || [e isEqualToString:@"otc"] || [e isEqualToString:@"dfont"]) [r addObject:f];
    }
    return [r sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
}

static NSString *AACFontPSName(NSString *path) {
    AACCTDescFn fn = (AACCTDescFn)dlsym(RTLD_DEFAULT, "CTFontManagerCreateFontDescriptorsFromURL");
    if (!fn || !path.length) return nil;
    CFArrayRef arr = fn((__bridge CFURLRef)[NSURL fileURLWithPath:path]);
    if (!arr) return nil;
    NSString *name = nil;
    if (CFArrayGetCount(arr) > 0) {
        UIFontDescriptor *ud = (__bridge UIFontDescriptor *)CFArrayGetValueAtIndex(arr, 0);
        name = [ud postscriptName];
        if (!name.length) {
            id v = [ud objectForKey:UIFontDescriptorNameAttribute];
            if ([v isKindOfClass:NSString.class]) name = v;
        }
    }
    CFRelease(arr);
    return name;
}

static BOOL AACFontRegister(NSString *path) {
    AACCTRegFn fn = (AACCTRegFn)dlsym(RTLD_DEFAULT, "CTFontManagerRegisterFontsForURL");
    if (!fn || !path.length) return NO;
    CFErrorRef err = NULL;
    BOOL ok = fn((__bridge CFURLRef)[NSURL fileURLWithPath:path], 1, &err);
    if (err) CFRelease(err);
    return ok;
}

static BOOL AACIconFontName(NSString *n) {
    if (!n.length) return NO;
    static NSCache *cache;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ cache = [NSCache new]; cache.countLimit = 256; });
    NSNumber *hit = [cache objectForKey:n];
    if (hit) return hit.boolValue;
    BOOL r = NO;
    NSString *l = n.lowercaseString;
    for (NSString *k in @[@"icon", @"symbol", @"glyph", @"emoji", @"dingbat", @"fontawesome", @"awesome", @"materialicons", @"ionicons", @"feather"]) {
        if ([l containsString:k]) { r = YES; break; }
    }
    [cache setObject:@(r) forKey:n];
    return r;
}

// ---- Chế độ "tất cả kiểu": mỗi kiểu chữ gốc (Thin…Black, nghiêng) được thay bằng kiểu gần nhất trong họ đã chọn.
// rank = độ đậm CSS (100…900) × 2 + nghiêng (0/1).
static NSArray<NSString *> *gFamPSList;
static int *gFamRanks;
static NSUInteger gFamCount;
static NSSet<NSString *> *gFamPS;

static int AACRankFromName(NSString *name) {
    if (!name.length) return 800;
    static NSCache *cache;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ cache = [NSCache new]; cache.countLimit = 512; });
    NSNumber *hit = [cache objectForKey:name];
    if (hit) return hit.intValue;
    const char *l = name.lowercaseString.UTF8String ?: "";
    static const struct { const char *k; int w; } t[] = {
        {"hairline", 100}, {"ultralight", 100}, {"ultra light", 100}, {"extralight", 200}, {"extra light", 200}, {"thin", 200},
        {"semilight", 300}, {"light", 300}, {"semibold", 600}, {"semi bold", 600}, {"demibold", 600}, {"demi", 600},
        {"medium", 500}, {"extrabold", 800}, {"extra bold", 800}, {"ultrabold", 800}, {"ultra bold", 800}, {"heavy", 800},
        {"black", 900}, {"bold", 700}
    };
    int w = 400;
    for (size_t i = 0; i < sizeof t / sizeof t[0]; i++) {
        if (strstr(l, t[i].k)) { w = t[i].w; break; }
    }
    BOOL it = strstr(l, "italic") || strstr(l, "oblique");
    int r = w * 2 + (it ? 1 : 0);
    [cache setObject:@(r) forKey:name];
    return r;
}

static int AACCssFromWeight(CGFloat w) {
    static const CGFloat uw[] = { -0.8, -0.6, -0.4, 0.0, 0.23, 0.3, 0.4, 0.56, 0.62 };
    int best = 400; CGFloat bd = 9;
    for (int i = 0; i < 9; i++) { CGFloat d = fabs(w - uw[i]); if (d < bd) { bd = d; best = (i + 1) * 100; } }
    return best;
}

static NSString *AACFontPSFor(int rank) {
    if (!gFamCount) return gFontName;
    BOOL it = rank & 1;
    int w = rank / 2;
    NSUInteger bi = 0; int bd = INT_MAX;
    for (NSUInteger i = 0; i < gFamCount; i++) {
        int fr = gFamRanks[i];
        int d = abs(fr / 2 - w) + (((fr & 1) != (int)it) ? 1000 : 0);
        if (d < bd) { bd = d; bi = i; }
    }
    return gFamPSList[bi];
}

static BOOL AACOwnFontName(NSString *n) {
    if (!n.length) return NO;
    if (gFontName && [n isEqualToString:gFontName]) return YES;
    return gFamPS && [gFamPS containsObject:n];
}

static UIFont *AACFontMakeR(CGFloat size, int rank) {
    if (!gFontName || size <= 0) return nil;
    NSString *ps = AACFontPSFor(rank);
    UIFont *f = ps ? [UIFont fontWithName:ps size:size] : nil;
    return f ?: [UIFont fontWithName:gFontName size:size];
}

static UIFont *AACFontMake(CGFloat size) { return AACFontMakeR(size, 800); }

static UIFont *AACFontMakeW(CGFloat size, CGFloat weight) { return AACFontMakeR(size, AACCssFromWeight(weight) * 2); }

static int AACRankOfFont(UIFont *f) {
    int r = AACRankFromName(f.fontName);
    UIFontDescriptorSymbolicTraits tr = f.fontDescriptor.symbolicTraits;
    if (tr & UIFontDescriptorTraitItalic) r |= 1;
    if ((tr & UIFontDescriptorTraitBold) && r / 2 < 600) r = 700 * 2 + (r & 1);
    return r;
}

// Nạp họ đã lưu (lúc mở ứng dụng): đăng ký mọi tệp và dựng bảng chọn kiểu.
static void AACFontFamilyLoad(void) {
    NSArray *faces = [NSUserDefaults.standardUserDefaults arrayForKey:kFontFacesKey];
    if (![faces isKindOfClass:NSArray.class] || !faces.count) return;
    NSMutableArray<NSString *> *ps = [NSMutableArray array];
    NSMutableArray<NSNumber *> *rk = [NSMutableArray array];
    NSMutableSet *files = [NSMutableSet set];
    NSString *dir = AACFontsDir();
    for (NSDictionary *e in faces) {
        if (![e isKindOfClass:NSDictionary.class]) continue;
        NSString *p = e[@"ps"], *file = e[@"file"];
        if (![p isKindOfClass:NSString.class] || !p.length) continue;
        if ([file isKindOfClass:NSString.class] && file.length && ![files containsObject:file]) {
            [files addObject:file];
            NSString *path = [dir stringByAppendingPathComponent:file.lastPathComponent];
            if ([NSFileManager.defaultManager fileExistsAtPath:path]) AACFontRegister(path);
        }
        if (![UIFont fontWithName:p size:12]) continue;
        [ps addObject:p];
        [rk addObject:@([e[@"rank"] intValue])];
    }
    if (!ps.count) return;
    int *arr = (int *)calloc(ps.count, sizeof(int));
    if (!arr) return;
    for (NSUInteger i = 0; i < rk.count; i++) arr[i] = rk[i].intValue;
    gFamPSList = [ps copy];
    gFamPS = [NSSet setWithArray:ps];
    gFamRanks = arr;
    gFamCount = ps.count;
    gFontName = AACFontPSFor(800);
}

static void AACFontSetup(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    if (![d boolForKey:kFontOnKey]) return;
    if ([d stringForKey:kFontFamKey].length) { AACFontFamilyLoad(); if (gFontName) return; }
    NSString *file = [d stringForKey:kFontFileKey].lastPathComponent;
    NSString *ps = [d stringForKey:kFontPSKey];
    if (file.length) {
        NSString *path = [AACFontsDir() stringByAppendingPathComponent:file];
        if ([NSFileManager.defaultManager fileExistsAtPath:path]) {
            if (!ps.length) ps = AACFontPSName(path);
            AACFontRegister(path);
        }
    }
    if (!ps.length) return;
    if ([UIFont fontWithName:ps size:12]) gFontName = ps;
}

static NSString *const kLangKey       = @"AccentColorAll_Language";
static NSString *const kLangCustomKey = @"AccentColorAll_CustomLanguages";
static NSString *const kLangTablePfx  = @"AccentColorAll_LangTable-";

static NSString *gLangCode;
static NSDictionary *gLangTable;

static NSDictionary *AACLangEnglish(void) {
    static NSDictionary *t;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        t = @{
        @"Phông chữ": @"Fonts",
        @"Cỡ chữ": @"Font size",
        @"Đặt lại": @"Reset",
        @"Cỡ chữ: kéo thanh để chỉnh, áp dụng sau khi mở lại ứng dụng.": @"Font size: drag the slider to change it; applies after fully closing and reopening the app.",
        @"Hành vi": @"Behavior",
        @"Bàn phím": @"Keyboard",
        @"Màu nhấn": @"Accent color",
        @"Phông riêng cho từng ứng dụng, áp dụng sau khi mở lại.": @"Fonts are saved per app and apply after relaunch.",
        @"Đổi màu nhấn của ứng dụng theo màu bạn chọn.": @"Changes the app's accent color to the one you pick.",
        @"Chế độ tối": @"Dark mode",
        @"Thư mục: vào thư mục chứa font rồi bấm Mở. Hoặc dùng Thêm từ Tệp… → Chọn → Chọn tất cả → Mở.\nVuốt trái để xoá phông chữ đã thêm. Áp dụng sau khi mở lại ứng dụng.": @"Folder: go into the font folder and tap Open. Or use Add from Files… → Select → Select All → Open.\nSwipe left to delete an added font. Applies after reopening the app.",
        @"Quản lý phông chữ": @"Manage fonts",
        @"Mặc định": @"Default",
        @"Từ tệp": @"From files",
        @"Thêm": @"Add",
        @"Đang dùng": @"In use",
        @"Chạm để dùng phông mặc định": @"Tap to use the default font",
        @"Đã thêm từ Tệp · %lu kiểu": @"Added from Files · %lu styles",
        @"Đang dùng · %lu kiểu": @"In use · %lu styles",
        @"Chọn từ phông chữ đã cài…": @"Choose from installed fonts…",
        @"Thêm từ Tệp…": @"Add from Files…",
        @"Thêm từ Thư mục…": @"Add from Folder…",
        @"Vuốt trái để xoá phông chữ đã thêm. Áp dụng sau khi đóng hẳn và mở lại ứng dụng.": @"Swipe left to delete an added font. Applies after fully closing and reopening the app.",
        @"Chạm một kiểu để dùng riêng kiểu đó. Chạm vùng trống để dùng tất cả kiểu. Áp dụng sau khi đóng hẳn và mở lại ứng dụng.": @"Tap a style to use only that style. Tap the empty area to use all styles. Applies after fully closing and reopening the app.",
        @"Tất cả kiểu": @"All styles",
        @"Đã chọn tất cả kiểu": @"All styles selected",
        @"Mỗi kiểu chữ sẽ dùng kiểu tương ứng trong họ này. Đóng hẳn và mở lại ứng dụng để áp dụng.": @"Each text style will use the matching style of this family. Fully close and reopen the app to apply.",
        @"Đang nhập phông chữ…": @"Importing fonts…",
        @"Mới": @"New",
        @"Ba ngón tay": @"Three Fingers",
        @"Cảm ơn các nhà phát triển đã chia sẻ mã nguồn mở. Accent viết lại các tính năng này theo ý tưởng và mã nguồn của họ. Chạm để mở trang dự án.": @"Thanks to the developers who shared their open-source work. Accent rewrites these features based on their ideas and code. Tap to open the project page.",
        @"Ghi công": @"Credits",
        @"Giữ bằng hai ngón tay": @"Hold with two fingers",
        @"Google Sans Flex và Plus Jakarta Sans (Google Fonts, giấy phép OFL) được tải về một lần khi chọn; cần mạng. Trong lúc tải, Accent dùng kiểu Đậm.": @"Google Sans Flex and Plus Jakarta Sans (Google Fonts, OFL license) are downloaded once when chosen; a network connection is needed. While downloading, Accent uses the Bold style.",
        @"Google Sans Flex — tải về lần đầu": @"Google Sans Flex — downloads the first time",
        @"Hai ngón tay": @"Two Fingers",
        @"Nhà phát triển tinh chỉnh": @"Tweak Developers",
        @"Plus Jakarta Sans — tải về lần đầu": @"Plus Jakarta Sans — downloads the first time",
        @"Thư viện & tài nguyên": @"Libraries & Resources",
        @"Vuốt bằng 2 ngón có thể trùng với cuộn hoặc phóng to trong một số ứng dụng; chỉ bật nếu cần.": @"Two-finger swipes may overlap with scrolling or zooming in some apps; turn them on only if needed.",
        @"Vuốt lên bằng 2 ngón": @"Swipe up with 2 fingers",
        @"Vuốt sang phải bằng 2 ngón": @"Swipe right with 2 fingers",
        @"Vuốt sang phải bằng 3 ngón": @"Swipe right with 3 fingers",
        @"Vuốt sang trái bằng 2 ngón": @"Swipe left with 2 fingers",
        @"Vuốt sang trái bằng 3 ngón": @"Swipe left with 3 fingers",
        @"Vuốt xuống bằng 2 ngón": @"Swipe down with 2 fingers",
        @"Xoay bằng 2 ngón": @"Rotate with 2 fingers",
        @"bởi %@ · %@": @"by %@ · %@",
        @"Bạn có chắc muốn đặt lại tất cả cài đặt hiển thị chạm về mặc định?": @"Are you sure you want to reset all touch display settings to their defaults?",
        @"Dùng màu gợi ý": @"Use Suggested Colors",
        @"Dùng màu trong suốt": @"Use Clear Colors",
        @"Dấu chấm trên thước là giá trị mặc định: kéo qua sẽ rung nhẹ, đến gần sẽ tự hút vào. Chạm hai lần vào thước để về mặc định.": @"The dot on the ruler marks the default value: dragging past it gives a light tap, and it snaps in when you get close. Double-tap the ruler to return to the default.",
        @"Hiệu ứng theo vệt": @"Tracking Effect",
        @"Màu sắc": @"Colors",
        @"Màu tô": @"Fill Color",
        @"Một số hiệu ứng viết lại theo Touch-Viz của OwnGoal Studio (giấy phép MIT), dựa trên LNTouchVisualizer của @LeoNatan (giấy phép MIT).": @"Some effects are rewritten after Touch-Viz by OwnGoal Studio (MIT License), based on LNTouchVisualizer by @LeoNatan (MIT License).",
        @"Thay đổi hình ảnh": @"Change Image",
        @"Theo vệt": @"Tracking",
        @"Tinh chỉnh": @"Adjustments",
        @"Tuỳ chọn hình ảnh": @"Image Options",
        @"Tỉ lệ khi nhấc tay": @"Lift Scale",
        @"Tự xoay hình ảnh theo hướng ngón tay di chuyển": @"Rotates the image to match the direction your finger moves",
        @"Tự động xoay": @"Auto Rotate",
        @"Vẽ vệt liền hình sao chổi, thon dần sau ngón tay": @"Draws a solid comet-shaped trail that tapers behind your finger",
        @"Xoá hình ảnh": @"Remove Image",
        @"Điểm chạm co giãn theo ngón tay, nảy trở lại và phập phồng khi giữ": @"The touch point stretches with your finger, bounces back and pulses while held",
        @"Đường vuốt nhanh": @"Quick Path",
        @"Để lại các bản sao thu nhỏ dần dọc đường ngón tay đi qua": @"Leaves shrinking copies along the path your finger takes",
        @"Độ mờ": @"Opacity",
        @"Giao diện Accent": @"Accent appearance",
        @"Kiểu icon": @"Icon style",
        @"Icon iOS": @"iOS icons",
        @"Icon màu": @"Colour icons",
        @"Icon màu — không nền, mỗi mục một màu": @"Colour icons — no background, a colour for each item",
        @"Icon iOS — ô vuông màu như Cài đặt": @"iOS icons — coloured squares like Settings",
        @"Lưới màu tự chọn, chuyển động phía sau nội dung ứng dụng.": @"Your own colour mesh, moving behind the app content.",
        @"Nền hạt": @"Grain",
        @"Kích thước hạt": @"Grain size",
        @"Độ đậm hạt": @"Grain intensity",
        @"Trung tính": @"Neutral",
        @"Rực rỡ": @"Vivid",
        @"Lưới màu chuyển động phía sau nội dung; nền trắng/đen của ứng dụng được làm trong suốt. Màn có nền riêng (ảnh, video) giữ nguyên. Tắt hẳn nên mở lại ứng dụng.": @"A moving colour mesh sits behind the content; the app's white/black backgrounds become transparent. Screens with their own backgrounds (photos, video) stay as they are. Reopen the app after turning it off for a full reset.",
        @"Than chì": @"Graphite",
        @"Tro": @"Ash",
        @"Hồng tro": @"Rose ash",
        @"Be": @"Beige",
        @"Sương": @"Mist",
        @"Đá": @"Stone",
        @"Ngọc trai": @"Pearl",
        @"Khói": @"Smoke",
        @"Sữa": @"Milk",
        @"Hoàng hôn rực": @"Blazing sunset",
        @"Đại dương": @"Ocean deep",
        @"Neon": @"Neon",
        @"Lửa": @"Fire",
        @"Rừng": @"Forest",
        @"Kẹo ngọt": @"Candy",
        @"Ngân hà": @"Galaxy",
        @"Chanh bạc hà": @"Lime mint",
        @"Đào chín": @"Ripe peach",
        @"Tím mộng": @"Dream violet",
        @"Màu nền": @"Background",
        @"Theo cá nhân": @"Custom",
        @"Bảng màu có sẵn": @"Preset palettes",
        @"Lưới màu chuyển động phía sau nội dung; nền trắng/đen lớn của ứng dụng được làm trong suốt. Màn có nền riêng (ảnh, video) giữ nguyên. Tắt hẳn nên mở lại ứng dụng.": @"A moving colour mesh sits behind the content; the app's large white/black backgrounds become transparent. Screens with their own backgrounds (photos, video) stay as they are. Reopen the app after turning it off for a full reset.",
        @"Chạm một chấm màu để đổi màu, + / − để thêm bớt (2–8 màu).": @"Tap a dot to change its colour, + / − to add or remove (2–8 colours).",
        @"Màu nền ứng dụng": @"App background",
        @"Thay nền trắng/đen bằng lưới màu.": @"Replace white/black backgrounds with a colour mesh.",
        @"Xuyên qua ô danh sách": @"See-through list cells",
        @"Ô danh sách thành kính mờ để thấy màu nền.": @"List cells turn frosted so the background shows through.",
        @"Tĩnh": @"Static",
        @"Động": @"Animated",
        @"Tốc độ": @"Speed",
        @"Độ đậm": @"Intensity",
        @"Bình minh": @"Sunrise",
        @"Hoàng hôn": @"Sunset",
        @"Hoa anh đào": @"Cherry blossom",
        @"Oải hương": @"Lavender",
        @"Kẹo bông": @"Cotton candy",
        @"Biển": @"Ocean",
        @"Bầu trời": @"Sky",
        @"Cực quang": @"Aurora",
        @"Kem dâu": @"Strawberry cream",
        @"Trà sữa": @"Milk tea",
        @"Matcha": @"Matcha",
        @"Việt quất": @"Blueberry",
        @"Chanh leo": @"Passion fruit",
        @"Mây": @"Cloud",
        @"Hoa nhài": @"Jasmine",
        @"Mộng mơ": @"Dreamy",
        @"Cầu vồng": @"Rainbow",
        @"%d skin": @"%d skins",
        @"Bé số %d/%d · đã mở %lu": @"Pet #%d/%d · %lu hatched",
        @"Bướm cam": @"Orange butterfly",
        @"Bướm xanh": @"Blue butterfly",
        @"Bạn đồng hành": @"Companion",
        @"Bọ rùa": @"Ladybug",
        @"Chanh": @"Lime",
        @"Chim sẻ": @"Sparrow",
        @"Chim xanh": @"Bluebird",
        @"Chàm": @"Indigo",
        @"Chưa mở": @"Not hatched yet",
        @"Chạm bé đã mở để xem, đổi skin, vật phẩm, bạn đồng hành hoặc đặt ở chân trang. Mỗi ngày có 10 quả trứng mới trong mục Trò chơi.": @"Tap a hatched pet to view it, change its skin, item or companion, or put it in the footer. 10 new eggs arrive every day in Game.",
        @"Chạm vào bé để chơi: chạm 1–4 lần, chạm dồn dập, giữ để nhấc lên, lắc qua lại.": @"Play with your pet: tap 1–4 times, tap rapidly, hold to lift it, shake it side to side.",
        @"Cát": @"Sand",
        @"Hồng tím": @"Orchid",
        @"Kem": @"Cream",
        @"Khôi phục mặc định": @"Restore defaults",
        @"Không có": @"None",
        @"Lá": @"Leaf",
        @"Mận": @"Plum",
        @"Ngọc": @"Teal",
        @"Ong nhỏ": @"Little bee",
        @"Quàng khăn": @"Scarf",
        @"Rêu": @"Moss",
        @"Skin": @"Skin",
        @"Than": @"Charcoal",
        @"Trắng sữa": @"Milk white",
        @"Vàng": @"Yellow",
        @"Vật phẩm": @"Items",
        @"Xanh trời": @"Sky blue",
        @"Xám tro": @"Ash gray",
        @"bờm cầu vồng": @"rainbow mane",
        @"lang": @"pinto",
        @"vớ trắng": @"white socks",
        @"Đang ở chân trang": @"In the footer",
        @"Đeo chuông": @"Bell collar",
        @"Đeo kính tròn": @"Round glasses",
        @"Đeo tai nghe": @"Headphones",
        @"Đào": @"Peach",
        @"Đã mở %lu/%d bé": @"%lu/%d pets hatched",
        @"Đặt ở chân trang": @"Put in footer",
        @"Đỏ": @"Red",
        @"Đội mũ cao bồi": @"Cowboy hat",
        @"Đội mũ len": @"Beanie",
        @"Đội vòng hoa": @"Flower crown",
        @"đốm": @"spotted",
        @"Bộ sưu tập": @"Collection",
        @"Đã mở %lu bé": @"%lu pets hatched",
        @"Chạm một bé để đặt ở chân trang. Mỗi ngày có 10 quả trứng mới trong mục Trò chơi.": @"Tap a pet to put it in the footer. 10 new eggs arrive every day in Game.",
        @"Mỗi ngày một bé": @"A pet a day",
        @"Sang ngày mới, chân trang tự đổi sang một bé ngẫu nhiên trong bộ sưu tập.": @"Each new day the footer switches to a random pet from your collection.",
        @"Hết trứng hôm nay": @"No eggs left today",
        @"Mỗi quả là một bé ngựa, có bé mới và bé đã gặp. Ngày mai sẽ có lứa trứng khác.": @"Each egg holds a pony, some new and some you've met. Tomorrow brings a new batch.",
        @"Ngày mai sẽ có 10 quả trứng mới. Xem các bé đã mở trong Bộ sưu tập.": @"10 new eggs arrive tomorrow. See your hatched pets in Collection.",
        @"Bé mới!": @"New pet!",
        @"Gặp lại bạn cũ!": @"An old friend!",
        @"Đã thêm vào Bộ sưu tập và đặt ở chân trang. Chạm, giữ hoặc chạm liên tục để chơi với bé.": @"Added to your Collection and placed in the footer. Tap, hold or tap repeatedly to play.",
        @"Bé đã có trong Bộ sưu tập, giờ đang ở chân trang.": @"Already in your Collection, now in the footer.",
        @"Ngựa đốm": @"Spotted horse",
        @"Ngựa kéo": @"Draft horse",
        @"Ngựa sao": @"Star horse",
        @"Ngựa lửa": @"Fire horse",
        @"Ngựa": @"Horse",
        @"Kỳ lân": @"Unicorn",
        @"Ngựa bay": @"Pegasus",
        @"Ngựa vằn": @"Zebra",
        @"Ngựa con": @"Foal",
        @"Lừa": @"Donkey",
        @"Kỳ lân bay": @"Alicorn",
        @"Nâu": @"Brown",
        @"Trắng": @"White",
        @"Vàng kem": @"Palomino",
        @"Hạt dẻ": @"Chestnut",
        @"Dịch ngôn ngữ app, dylib ngoài": @"Translate app & external dylibs",
        @"Dịch chữ của dylib (tweak) khác sang tiếng Việt, mọi ngôn ngữ: Anh, Trung, Nhật, Hàn…": @"Translate other dylibs (tweaks) into Vietnamese, every language: English, Chinese, Japanese, Korean…",
        @"Dịch chữ của tweak khác được tiêm vào ứng dụng. Chọn dylib cụ thể ở dòng dưới, hoặc để dịch tất cả.": @"Translates text from other tweaks injected into the app. Pick specific dylibs below, or leave it to translate everything.",
        @"“Dịch ứng dụng” dịch chữ của chính ứng dụng; “Dịch dylib ngoài” dịch chữ của tweak khác. Cả hai dịch mọi ngôn ngữ sang tiếng Việt bằng Google/Yandex/Bing. Không dịch chữ dạng ảnh, SwiftUI/Metal. Tắt cần mở lại ứng dụng.": @"“Translate app” translates the app's own text; “Translate external dylibs” translates other tweaks. Both translate every language into Vietnamese with Google/Yandex/Bing. Text in images and SwiftUI/Metal is not translated. Turning off requires reopening the app.",
        @"Trò chơi": @"Game",
        @"Hồng": @"Pink",
        @"Xanh dương": @"Blue",
        @"Tím": @"Purple",
        @"San hô": @"Coral",
        @"Xám": @"Gray",
        @"Đen": @"Black",
        @"Cam": @"Orange",
        @"Bạc hà": @"Mint",
        @"Đội vương miện": @"Crown",
        @"Thắt nơ": @"Bow",
        @"Đội mũ tiệc": @"Party hat",
        @"Cài hoa": @"Flower",
        @"Mọc mầm": @"Sprout",
        @"Có hào quang": @"Halo",
        @"Đeo kính râm": @"Sunglasses",
        @"Đội mũ phù thuỷ": @"Witch hat",
        @"Còn %d/10 quả": @"%d/10 eggs left",
        @"Chọn một quả trứng": @"Pick an egg",
        @"Hết trứng rồi": @"No eggs left",
        @"Mỗi quả nở ra một bé ngựa có hình dạng khác nhau. Bé mới sẽ thay pet ở chân trang.": @"Each egg hatches a pony with a different look. The new pony replaces the one in the footer.",
        @"Ấp lứa trứng mới để tiếp tục.": @"Hatch a new batch to continue.",
        @"Ấp lứa trứng mới": @"New batch of eggs",
        @"Nó đang động đậy…": @"It's wiggling…",
        @"Chạm vào trứng để giúp bé chui ra": @"Tap the egg to help it hatch",
        @"Sắp nở rồi!": @"Almost there!",
        @"Chúc mừng!": @"Congratulations!",
        @"Bé mới đã thay pet ở chân trang. Chạm, giữ hoặc chạm liên tục để chơi với bé.": @"Your new pet now lives in the footer. Tap, hold or tap repeatedly to play with it.",
        @"Chọn quả khác": @"Pick another egg",
        @"Dịch ứng dụng": @"Translate app",
        @"Dịch toàn bộ chữ của ứng dụng (ngôn ngữ hiện tại) sang tiếng Việt.": @"Translate all of this app's text (current language) into Vietnamese.",
        @"Dịch chữ của chính ứng dụng này, kể cả tiếng Anh. Chuỗi giao diện được dịch trước ở nền.": @"Translates this app's own text, English included. Interface strings are pre-translated in the background.",
        @"Đã xoá ✓": @"Cleared ✓",
        @"Sửa": @"Edit",
        @"%d giây trước": @"%d sec ago",
        @"Ứng dụng": @"App",
        @"Muốn cảm ơn?": @"Want to say thanks?",
        @"Giữ ứng dụng hoạt động khi chạy nền, kể cả khi khoá hoặc tắt màn hình.": @"Keeps the app running in the background, even when the screen is locked or off.",
        @"Hiển thị lời cảm ơn": @"Show a thank-you",
        @"Bạn thích Accent chứ?": @"Enjoying Accent?",
        @"Mình làm Accent trong thời gian rảnh. Nếu nó giúp trải nghiệm của bạn tốt hơn, %@ sẽ giúp mình tiếp tục.": @"I build Accent in my spare time. If it made your experience better, %@ helps me keep going.",
        @"Mời mình %@": @"Buy me %@",
        @"Để sau": @"Later",
        @"một gói mỳ tôm": @"instant noodles",
        @"một ly cà phê": @"a coffee",
        @"một bát phở": @"a bowl of pho",
        @"một bữa buffet": @"a buffet",
        @"Khác": @"Other",
        @"Gỡ lỗi": @"Debug",
        @"Nhật ký gỡ lỗi": @"Debug logs",
        @"Crash lần trước": @"Last crash",
        @"Bị hệ thống đóng khi chạy nền": @"Closed by iOS in background",
        @"Chẩn đoán của iOS (MetricKit)": @"iOS diagnostics (MetricKit)",
        @"Sao chép tất cả": @"Copy all",
        @"Chia sẻ nhật ký…": @"Share logs…",
        @"Xoá nhật ký": @"Clear logs",
        @"Ghi lại lỗi của cả ứng dụng, không riêng Accent: crash do bất kỳ tweak/dylib nào, lần bị iOS đóng khi chạy nền và chẩn đoán MetricKit. Gửi nhật ký cho tác giả để được hỗ trợ.": @"Records errors for the whole app, not just Accent: crashes from any tweak/dylib, times iOS closed the app in the background, and MetricKit diagnostics. Send the logs to the author for help.",
        @"Nhật ký lỗi đã được sao chép. Hãy gửi cho tác giả để khắc phục. Xem lại tại Accent → Khác.": @"The crash log was copied. Send it to the author so it can be fixed. View it again in Accent → Other.",
        @"Xoá phông chữ": @"Delete font",
        @"Xoá “%@” cùng mọi kiểu của nó?": @"Delete “%@” and all its styles?",
        @"Cách mở Accent": @"How to open Accent",
        @"Mở Accent bằng": @"Open Accent with",
        @"Nhấn 2 lần bằng 2 ngón": @"Double-tap with two fingers",
        @"Giữ bằng ba ngón tay": @"Hold with three fingers",
        @"Lắc": @"Shake",
        @"Nhấn 2 lần bằng 3 ngón": @"Double-tap with three fingers",
        @"Vuốt xuống bằng 3 ngón": @"Swipe down with three fingers",
        @"Vuốt lên bằng 3 ngón": @"Swipe up with three fingers",
        @"Accent luôn được ưu tiên mở trước: khi cử chỉ khớp, cử chỉ của tweak khác trên cùng các ngón tay sẽ bị huỷ để không hiện đè lên Accent. Cần bật ít nhất một cách.": @"Accent always opens first: when a gesture matches, other tweaks' gestures on the same fingers are cancelled so they can't cover Accent. Keep at least one method on.",
        @"Cần bật ít nhất một cách để mở được Accent.": @"Keep at least one method on so you can open Accent.",
        @"Tặng gói mỳ tôm": @"Buy me instant noodles",
        @"Tặng ly cà phê": @"Buy me a coffee",
        @"Tặng bát phở": @"Buy me a bowl of pho",
        @"Tặng bữa buffet": @"Buy me a buffet",
        @"Nội dung": @"Message",
        @"Accent luôn miễn phí. Mỗi món quà nhỏ là động lực để mình làm thêm tính năng mới. Cảm ơn bạn rất nhiều ♡": @"Accent is always free. Every little gift motivates me to build new features. Thank you so much ♡",
        @"Kiểu chữ của Accent": @"Accent text style",
        @"Chữ trong bảng cài đặt này.": @"Text in this settings panel.",
        @"Thường": @"Regular",
        @"Đậm": @"Bold",
        @"Đậm — phông hiện tại": @"Bold — current font",
        @"Thường — phông gốc iOS, không đậm": @"Regular — iOS system font, not bold",
        @"Chạy khi tắt màn hình": @"Run with screen off",
        @"Ứng dụng vẫn chạy khi khoá hoặc tắt màn hình (cần bật Chạy nền).": @"The app keeps running when the screen is locked or off (needs Keep-Alive).",
        @"Tinh chỉnh nhỏ, khác biệt lớn — dành cho mọi ứng dụng.": @"A small tweak, a big difference — for every app.",
        @"Tác giả": @"Author",
        @"Mạng xã hội": @"Social",
        @"Góp ý, báo lỗi hay cần hỗ trợ? Nhắn mình qua bất kỳ kênh nào ở trên.": @"Feedback, bug reports or need help? Message me on any channel above.",
        @"Tác giả Accent · Nhà phát triển tinh chỉnh iOS": @"Accent author · iOS tweak developer",
        @"Điện thoại · Zalo": @"Phone · Zalo",
        @"Gọi điện": @"Call",
        @"Nhắn Zalo": @"Message on Zalo",
        @"Sao chép số": @"Copy number",
        @"Đã sao chép": @"Copied",
        @"Thông tin chuyển khoản": @"Bank transfer details",
        @"Accent luôn miễn phí. Mỗi ly cà phê bạn gửi là động lực để mình làm thêm tính năng mới. Cảm ơn bạn rất nhiều ♡": @"Accent is always free. Every coffee you send motivates me to build new features. Thank you so much ♡",
        @"Quét bằng ứng dụng ngân hàng bất kỳ": @"Scan with any banking app",
        @"Số tài khoản": @"Account number",
        @"Chủ tài khoản": @"Account holder",
        @"Ngân hàng": @"Bank",
        @"Dịch mọi ngôn ngữ": @"Translate all languages",
        @"Dịch cả tiếng Anh, Pháp, Tây Ban Nha… sang tiếng Việt, không chỉ chữ Hán, Nhật, Hàn.": @"Also translates English, French, Spanish… into Vietnamese, not just Chinese, Japanese and Korean.",
        @"Tự dịch mọi ngôn ngữ sang tiếng Việt (Google/Yandex/Bing). Tắt “Dịch mọi ngôn ngữ” để chỉ dịch chữ Hán, Nhật, Hàn, Nga, Thái… Không dịch chữ dạng ảnh, SwiftUI/Metal. Tắt cần mở lại ứng dụng.": @"Automatically translates every language into Vietnamese (Google/Yandex/Bing). Turn off “Translate all languages” to translate only Chinese, Japanese, Korean, Russian, Thai… Text in images, SwiftUI/Metal isn't translated. Turning off requires reopening the app.",
        @"Chọn emoji": @"Choose emoji",
        @"Emoji khác": @"Other emoji",
        @"Phổ biến": @"Popular",
        @"Chạm để nhập emoji bất kỳ": @"Tap to type any emoji",
        @"Emoji & văn bản": @"Emoji & text",
        @"Dùng emoji": @"Use emoji",
        @"Hiển thị emoji thay cho điểm chạm": @"Shows an emoji instead of the touch",
        @"Dùng văn bản": @"Use text",
        @"Hiển thị chữ bạn nhập thay cho điểm chạm. Màu chữ theo Màu cảm ứng": @"Shows your text instead of the touch. Text uses the Touch color",
        @"Nhập văn bản": @"Enter text",
        @"Chưa có": @"None",
        @"Chữ hiện tại vị trí chạm (tối đa 24 ký tự).": @"Text shown where you touch (up to 24 characters).",
        @"Ví dụ: Chạm": @"e.g. Tap",
        @"Chọn cả thư mục": @"Add a whole folder",
        @"Ứng dụng này được ký lại với mã khác nên iOS không trả về thư mục đã chọn. Cách thêm cả thư mục: mở thư mục font → bấm Chọn → Chọn tất cả → Mở. Mọi kiểu trong thư mục được gộp thành một họ.": @"This app was re-signed with a different ID, so iOS won't return the chosen folder. To add a whole folder: open the font folder → tap Select → Select All → Open. All styles in the folder are grouped into one family.",
        @"Tiếp tục": @"Continue",
        @"Không nhắc lại": @"Don't show again",
        @"Hiển thị chế độ ghi màn hình": @"Show in screen recording mode",
        @"Hiển thị báo cảm ứng trong quá trình ghi màn hình": @"Show touch indicators while recording the screen",
        @"Biến hình": @"Morph",
        @"Điểm chạm co giãn theo ngón tay và nảy trở lại": @"Touches stretch with your finger and bounce back",
        @"Để lại vệt mờ dần sau ngón tay như sao băng": @"Leaves a fading trail behind your finger like a shooting star",
        @"Màu cảm ứng": @"Touch color",
        @"Dùng hình ảnh": @"Use image",
        @"Hiển thị hình ảnh của bạn thay cho điểm chạm. Biến hình không áp dụng cho hình ảnh": @"Shows your image instead of the touch. Morph doesn't apply to images",
        @"Chọn hình ảnh": @"Choose image",
        @"Thời gian hoạt ảnh": @"Animation duration",
        @"Kích thước cảm ứng": @"Touch size",
        @"Bán kính góc": @"Corner radius",
        @"Độ rộng viền": @"Border width",
        @"Khôi phục cài đặt về mặc định": @"Restore default settings",
        @"Khôi phục": @"Restore",
        @"Không mở được bộ chọn": @"Couldn't open the picker",
        @"Thư mục \u201C%@\u201D: tìm thấy %lu tệp phông chữ, đọc được 0. Hãy dùng Thêm từ Tệp… → Chọn → Chọn tất cả → Mở.": @"Folder \u201C%@\u201D: found %lu font files, read 0. Use Add from Files… → Select → Select All → Open.",
        @"Hiển thị chạm": @"Show touches",
        @"Hiện điểm chạm của ngón tay trên màn hình.": @"Show your finger touches on screen.",
        @"Chỉ khi quay màn hình": @"Only while recording",
        @"Chỉ hiện điểm chạm khi đang quay hoặc chiếu màn hình.": @"Show touches only while recording or mirroring the screen.",
        @"Kích thước": @"Size",
        @"Độ dày viền": @"Border width",
        @"Bo góc": @"Corner radius",
        @"Thời gian mờ dần": @"Fade duration",
        @"Hiệu ứng": @"Effect",
        @"Màu chạm": @"Touch color",
        @"Màu viền": @"Border color",
        @"Ảnh chạm": @"Touch image",
        @"Chọn ảnh…": @"Choose image…",
        @"Chọn ảnh khác…": @"Choose another image…",
        @"Xoá ảnh": @"Remove image",
        @"Đặt lại mặc định": @"Reset to defaults",
        @"Sao chổi": @"Comet",
        @"Co giãn": @"Morph",
        @"Không": @"None",
        @"Sao chổi: để lại vệt mờ sau ngón tay. Co giãn: điểm chạm kéo dài theo hướng vuốt rồi bật lại (không áp dụng cho ảnh).": @"Comet: leaves a fading trail behind your finger. Morph: the touch stretches in the swipe direction and springs back (not for images).",
        @"Điểm chạm hiện trong ứng dụng này, kể cả khi quay màn hình. Ảnh thay cho điểm chạm (hiệu ứng Co giãn không áp dụng cho ảnh).": @"Touches show in this app, including in screen recordings. An image replaces the touch dot (Morph doesn't apply to images).",
        @"Khi quay": @"When recording",
        @"Luôn hiện": @"Always",
        @"Tuỳ chỉnh": @"Custom",
        @"Lớn": @"Large",
        @"Nhỏ": @"Small",
        @"Bật": @"On",
        @"Tắt": @"Off",
        @"Đã dịch": @"Translated",
        @"Gốc": @"Original",
        @"Hiện": @"Show",
        @"Ẩn": @"Hide",
        @"Phông của bạn": @"Your font",
        @"Không đọc được thư mục? Hãy dùng Thêm từ Tệp… để chọn nhiều tệp hoặc nén thành ZIP.": @"Can't read the folder? Use Add from Files… to pick several files, or compress them into a ZIP.",
        @"Đã thêm %lu tệp phông chữ.": @"Added %lu font files.",
        @"%lu tệp không hợp lệ hoặc bị lỗi.": @"%lu files were invalid or damaged.",
        @"%lu tệp WOFF2 chưa được hỗ trợ — hãy đổi sang TTF, OTF hoặc WOFF.": @"%lu WOFF2 files are not supported — convert them to TTF, OTF or WOFF.",
        @"Không tìm thấy phông chữ hợp lệ (TTF, OTF, TTC, OTC, WOFF, DFONT hoặc ZIP).": @"No valid fonts found (TTF, OTF, TTC, OTC, WOFF, DFONT or ZIP).",
        @"Không dùng được phông này": @"This font can't be used",
        @"Phông chữ này chưa sẵn sàng trên thiết bị.": @"This font is not available on the device yet.",
        @"Nút mờ: chưa dùng được. B/I/U sáng khi chữ chọn có định dạng. TrollPad: phím tắt ở hàng gợi ý.\nChỉ bật Kayoko hoặc CopyLog; nút ở góc phải dock.": @"Dimmed: no action available. B/I/U light up when the selection is formatted. TrollPad moves shortcuts to the suggestion bar.\nEnable either Kayoko or CopyLog; its button sits at the right of the dock.",
        @"Bật phông chữ tuỳ chỉnh": @"Enable custom font",
        @"Nhập phông chữ…": @"Import font…",
        @"Chọn tệp OTF, TTF hoặc TTC trong Tệp": @"Choose an OTF, TTF or TTC file from Files",
        @"Chạy nền (Keep-Alive)": @"Background running (Keep-Alive)",
        @"Giữ ứng dụng hoạt động khi chạy nền hoặc khoá màn hình.": @"Keeps the app active in the background or when the screen is locked.",
        @"Giữ ứng dụng hoạt động khi chạy nền (khai báo tự động).": @"Keeps the app active in the background (auto-declared).",
        @"Chưa khai báo nền âm thanh trong Info.plist.": @"No audio background mode declared in Info.plist.",
        @"Khai báo chạy nền": @"Declare background mode",
        @"Info.plist đã có sẵn chế độ nền.": @"Info.plist already has a background mode.",
        @"Tự thêm chế độ nền, không cần sửa Info.plist.": @"Adds the background mode automatically, no Info.plist edit needed.",
        @"Ẩn thanh trạng thái": @"Hide status bar",
        @"Ẩn giờ, pin, sóng.": @"Hides the clock, battery and signal at the top of the screen.",
        @"Ẩn thanh Home": @"Hide Home bar",
        @"Thanh Home tự ẩn khi không chạm.": @"Hides the Home bar when idle.",
        @"Xoá lịch sử bảng tạm…": @"Clear clipboard history…",
        @"Thanh phím tắt": @"Shortcut bar",
        @"Dạng TrollPad": @"TrollPad style",
        @"Kayoko — danh sách bảng tạm": @"Kayoko — clipboard list",
        @"CopyLog — thẻ bảng tạm": @"CopyLog — clipboard cards",
        @"Tự động dán khi chọn": @"Auto-paste on select",
        @"Lưu cả hình ảnh": @"Also save images",
        @"Bật màu nhấn": @"Enable accent color",
        @"Chọn màu…": @"Choose color…",
        @"Lỗi crash lần trước": @"Last crash error",
        @"Mở lại ứng dụng": @"Reopen the app",
        @"Đóng hẳn và mở lại ứng dụng để áp dụng phông chữ.": @"Fully close and reopen the app to apply the font.",
        @"Đã hiểu": @"Got it",
        @"Không nhập được": @"Could not import",
        @"Tệp không phải phông chữ hợp lệ (OTF, TTF, TTC).": @"The file is not a valid font (OTF, TTF, TTC).",
        @"Đóng": @"Close",
        @"Xoá lịch sử bảng tạm": @"Clear clipboard history",
        @"Lịch sử chỉ lưu trong ứng dụng này.": @"History is only stored in this app.",
        @"Xoá lịch sử (giữ yêu thích)": @"Clear history (keep favorites)",
        @"Xoá tất cả (kể cả yêu thích)": @"Clear all (including favorites)",
        @"Huỷ": @"Cancel",
        @"Sao chép": @"Copy",
        @"Xoá": @"Delete",
        @"Mã màu": @"Color code",
        @"Nhập #RRGGBB": @"Enter #RRGGBB",
        @"Lưu": @"Save",
        @"Hoàn tác": @"Undo",
        @"Làm lại": @"Redo",
        @"Cắt": @"Cut",
        @"Dán": @"Paste",
        @"Ẩn phím": @"Hide keyboard",
        @"Kayoko — lịch sử bảng tạm": @"Kayoko — clipboard history",
        @"(khoảng trắng)": @"(whitespace)",
        @"Vừa xong": @"Just now",
        @"%d phút trước": @"%d min ago",
        @"%d giờ trước": @"%d hr ago",
        @"%d ngày trước": @"%d days ago",
        @"Hôm qua": @"Yesterday",
        @"Hình ảnh": @"Image",
        @"Văn bản": @"Text",
        @"Bỏ yêu thích": @"Unfavorite",
        @"Yêu thích": @"Favorite",
        @"Xoá lịch sử": @"Clear history",
        @"Lịch sử ♡": @"History ♡",
        @"♥ Yêu thích": @"♥ Favorites",
        @"Chưa có mục yêu thích\nVuốt sang trái một mục trong Lịch sử để thêm": @"No favorites yet\nSwipe left on an item in History to add one",
        @"Chưa có nội dung nào được sao chép": @"Nothing has been copied yet",
        @"Xoá tất cả mục yêu thích?": @"Delete all favorites?",
        @"Xoá lịch sử bảng tạm? Mục yêu thích được giữ lại.": @"Clear clipboard history? Favorites are kept.",
        @"Xoá mục yêu thích": @"Delete favorites",
        @"Bỏ thích": @"Unlike",
        @"Chỉ hiện mục yêu thích": @"Show favorites only",
        @"mục yêu thích": @"favorites",
        @"mục đã chép": @"copied items",
        @"Chưa có mục yêu thích\nGiữ một thẻ rồi chọn Yêu thích để thêm": @"No favorites yet\nHold a card, then choose Favorite to add one",
        @"Lần chạy trước bị crash": @"The last run crashed",
        @"Nhật ký lỗi đã được sao chép. Hãy gửi cho tác giả để khắc phục. Xem lại tại Cài đặt → Lỗi crash lần trước.": @"The crash log has been copied. Send it to the developer for a fix. View it again in Settings → Last crash error.",
        @"Ngôn ngữ": @"Language",
        @"Thêm bản dịch": @"Add translation",
        @"Nhập mã ngôn ngữ…": @"Enter language code…",
        @"Mã ngôn ngữ": @"Language code",
        @"Ví dụ: ja, de, pt-BR": @"For example: ja, de, pt-BR",
        @"Mã ngôn ngữ không hợp lệ.": @"Invalid language code.",
        @"Dịch": @"Translate",
        @"Đang dịch…": @"Translating…",
        @"Đã thêm bản dịch": @"Translation added",
        @"Dịch thất bại: %@": @"Translation failed: %@",
        @"Bản dịch được tạo tự động bằng Google Translate và lưu trên thiết bị. Một số mục cần mở lại ứng dụng.": @"Translations are generated by Google Translate and stored on device. Some items require relaunching the app.",
        @"Dịch dylib ngoài": @"Translate external dylib",
        @"Dịch chữ ngoại ngữ của dylib khác.": @"Translates foreign text shown by other dylibs in the app.",
        @"Dylib cần dịch": @"Dylib to translate",
        @"Tất cả chữ ngoại ngữ": @"All foreign text",
        @"Dịch mọi chữ không phải Latin (Trung, Nhật, Hàn, Nga, Thái…)": @"Translates all non-Latin text (Chinese, Japanese, Korean, Russian, Thai…)",
        @"Chưa được nạp": @"Not loaded",
        @"Dịch trước toàn bộ chuỗi": @"Pre-translate all strings",
        @"Nhập bản dịch (.json / .strings)…": @"Import translations (.json / .strings)…",
        @"Dùng bản dịch riêng thay bản dịch tự động": @"Use your own translations instead of machine translation",
        @"Xoá bộ nhớ dịch…": @"Clear translation memory…",
        @"Xoá bộ nhớ dịch": @"Clear translation memory",
        @"Xoá bộ nhớ dịch tự động": @"Clear automatic translations",
        @"Xoá cả bản dịch nhập tay": @"Also clear imported translations",
        @"Bộ nhớ dịch: %lu chuỗi · nhập tay: %lu": @"Translation memory: %lu strings · imported: %lu",
        @"Đang dịch %lu chuỗi ở nền, văn bản sẽ tự cập nhật khi xong.": @"Translating %lu strings in the background; text updates automatically when done.",
        @"Ở chế độ “Tất cả chữ ngoại ngữ”, chuỗi được dịch khi hiện trên màn hình. Chọn dylib cụ thể để dịch trước.": @"In “All foreign text” mode, strings are translated as they appear. Select specific dylibs to pre-translate.",
        @"Chưa thấy dylib nào đang chạy trong ứng dụng": @"None of the selected dylibs is running in the app",
        @"Dylib đã nạp: %lu/%lu · chuỗi cần dịch: %lu · đã dịch: %lu": @"Loaded dylibs: %lu/%lu · strings to translate: %lu · translated: %lu",
        @"Không tìm thấy chuỗi ngoại ngữ trong dylib đã chọn. Kiểm tra dylib đã được tiêm hoặc chọn “Tất cả chữ ngoại ngữ”.": @"No foreign strings found in the selected dylibs. Check that they are injected, or choose “All foreign text”.",
        @"Có thể chọn nhiều dylib. Chỉ chữ của dylib đã chọn được dịch; bài viết và tin nhắn giữ nguyên. Không tìm thấy chữ của dylib thì chọn “Tất cả chữ ngoại ngữ”.": @"Multiple dylibs can be selected. Only their text is translated; posts and messages stay unchanged. If a dylib's text isn't found, choose “All foreign text”.",
        @"Đã nhập": @"Imported",
        @"Đã nhập %lu bản dịch.": @"Imported %lu translations.",
        @"Tệp không chứa bản dịch hợp lệ (.json hoặc .strings).": @"The file contains no valid translations (.json or .strings).",
        @"Xuất file dịch": @"Export translation file",
        @"Lưu bản dịch ra tệp .strings hoặc .json": @"Save translations as a .strings or .json file",
        @"Có %lu chuỗi đã dịch. Chọn định dạng tệp.": @"%lu strings translated. Choose a file format.",
        @"Tệp .strings": @".strings file",
        @"Tệp .json": @".json file",
        @"Chưa có bản dịch để xuất. Hãy chạy “Dịch trước toàn bộ chuỗi” hoặc dùng ứng dụng một lúc.": @"No translations to export yet. Run “Pre-translate all strings” or use the app for a while.",
        @"Không xuất được": @"Export failed",
        @"Không thể ghi tệp dịch.": @"The translation file could not be written.",
        @"Công cụ dịch": @"Translation engine",
        @"Công cụ lỗi sẽ tự chuyển sang công cụ khác. Bản dịch đã lưu được giữ nguyên; xoá bộ nhớ dịch để dịch lại bằng công cụ mới.": @"If an engine fails, another is used automatically. Saved translations are kept; clear the translation memory to retranslate with the new engine.",
        @"Tự dịch sang tiếng Việt (Google/Yandex/Bing). Chữ Latin chỉ dịch khi chọn dylib. Không dịch chữ dạng ảnh, SwiftUI/Metal. Tắt cần mở lại ứng dụng.": @"Auto-detects and translates into Vietnamese using Google, Yandex or Bing, switching engines on failure. Translations are stored on device and applied instantly. Latin text is translated only when a specific dylib is selected. Text rendered as images or by SwiftUI/Metal is not supported. Turning off requires relaunching the app.",
        };
    });
    return t;
}

static NSString *AACL(NSString *s) {
    NSDictionary *t = gLangTable;
    NSString *r = t ? t[s] : nil;
    return r.length ? r : s;
}

static NSDictionary *AACLangLoadTable(NSString *code) {
    if ([code isEqualToString:@"vi"]) return nil;
    if ([code isEqualToString:@"en"]) return AACLangEnglish();
    id t = [NSUserDefaults.standardUserDefaults objectForKey:[kLangTablePfx stringByAppendingString:code]];
    return [t isKindOfClass:NSDictionary.class] ? t : nil;
}

static void AACLangSelect(NSString *code) {
    [NSUserDefaults.standardUserDefaults setObject:code forKey:kLangKey];
    gLangCode = code;
    gLangTable = AACLangLoadTable(code);
}

static void AACLangInit(void) {
    NSString *c = [NSUserDefaults.standardUserDefaults stringForKey:kLangKey];
    gLangCode = c.length ? c : @"vi";
    gLangTable = AACLangLoadTable(gLangCode);
}

// ======================= Quản lý phông chữ =======================
// Hỗ trợ: TTF, OTF, TTC, OTC, DFONT (CoreText đọc trực tiếp), WOFF (tự đổi sang TTF/OTF), ZIP chứa phông. Nhận diện theo nội dung tệp, không chỉ theo đuôi.
typedef size_t (*AACDecodeFn)(uint8_t *, size_t, const uint8_t *, size_t, void *, int);

// Giải nén deflate thô bằng libcompression của hệ thống (COMPRESSION_ZLIB = 0x205), nạp lúc chạy nên không cần thêm thư viện khi build.
static size_t AACInflateRaw(const uint8_t *src, size_t sl, uint8_t *dst, size_t dl) {
    static AACDecodeFn fn;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        void *h = dlopen("/usr/lib/libcompression.dylib", RTLD_LAZY);
        fn = (AACDecodeFn)dlsym(h ? h : RTLD_DEFAULT, "compression_decode_buffer");
    });
    if (!fn || !src || !dst || !sl || !dl) return 0;
    return fn(dst, dl, src, sl, NULL, 0x205);
}

// AACCORE-BEGIN
#define AAC_MAX_FONT_BYTES (256u * 1024u * 1024u)

static inline uint32_t AACBE32(const uint8_t *p) { return ((uint32_t)p[0] << 24) | ((uint32_t)p[1] << 16) | ((uint32_t)p[2] << 8) | (uint32_t)p[3]; }
static inline uint16_t AACBE16(const uint8_t *p) { return (uint16_t)(((uint16_t)p[0] << 8) | (uint16_t)p[1]); }
static inline uint32_t AACLE32(const uint8_t *p) { return ((uint32_t)p[3] << 24) | ((uint32_t)p[2] << 16) | ((uint32_t)p[1] << 8) | (uint32_t)p[0]; }
static inline uint16_t AACLE16(const uint8_t *p) { return (uint16_t)(((uint16_t)p[1] << 8) | (uint16_t)p[0]); }

// WOFF 1.0 -> SFNT (TTF/OTF). Trả về bộ đệm malloc hoặc NULL nếu tệp hỏng.
static uint8_t *AACWoffToSfnt(const uint8_t *w, size_t n, size_t *outLen) {
    if (!w || n < 44 || AACBE32(w) != 0x774F4646u) return NULL;
    uint32_t flavor = AACBE32(w + 4);
    uint32_t nt = AACBE16(w + 12);
    if (nt == 0 || nt > 512 || n < 44 + (size_t)nt * 20) return NULL;
    size_t hdr = 12 + (size_t)nt * 16;
    size_t total = hdr;
    for (uint32_t i = 0; i < nt; i++) {
        const uint8_t *e = w + 44 + (size_t)i * 20;
        uint32_t off = AACBE32(e + 4), cl = AACBE32(e + 8), ol = AACBE32(e + 12);
        if (cl > ol || ol > AAC_MAX_FONT_BYTES) return NULL;
        if ((uint64_t)off + (uint64_t)cl > (uint64_t)n) return NULL;
        total += ((size_t)ol + 3) & ~(size_t)3;
        if (total > AAC_MAX_FONT_BYTES) return NULL;
    }
    uint8_t *buf = (uint8_t *)calloc(1, total);
    if (!buf) return NULL;
    uint32_t sel = 0;
    while ((2u << sel) <= nt) sel++;
    uint32_t range = (1u << sel) * 16u;
    buf[0] = (uint8_t)(flavor >> 24); buf[1] = (uint8_t)(flavor >> 16); buf[2] = (uint8_t)(flavor >> 8); buf[3] = (uint8_t)flavor;
    buf[4] = (uint8_t)(nt >> 8); buf[5] = (uint8_t)nt;
    buf[6] = (uint8_t)(range >> 8); buf[7] = (uint8_t)range;
    buf[8] = (uint8_t)(sel >> 8); buf[9] = (uint8_t)sel;
    uint32_t shift = nt * 16u - range;
    buf[10] = (uint8_t)(shift >> 8); buf[11] = (uint8_t)shift;
    size_t cur = hdr;
    for (uint32_t i = 0; i < nt; i++) {
        const uint8_t *e = w + 44 + (size_t)i * 20;
        uint32_t off = AACBE32(e + 4), cl = AACBE32(e + 8), ol = AACBE32(e + 12);
        uint8_t *rec = buf + 12 + (size_t)i * 16;
        memcpy(rec, e, 4);
        memcpy(rec + 4, e + 16, 4);
        rec[8] = (uint8_t)(cur >> 24); rec[9] = (uint8_t)(cur >> 16); rec[10] = (uint8_t)(cur >> 8); rec[11] = (uint8_t)cur;
        rec[12] = (uint8_t)(ol >> 24); rec[13] = (uint8_t)(ol >> 16); rec[14] = (uint8_t)(ol >> 8); rec[15] = (uint8_t)ol;
        if (ol) {
            if (cl == ol) {
                memcpy(buf + cur, w + off, ol);
            } else {
                // zlib: 2 byte đầu + deflate + 4 byte adler32; AACInflateRaw chỉ nhận deflate thô.
                size_t got = 0;
                if (cl > 6) got = AACInflateRaw(w + off + 2, cl - 6, buf + cur, ol);
                if (got != ol && cl > 2) got = AACInflateRaw(w + off + 2, cl - 2, buf + cur, ol);
                if (got != ol) { free(buf); return NULL; }
            }
        }
        cur += ((size_t)ol + 3) & ~(size_t)3;
    }
    if (outLen) *outLen = total;
    return buf;
}

typedef struct { uint16_t method, flags; uint32_t csize, usize, lho; const uint8_t *name; uint16_t nlen; } AACZipEnt;

// Tìm danh mục trung tâm của ZIP. Trả về số mục (0 nếu không phải ZIP hợp lệ).
static size_t AACZipOpen(const uint8_t *z, size_t n, size_t *cdPos) {
    if (!z || n < 22) return 0;
    size_t lo = n > 22 + 65535 ? n - 22 - 65535 : 0;
    for (size_t i = n - 22 + 1; i-- > lo;) {
        if (AACLE32(z + i) == 0x06054B50u) {
            size_t cnt = AACLE16(z + i + 10);
            uint32_t cdSize = AACLE32(z + i + 12), cdOff = AACLE32(z + i + 16);
            if ((uint64_t)cdOff + cdSize > (uint64_t)n) return 0;
            if (cdPos) *cdPos = cdOff;
            return cnt;
        }
    }
    return 0;
}

static int AACZipNext(const uint8_t *z, size_t n, size_t *pos, AACZipEnt *e) {
    size_t p = *pos;
    if (p + 46 > n || AACLE32(z + p) != 0x02014B50u) return 0;
    e->flags = AACLE16(z + p + 8);
    e->method = AACLE16(z + p + 10);
    e->csize = AACLE32(z + p + 20);
    e->usize = AACLE32(z + p + 24);
    e->nlen = AACLE16(z + p + 28);
    uint16_t xl = AACLE16(z + p + 30), cl = AACLE16(z + p + 32);
    e->lho = AACLE32(z + p + 42);
    if (p + 46 + (size_t)e->nlen + xl + cl > n) return 0;
    e->name = z + p + 46;
    *pos = p + 46 + (size_t)e->nlen + xl + cl;
    return 1;
}

static uint8_t *AACZipExtract(const uint8_t *z, size_t n, const AACZipEnt *e, size_t *outLen) {
    if ((e->flags & 1) || e->usize == 0 || e->usize > AAC_MAX_FONT_BYTES) return NULL;
    if ((uint64_t)e->lho + 30 > (uint64_t)n || AACLE32(z + e->lho) != 0x04034B50u) return NULL;
    uint64_t ds = (uint64_t)e->lho + 30 + AACLE16(z + e->lho + 26) + AACLE16(z + e->lho + 28);
    if (ds + e->csize > (uint64_t)n) return NULL;
    uint8_t *buf = (uint8_t *)malloc(e->usize);
    if (!buf) return NULL;
    if (e->method == 0 && e->csize == e->usize) {
        memcpy(buf, z + ds, e->usize);
    } else if (e->method == 8) {
        if (AACInflateRaw(z + ds, e->csize, buf, e->usize) != e->usize) { free(buf); return NULL; }
    } else { free(buf); return NULL; }
    if (outLen) *outLen = e->usize;
    return buf;
}
// AACCORE-END

@interface AACFontFace : NSObject
@property (nonatomic, copy) NSString *file;
@property (nonatomic, copy) NSString *ps;
@property (nonatomic, copy) NSString *family;
@property (nonatomic, copy) NSString *style;
@property (nonatomic) int rank;
@end
@implementation AACFontFace
@end

@interface AACFontFamily : NSObject
@property (nonatomic, copy) NSString *name;
@property (nonatomic, strong) NSMutableArray<AACFontFace *> *faces;
@end
@implementation AACFontFamily
@end

typedef struct { NSUInteger saved, bad, woff2, seen; } AACImpStat;

static BOOL AACFontExtOK(NSString *e) {
    static NSSet *s;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ s = [NSSet setWithArray:@[@"ttf", @"otf", @"ttc", @"otc", @"woff", @"woff2", @"dfont", @"zip"]]; });
    return [s containsObject:e];
}

static NSString *AACCTDescStr(CTFontDescriptorRef d, CFStringRef attr) {
    CFTypeRef v = CTFontDescriptorCopyAttribute(d, attr);
    NSString *s = nil;
    if (v) {
        if (CFGetTypeID(v) == CFStringGetTypeID()) s = [(__bridge NSString *)v copy];
        CFRelease(v);
    }
    return s;
}

static int AACStyleRank(NSString *style) {
    NSString *l = style.lowercaseString;
    static const struct { const char *k; int w; } t[] = {
        {"hairline", 100}, {"thin", 100}, {"extralight", 200}, {"extra light", 200}, {"ultralight", 200}, {"ultra light", 200},
        {"semilight", 300}, {"light", 300}, {"semibold", 600}, {"semi bold", 600}, {"demibold", 600}, {"demi", 600},
        {"medium", 500}, {"extrabold", 800}, {"extra bold", 800}, {"ultrabold", 800}, {"ultra bold", 800},
        {"bold", 700}, {"heavy", 900}, {"black", 900}
    };
    int w = 400;
    for (size_t i = 0; i < sizeof t / sizeof t[0]; i++) {
        if ([l containsString:[NSString stringWithUTF8String:t[i].k]]) { w = t[i].w; break; }
    }
    BOOL it = [l containsString:@"italic"] || [l containsString:@"oblique"];
    return w * 2 + (it ? 1 : 0);
}

static NSMutableDictionary<NSString *, NSArray *> *gFaceCache;
static NSMutableDictionary<NSString *, NSString *> *gFaceStamp;

static void AACFacesInvalidate(NSString *path) {
    @synchronized ([NSFileManager class]) {
        [gFaceCache removeObjectForKey:path];
        [gFaceStamp removeObjectForKey:path];
    }
}

// Đọc danh sách kiểu (face) trong một tệp phông; có nhớ đệm theo kích thước và ngày sửa.
static NSArray<AACFontFace *> *AACFacesForPath(NSString *path) {
    if (!path.length) return @[];
    NSDictionary *at = [NSFileManager.defaultManager attributesOfItemAtPath:path error:nil];
    NSString *stamp = [NSString stringWithFormat:@"%llu-%.3f", at.fileSize, at.fileModificationDate.timeIntervalSince1970];
    @synchronized ([NSFileManager class]) {
        if (!gFaceCache) { gFaceCache = [NSMutableDictionary new]; gFaceStamp = [NSMutableDictionary new]; }
        NSArray *hit = gFaceCache[path];
        if (hit && [gFaceStamp[path] isEqualToString:stamp]) return hit;
    }
    NSMutableArray<AACFontFace *> *r = [NSMutableArray array];
    AACCTDescFn fn = (AACCTDescFn)dlsym(RTLD_DEFAULT, "CTFontManagerCreateFontDescriptorsFromURL");
    CFArrayRef arr = fn ? fn((__bridge CFURLRef)[NSURL fileURLWithPath:path]) : NULL;
    if (arr) {
        for (CFIndex i = 0; i < CFArrayGetCount(arr); i++) {
            CTFontDescriptorRef d = (CTFontDescriptorRef)CFArrayGetValueAtIndex(arr, i);
            NSString *ps = AACCTDescStr(d, kCTFontNameAttribute);
            if (!ps.length) continue;
            AACFontFace *f = [AACFontFace new];
            f.file = path.lastPathComponent;
            f.ps = ps;
            NSString *fam = AACCTDescStr(d, kCTFontFamilyNameAttribute);
            f.family = fam.length ? fam : ps;
            NSString *st = AACCTDescStr(d, kCTFontStyleNameAttribute);
            f.style = st.length ? st : @"Regular";
            f.rank = AACStyleRank(f.style);
            [r addObject:f];
        }
        CFRelease(arr);
    }
    @synchronized ([NSFileManager class]) {
        gFaceCache[path] = r;
        gFaceStamp[path] = stamp;
    }
    return r;
}

static NSArray<AACFontFamily *> *AACFontFamilies(void) {
    NSMutableDictionary<NSString *, AACFontFamily *> *map = [NSMutableDictionary dictionary];
    NSMutableSet<NSString *> *seen = [NSMutableSet set];
    NSString *dir = AACFontsDir();
    for (NSString *file in AACFontFiles()) {
        for (AACFontFace *f in AACFacesForPath([dir stringByAppendingPathComponent:file])) {
            if ([seen containsObject:f.ps.lowercaseString]) continue;
            [seen addObject:f.ps.lowercaseString];
            NSString *k = f.family.lowercaseString;
            AACFontFamily *fam = map[k];
            if (!fam) { fam = [AACFontFamily new]; fam.name = f.family; fam.faces = [NSMutableArray array]; map[k] = fam; }
            [fam.faces addObject:f];
        }
    }
    NSArray *all = [map.allValues sortedArrayUsingComparator:^NSComparisonResult(AACFontFamily *a, AACFontFamily *b) {
        return [a.name localizedCaseInsensitiveCompare:b.name];
    }];
    for (AACFontFamily *fam in all) {
        [fam.faces sortUsingComparator:^NSComparisonResult(AACFontFace *a, AACFontFace *b) {
            if (a.rank != b.rank) return a.rank < b.rank ? NSOrderedAscending : NSOrderedDescending;
            return [a.style localizedCaseInsensitiveCompare:b.style];
        }];
    }
    return all;
}

static AACFontFace *AACFamilyRepFace(AACFontFamily *fam) {
    AACFontFace *best = nil;
    int bd = INT_MAX;
    for (AACFontFace *f in fam.faces) {
        int d = abs(f.rank - 800);
        if (d < bd) { bd = d; best = f; }
    }
    return best ? best : fam.faces.firstObject;
}

// Đăng ký mọi phông đã thêm để xem trước trong trình quản lý (chỉ trong tiến trình hiện tại, mỗi tệp một lần).
static void AACFontRegisterAll(void) {
    static NSMutableSet *done;
    NSString *dir = AACFontsDir();
    @synchronized ([NSFileManager class]) {
        if (!done) done = [NSMutableSet new];
        for (NSString *f in AACFontFiles()) {
            if ([done containsObject:f]) continue;
            [done addObject:f];
            AACFontRegister([dir stringByAppendingPathComponent:f]);
        }
    }
}

static UIFont *AACPreviewFont(NSString *ps, CGFloat size) {
    if (!ps.length) return nil;
    AAC_FONT_INNER_SCOPE;
    return [UIFont fontWithName:ps size:size];
}

static NSString *AACFontSelectedPS(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    NSString *ps = [d stringForKey:kFontPSKey];
    if (ps.length) return ps;
    NSString *file = [d stringForKey:kFontFileKey].lastPathComponent;
    if (file.length) return AACFacesForPath([AACFontsDir() stringByAppendingPathComponent:file]).firstObject.ps;
    return nil;
}

static void AACFontSelect(NSString *file, NSString *ps) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d removeObjectForKey:kFontFamKey];
    [d removeObjectForKey:kFontFacesKey];
    [d setObject:ps forKey:kFontPSKey];
    if (file.length) [d setObject:file forKey:kFontFileKey]; else [d removeObjectForKey:kFontFileKey];
    [d setBool:YES forKey:kFontOnKey];
}

// Dùng cả họ: mọi kiểu (Thin…Black, nghiêng) được dùng theo độ đậm của chữ gốc.
static void AACFontSelectFamily(AACFontFamily *fam) {
    if (!fam.faces.count) return;
    NSMutableArray *arr = [NSMutableArray array];
    for (AACFontFace *f in fam.faces) {
        if (!f.ps.length) continue;
        [arr addObject:@{ @"ps": f.ps, @"file": f.file ?: @"", @"rank": @(f.rank) }];
    }
    AACFontFace *rep = AACFamilyRepFace(fam);
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d setObject:fam.name forKey:kFontFamKey];
    [d setObject:arr forKey:kFontFacesKey];
    [d setObject:rep.ps forKey:kFontPSKey];
    if (rep.file.length) [d setObject:rep.file forKey:kFontFileKey];
    [d setBool:YES forKey:kFontOnKey];
}

static BOOL AACFontFamilyActive(NSString *famName) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    NSString *cur = [d stringForKey:kFontFamKey];
    return [d boolForKey:kFontOnKey] && cur.length && (!famName || [cur isEqualToString:famName]);
}

// Tên phông đang dùng để hiển thị; trả về nil khi chưa bật hoặc chưa chọn.
static NSString *AACFontCurrentTitle(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    if (![d boolForKey:kFontOnKey]) return nil;
    if (AACFontFamilyActive(nil)) return [NSString stringWithFormat:@"%@ · %@", [d stringForKey:kFontFamKey], AACL(@"Tất cả kiểu")];
    NSString *ps = AACFontSelectedPS();
    if (!ps.length) return nil;
    for (AACFontFamily *fam in AACFontFamilies()) {
        for (AACFontFace *f in fam.faces) if ([f.ps isEqualToString:ps]) return [NSString stringWithFormat:@"%@ %@", fam.name, f.style];
    }
    UIFont *f = AACPreviewFont(ps, 12);
    if (!f) return nil;
    return [NSString stringWithFormat:@"%@ · %@", f.familyName ?: ps, ps];
}

// ---- Nhập phông
static NSString *AACUniqueFontName(NSString *name, NSMutableSet *used) {
    NSString *base = name.stringByDeletingPathExtension;
    NSString *ext = name.pathExtension;
    NSString *n = name;
    int i = 2;
    while ([used containsObject:n.lowercaseString]) n = [NSString stringWithFormat:@"%@ %d.%@", base, i++, ext];
    [used addObject:n.lowercaseString];
    return n;
}

static void AACImportBytes(NSData *data, NSString *name, NSMutableSet *used, AACImpStat *st, int depth) {
    const uint8_t *b = (const uint8_t *)data.bytes;
    size_t n = data.length;
    if (n < 16) { st->bad++; return; }
    uint32_t tag = AACBE32(b);
    NSString *ext = name.pathExtension.lowercaseString;
    NSString *base = name.lastPathComponent.stringByDeletingPathExtension;
    if (!base.length) base = @"Font";

    if (tag == 0x504B0304u) {
        if (depth >= 2) return;
        size_t pos = 0;
        size_t cnt = AACZipOpen(b, n, &pos);
        AACZipEnt e;
        for (size_t i = 0; i < cnt && AACZipNext(b, n, &pos, &e); i++) {
            @autoreleasepool {
                NSString *en = [[NSString alloc] initWithBytes:e.name length:e.nlen encoding:NSUTF8StringEncoding];
                if (!en.length) en = [[NSString alloc] initWithBytes:e.name length:e.nlen encoding:NSISOLatin1StringEncoding];
                if (!en.length || [en hasSuffix:@"/"] || [en hasPrefix:@"__MACOSX"] || [en.lastPathComponent hasPrefix:@"."]) continue;
                if (!AACFontExtOK(en.pathExtension.lowercaseString)) continue;
                size_t len = 0;
                uint8_t *buf = AACZipExtract(b, n, &e, &len);
                if (!buf) { st->bad++; continue; }
                NSData *d = [NSData dataWithBytesNoCopy:buf length:len freeWhenDone:YES];
                AACImportBytes(d, en.lastPathComponent, used, st, depth + 1);
            }
        }
        return;
    }

    NSData *out = nil;
    NSString *oext = nil;
    if (tag == 0x774F4646u) {
        size_t ol = 0;
        uint8_t *buf = AACWoffToSfnt(b, n, &ol);
        if (!buf) { st->bad++; return; }
        out = [NSData dataWithBytesNoCopy:buf length:ol freeWhenDone:YES];
        oext = (AACBE32(b + 4) == 0x4F54544Fu) ? @"otf" : @"ttf";
    } else if (tag == 0x774F4632u) {
        st->woff2++;
        return;
    } else if (tag == 0x00010000u || tag == 0x74727565u || tag == 0x4F54544Fu || tag == 0x74746366u || tag == 0x74797031u) {
        out = data;
        if ([ext isEqualToString:@"ttf"] || [ext isEqualToString:@"otf"] || [ext isEqualToString:@"ttc"] || [ext isEqualToString:@"otc"]) oext = ext;
        else oext = (tag == 0x4F54544Fu) ? @"otf" : (tag == 0x74746366u ? @"ttc" : @"ttf");
    } else if ([ext isEqualToString:@"dfont"]) {
        out = data;
        oext = @"dfont";
    } else {
        st->bad++;
        return;
    }

    NSFileManager *fm = NSFileManager.defaultManager;
    NSString *fn = AACUniqueFontName([base stringByAppendingPathExtension:oext], used);
    NSString *dest = [AACFontsDir() stringByAppendingPathComponent:fn];
    [fm removeItemAtPath:dest error:nil];
    AACFacesInvalidate(dest);
    if (![out writeToFile:dest atomically:YES]) { st->bad++; return; }
    if (AACFacesForPath(dest).count == 0) {
        [fm removeItemAtPath:dest error:nil];
        AACFacesInvalidate(dest);
        st->bad++;
        return;
    }
    AACFontRegister(dest);
    st->saved++;
}

// Duyệt cả thư mục (kể cả thư mục con). coord = YES: đọc từng tệp có điều phối (tải tệp iCloud về trước khi đọc).
// Không gọi coord = YES khi đang ở trong một lần điều phối thư mục khác (điều phối lồng nhau có thể treo).
static void AACImportFolder(NSURL *folder, NSMutableSet *used, AACImpStat *st, BOOL coord) {
    NSDirectoryEnumerator *en = [NSFileManager.defaultManager enumeratorAtURL:folder
        includingPropertiesForKeys:@[NSURLIsRegularFileKey]
        options:0
        errorHandler:^BOOL(NSURL *u, NSError *e) { return YES; }];
    for (NSURL *u in en) {
        @autoreleasepool {
            NSString *name = u.lastPathComponent;
            // Tệp iCloud chưa tải về có dạng ".Ten.ttf.icloud": yêu cầu tải và bỏ qua lần này.
            if ([name hasPrefix:@"."] && [name.pathExtension.lowercaseString isEqualToString:@"icloud"]) {
                NSString *real = [[name substringFromIndex:1] stringByDeletingPathExtension];
                if (AACFontExtOK(real.pathExtension.lowercaseString)) {
                    st->seen++;
                    NSURL *ru = [u.URLByDeletingLastPathComponent URLByAppendingPathComponent:real];
                    [NSFileManager.defaultManager startDownloadingUbiquitousItemAtURL:ru error:nil];
                    __block NSData *d = nil;
                    if (coord) {
                        NSFileCoordinator *fc = [[NSFileCoordinator alloc] initWithFilePresenter:nil];
                        [fc coordinateReadingItemAtURL:ru options:0 error:nil byAccessor:^(NSURL *nu) {
                            d = [NSData dataWithContentsOfURL:nu options:0 error:nil];
                        }];
                    }
                    if (d) AACImportBytes(d, real, used, st, 0); else st->bad++;
                }
                continue;
            }
            if ([name hasPrefix:@"."]) continue;
            NSNumber *reg = nil;
            [u getResourceValue:&reg forKey:NSURLIsRegularFileKey error:nil];
            if (!reg.boolValue || !AACFontExtOK(u.pathExtension.lowercaseString)) continue;
            st->seen++;
            __block NSData *d = [NSData dataWithContentsOfURL:u options:0 error:nil];
            if (!d && coord) {
                NSFileCoordinator *fc = [[NSFileCoordinator alloc] initWithFilePresenter:nil];
                [fc coordinateReadingItemAtURL:u options:0 error:nil byAccessor:^(NSURL *nu) {
                    d = [NSData dataWithContentsOfURL:nu options:0 error:nil];
                }];
            }
            if (!d) { st->bad++; continue; }
            AACImportBytes(d, name, used, st, 0);
        }
    }
}

static NSString *gSignedAppID;
// Ứng dụng có bị ký lại với mã khác bundle ID không (đọc application-identifier của chính tiến trình).
static BOOL AACSignedIDMismatch(void) {
    static int cached = -1;
    if (cached >= 0) return cached == 1;
    cached = 0;
    void *sec = dlopen("/System/Library/Frameworks/Security.framework/Security", RTLD_LAZY);
    typedef CFTypeRef (*AACSecCreateFn)(CFAllocatorRef);
    typedef CFTypeRef (*AACSecCopyFn)(CFTypeRef, CFStringRef, CFErrorRef *);
    AACSecCreateFn cr = sec ? (AACSecCreateFn)dlsym(sec, "SecTaskCreateFromSelf") : NULL;
    AACSecCopyFn cp = sec ? (AACSecCopyFn)dlsym(sec, "SecTaskCopyValueForEntitlement") : NULL;
    if (!cr || !cp) return NO;
    CFTypeRef task = cr(NULL);
    if (!task) return NO;
    CFTypeRef v = cp(task, CFSTR("application-identifier"), NULL);
    CFRelease(task);
    id aid = CFBridgingRelease(v);
    if (![aid isKindOfClass:NSString.class]) return NO;
    NSString *str = aid;
    NSRange dot = [str rangeOfString:@"."];
    NSString *signedID = dot.location != NSNotFound ? [str substringFromIndex:dot.location + 1] : str;
    NSString *bid = NSBundle.mainBundle.bundleIdentifier;
    if (!bid.length || !signedID.length || [signedID hasSuffix:@"*"]) return NO;
    gSignedAppID = signedID;
    cached = [signedID isEqualToString:bid] ? 0 : 1;
    return cached == 1;
}

// App ký lại khác bundle ID: đổi định danh app trong cấu hình bộ chọn tệp (DocumentManager) sang mã đã ký,
// để File Provider nhận đúng quyền và trả về thư mục đã chọn (cách FilePickerFixer).
static void AACFixDocHostIdentity(void) {
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        if (!AACSignedIDMismatch() || !gSignedAppID.length) return;
        dlopen("/System/Library/PrivateFrameworks/DocumentManagerCore.framework/DocumentManagerCore", RTLD_LAZY);
        dlopen("/System/Library/PrivateFrameworks/DocumentManager.framework/DocumentManager", RTLD_LAZY);
        NSString *bid = NSBundle.mainBundle.bundleIdentifier;
        NSString *sid = gSignedAppID;
        for (NSString *cn in @[@"DOCConfiguration", @"DOCManagedPermission", @"DOCAppProtectionManager", @"DOCEnumerationProperties"]) {
            Class c = NSClassFromString(cn);
            if (!c) continue;
            SEL ss = NSSelectorFromString(@"setHostIdentifier:");
            Method m = class_getInstanceMethod(c, ss);
            if (m) {
                IMP o = method_getImplementation(m);
                method_setImplementation(m, imp_implementationWithBlock(^(id me, NSString *v) {
                    if ([v isKindOfClass:NSString.class] && [v isEqualToString:bid]) v = sid;
                    ((void (*)(id, SEL, NSString *))o)(me, ss, v);
                }));
            }
            SEL gs = NSSelectorFromString(@"hostIdentifier");
            Method g = class_getInstanceMethod(c, gs);
            if (g) {
                IMP og = method_getImplementation(g);
                method_setImplementation(g, imp_implementationWithBlock(^NSString *(id me) {
                    NSString *v = ((NSString *(*)(id, SEL))og)(me, gs);
                    return ([v isKindOfClass:NSString.class] && [v isEqualToString:bid]) ? sid : v;
                }));
            }
        }
    });
}

static void AACFontNotice(UIViewController *vc) {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Mở lại ứng dụng")
        message:AACL(@"Đóng hẳn và mở lại ứng dụng để áp dụng phông chữ.") preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Đã hiểu") style:UIAlertActionStyleDefault handler:nil]];
    [vc presentViewController:ac animated:YES completion:nil];
}


static NSArray<NSDictionary *> *AACLangCustom(void) {
    id a = [NSUserDefaults.standardUserDefaults objectForKey:kLangCustomKey];
    return [a isKindOfClass:NSArray.class] ? a : @[];
}

static void AACLangAddCustom(NSString *code, NSString *name, NSDictionary *table) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d setObject:table forKey:[kLangTablePfx stringByAppendingString:code]];
    NSMutableArray *a = [NSMutableArray array];
    for (NSDictionary *e in AACLangCustom()) {
        if (![e[@"code"] isEqual:code]) [a addObject:e];
    }
    [a addObject:@{ @"code": code, @"name": name }];
    [d setObject:a forKey:kLangCustomKey];
}

static void AACLangRemove(NSString *code) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    NSMutableArray *a = [NSMutableArray array];
    for (NSDictionary *e in AACLangCustom()) {
        if (![e[@"code"] isEqual:code]) [a addObject:e];
    }
    [d setObject:a forKey:kLangCustomKey];
    [d removeObjectForKey:[kLangTablePfx stringByAppendingString:code]];
    if ([gLangCode isEqualToString:code]) AACLangSelect(@"vi");
}

static NSString *AACLangName(NSString *code) {
    if ([code isEqualToString:@"vi"]) return @"Tiếng Việt";
    if ([code isEqualToString:@"en"]) return @"English";
    for (NSDictionary *e in AACLangCustom()) {
        if ([e[@"code"] isEqual:code] && [e[@"name"] isKindOfClass:NSString.class]) return e[@"name"];
    }
    return code;
}

static NSString *AACLangNativeName(NSString *code) {
    NSLocale *loc = [NSLocale localeWithLocaleIdentifier:[code stringByReplacingOccurrencesOfString:@"-" withString:@"_"]];
    NSString *n = [loc displayNameForKey:NSLocaleIdentifier value:loc.localeIdentifier];
    return n.length ? [n capitalizedStringWithLocale:loc] : code;
}

static NSArray<NSString *> *AACLangCodes(void) {
    return @[@"ar", @"bg", @"bn", @"ca", @"cs", @"da", @"de", @"el", @"es", @"et", @"fa", @"fi", @"fr", @"he", @"hi", @"hr",
             @"hu", @"id", @"it", @"ja", @"ko", @"lt", @"lv", @"ms", @"nl", @"no", @"pl", @"pt", @"ro", @"ru", @"sk", @"sl",
             @"sq", @"sr", @"sv", @"th", @"tl", @"tr", @"uk", @"ur", @"zh-CN", @"zh-TW"];
}

static NSString *AACLangEncode(NSString *s) {
    NSCharacterSet *ok = [NSCharacterSet characterSetWithCharactersInString:@"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"];
    return [s stringByAddingPercentEncodingWithAllowedCharacters:ok] ?: @"";
}

static NSString *AACLangProtect(NSString *s, NSMutableArray<NSString *> *ph) {
    static NSRegularExpression *re;
    if (!re) re = [NSRegularExpression regularExpressionWithPattern:@"%l{0,2}[du@]" options:0 error:nil];
    NSArray<NSTextCheckingResult *> *ms = [re matchesInString:s options:0 range:NSMakeRange(0, s.length)];
    NSMutableString *out = [s mutableCopy];
    for (NSInteger i = (NSInteger)ms.count - 1; i >= 0; i--) {
        [out replaceCharactersInRange:ms[(NSUInteger)i].range withString:[NSString stringWithFormat:@"{%ld}", (long)i]];
    }
    for (NSTextCheckingResult *m in ms) [ph addObject:[s substringWithRange:m.range]];
    return out;
}

static NSString *AACLangRestore(NSString *t, NSArray<NSString *> *ph) {
    NSMutableString *out = [t mutableCopy];
    for (NSUInteger i = 0; i < ph.count; i++) {
        NSString *pat = [NSString stringWithFormat:@"\\{\\s*%lu\\s*\\}", (unsigned long)i];
        NSRegularExpression *re = [NSRegularExpression regularExpressionWithPattern:pat options:0 error:nil];
        if ([re numberOfMatchesInString:out options:0 range:NSMakeRange(0, out.length)] == 0) return nil;
        [re replaceMatchesInString:out options:0 range:NSMakeRange(0, out.length)
                      withTemplate:[NSRegularExpression escapedTemplateForString:ph[i]]];
    }
    return out;
}

static NSUInteger AACLangPercentCount(NSString *s) {
    return [s componentsSeparatedByString:@"%"].count;
}

static void AACLangRun(NSArray<NSArray<NSString *> *> *chunks, NSUInteger idx, NSURL *url, NSMutableDictionary *out,
                       void (^done)(NSDictionary *table, NSString *err)) {
    if (idx >= chunks.count) {
        dispatch_async(dispatch_get_main_queue(), ^{ done(out, nil); });
        return;
    }
    NSArray<NSString *> *chunk = chunks[idx];
    NSMutableArray<NSArray<NSString *> *> *phs = [NSMutableArray array];
    NSMutableString *body = [NSMutableString string];
    for (NSString *s in chunk) {
        NSMutableArray<NSString *> *ph = [NSMutableArray array];
        NSString *p = AACLangProtect(s, ph);
        [phs addObject:ph];
        if (body.length) [body appendString:@"&"];
        [body appendFormat:@"q=%@", AACLangEncode(p)];
    }
    NSMutableURLRequest *rq = [NSMutableURLRequest requestWithURL:url];
    rq.HTTPMethod = @"POST";
    rq.timeoutInterval = 20;
    [rq setValue:@"application/x-www-form-urlencoded; charset=UTF-8" forHTTPHeaderField:@"Content-Type"];
    rq.HTTPBody = [body dataUsingEncoding:NSUTF8StringEncoding];
    [[NSURLSession.sharedSession dataTaskWithRequest:rq completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
        NSString *fail = nil;
        NSInteger st = [resp isKindOfClass:NSHTTPURLResponse.class] ? ((NSHTTPURLResponse *)resp).statusCode : 0;
        id json = nil;
        if (err) fail = err.localizedDescription;
        else if (st != 200) fail = [NSString stringWithFormat:@"HTTP %ld", (long)st];
        else {
            json = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
            if (chunk.count == 1 && [json isKindOfClass:NSArray.class] && [(NSArray *)json count] > 0 &&
                [[(NSArray *)json firstObject] isKindOfClass:NSString.class]) json = @[ [(NSArray *)json firstObject] ];
            if (![json isKindOfClass:NSArray.class] || [(NSArray *)json count] != chunk.count) fail = @"bad response";
        }
        if (fail) {
            dispatch_async(dispatch_get_main_queue(), ^{ done(nil, fail); });
            return;
        }
        for (NSUInteger i = 0; i < chunk.count; i++) {
            id item = ((NSArray *)json)[i];
            if ([item isKindOfClass:NSArray.class]) item = [(NSArray *)item firstObject];
            if (![item isKindOfClass:NSString.class] || ![(NSString *)item length]) continue;
            NSString *r = AACLangRestore(item, phs[i]);
            if (r.length && AACLangPercentCount(r) == AACLangPercentCount(chunk[i])) out[chunk[i]] = r;
        }
        AACLangRun(chunks, idx + 1, url, out, done);
    }] resume];
}

static void AACLangTranslate(NSString *code, void (^done)(NSDictionary *table, NSString *err)) {
    NSArray<NSString *> *src = [AACLangEnglish().allKeys sortedArrayUsingSelector:@selector(compare:)];
    NSMutableArray<NSArray<NSString *> *> *chunks = [NSMutableArray array];
    NSMutableArray<NSString *> *cur = [NSMutableArray array];
    NSUInteger bytes = 0;
    for (NSString *s in src) {
        NSUInteger b = s.length * 3 + 8;
        if (cur.count && (cur.count >= 20 || bytes + b > 6000)) {
            [chunks addObject:cur];
            cur = [NSMutableArray array];
            bytes = 0;
        }
        [cur addObject:s];
        bytes += b;
    }
    if (cur.count) [chunks addObject:cur];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"https://translate.googleapis.com/translate_a/t?client=gtx&sl=vi&tl=%@", AACLangEncode(code)]];
    if (!url) { done(nil, @"bad code"); return; }
    NSMutableDictionary *out = [NSMutableDictionary dictionary];
    AACLangRun(chunks, 0, url, out, ^(NSDictionary *table, NSString *err) {
        if (table && table.count < src.count / 2) { done(nil, @"bad response"); return; }
        done(table, err);
    });
}

static BOOL AACSugEligible(id t) {
    if (!gForceSug || !t) return NO;
    @try {
        SEL sSec = @selector(isSecureTextEntry), sKt = @selector(keyboardType), sCt = @selector(textContentType);
        if ([t respondsToSelector:sSec] && ((BOOL (*)(id, SEL))objc_msgSend)(t, sSec)) return NO;
        if ([t respondsToSelector:sKt]) {
            NSInteger kt = ((NSInteger (*)(id, SEL))objc_msgSend)(t, sKt);
            if (kt == UIKeyboardTypeASCIICapable || kt == UIKeyboardTypeURL || kt == UIKeyboardTypeNumberPad ||
                kt == UIKeyboardTypePhonePad || kt == UIKeyboardTypeNamePhonePad || kt == UIKeyboardTypeEmailAddress ||
                kt == UIKeyboardTypeDecimalPad || kt == UIKeyboardTypeASCIICapableNumberPad) return NO;
        }
        if ([t respondsToSelector:sCt]) {
            id ct = ((id (*)(id, SEL))objc_msgSend)(t, sCt);
            if ([ct isKindOfClass:NSString.class]) {
                NSString *l = [(NSString *)ct lowercaseString];
                if ([l containsString:@"user"] || [l containsString:@"pass"] || [l containsString:@"code"] ||
                    [l containsString:@"email"] || [l containsString:@"url"] || [l containsString:@"tel"] ||
                    [l containsString:@"card"]) return NO;
            }
        }
    } @catch (__unused id x) { return NO; }
    return YES;
}

static IMP gSugTrAC, gSugTrSC, gSugWkAC, gSugWkSC;

#define AAC_SUG_FN(NAME, ORIG) \
static NSInteger NAME(id self, SEL _cmd) { \
    NSInteger o = ORIG ? ((NSInteger (*)(id, SEL))ORIG)(self, _cmd) : 0; \
    return (o == 1 && AACSugEligible(self)) ? 2 : o; \
}
AAC_SUG_FN(new_sugTrAC, gSugTrAC)
AAC_SUG_FN(new_sugTrSC, gSugTrSC)
AAC_SUG_FN(new_sugWkAC, gSugWkAC)
AAC_SUG_FN(new_sugWkSC, gSugWkSC)

static void AACInstallForceSuggest(void) {
    static BOOL trDone, wkDone;
    if (!trDone) {
        Class c = NSClassFromString(@"UITextInputTraits");
        if (c && class_getInstanceMethod(c, @selector(autocorrectionType))) {
            trDone = YES;
            MSHookMessageEx(c, @selector(autocorrectionType), (IMP)new_sugTrAC, &gSugTrAC);
            MSHookMessageEx(c, @selector(spellCheckingType),  (IMP)new_sugTrSC, &gSugTrSC);
        }
    }
    if (!wkDone) {
        Class c = NSClassFromString(@"WKContentView");
        if (c && class_getInstanceMethod(c, @selector(autocorrectionType))) {
            wkDone = YES;
            MSHookMessageEx(c, @selector(autocorrectionType), (IMP)new_sugWkAC, &gSugWkAC);
            MSHookMessageEx(c, @selector(spellCheckingType),  (IMP)new_sugWkSC, &gSugWkSC);
        }
    }
}

// ============================================================================
// Dịch dylib ngoài (mọi ngôn ngữ → Việt)
// Hook các hàm đặt chữ của UIKit. Ngôn ngữ gốc được Google Translate tự nhận diện
// (Trung, Anh, Nhật, Hàn, Nga, Thái, Ả Rập, Pháp, Tây Ban Nha…). Chữ đầu mỗi câu
// của bản dịch tiếng Việt luôn được viết hoa.
// Chỉ dịch chuỗi của dylib đã chọn (quét __cstring/__ustring của dylib đó),
// hoặc mọi chữ không phải Latin nếu không chọn dylib. Bản dịch lấy từ Google Translate,
// lưu lại trên thiết bị; có thể nhập bản dịch riêng (.json / .strings).
// ============================================================================

static NSString *const kExtOnKey    = @"AccentColorAll_ExtTransOn";
static NSString *const kExtAllKey   = @"AccentColorAll_ExtAllLang";
static NSString *const kExtDylibKey = @"AccentColorAll_ExtTransDylib";
static NSString *const kExtDylibsKey = @"AccentColorAll_ExtTransDylibs";
static NSString *const kExtEngineKey = @"AccentColorAll_ExtEngine";
static NSString *const kExtAppKey    = @"AccentColorAll_ExtTransApp";   // dịch chữ của chính ứng dụng sang tiếng Việt

#if __LP64__
typedef struct mach_header_64 AACExtMH;
#else
typedef struct mach_header AACExtMH;
#endif

static BOOL gExtOn;                          // bộ dịch đang chạy (= Dịch dylib ngoài hoặc Dịch ứng dụng)
static BOOL gExtApp;                         // Dịch ứng dụng: dịch mọi chữ của ứng dụng (ngôn ngữ hiện tại) sang tiếng Việt
static NSInteger gExtEngine;                 // 0 = Google Translate, 1 = Yandex Translate, 2 = Bing (Microsoft) Translator
static BOOL gExtPatchSrc;                    // vá thẳng chuỗi hằng CFString (đi cùng công tắc “Dịch dylib ngoài”)
static BOOL gExtPatchTrail;
static NSMutableSet<NSNumber *> *gExtPatched;
static volatile int32_t gExtPatchPending;
static NSArray<NSString *> *gExtDylibs;
static NSSet<NSString *> *gExtDylibKeys;
static NSMutableSet<NSString *> *gExtFoundNames;
static NSMutableDictionary *gExtCache;
static NSMutableDictionary *gExtUser;
static NSMutableSet *gExtSet;
static NSMutableArray *gExtFmt;
static NSArray<NSString *> *gExtSub;
static NSMutableDictionary *gExtMemo;
static NSMutableSet *gExtMiss;
static NSMutableArray<NSString *> *gExtQueue;
static NSMutableSet *gExtQueued;
static NSMutableDictionary *gExtFailed;
static BOOL gExtFlushPending, gExtRefreshPending, gExtSavePending, gExtHooked;
static int gExtInFlight;                     // số yêu cầu dịch đang chạy song song
#define AAC_EXT_MAX_INFLIGHT 2
static NSMutableDictionary *gExtRetry;       // số lần thử lại khi lỗi mạng
static BOOL gExtAutoPending;
static BOOL gExtRefreshTrail;
static CFAbsoluteTime gExtRefreshLast;
static uint32_t gExtScanCount;
static NSMapTable *gExtClsMemo;
static __thread int gExtEditDepth;
static NSMutableSet *gExtLearn;
static BOOL gExtLearnPending;
static NSMutableArray *gExtPend;
static __thread int gExtLocDepth;

static id AACExtLock(void) {
    static NSObject *o;
    static dispatch_once_t t;
    dispatch_once(&t, ^{ o = [NSObject new]; });
    return o;
}

static NSString *AACExtDir(void) {
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES);
    NSString *base = paths.firstObject;
    if (!base.length) base = NSTemporaryDirectory();
    NSString *dir = [base stringByAppendingPathComponent:@"AccentColorAll"];
    [NSFileManager.defaultManager createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
    return dir;
}

static NSMutableDictionary *AACExtLoadFile(NSString *name) {
    NSData *d = [NSData dataWithContentsOfFile:[AACExtDir() stringByAppendingPathComponent:name]];
    id j = d.length ? [NSJSONSerialization JSONObjectWithData:d options:0 error:nil] : nil;
    NSMutableDictionary *m = [NSMutableDictionary dictionary];
    if ([j isKindOfClass:NSDictionary.class]) {
        for (id k in (NSDictionary *)j) {
            id v = ((NSDictionary *)j)[k];
            if ([k isKindOfClass:NSString.class] && [v isKindOfClass:NSString.class]) m[k] = v;
        }
    }
    return m;
}

static void AACExtWriteFile(NSString *name, NSDictionary *d) {
    NSData *data = [NSJSONSerialization dataWithJSONObject:d options:0 error:nil];
    if (data) [data writeToFile:[AACExtDir() stringByAppendingPathComponent:name] atomically:YES];
}

static void AACExtSaveSoon(void) {
    @synchronized (AACExtLock()) {
        if (gExtSavePending) return;
        gExtSavePending = YES;
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)),
                   dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_BACKGROUND, 0), ^{
        NSDictionary *c = nil, *u = nil;
        NSMutableDictionary *lr = [NSMutableDictionary dictionary];
        @synchronized (AACExtLock()) {
            gExtSavePending = NO;
            c = [gExtCache copy];
            u = [gExtUser copy];
            for (NSString *lk in gExtLearn) lr[lk] = @"1";
        }
        @try {
            AACExtWriteFile(@"ExtTrans.json", c ?: @{});
            AACExtWriteFile(@"ExtUser.json", u ?: @{});
            AACExtWriteFile(@"ExtLearn.json", lr);
        } @catch (__unused id x) {}
    });
}

// Chữ thuộc bảng chữ khác Latin (Hán, Nhật, Hàn, Nga, Thái, Ả Rập, Do Thái, Ấn Độ…)
static BOOL AACExtHasForeign(NSString *s) {
    NSUInteger n = s.length;
    if (!n || n > 4000) return NO;
    unichar buf[256];
    NSUInteger greek = 0;
    for (NSUInteger off = 0; off < n; off += 256) {
        NSUInteger len = MIN((NSUInteger)256, n - off);
        [s getCharacters:buf range:NSMakeRange(off, len)];
        for (NSUInteger i = 0; i < len; i++) {
            unichar c = buf[i];
            if (c < 0x0370) continue;
            if (c <= 0x03FF) { if (++greek >= 3) return YES; continue; }
            if (c <= 0x052F) return YES;                                   // Cyrillic
            if (c >= 0x0530 && c <= 0x10FF) return YES;                    // Armenian … Georgian (Hebrew, Arabic, Indic, Thai, Tibetan, Myanmar)
            if (c >= 0x1100 && c <= 0x139F) return YES;                    // Hangul Jamo, Ethiopic
            if (c >= 0x1780 && c <= 0x18AF) return YES;                    // Khmer, Mongolian
            if (c >= 0x2E80 && c <= 0x2FDF) return YES;                    // CJK radicals
            if (c >= 0x3040 && c <= 0x30FF) return YES;                    // Hiragana, Katakana
            if (c >= 0x3100 && c <= 0x31FF) return YES;                    // Bopomofo, Hangul compat, Kanbun
            if (c >= 0x3400 && c <= 0x4DBF) return YES;                    // CJK ext A
            if (c >= 0x4E00 && c <= 0x9FFF) return YES;                    // CJK
            if (c >= 0xAC00 && c <= 0xD7AF) return YES;                    // Hangul
            if (c >= 0xF900 && c <= 0xFAFF) return YES;                    // CJK compat
            if (c >= 0xFB50 && c <= 0xFDFF) return YES;                    // Arabic presentation A
            if (c >= 0xFE70 && c <= 0xFEFF) return YES;                    // Arabic presentation B
            if (c >= 0xFF66 && c <= 0xFF9F) return YES;                    // halfwidth Katakana
            if (c >= 0xFFA0 && c <= 0xFFDC) return YES;                    // halfwidth Hangul
        }
    }
    return NO;
}

// Câu/cụm chữ Latin (Anh, Pháp, Tây Ban Nha, Indonesia…) trông giống chữ hiển thị cho người dùng,
// không phải tên hàm / đường dẫn / mã. Chữ tiếng Việt (có đ, ă, ơ, ư, dấu mở rộng) bị loại.
static BOOL AACExtLatinPhrase(NSString *s) {
    NSUInteger n = s.length;
    if (n < 3 || n > 600) return NO;
    NSCharacterSet *letters = NSCharacterSet.letterCharacterSet;
    NSUInteger nl = 0, sp = 0, up0 = 0;
    BOOL singleOK = YES;
    for (NSUInteger i = 0; i < n; i++) {
        unichar c = [s characterAtIndex:i];
        if (c < 0x20 && c != '\n') return NO;
        if (c == '_' || c == '\\' || c == '/' || c == '<' || c == '>' || c == '{' || c == '}' ||
            c == '[' || c == ']' || c == '|' || c == '=' || c == ';' || c == '$' || (c == '@' && (i == 0 || [s characterAtIndex:i - 1] != '%')) || c == '#') return NO;
        if (c == ':' && i + 1 < n && [s characterAtIndex:i + 1] != ' ' && [s characterAtIndex:i + 1] != '\n') return NO;
        if (c == 0x0110 || c == 0x0111 || c == 0x0102 || c == 0x0103 || c == 0x01A0 || c == 0x01A1 ||
            c == 0x01AF || c == 0x01B0 || (c >= 0x1EA0 && c <= 0x1EF9)) return NO;
        if (c == ' ' || c == '\n') { sp++; singleOK = NO; continue; }
        if ([letters characterIsMember:c]) {
            nl++;
            if (i == 0 && c >= 'A' && c <= 'Z') up0 = 1;
            else if (i > 0 && c >= 'A' && c <= 'Z') singleOK = NO;
        }
    }
    if (nl < 2 || nl * 2 < n - sp) return NO;
    if (sp == 0) return up0 == 1 && singleOK && n <= 24;   // một từ: chỉ nhận dạng “Settings”, “Cancel”
    return YES;
}

static volatile BOOL gExtLatinOn;
static volatile BOOL gExtAllLang = YES;   // dịch mọi ngôn ngữ (cả chữ Latin: Anh, Pháp, Tây Ban Nha…) trong toàn ứng dụng
static volatile BOOL gAACPanelOpen;       // bảng Accent đang mở: không dịch chữ Latin của chính bảng

static void AACExtEnsureScan(void);
static void AACExtAutoSoon(void);

// Chuỗi này có cần dịch không (chữ ngoại ngữ, hoặc chữ Latin của dylib đã chọn / bản dịch nhập tay)
static BOOL AACExtNeeds(NSString *s) {
    if (![s isKindOfClass:NSString.class] || !s.length) return NO;
    if (AACExtHasForeign(s)) return YES;
    if (gAACPanelOpen) return NO;     // bảng Accent đang mở: giữ nguyên chữ Latin của bảng (Telegram, Facebook…)
    if ((gExtAllLang || gExtApp) && AACExtLatinPhrase(s)) return YES;
    if (!gExtLatinOn || s.length > 600) return NO;
    @synchronized (AACExtLock()) {
        if (gExtUser[s]) return YES;
        if (!gExtDylibs.count) return NO;
        AACExtEnsureScan();
        return [gExtSet containsObject:s] || [gExtLearn containsObject:s];
    }
}

// Làm sạch bản dịch: giải mã thực thể HTML (&#39; &quot; …), bỏ ký tự vô hình / khoảng trắng lạ,
// rồi đưa về dạng dựng sẵn (NFC) để mọi dấu tiếng Việt luôn hiển thị đúng, không bị rơi hoặc nhân đôi chữ.
static NSString *AACExtClean(NSString *t) {
    if (![t isKindOfClass:NSString.class] || !t.length || t.length > 3000) return t;
    NSString *r = t;
    if ([r rangeOfString:@"&"].location != NSNotFound) {
        NSMutableString *m = [r mutableCopy];
        NSArray<NSString *> *pairs = @[ @"&#39;", @"'", @"&#x27;", @"'", @"&apos;", @"'", @"&quot;", @"\"", @"&#34;", @"\"",
                                        @"&lt;", @"<", @"&gt;", @">", @"&nbsp;", @" ", @"&amp;", @"&" ];
        for (NSUInteger i = 0; i + 1 < pairs.count; i += 2) {
            [m replaceOccurrencesOfString:pairs[i] withString:pairs[i + 1] options:0 range:NSMakeRange(0, m.length)];
        }
        r = m;
    }
    NSUInteger n = r.length;
    BOOL dirty = NO;
    for (NSUInteger i = 0; i < n; i++) {
        unichar c = [r characterAtIndex:i];
        if (c == 0x00AD || c == 0x00A0 || c == 0x202F || (c >= 0x200B && c <= 0x200F) || c == 0x2060 || c == 0xFEFF) { dirty = YES; break; }
    }
    if (dirty) {
        NSMutableString *m = [NSMutableString stringWithCapacity:n];
        for (NSUInteger i = 0; i < n; i++) {
            unichar c = [r characterAtIndex:i];
            if (c == 0x00A0 || c == 0x202F) { [m appendString:@" "]; continue; }
            if (c == 0x00AD || (c >= 0x200B && c <= 0x200F) || c == 0x2060 || c == 0xFEFF) continue;
            [m appendString:[NSString stringWithCharacters:&c length:1]];
        }
        r = m;
    }
    NSString *nfc = [r precomposedStringWithCanonicalMapping];
    return nfc.length ? nfc : r;
}

// Chữ liền kề có cần chèn khoảng trắng khi ghép cụm đã dịch vào giữa câu không (không áp dụng cho khoảng trắng / dấu câu)
static BOOL AACExtGlueNeeded(unichar c) {
    static NSCharacterSet *skip;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSMutableCharacterSet *m = [[NSCharacterSet whitespaceAndNewlineCharacterSet] mutableCopy];
        [m formUnionWithCharacterSet:NSCharacterSet.punctuationCharacterSet];
        [m formUnionWithCharacterSet:NSCharacterSet.symbolCharacterSet];
        skip = [m copy];
    });
    return ![skip characterIsMember:c];
}

// Cụm đã dịch nằm giữa câu thì chữ đầu viết thường (giữ nguyên từ viết tắt / tên riêng như URL, Wi-Fi)
static NSString *AACExtMidCase(NSString *p) {
    if (p.length < 2) return p;
    NSCharacterSet *up = NSCharacterSet.uppercaseLetterCharacterSet;
    NSCharacterSet *ws = NSCharacterSet.whitespaceAndNewlineCharacterSet;
    if (![up characterIsMember:[p characterAtIndex:0]]) return p;
    for (NSUInteger j = 1; j < p.length; j++) {
        unichar d = [p characterAtIndex:j];
        if ([ws characterIsMember:d]) break;
        if ([up characterIsMember:d]) return p;
    }
    NSString *lo = [[p substringToIndex:1] lowercaseString];
    if (lo.length != 1) return p;
    return [lo stringByAppendingString:[p substringFromIndex:1]];
}

// Viết hoa chữ cái đầu mỗi câu của bản dịch tiếng Việt.
static NSString *AACExtCap(NSString *t) {
    t = AACExtClean(t);
    NSUInteger n = t.length;
    if (!n || n > 1500) return t;
    NSCharacterSet *lower = NSCharacterSet.lowercaseLetterCharacterSet;
    NSCharacterSet *upper = NSCharacterSet.uppercaseLetterCharacterSet;
    NSCharacterSet *letters = NSCharacterSet.letterCharacterSet;
    NSCharacterSet *ws = NSCharacterSet.whitespaceAndNewlineCharacterSet;
    NSMutableString *m = nil;
    BOOL need = YES;
    for (NSUInteger i = 0; i < n; i++) {
        unichar c = [t characterAtIndex:i];
        if (need) {
            if ([lower characterIsMember:c]) {
                BOOL skip = NO;
                for (NSUInteger j = i; j < n; j++) {
                    unichar d = [t characterAtIndex:j];
                    if ([ws characterIsMember:d]) break;
                    if (d == '/' || d == '@' || d == '_' || d == '\\' || d == '#') { skip = YES; break; }
                    if (j > i && [upper characterIsMember:d]) { skip = YES; break; }
                }
                if (!skip) {
                    NSString *up = [[NSString stringWithCharacters:&c length:1] uppercaseString];
                    if (up.length == 1) {
                        if (!m) m = [t mutableCopy];
                        [m replaceCharactersInRange:NSMakeRange(i, 1) withString:up];
                    }
                }
                need = NO;
            } else if ([letters characterIsMember:c] || (c >= '0' && c <= '9') || c == '%') {
                need = NO;
            }
        }
        if (c == '\n') {
            need = YES;
        } else if ((c == '.' || c == '!' || c == '?' || c == 0x2026 || c == 0x3002 || c == 0xFF01 || c == 0xFF1F) &&
                   i + 1 < n && [ws characterIsMember:[t characterAtIndex:i + 1]]) {
            need = YES;
        }
    }
    return m ? [m copy] : t;
}

// Chữ của tweak này ở ngôn ngữ giao diện khác (nhật, hàn…) không được dịch ngược.
static BOOL AACExtOwnText(NSString *s) {
    NSDictionary *tbl = gLangTable;
    if (!tbl.count) return NO;
    static NSDictionary *srcTbl;
    static NSSet *vals;
    @synchronized (AACExtLock()) {
        if (tbl != srcTbl) { srcTbl = tbl; vals = [NSSet setWithArray:tbl.allValues]; }
        return [vals containsObject:s];
    }
}

static NSRegularExpression *AACExtSpecRE(void) {
    static NSRegularExpression *re;
    static dispatch_once_t t;
    dispatch_once(&t, ^{
        re = [NSRegularExpression regularExpressionWithPattern:@"%%|%(?:\\d+\\$)?[-+ #0]*\\d*(?:\\.\\d+)?(?:hh|h|ll|l|z|q)?[@dDuUiIfFsScCxXoOeEgGp]"
                                                       options:0 error:nil];
    });
    return re;
}

static NSRegularExpression *AACExtMakeFmt(NSString *s, NSUInteger *outCount) {
    if ([s rangeOfString:@"%"].location == NSNotFound) return nil;
    NSMutableString *pat = [NSMutableString stringWithString:@"^"];
    NSUInteger last = 0, cnt = 0;
    for (NSTextCheckingResult *m in [AACExtSpecRE() matchesInString:s options:0 range:NSMakeRange(0, s.length)]) {
        NSString *lit = [s substringWithRange:NSMakeRange(last, m.range.location - last)];
        [pat appendString:[NSRegularExpression escapedPatternForString:lit]];
        if ([[s substringWithRange:m.range] isEqualToString:@"%%"]) [pat appendString:@"%"];
        else { [pat appendString:@"(.*?)"]; cnt++; }
        last = NSMaxRange(m.range);
    }
    if (!cnt) return nil;
    [pat appendString:[NSRegularExpression escapedPatternForString:[s substringFromIndex:last]]];
    [pat appendString:@"$"];
    if (outCount) *outCount = cnt;
    return [NSRegularExpression regularExpressionWithPattern:pat options:NSRegularExpressionDotMatchesLineSeparators error:nil];
}

static void AACExtRebuildSub(void) {
    NSMutableSet *all = [NSMutableSet set];
    if (gExtDylibs.count) {
        for (NSString *s in gExtSet) {
            if (s.length >= 2 && [s rangeOfString:@"%"].location == NSNotFound && AACExtHasForeign(s)) [all addObject:s];
        }
        for (NSString *ls in gExtLearn) {
            if (ls.length >= 2 && [ls rangeOfString:@"%"].location == NSNotFound && AACExtHasForeign(ls)) [all addObject:ls];
        }
    }
    for (NSString *k in gExtUser) {
        if (k.length >= 2 && AACExtHasForeign(k)) [all addObject:k];
    }
    gExtLatinOn = gExtDylibs.count > 0 || gExtUser.count > 0;
    gExtSub = [all.allObjects sortedArrayUsingComparator:^NSComparisonResult(NSString *a, NSString *b) {
        if (a.length != b.length) return a.length > b.length ? NSOrderedAscending : NSOrderedDescending;
        return [a compare:b];
    }];
}

static void AACExtAddString(NSString *s, NSMutableSet *out) {
    if (!s || s.length < 1 || s.length > 600 || out.count >= 9000) return;
    if (AACExtHasForeign(s)) [out addObject:s];
    else if (out.count < 6000 && AACExtLatinPhrase(s)) [out addObject:s];
}

static void AACExtScanImage(const AACExtMH *mh, NSMutableSet *out) {
    unsigned long sz = 0;
    const char *cs = (const char *)getsectiondata(mh, "__TEXT", "__cstring", &sz);
    if (cs && sz) {
        const char *p = cs, *end = cs + sz;
        while (p < end) {
            size_t l = strnlen(p, (size_t)(end - p));
            if (l >= 3 && l <= 1200) {
                NSString *s = [[NSString alloc] initWithBytes:p length:l encoding:NSUTF8StringEncoding];
                if (s) AACExtAddString(s, out);
            }
            p += l + 1;
        }
    }
    sz = 0;
    const char *cn = (const char *)getsectiondata(mh, "__TEXT", "__const", &sz);
    if (cn && sz) {
        const char *p = cn, *end = cn + sz;
        while (p < end) {
            size_t l = strnlen(p, (size_t)(end - p));
            if (l >= 6 && l <= 1200) {
                NSString *s = [[NSString alloc] initWithBytes:p length:l encoding:NSUTF8StringEncoding];
                if (s && AACExtHasForeign(s) && out.count < 9000) [out addObject:s];
            }
            p += l + 1;
        }
    }
    sz = 0;
    const uint16_t *us = (const uint16_t *)getsectiondata(mh, "__TEXT", "__ustring", &sz);
    if (us && sz >= 2) {
        size_t n = sz / 2, i = 0;
        while (i < n) {
            size_t j = i;
            while (j < n && us[j]) j++;
            if (j > i && j - i <= 600) {
                NSString *s = [[NSString alloc] initWithCharacters:(const unichar *)(us + i) length:(NSUInteger)(j - i)];
                if (s) AACExtAddString(s, out);
            }
            i = j + 1;
        }
    }
}

// gọi khi đang giữ khoá. Quét lần lượt mọi dylib đã chọn (kể cả dylib nạp muộn).
static void AACExtEnsureScan(void) {
    if (!gExtDylibKeys.count || gExtFoundNames.count >= gExtDylibKeys.count) return;
    uint32_t c = _dyld_image_count();
    if (c == gExtScanCount) return;
    gExtScanCount = c;
    BOOL added = NO;
    for (uint32_t i = 0; i < c; i++) {
        const char *nm = _dyld_get_image_name(i);
        if (!nm) continue;
        NSString *full = [NSString stringWithUTF8String:nm];
        NSString *key = full.lastPathComponent.lowercaseString;
        if (!key.length || ![gExtDylibKeys containsObject:key] || [gExtFoundNames containsObject:key]) continue;
        const void *hdr = _dyld_get_image_header(i);
        if (!hdr) continue;
        NSMutableSet *out = [NSMutableSet set];
        AACExtScanImage((const AACExtMH *)hdr, out);
        [gExtFoundNames addObject:key];
        for (NSString *str in out) {
            if ([gExtSet containsObject:str]) continue;
            [gExtSet addObject:str];
            NSUInteger n = 0;
            NSRegularExpression *re = AACExtMakeFmt(str, &n);
            if (re) [gExtFmt addObject:@{ @"src": str, @"re": re, @"n": @(n) }];
        }
        added = YES;
    }
    if (!added) return;
    [gExtFmt sortUsingComparator:^NSComparisonResult(NSDictionary *x, NSDictionary *y) {
        NSUInteger la = [x[@"src"] length], lb = [y[@"src"] length];
        if (la != lb) return la > lb ? NSOrderedAscending : NSOrderedDescending;
        return NSOrderedSame;
    }];
    AACExtRebuildSub();
    [gExtMemo removeAllObjects];
    [gExtMiss removeAllObjects];
    AACExtAutoSoon();
}

static void AACExtKick(void);
static void AACExtPatchAll(void);

// Chuỗi đang hiện trên màn hình: đưa lên đầu hàng đợi để dịch ngay (không phải chờ phần dịch trước ở nền).
static void AACExtEnqueue(NSString *s) {
    if (!s.length || s.length > 600) return;
    @synchronized (AACExtLock()) {
        if (gExtUser[s] || gExtCache[s]) return;
        NSNumber *f = gExtFailed[s];
        if (f && CFAbsoluteTimeGetCurrent() - f.doubleValue < 30) return;
        if ([gExtQueued containsObject:s]) {
            NSUInteger at = [gExtQueue indexOfObject:s];
            if (at != NSNotFound && at > 0) {
                [gExtQueue removeObjectAtIndex:at];
                [gExtQueue insertObject:s atIndex:0];
            }
        } else {
            if (gExtQueue.count >= 9000) {
                [gExtQueued removeObject:gExtQueue.lastObject];
                [gExtQueue removeLastObject];
            }
            [gExtQueued addObject:s];
            [gExtQueue insertObject:s atIndex:0];
        }
    }
    AACExtKick();
}

// Dịch trước ở nền: xếp cuối hàng đợi.
static void AACExtEnqueueLow(NSString *s) {
    if (!s.length || s.length > 600) return;
    @synchronized (AACExtLock()) {
        if (gExtUser[s] || gExtCache[s] || [gExtQueued containsObject:s] || gExtQueue.count >= 9000) return;
        NSNumber *f = gExtFailed[s];
        if (f && CFAbsoluteTimeGetCurrent() - f.doubleValue < 30) return;
        [gExtQueued addObject:s];
        [gExtQueue addObject:s];
    }
    AACExtKick();
}

static void AACExtFlush(void);

static void AACExtKick(void) {
    @synchronized (AACExtLock()) {
        if (gExtFlushPending || gExtInFlight >= AAC_EXT_MAX_INFLIGHT || !gExtQueue.count) return;
        gExtFlushPending = YES;
    }
    // gom các chuỗi xuất hiện cùng lúc vào một yêu cầu, rồi gửi gần như ngay lập tức
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.05 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ AACExtFlush(); });
}

static void AACExtScheduleRefresh(void);

// ---------------------------------------------------------------- Yandex Translate (không cần khoá)
static NSString *AACExtUCID(void) {
    static NSString *u;
    static dispatch_once_t t;
    dispatch_once(&t, ^{
        u = [[NSUUID.UUID.UUIDString stringByReplacingOccurrencesOfString:@"-" withString:@""] lowercaseString];
    });
    return u;
}

static void AACExtYandexRun(NSArray<NSString *> *chunk, void (^done)(NSDictionary *table, NSString *err)) {
    NSMutableArray<NSArray<NSString *> *> *phs = [NSMutableArray array];
    NSMutableString *body = [NSMutableString stringWithString:@"lang=vi&format=text"];
    for (NSString *s in chunk) {
        NSMutableArray<NSString *> *ph = [NSMutableArray array];
        NSString *p = AACLangProtect(s, ph);
        [phs addObject:ph];
        [body appendFormat:@"&text=%@", AACLangEncode(p)];
    }
    NSString *us = [NSString stringWithFormat:@"https://translate.yandex.net/api/v1/tr.json/translate?id=%@-0-0&srv=android", AACExtUCID()];
    NSURL *url = [NSURL URLWithString:us];
    if (!url) {
        dispatch_async(dispatch_get_main_queue(), ^{ done(nil, @"bad url"); });
        return;
    }
    NSMutableURLRequest *rq = [NSMutableURLRequest requestWithURL:url];
    rq.HTTPMethod = @"POST";
    rq.timeoutInterval = 20;
    [rq setValue:@"application/x-www-form-urlencoded; charset=UTF-8" forHTTPHeaderField:@"Content-Type"];
    rq.HTTPBody = [body dataUsingEncoding:NSUTF8StringEncoding];
    [[NSURLSession.sharedSession dataTaskWithRequest:rq completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
        NSMutableDictionary *out = [NSMutableDictionary dictionary];
        NSString *fail = nil;
        NSInteger st = [resp isKindOfClass:NSHTTPURLResponse.class] ? ((NSHTTPURLResponse *)resp).statusCode : 0;
        id json = nil;
        if (err) fail = err.localizedDescription;
        else if (st != 200) fail = [NSString stringWithFormat:@"HTTP %ld", (long)st];
        else json = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
        NSArray *texts = nil;
        if (!fail) {
            if ([json isKindOfClass:NSDictionary.class]) {
                id code = ((NSDictionary *)json)[@"code"];
                id tx = ((NSDictionary *)json)[@"text"];
                if ([code respondsToSelector:@selector(integerValue)] && [code integerValue] == 200 && [tx isKindOfClass:NSArray.class]) texts = tx;
            }
            if (!texts || texts.count != chunk.count) fail = @"bad response";
        }
        if (!fail) {
            for (NSUInteger i = 0; i < chunk.count; i++) {
                id item = texts[i];
                if (![item isKindOfClass:NSString.class] || ![(NSString *)item length]) continue;
                NSString *r = AACLangRestore(item, phs[i]);
                if (r.length && AACLangPercentCount(r) == AACLangPercentCount(chunk[i])) out[chunk[i]] = r;
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{ done(fail ? nil : out, fail); });
    }] resume];
}

// ---------------------------------------------------------------- Bing / Microsoft Translator (không cần khoá)
// Lấy mã truy cập miễn phí của trình dịch Microsoft Edge (dùng chung máy dịch với Bing Translator),
// mã có hạn khoảng 10 phút nên được lưu lại 8 phút rồi xin mã mới.
static NSString *gExtBingTok;
static CFAbsoluteTime gExtBingTokAt;

static NSString *AACExtBingUA(void) {
    return @"Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1 EdgiOS/120.0.2210.150";
}

static void AACExtBingToken(BOOL force, void (^done)(NSString *tok)) {
    NSString *cur = nil;
    @synchronized (AACExtLock()) {
        if (!force && gExtBingTok.length && CFAbsoluteTimeGetCurrent() - gExtBingTokAt < 480) cur = gExtBingTok;
    }
    if (cur) { done(cur); return; }
    NSURL *url = [NSURL URLWithString:@"https://edge.microsoft.com/translate/auth"];
    if (!url) { done(nil); return; }
    NSMutableURLRequest *rq = [NSMutableURLRequest requestWithURL:url];
    rq.timeoutInterval = 15;
    [rq setValue:AACExtBingUA() forHTTPHeaderField:@"User-Agent"];
    [[NSURLSession.sharedSession dataTaskWithRequest:rq completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
        NSInteger st = [resp isKindOfClass:NSHTTPURLResponse.class] ? ((NSHTTPURLResponse *)resp).statusCode : 0;
        NSString *tok = nil;
        if (!err && st == 200 && data.length && data.length < 8192) {
            tok = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
            tok = [tok stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
            if (tok.length < 20 || [tok rangeOfString:@" "].location != NSNotFound || [tok hasPrefix:@"<"] || [tok hasPrefix:@"{"]) tok = nil;
        }
        if (tok) {
            @synchronized (AACExtLock()) {
                gExtBingTok = tok;
                gExtBingTokAt = CFAbsoluteTimeGetCurrent();
            }
        }
        done(tok);
    }] resume];
}

static void AACExtBingRun(NSArray<NSString *> *chunk, BOOL retried, void (^done)(NSDictionary *table, NSString *err)) {
    AACExtBingToken(retried, ^(NSString *tok) {
        if (!tok.length) {
            dispatch_async(dispatch_get_main_queue(), ^{ done(nil, @"bing auth"); });
            return;
        }
        NSMutableArray<NSArray<NSString *> *> *phs = [NSMutableArray array];
        NSMutableArray *items = [NSMutableArray array];
        for (NSString *s in chunk) {
            NSMutableArray<NSString *> *ph = [NSMutableArray array];
            NSString *p = AACLangProtect(s, ph);
            [phs addObject:ph];
            [items addObject:@{ @"Text": p ?: @"" }];
        }
        NSData *body = [NSJSONSerialization dataWithJSONObject:items options:0 error:nil];
        NSURL *url = [NSURL URLWithString:@"https://api-edge.cognitive.microsofttranslator.com/translate?api-version=3.0&to=vi"];
        if (!body || !url) {
            dispatch_async(dispatch_get_main_queue(), ^{ done(nil, @"bad request"); });
            return;
        }
        NSMutableURLRequest *rq = [NSMutableURLRequest requestWithURL:url];
        rq.HTTPMethod = @"POST";
        rq.timeoutInterval = 20;
        [rq setValue:@"application/json; charset=UTF-8" forHTTPHeaderField:@"Content-Type"];
        [rq setValue:[@"Bearer " stringByAppendingString:tok] forHTTPHeaderField:@"Authorization"];
        [rq setValue:AACExtBingUA() forHTTPHeaderField:@"User-Agent"];
        rq.HTTPBody = body;
        [[NSURLSession.sharedSession dataTaskWithRequest:rq completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
            NSInteger st = [resp isKindOfClass:NSHTTPURLResponse.class] ? ((NSHTTPURLResponse *)resp).statusCode : 0;
            if (!err && (st == 401 || st == 403) && !retried) {
                AACExtBingRun(chunk, YES, done);   // mã hết hạn: xin mã mới rồi gửi lại một lần
                return;
            }
            NSMutableDictionary *out = [NSMutableDictionary dictionary];
            NSString *fail = nil;
            id json = nil;
            if (err) fail = err.localizedDescription;
            else if (st != 200) fail = [NSString stringWithFormat:@"HTTP %ld", (long)st];
            else json = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
            if (!fail && (![json isKindOfClass:NSArray.class] || [(NSArray *)json count] != chunk.count)) fail = @"bad response";
            if (!fail) {
                for (NSUInteger i = 0; i < chunk.count; i++) {
                    id it = ((NSArray *)json)[i];
                    if (![it isKindOfClass:NSDictionary.class]) continue;
                    id trs = ((NSDictionary *)it)[@"translations"];
                    if (![trs isKindOfClass:NSArray.class] || ![(NSArray *)trs count]) continue;
                    id first = [(NSArray *)trs firstObject];
                    if (![first isKindOfClass:NSDictionary.class]) continue;
                    id txt = ((NSDictionary *)first)[@"text"];
                    if (![txt isKindOfClass:NSString.class] || ![(NSString *)txt length]) continue;
                    NSString *r = AACLangRestore(txt, phs[i]);
                    if (r.length && AACLangPercentCount(r) == AACLangPercentCount(chunk[i])) out[chunk[i]] = r;
                }
            }
            dispatch_async(dispatch_get_main_queue(), ^{ done(fail ? nil : out, fail); });
        }] resume];
    });
}

// Gửi một nhóm chuỗi tới công cụ đã chọn. Chuỗi nào công cụ chính không dịch được thì tự dùng công cụ dự phòng
// (Yandex / Bing → Google; Google → Bing), nên hầu như luôn có bản dịch ngay trong lần đầu.
static void AACExtRunEngine(NSArray<NSString *> *chunk, void (^done)(NSDictionary *table, NSString *err)) {
    NSURL *gurl = [NSURL URLWithString:@"https://translate.googleapis.com/translate_a/t?client=gtx&sl=auto&tl=vi"];
    NSInteger engine = gExtEngine;
    void (^fallback)(NSDictionary *, NSString *) = ^(NSDictionary *pt, NSString *perr) {
        NSMutableArray<NSString *> *miss = [NSMutableArray array];
        for (NSString *s in chunk) {
            NSString *v = pt[s];
            if (![v isKindOfClass:NSString.class] || !v.length) [miss addObject:s];
        }
        if (!miss.count) { done(pt, nil); return; }
        NSMutableDictionary *merged = [NSMutableDictionary dictionaryWithDictionary:pt ?: @{}];
        if (engine == 0) {
            AACExtBingRun(miss, NO, ^(NSDictionary *bt, NSString *berr) {
                if (bt.count) [merged addEntriesFromDictionary:bt];
                done(merged.count ? merged : nil, merged.count ? nil : (perr ?: berr));
            });
        } else {
            AACLangRun(@[miss], 0, gurl, merged, ^(NSDictionary *gt, NSString *gerr) {
                NSDictionary *res = gt ?: merged;
                done(res.count ? res : nil, res.count ? nil : (gerr ?: perr));
            });
        }
    };
    if (engine == 1) {
        AACExtYandexRun(chunk, fallback);
    } else if (engine == 2) {
        AACExtBingRun(chunk, NO, fallback);
    } else {
        NSMutableDictionary *out = [NSMutableDictionary dictionary];
        AACLangRun(@[chunk], 0, gurl, out, fallback);
    }
}

static void AACExtFlush(void) {
    NSMutableArray<NSString *> *chunk = [NSMutableArray array];
    @synchronized (AACExtLock()) {
        gExtFlushPending = NO;
        if (gExtInFlight >= AAC_EXT_MAX_INFLIGHT || !gExtQueue.count) return;
        NSUInteger bytes = 0;
        while (gExtQueue.count && chunk.count < 20) {
            NSString *s = gExtQueue.firstObject;
            NSUInteger b = s.length * 3 + 8;
            if (chunk.count && bytes + b > 6000) break;
            [chunk addObject:s];
            bytes += b;
            [gExtQueue removeObjectAtIndex:0];
        }
        if (!chunk.count) return;
        gExtInFlight++;
    }
    void (^finish)(NSDictionary *, NSString *) = ^(NSDictionary *table, NSString *err) {
        BOOL any = NO;
        NSMutableArray<NSString *> *retry = [NSMutableArray array];
        @synchronized (AACExtLock()) {
            CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
            if (!gExtRetry) gExtRetry = [NSMutableDictionary dictionary];
            for (NSString *s in chunk) {
                [gExtQueued removeObject:s];
                NSString *t = table[s];
                if ([t isKindOfClass:NSString.class] && t.length) t = AACExtClean(t);
                if ([t isKindOfClass:NSString.class] && t.length && !([t isEqualToString:s] && AACExtHasForeign(s))) {
                    gExtCache[s] = t;
                    [gExtRetry removeObjectForKey:s];
                    any = YES;
                } else if (!table) {
                    // lỗi mạng / máy chủ: tự thử lại sau ít giây thay vì bắt người dùng mở lại màn hình
                    NSUInteger n = [gExtRetry[s] unsignedIntegerValue] + 1;
                    if (n <= 3) { gExtRetry[s] = @(n); [retry addObject:s]; }
                    else { [gExtRetry removeObjectForKey:s]; gExtFailed[s] = @(now); }
                } else {
                    gExtFailed[s] = @(now);
                }
            }
            if (gExtInFlight > 0) gExtInFlight--;
            if (any) {
                [gExtMemo removeAllObjects];
                [gExtMiss removeAllObjects];
            }
        }
        if (any) {
            AACExtSaveSoon();
            AACExtScheduleRefresh();
            AACExtPatchAll();
        }
        if (retry.count) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                for (NSString *rs in retry) AACExtEnqueue(rs);
            });
        }
        AACExtKick();
    };
    AACExtRunEngine(chunk, finish);
    AACExtKick();   // còn chuỗi trong hàng đợi thì gửi song song nhóm tiếp theo
}

// ---------------------------------------------------------------- vá chuỗi gốc của dylib (nguyên lý chính)
// Chữ Trung/Nhật/Hàn… trong một dylib là hằng NSString (CFString) nằm ở __DATA_CONST,__cfstring, mỗi mục 32 byte:
// { isa, flags, con trỏ tới UTF-16 trong __ustring, độ dài }. Dylib đưa thẳng hằng đó vào giao diện của ứng dụng
// (bộ cài đặt riêng, nhãn tự vẽ, CoreText…) nên chặn ở UILabel/UIButton… có thể bỏ sót. Ở đây ta đổi con trỏ + độ dài
// của chính hằng đó sang bản dịch, nên mọi nơi dùng hằng đều thấy tiếng Việt. Chỉ vá chuỗi đã có bản dịch.
// Chọn dylib cụ thể: vá chuỗi của các dylib đó. Chế độ “Tất cả”: vá cả ứng dụng (chỉ chuỗi đã có trong bộ nhớ dịch).

typedef struct { void *isa; uint64_t flags; const void *data; int64_t len; } AACCFStr;
typedef struct { AACCFStr *e; unichar *buf; int64_t n; } AACPatchItem;

#ifndef VM_PROT_COPY
#define VM_PROT_COPY ((vm_prot_t)0x10)
#endif

static BOOL AACExtSystemPath(NSString *p);

static BOOL AACExtSetProt(const void *base, unsigned long sz, vm_prot_t prot) {
    uintptr_t pg = (uintptr_t)getpagesize();
    uintptr_t s = (uintptr_t)base & ~(pg - 1);
    uintptr_t e = ((uintptr_t)base + sz + pg - 1) & ~(pg - 1);
    return vm_protect(mach_task_self(), (vm_address_t)s, (vm_size_t)(e - s), FALSE, prot) == KERN_SUCCESS;
}

static NSUInteger AACExtPatchSection(const AACExtMH *mh, const char *seg, BOOL lazy) {
    unsigned long sz = 0;
    uint8_t *base = getsectiondata(mh, seg, "__cfstring", &sz);
    if (!base || sz < sizeof(AACCFStr)) return 0;
    NSUInteger cnt = sz / sizeof(AACCFStr);
    if (cnt > 8192) cnt = 8192;
    AACPatchItem *items = (AACPatchItem *)calloc(cnt, sizeof(AACPatchItem));
    if (!items) return 0;
    NSUInteger np = 0;
    for (NSUInteger i = 0; i < cnt; i++) {
        AACCFStr *e = (AACCFStr *)base + i;
        if (!(e->flags & 0x10) || !e->data) continue;     // chỉ chuỗi UTF-16
        int64_t len = e->len;
        if (len < (lazy ? 1 : 5) || len > 600) continue;   // dylib riêng: cụm ngắn để nguyên (dịch qua hook theo cả câu); chế độ “Tất cả”: vá mọi chuỗi
        if (lazy) {   // chế độ “tất cả”: lọc nhanh bằng C trước khi tạo NSString
            const unichar *cp = (const unichar *)e->data;
            BOOL f = NO;
            for (int64_t k = 0; k < len; k++) { if (cp[k] >= 0x0400) { f = YES; break; } }
            if (!f) continue;
        }
        NSNumber *key = @((uintptr_t)e);
        @synchronized (AACExtLock()) { if ([gExtPatched containsObject:key]) continue; }
        NSString *s = [[NSString alloc] initWithCharacters:(const unichar *)e->data length:(NSUInteger)len];
        if (!s.length || !AACExtHasForeign(s)) continue;
        NSString *t = nil;
        @synchronized (AACExtLock()) { t = gExtUser[s] ?: gExtCache[s]; }
        if (!t.length) { if (!lazy) AACExtEnqueue(s); continue; }
        t = AACExtCap(t);
        if (!t.length || t.length > 1200 || [t isEqualToString:s]) continue;
        if (AACLangPercentCount(t) != AACLangPercentCount(s)) continue;
        NSUInteger n = t.length;
        unichar *buf = (unichar *)malloc((n + 1) * sizeof(unichar));
        if (!buf) continue;
        [t getCharacters:buf range:NSMakeRange(0, n)];
        buf[n] = 0;
        items[np].e = e;
        items[np].buf = buf;
        items[np].n = (int64_t)n;
        np++;
    }
    NSUInteger done = 0;
    if (np) {
        BOOL isConst = strcmp(seg, "__DATA_CONST") == 0;
        BOOL ok = isConst ? AACExtSetProt(base, sz, VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY) : YES;
        if (ok) {
            for (NSUInteger k = 0; k < np; k++) {
                AACCFStr *e = items[k].e;
                // luôn để (con trỏ, độ dài) hợp lệ ở mọi thời điểm cho luồng khác đang đọc
                if (items[k].n > e->len) {
                    e->data = items[k].buf;
                    __sync_synchronize();
                    e->len = items[k].n;
                } else {
                    e->len = items[k].n;
                    __sync_synchronize();
                    e->data = items[k].buf;
                }
                @synchronized (AACExtLock()) { [gExtPatched addObject:@((uintptr_t)e)]; }
                done++;
            }
            if (isConst) AACExtSetProt(base, sz, VM_PROT_READ);
        } else {
            for (NSUInteger k = 0; k < np; k++) free(items[k].buf);
        }
    }
    free(items);
    return done;
}

static NSUInteger AACExtPatchImage(const AACExtMH *mh, BOOL lazy) {
    NSUInteger c = AACExtPatchSection(mh, "__DATA_CONST", lazy);
    c += AACExtPatchSection(mh, "__DATA", lazy);
    return c;
}

static void AACExtPatchAll(void) {
    if (!gExtOn || !gExtPatchSrc || !gExtPatched) return;
    if (!NSThread.isMainThread) {
        dispatch_async(dispatch_get_main_queue(), ^{ AACExtPatchAll(); });
        return;
    }
    BOOL all = gExtDylibKeys.count == 0;
    if (all) {   // “Tất cả chữ ngoại ngữ”: vá cả ứng dụng, giới hạn tần suất
        static CFAbsoluteTime last;
        CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
        if (now - last < 2.0) {
            if (!gExtPatchTrail) {
                gExtPatchTrail = YES;
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    gExtPatchTrail = NO;
                    AACExtPatchAll();
                });
            }
            return;
        }
        last = now;
    }
    @try {
        NSString *me = nil;
        if (all) {
            Dl_info di;
            memset(&di, 0, sizeof di);
            if (dladdr((const void *)&AACExtHasForeign, &di) && di.dli_fname) me = [NSString stringWithUTF8String:di.dli_fname];
        }
        uint32_t c = _dyld_image_count();
        for (uint32_t i = 0; i < c; i++) {
            const char *nm = _dyld_get_image_name(i);
            if (!nm) continue;
            NSString *path = [NSString stringWithUTF8String:nm];
            if (!path.length) continue;
            if (all) {
                if (AACExtSystemPath(path) || (me && [path isEqualToString:me])) continue;
            } else {
                NSString *key = path.lastPathComponent.lowercaseString;
                if (!key.length || ![gExtDylibKeys containsObject:key]) continue;
            }
            const void *hdr = _dyld_get_image_header(i);
            if (hdr) AACExtPatchImage((const AACExtMH *)hdr, all);
        }
    } @catch (__unused id x) {}
}

static void AACExtPatchAllSoon(void) {
    dispatch_async(dispatch_get_main_queue(), ^{ AACExtPatchAll(); });
}

static void AACExtImageAdded(const struct mach_header *mh, intptr_t slide) {
    if (!gExtOn || !gExtPatchSrc) return;
    if (!__sync_bool_compare_and_swap(&gExtPatchPending, 0, 1)) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        gExtPatchPending = 0;
        AACExtPatchAll();
    });
}

// gọi khi đang giữ khoá
static NSString *AACExtApplyFmt(NSDictionary *f, NSString *d) {
    NSRegularExpression *re = f[@"re"];
    NSTextCheckingResult *m = [re firstMatchInString:d options:0 range:NSMakeRange(0, d.length)];
    if (!m) return nil;
    NSString *src = f[@"src"];
    NSString *t = gExtUser[src] ?: gExtCache[src];
    if (!t.length) { AACExtEnqueue(src); return nil; }
    t = AACExtCap(t);
    NSUInteger n = [f[@"n"] unsignedIntegerValue];
    if (m.numberOfRanges < n + 1) return nil;
    NSMutableString *out = [NSMutableString string];
    NSUInteger last = 0, gi = 1;
    for (NSTextCheckingResult *x in [AACExtSpecRE() matchesInString:t options:0 range:NSMakeRange(0, t.length)]) {
        [out appendString:[t substringWithRange:NSMakeRange(last, x.range.location - last)]];
        if ([[t substringWithRange:x.range] isEqualToString:@"%%"]) {
            [out appendString:@"%"];
        } else {
            if (gi > n) return nil;
            NSRange gr = [m rangeAtIndex:gi++];
            if (gr.location != NSNotFound) [out appendString:[d substringWithRange:gr]];
        }
        last = NSMaxRange(x.range);
    }
    [out appendString:[t substringFromIndex:last]];
    if (gi != n + 1) return nil;
    return out;
}

// gọi khi đang giữ khoá
// Thay từng cụm ngoại ngữ đã biết bằng bản dịch. Cụm được ghép vào câu có khoảng trắng đúng chỗ,
// chữ đầu in thường nếu nằm giữa câu; chữ đầu câu viết hoa ở bước cuối.
static NSString *AACExtSubst(NSString *d) {
    NSMutableString *r = nil;
    NSCharacterSet *ws = NSCharacterSet.whitespaceAndNewlineCharacterSet;
    for (NSString *k in gExtSub) {
        NSString *cur = r ?: d;
        if ([cur rangeOfString:k].location == NSNotFound) continue;
        NSString *t = gExtUser[k] ?: gExtCache[k];
        if (!t.length) { AACExtEnqueue(k); continue; }
        t = AACExtClean(t);
        if (!t.length) continue;
        if (!r) r = [d mutableCopy];
        NSUInteger from = 0;
        while (from < r.length) {
            NSRange f = [r rangeOfString:k options:0 range:NSMakeRange(from, r.length - from)];
            if (f.location == NSNotFound) break;
            NSString *ins = t;
            if (f.location > 0) {
                BOOL glueL = AACExtGlueNeeded([r characterAtIndex:f.location - 1]);
                NSUInteger q = f.location;
                while (q > 0 && [ws characterIsMember:[r characterAtIndex:q - 1]]) q--;
                if (q > 0) {
                    unichar pc = [r characterAtIndex:q - 1];
                    BOOL stop = (pc == '.' || pc == '!' || pc == '?' || pc == ':' || pc == 0x2026 ||
                                 pc == 0x3002 || pc == 0xFF01 || pc == 0xFF1F || pc == 0xFF1A);
                    if (!stop) ins = AACExtMidCase(ins);
                }
                if (glueL) ins = [@" " stringByAppendingString:ins];
            }
            NSUInteger endLoc = NSMaxRange(f);
            if (endLoc < r.length && AACExtGlueNeeded([r characterAtIndex:endLoc])) ins = [ins stringByAppendingString:@" "];
            [r replaceCharactersInRange:f withString:ins];
            from = f.location + ins.length;
        }
    }
    if (!r) return nil;
    return AACExtCap([r copy]);
}

static NSString *AACExtResolve(NSString *s) {
    @synchronized (AACExtLock()) {
        NSString *u = gExtUser[s];
        if (u.length) return AACExtCap(u);
        NSString *memo = gExtMemo[s];
        if (memo) return memo;
        if ([gExtMiss containsObject:s]) return nil;
        AACExtEnsureScan();
        BOOL dm = gExtDylibs.count > 0 && !gExtApp;   // Dịch ứng dụng: dịch mọi chuỗi, không chỉ chuỗi của dylib đã chọn
        NSString *r = nil;
        if (dm) {
            if ([gExtSet containsObject:s] || [gExtLearn containsObject:s]) {
                NSString *t = gExtCache[s];
                if (t.length) return AACExtCap(t);
                AACExtEnqueue(s);
                return nil;
            }
            for (NSDictionary *f in gExtFmt) {
                r = AACExtApplyFmt(f, s);
                if (r) break;
            }
        } else {
            NSString *t = gExtCache[s];
            if (t.length) return AACExtCap(t);
            AACExtEnqueue(s);
        }
        if (!r) {
            r = AACExtSubst(s);
        } else if (AACExtHasForeign(r)) {
            NSString *r2 = AACExtSubst(r);
            if (r2.length) r = r2;
        }
        if (r) {
            if (gExtMemo.count > 3000) [gExtMemo removeAllObjects];
            gExtMemo[s] = r;
        } else if (dm) {
            if (gExtMiss.count > 3000) [gExtMiss removeAllObjects];
            [gExtMiss addObject:s];
        }
        return r;
    }
}

static NSString *AACExtTr(NSString *s) {
    if (!gExtOn || ![s isKindOfClass:NSString.class] || s.length == 0 || s.length > 600) return s;
    if (!AACExtNeeds(s) || AACExtOwnText(s)) return s;
    @try {
        NSString *r = AACExtResolve(s);
        return r.length ? r : s;
    } @catch (__unused id x) {
        return s;
    }
}

static NSAttributedString *AACExtTrAttr(NSAttributedString *a) {
    if (!a.length) return a;
    NSString *s = a.string;
    if (!AACExtNeeds(s) || [s containsString:@"\uFFFC"]) return a;
    NSString *t = AACExtTr(s);
    if (!t || [t isEqualToString:s]) return a;
    NSDictionary *at = [a attributesAtIndex:0 effectiveRange:NULL];
    return [[NSAttributedString alloc] initWithString:t attributes:at];
}

// ---------------------------------------------------------------- cấu hình nội dung ô (UIListContentConfiguration)
// Hàng bảng / tiêu đề nhóm / chân nhóm dùng UIListContentConfiguration không đi qua UILabel nên cần dịch riêng.

static Class AACExtListCfgClass(void) {
    static Class c;
    static dispatch_once_t t;
    dispatch_once(&t, ^{ c = NSClassFromString(@"UIListContentConfiguration"); });
    return c;
}

static id AACExtTrConfig(id cfg) {
    if (!gExtOn || !cfg) return cfg;
    Class lc = AACExtListCfgClass();
    if (!lc || ![cfg isKindOfClass:lc]) return cfg;
    @try {
        id cc = nil;
        for (NSString *k in @[@"text", @"secondaryText"]) {
            id t = [cfg valueForKey:k];
            if ([t isKindOfClass:NSString.class] && AACExtNeeds(t)) {
                NSString *r = AACExtTr(t);
                if (r.length && ![r isEqualToString:t]) {
                    if (!cc) cc = [cfg copy];
                    [cc setValue:r forKey:k];
                }
            }
        }
        for (NSString *k in @[@"attributedText", @"secondaryAttributedText"]) {
            id t = [cfg valueForKey:k];
            if ([t isKindOfClass:NSAttributedString.class]) {
                NSAttributedString *r = AACExtTrAttr((NSAttributedString *)t);
                if (r && r != t) {
                    if (!cc) cc = [cfg copy];
                    [cc setValue:r forKey:k];
                }
            }
        }
        return cc ?: cfg;
    } @catch (__unused id x) {
        return cfg;
    }
}

// ---------------------------------------------------------------- chữ thuộc giao diện của dylib đã chọn
// Chữ hiển thị trong màn hình do một dylib đã chọn tạo ra (nhận biết qua lớp view / view controller /
// dataSource thuộc ảnh Mach-O của dylib đó) được dịch kể cả khi chuỗi không nằm trong vùng chuỗi tĩnh
// của dylib (chuỗi ghép động, đọc từ tệp cấu hình, chuỗi mã hoá...).

static BOOL AACExtClassSelected(Class c) {
    if (!c) return NO;
    NSSet *keys = gExtDylibKeys;
    if (!keys.count) return NO;
    @synchronized (AACExtLock()) {
        if (!gExtClsMemo) {
            gExtClsMemo = [NSMapTable mapTableWithKeyOptions:NSPointerFunctionsOpaqueMemory | NSPointerFunctionsOpaquePersonality
                                                valueOptions:NSPointerFunctionsStrongMemory];
        }
        NSNumber *m = [gExtClsMemo objectForKey:(id)c];
        if (m) return m.boolValue;
        BOOL r = NO;
        const char *img = class_getImageName(c);
        if (img) {
            NSString *key = [NSString stringWithUTF8String:img].lastPathComponent.lowercaseString;
            r = key.length && [keys containsObject:key];
        }
        [gExtClsMemo setObject:@(r) forKey:(id)c];
        return r;
    }
}

static BOOL AACExtViewOwnedBySelected(UIView *v) {
    if (!gExtDylibKeys.count) return NO;
    UIResponder *r = v;
    int depth = 0;
    while (r && depth++ < 48) {
        if (AACExtClassSelected(object_getClass(r))) return YES;
        id ds = nil, dg = nil;
        if ([r isKindOfClass:UITableView.class]) {
            ds = ((UITableView *)r).dataSource;
            dg = ((UITableView *)r).delegate;
        } else if ([r isKindOfClass:UICollectionView.class]) {
            ds = ((UICollectionView *)r).dataSource;
            dg = ((UICollectionView *)r).delegate;
        }
        if (ds && AACExtClassSelected(object_getClass(ds))) return YES;
        if (dg && AACExtClassSelected(object_getClass(dg))) return YES;
        if ([r isKindOfClass:UIViewController.class]) return NO;
        r = r.nextResponder;
    }
    return NO;
}

// gọi khi đang giữ khoá: chuỗi này là bản dịch do chính tính năng này tạo ra
static BOOL AACExtIsOwnTranslation(NSString *s) {
    static NSSet *vals;
    static NSUInteger stamp = NSNotFound;
    NSUInteger now = gExtCache.count * 100003u + gExtUser.count;
    if (now != stamp) {
        NSMutableSet *m = [NSMutableSet setWithArray:gExtCache.allValues];
        [m addObjectsFromArray:gExtUser.allValues];
        vals = m;
        stamp = now;
    }
    return [vals containsObject:s];
}

// Ghi nhớ chuỗi do dylib đã chọn đặt lên giao diện lúc chạy (chuỗi mã hoá / ghép động / không nằm trong vùng chuỗi tĩnh).
// Lần sau chuỗi này được coi như chuỗi tĩnh của dylib (kể cả ở nơi không nhận ra được nguồn gốc).
static void AACExtLearnAdd(NSString *s) {
    BOOL kick = NO;
    @synchronized (AACExtLock()) {
        if (!gExtLearn || gExtLearn.count >= 4000) return;
        if ([gExtLearn containsObject:s] || [gExtSet containsObject:s]) return;
        [gExtLearn addObject:s];
        if (!gExtLearnPending) { gExtLearnPending = YES; kick = YES; }
    }
    AACExtSaveSoon();
    if (!kick) return;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.6 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        @synchronized (AACExtLock()) {
            gExtLearnPending = NO;
            AACExtRebuildSub();
            [gExtMemo removeAllObjects];
            [gExtMiss removeAllObjects];
        }
    });
}

// Dịch bắt buộc (chuỗi thuộc giao diện của dylib đã chọn). Trả nil nếu chưa có bản dịch (đã xếp hàng dịch).
static NSString *AACExtResolveForced(NSString *s) {
    if (!s.length || s.length > 600) return nil;
    BOOL foreign = AACExtHasForeign(s);
    if (!foreign && !AACExtLatinPhrase(s)) return nil;
    if (AACExtOwnText(s)) return nil;
    @synchronized (AACExtLock()) {
        NSString *u = gExtUser[s];
        if (u.length) return AACExtCap(u);
        NSString *t = gExtCache[s];
        if (t.length) { AACExtLearnAdd(s); return AACExtCap(t); }
        if (!foreign && AACExtIsOwnTranslation(s)) return nil;
        AACExtLearnAdd(s);
        AACExtEnqueue(s);
    }
    return nil;
}

// Dự phòng cho UILabel mà đường đặt chữ không đi qua các hook (ô bảng, tiêu đề nhóm, nhãn của dylib...).
static void AACExtFixLabel(UILabel *lb) {
    if (!gExtOn || !lb) return;
    @try {
        NSString *s = lb.text;
        if (![s isKindOfClass:NSString.class] || !s.length || s.length > 600) return;
        NSString *t = nil;
        if (AACExtNeeds(s)) t = AACExtTr(s);
        if ((!t.length || [t isEqualToString:s] || AACExtHasForeign(t)) && gExtDylibKeys.count) {
            if ((AACExtHasForeign(s) || AACExtLatinPhrase(s)) && AACExtViewOwnedBySelected(lb)) {
                NSString *f = AACExtResolveForced(s);
                if (f.length) t = f;
                else if (t.length && AACExtHasForeign(t)) t = nil;
            }
        }
        if (!t.length || [t isEqualToString:s]) return;
        NSAttributedString *a = lb.attributedText;
        if (!a.length || [a.string containsString:@"\uFFFC"]) return;
        lb.attributedText = [[NSAttributedString alloc] initWithString:t attributes:[a attributesAtIndex:0 effectiveRange:NULL]];
    } @catch (__unused id x) {}
}

// ---------------------------------------------------------------- dịch sâu: nhận diện nguồn gốc lời gọi
// Chữ do dylib đã chọn đặt vào UIKit được nhận ra qua ảnh Mach-O của nơi gọi (địa chỉ trả về), nên dịch được
// cả chuỗi mã hoá / ghép động / chuỗi Swift nhỏ không nằm trong vùng chuỗi tĩnh của dylib.

static const void *gExtAddrBase[48];
static uint8_t gExtAddrVal[48];
static uint32_t gExtAddrCnt;
static uint32_t gExtAddrSeen;
static uint32_t gExtAddrGen;

static BOOL AACExtAddrSelected(const void *addr) {
    if (!addr || !gExtDylibKeys.count) return NO;
#if defined(__arm64e__) && __has_include(<ptrauth.h>)
    addr = ptrauth_strip(addr, ptrauth_key_return_address);
#endif
    Dl_info di;
    memset(&di, 0, sizeof di);
    if (!dladdr(addr, &di) || !di.dli_fbase) return NO;
    @synchronized (AACExtLock()) {
        if (gExtAddrSeen != gExtAddrGen) { gExtAddrSeen = gExtAddrGen; gExtAddrCnt = 0; }
        for (uint32_t i = 0; i < gExtAddrCnt; i++) {
            if (gExtAddrBase[i] == di.dli_fbase) return gExtAddrVal[i] != 0;
        }
    }
    BOOL r = NO;
    if (di.dli_fname) {
        NSString *path = [NSString stringWithUTF8String:di.dli_fname];
        NSString *key = path.lastPathComponent.lowercaseString;
        NSSet *keys = gExtDylibKeys;
        r = key.length && [keys containsObject:key];
    }
    @synchronized (AACExtLock()) {
        if (gExtAddrCnt < 48) {
            gExtAddrBase[gExtAddrCnt] = di.dli_fbase;
            gExtAddrVal[gExtAddrCnt] = r ? 1 : 0;
            gExtAddrCnt++;
        }
    }
    return r;
}

static BOOL AACExtOwnerSelected(id owner) {
    if (!owner) return NO;
    if ([owner isKindOfClass:UIView.class]) {
        UIView *v = (UIView *)owner;
        if (!v.superview) return NO;
        return AACExtViewOwnedBySelected(v);
    }
    if ([owner isKindOfClass:UIViewController.class]) return AACExtClassSelected(object_getClass(owner));
    return NO;
}

static BOOL AACExtOrigin(id owner, const void *ra) {
    if (!gExtDylibKeys.count) return NO;
    return AACExtAddrSelected(ra) || AACExtOwnerSelected(owner);
}


static id AACExtArg(id a) {
    if (!gExtOn || !a) return a;
    if ([a isKindOfClass:NSString.class]) return AACExtTr((NSString *)a);
    if ([a isKindOfClass:NSAttributedString.class]) return AACExtTrAttr((NSAttributedString *)a);
    return AACExtTrConfig(a);
}

// Ghi nhớ view đã nhận chuỗi của dylib nhưng chưa có bản dịch: sẽ được dịch lại khi bản dịch về.
static void AACExtPendAdd(id owner) {
    if (![owner isKindOfClass:UIView.class]) return;
    @synchronized (AACExtLock()) {
        if (!gExtPend) gExtPend = [NSMutableArray array];
        if (gExtPend.count >= 300) [gExtPend removeObjectAtIndex:0];
        AACWeak *w = [AACWeak new];
        w.obj = owner;
        [gExtPend addObject:w];
    }
}

static NSAttributedString *AACExtForcedAttr(NSAttributedString *a) {
    if (!a.length || a.length > 600) return a;
    NSString *s = a.string;
    if ([s containsString:@"\uFFFC"]) return a;
    NSString *t = AACExtResolveForced(s);
    if (!t.length || [t isEqualToString:s]) return a;
    return [[NSAttributedString alloc] initWithString:t attributes:[a attributesAtIndex:0 effectiveRange:NULL]];
}

static id AACExtForcedConfig(id cfg) {
    Class lc = AACExtListCfgClass();
    if (!lc || ![cfg isKindOfClass:lc]) return cfg;
    @try {
        id cc = nil;
        for (NSString *k in @[@"text", @"secondaryText"]) {
            id t = [cfg valueForKey:k];
            if ([t isKindOfClass:NSString.class] && [(NSString *)t length]) {
                NSString *r = AACExtResolveForced((NSString *)t);
                if (r.length && ![r isEqualToString:t]) {
                    if (!cc) cc = [cfg copy];
                    [cc setValue:r forKey:k];
                }
            }
        }
        for (NSString *k in @[@"attributedText", @"secondaryAttributedText"]) {
            id t = [cfg valueForKey:k];
            if ([t isKindOfClass:NSAttributedString.class]) {
                NSAttributedString *r = AACExtForcedAttr((NSAttributedString *)t);
                if (r != t) {
                    if (!cc) cc = [cfg copy];
                    [cc setValue:r forKey:k];
                }
            }
        }
        return cc ?: cfg;
    } @catch (__unused id x) {
        return cfg;
    }
}

// Như AACExtArg nhưng có thêm nhánh “dịch bắt buộc” khi chữ đến từ dylib đã chọn
// (nơi gọi thuộc dylib đó, hoặc view/controller thuộc giao diện của dylib đó).
static id AACExtArgX(id a, id owner, const void *ra) {
    id r = AACExtArg(a);
    if (!gExtOn || !a || !gExtDylibKeys.count) return r;
    if (r != a) {
        // Mới thay được một phần (còn sót chữ ngoại ngữ): với chữ của dylib đã chọn thì dịch trọn câu,
        // chưa có bản dịch thì giữ nguyên câu gốc, không hiện câu nửa Trung nửa Việt.
        @try {
            if ([a isKindOfClass:NSString.class] && [r isKindOfClass:NSString.class]) {
                NSString *s0 = (NSString *)a;
                if (s0.length && s0.length <= 600 && AACExtHasForeign((NSString *)r) && AACExtOrigin(owner, ra)) {
                    NSString *t0 = AACExtResolveForced(s0);
                    if (t0.length) return t0;
                    AACExtPendAdd(owner);
                    return a;
                }
            } else if ([a isKindOfClass:NSAttributedString.class] && [r isKindOfClass:NSAttributedString.class]) {
                NSAttributedString *at0 = (NSAttributedString *)a;
                if (at0.length && at0.length <= 600 && ![at0.string containsString:@"\uFFFC"] &&
                    AACExtHasForeign(((NSAttributedString *)r).string) && AACExtOrigin(owner, ra)) {
                    NSAttributedString *n0 = AACExtForcedAttr(at0);
                    if (n0 != at0) return n0;
                    AACExtPendAdd(owner);
                    return a;
                }
            }
        } @catch (__unused id x) {}
        return r;
    }
    @try {
        if ([a isKindOfClass:NSString.class]) {
            NSString *s = (NSString *)a;
            if (!s.length || s.length > 600) return a;
            if (!(AACExtHasForeign(s) || AACExtLatinPhrase(s))) return a;
            if (!AACExtOrigin(owner, ra)) return a;
            NSString *t = AACExtResolveForced(s);
            if (t.length) return t;
            AACExtPendAdd(owner);
            return a;
        }
        if ([a isKindOfClass:NSAttributedString.class]) {
            NSAttributedString *at = (NSAttributedString *)a;
            NSString *s = at.string;
            if (!s.length || s.length > 600 || [s containsString:@"\uFFFC"]) return a;
            if (!(AACExtHasForeign(s) || AACExtLatinPhrase(s))) return a;
            if (!AACExtOrigin(owner, ra)) return a;
            NSAttributedString *n = AACExtForcedAttr(at);
            if (n != at) return n;
            AACExtPendAdd(owner);
            return a;
        }
        Class lc = AACExtListCfgClass();
        if (lc && [a isKindOfClass:lc] && AACExtOrigin(owner, ra)) return AACExtForcedConfig(a);
    } @catch (__unused id x) {}
    return a;
}


// ---------------------------------------------------------------- hooks

#define AAC_EXT_H1(NAME) \
static IMP orig_ext_##NAME; \
static void new_ext_##NAME(id self, SEL _cmd, id a) { \
    id r = AACExtArgX(a, self, __builtin_return_address(0)); \
    if (orig_ext_##NAME) ((void (*)(id, SEL, id))orig_ext_##NAME)(self, _cmd, r); \
}

#define AAC_EXT_H2(NAME) \
static IMP orig_ext_##NAME; \
static void new_ext_##NAME(id self, SEL _cmd, id a, NSUInteger b) { \
    id r = AACExtArgX(a, self, __builtin_return_address(0)); \
    if (orig_ext_##NAME) ((void (*)(id, SEL, id, NSUInteger))orig_ext_##NAME)(self, _cmd, r, b); \
}

AAC_EXT_H1(lblText)
AAC_EXT_H1(lblAttr)
AAC_EXT_H2(btnTitle)
AAC_EXT_H2(btnAttr)
AAC_EXT_H1(tfPh)
AAC_EXT_H1(tfAttrPh)
AAC_EXT_H1(navTitle)
AAC_EXT_H1(barTitle)
AAC_EXT_H1(vcTitle)
AAC_EXT_H1(alertMsg)
AAC_EXT_H2(segTitle)
AAC_EXT_H1(lcText)
AAC_EXT_H1(lcSec)
AAC_EXT_H1(lcAttr)
AAC_EXT_H1(cfgTitle)
AAC_EXT_H1(cfgSub)
AAC_EXT_H1(cfgAttr)
AAC_EXT_H1(layerStr)

AAC_EXT_H1(alertTitle)
AAC_EXT_H1(actTitle)
AAC_EXT_H1(navPrompt)
AAC_EXT_H1(searchPh)
AAC_EXT_H1(tabItemTitle)
AAC_EXT_H1(barBtnTitle)

static IMP orig_ext_tvText;
static void new_ext_tvText(id self, SEL _cmd, id a) {
    BOOL ed = [self isKindOfClass:UITextView.class] && ((UITextView *)self).isEditable;
    id r = ed ? a : AACExtArgX(a, self, __builtin_return_address(0));
    if (ed) gExtEditDepth++;
    if (orig_ext_tvText) ((void (*)(id, SEL, id))orig_ext_tvText)(self, _cmd, r);
    if (ed) gExtEditDepth--;
}

static IMP orig_ext_tvAttr;
static void new_ext_tvAttr(id self, SEL _cmd, id a) {
    BOOL ed = [self isKindOfClass:UITextView.class] && ((UITextView *)self).isEditable;
    id r = ed ? a : AACExtArgX(a, self, __builtin_return_address(0));
    if (ed) gExtEditDepth++;
    if (orig_ext_tvAttr) ((void (*)(id, SEL, id))orig_ext_tvAttr)(self, _cmd, r);
    if (ed) gExtEditDepth--;
}

static IMP orig_ext_alertAct;
static id new_ext_alertAct(id self, SEL _cmd, id title, NSInteger style, id handler) {
    id r = AACExtArgX(title, nil, __builtin_return_address(0));
    return orig_ext_alertAct ? ((id (*)(id, SEL, id, NSInteger, id))orig_ext_alertAct)(self, _cmd, r, style, handler) : nil;
}

static IMP orig_ext_alertCtl;
static id new_ext_alertCtl(id self, SEL _cmd, id title, id msg, NSInteger style) {
    id t = AACExtArgX(title, nil, __builtin_return_address(0));
    id m = AACExtArgX(msg, nil, __builtin_return_address(0));
    return orig_ext_alertCtl ? ((id (*)(id, SEL, id, id, NSInteger))orig_ext_alertCtl)(self, _cmd, t, m, style) : nil;
}

static IMP orig_ext_uiAction;
static id new_ext_uiAction(id self, SEL _cmd, id title, id image, id ident, id handler) {
    id r = AACExtArgX(title, nil, __builtin_return_address(0));
    return orig_ext_uiAction ? ((id (*)(id, SEL, id, id, id, id))orig_ext_uiAction)(self, _cmd, r, image, ident, handler) : nil;
}

static IMP orig_ext_uiMenu;
static id new_ext_uiMenu(id self, SEL _cmd, id title, id image, id ident, NSUInteger opts, id children) {
    id r = AACExtArgX(title, nil, __builtin_return_address(0));
    return orig_ext_uiMenu ? ((id (*)(id, SEL, id, id, id, NSUInteger, id))orig_ext_uiMenu)(self, _cmd, r, image, ident, opts, children) : nil;
}

static IMP orig_ext_uiMenu2;
static id new_ext_uiMenu2(id self, SEL _cmd, id title, id children) {
    id r = AACExtArgX(title, nil, __builtin_return_address(0));
    return orig_ext_uiMenu2 ? ((id (*)(id, SEL, id, id))orig_ext_uiMenu2)(self, _cmd, r, children) : nil;
}

static IMP orig_ext_ctxAct;
static id new_ext_ctxAct(id self, SEL _cmd, NSInteger style, id title, id handler) {
    id r = AACExtArgX(title, nil, __builtin_return_address(0));
    return orig_ext_ctxAct ? ((id (*)(id, SEL, NSInteger, id, id))orig_ext_ctxAct)(self, _cmd, style, r, handler) : nil;
}

static IMP orig_ext_barBtnInit;
static id new_ext_barBtnInit(id self, SEL _cmd, id title, NSInteger style, id target, SEL action) {
    id r = AACExtArgX(title, nil, __builtin_return_address(0));
    return orig_ext_barBtnInit ? ((id (*)(id, SEL, id, NSInteger, id, SEL))orig_ext_barBtnInit)(self, _cmd, r, style, target, action) : self;
}

static IMP orig_ext_tabInit1;
static id new_ext_tabInit1(id self, SEL _cmd, id title, id image, NSInteger tag) {
    id r = AACExtArgX(title, nil, __builtin_return_address(0));
    return orig_ext_tabInit1 ? ((id (*)(id, SEL, id, id, NSInteger))orig_ext_tabInit1)(self, _cmd, r, image, tag) : self;
}

static IMP orig_ext_tabInit2;
static id new_ext_tabInit2(id self, SEL _cmd, id title, id image, id selImage) {
    id r = AACExtArgX(title, nil, __builtin_return_address(0));
    return orig_ext_tabInit2 ? ((id (*)(id, SEL, id, id, id))orig_ext_tabInit2)(self, _cmd, r, image, selImage) : self;
}

static IMP orig_ext_navInit;
static id new_ext_navInit(id self, SEL _cmd, id title) {
    id r = AACExtArgX(title, nil, __builtin_return_address(0));
    return orig_ext_navInit ? ((id (*)(id, SEL, id))orig_ext_navInit)(self, _cmd, r) : self;
}

AAC_EXT_H1(cellCfg)
AAC_EXT_H1(collCfg)
AAC_EXT_H1(hfCfg)
AAC_EXT_H1(lcvCfg)

// NSTextStorage (ComponentKit / Texture / TextKit tự vẽ) tạo kho chữ từ chuỗi gốc: dịch ngay lúc tạo
// nên bố cục luôn khớp với chuỗi đã dịch. Bỏ qua khi đang nạp chữ vào ô nhập liệu.
static IMP orig_ext_tsInitAttr;
static id new_ext_tsInitAttr(id self, SEL _cmd, id a) {
    id r = gExtEditDepth > 0 ? a : AACExtArgX(a, nil, __builtin_return_address(0));
    return orig_ext_tsInitAttr ? ((id (*)(id, SEL, id))orig_ext_tsInitAttr)(self, _cmd, r) : self;
}

static IMP orig_ext_tsInitStr;
static id new_ext_tsInitStr(id self, SEL _cmd, id a, id b) {
    id r = gExtEditDepth > 0 ? a : AACExtArgX(a, nil, __builtin_return_address(0));
    return orig_ext_tsInitStr ? ((id (*)(id, SEL, id, id))orig_ext_tsInitStr)(self, _cmd, r, b) : self;
}

// ---------------------------------------------------------------- chế độ “Tất cả chữ ngoại ngữ”: chữ tự vẽ
// Nhãn tự vẽ bằng drawInRect / drawAtPoint (không đi qua UILabel) cũng được dịch, và đo kích thước theo chữ đã dịch
// để không bị cắt chữ. Chỉ chạy khi không chọn dylib riêng nào.

static inline BOOL AACExtAllMode(void) { return gExtOn && (gExtDylibKeys.count == 0 || gExtApp); }

static inline NSString *AACExtDrawStr(id self) {
    if (!AACExtAllMode() || ![self isKindOfClass:NSString.class]) return self;
    NSString *r = AACExtTr((NSString *)self);
    return r.length ? r : self;
}

static inline NSAttributedString *AACExtDrawAttr(id self) {
    if (!AACExtAllMode() || ![self isKindOfClass:NSAttributedString.class]) return self;
    NSAttributedString *a = (NSAttributedString *)self;
    if (!a.length || a.length > 600) return a;
    NSAttributedString *r = AACExtTrAttr(a);
    return r ?: a;
}

static IMP orig_ext_nsDrawPt, orig_ext_nsDrawRect, orig_ext_nsDrawOpt, orig_ext_nsSize, orig_ext_nsBound;
static IMP orig_ext_asDrawPt, orig_ext_asDrawRect, orig_ext_asDrawOpt, orig_ext_asSize, orig_ext_asBound;

static void new_ext_nsDrawPt(id self, SEL _cmd, CGPoint p, id attrs) {
    if (orig_ext_nsDrawPt) ((void (*)(id, SEL, CGPoint, id))orig_ext_nsDrawPt)(AACExtDrawStr(self), _cmd, p, attrs);
}
static void new_ext_nsDrawRect(id self, SEL _cmd, CGRect rc, id attrs) {
    if (orig_ext_nsDrawRect) ((void (*)(id, SEL, CGRect, id))orig_ext_nsDrawRect)(AACExtDrawStr(self), _cmd, rc, attrs);
}
static void new_ext_nsDrawOpt(id self, SEL _cmd, CGRect rc, NSInteger opt, id attrs, id ctx) {
    if (orig_ext_nsDrawOpt) ((void (*)(id, SEL, CGRect, NSInteger, id, id))orig_ext_nsDrawOpt)(AACExtDrawStr(self), _cmd, rc, opt, attrs, ctx);
}
static CGSize new_ext_nsSize(id self, SEL _cmd, id attrs) {
    return orig_ext_nsSize ? ((CGSize (*)(id, SEL, id))orig_ext_nsSize)(AACExtDrawStr(self), _cmd, attrs) : CGSizeZero;
}
static CGRect new_ext_nsBound(id self, SEL _cmd, CGSize sz, NSInteger opt, id attrs, id ctx) {
    return orig_ext_nsBound ? ((CGRect (*)(id, SEL, CGSize, NSInteger, id, id))orig_ext_nsBound)(AACExtDrawStr(self), _cmd, sz, opt, attrs, ctx) : CGRectZero;
}

static void new_ext_asDrawPt(id self, SEL _cmd, CGPoint p) {
    if (orig_ext_asDrawPt) ((void (*)(id, SEL, CGPoint))orig_ext_asDrawPt)(AACExtDrawAttr(self), _cmd, p);
}
static void new_ext_asDrawRect(id self, SEL _cmd, CGRect rc) {
    if (orig_ext_asDrawRect) ((void (*)(id, SEL, CGRect))orig_ext_asDrawRect)(AACExtDrawAttr(self), _cmd, rc);
}
static void new_ext_asDrawOpt(id self, SEL _cmd, CGRect rc, NSInteger opt, id ctx) {
    if (orig_ext_asDrawOpt) ((void (*)(id, SEL, CGRect, NSInteger, id))orig_ext_asDrawOpt)(AACExtDrawAttr(self), _cmd, rc, opt, ctx);
}
static CGSize new_ext_asSize(id self, SEL _cmd) {
    return orig_ext_asSize ? ((CGSize (*)(id, SEL))orig_ext_asSize)(AACExtDrawAttr(self), _cmd) : CGSizeZero;
}
static CGRect new_ext_asBound(id self, SEL _cmd, CGSize sz, NSInteger opt, id ctx) {
    return orig_ext_asBound ? ((CGRect (*)(id, SEL, CGSize, NSInteger, id))orig_ext_asBound)(AACExtDrawAttr(self), _cmd, sz, opt, ctx) : CGRectZero;
}

static void AACExtHookI(const char *cls, SEL s, IMP n, IMP *o) {
    Class c = objc_getClass(cls);
    if (!c || !class_getInstanceMethod(c, s)) return;
    MSHookMessageEx(c, s, n, o);
}

static void AACExtHookOwn(const char *cls, SEL s, IMP n, IMP *o) {
    Class c = objc_getClass(cls);
    if (!c) return;
    Method m = class_getInstanceMethod(c, s);
    if (!m) return;
    Class sc = class_getSuperclass(c);
    Method sm = sc ? class_getInstanceMethod(sc, s) : NULL;
    if (sm && method_getImplementation(sm) == method_getImplementation(m)) return;
    MSHookMessageEx(c, s, n, o);
}

static void AACExtHookC(const char *cls, SEL s, IMP n, IMP *o) {
    Class c = objc_getClass(cls);
    Class m = c ? object_getClass(c) : Nil;
    if (!m || !class_getInstanceMethod(m, s)) return;
    MSHookMessageEx(m, s, n, o);
}

static void AACExtInstallDeepHooks(void);

static void AACExtInstallHooks(void) {
    if (gExtHooked) return;
    gExtHooked = YES;
    AACExtHookI("UILabel", @selector(setText:), (IMP)new_ext_lblText, &orig_ext_lblText);
    AACExtHookI("UILabel", @selector(setAttributedText:), (IMP)new_ext_lblAttr, &orig_ext_lblAttr);
    AACExtHookI("UIButton", @selector(setTitle:forState:), (IMP)new_ext_btnTitle, &orig_ext_btnTitle);
    AACExtHookI("UIButton", @selector(setAttributedTitle:forState:), (IMP)new_ext_btnAttr, &orig_ext_btnAttr);
    AACExtHookI("UITextView", @selector(setText:), (IMP)new_ext_tvText, &orig_ext_tvText);
    AACExtHookI("UITextView", @selector(setAttributedText:), (IMP)new_ext_tvAttr, &orig_ext_tvAttr);
    AACExtHookI("UITextField", @selector(setPlaceholder:), (IMP)new_ext_tfPh, &orig_ext_tfPh);
    AACExtHookI("UITextField", @selector(setAttributedPlaceholder:), (IMP)new_ext_tfAttrPh, &orig_ext_tfAttrPh);
    AACExtHookI("UINavigationItem", @selector(setTitle:), (IMP)new_ext_navTitle, &orig_ext_navTitle);
    AACExtHookI("UIBarItem", @selector(setTitle:), (IMP)new_ext_barTitle, &orig_ext_barTitle);
    AACExtHookI("UIViewController", @selector(setTitle:), (IMP)new_ext_vcTitle, &orig_ext_vcTitle);
    AACExtHookI("UIAlertController", @selector(setMessage:), (IMP)new_ext_alertMsg, &orig_ext_alertMsg);
    AACExtHookI("UISegmentedControl", @selector(setTitle:forSegmentAtIndex:), (IMP)new_ext_segTitle, &orig_ext_segTitle);
    AACExtHookI("UIListContentConfiguration", @selector(setText:), (IMP)new_ext_lcText, &orig_ext_lcText);
    AACExtHookI("UIListContentConfiguration", @selector(setSecondaryText:), (IMP)new_ext_lcSec, &orig_ext_lcSec);
    AACExtHookI("UIListContentConfiguration", @selector(setAttributedText:), (IMP)new_ext_lcAttr, &orig_ext_lcAttr);
    AACExtHookI("UIButtonConfiguration", @selector(setTitle:), (IMP)new_ext_cfgTitle, &orig_ext_cfgTitle);
    AACExtHookI("UIButtonConfiguration", @selector(setSubtitle:), (IMP)new_ext_cfgSub, &orig_ext_cfgSub);
    AACExtHookI("UIButtonConfiguration", @selector(setAttributedTitle:), (IMP)new_ext_cfgAttr, &orig_ext_cfgAttr);
    AACExtHookI("CATextLayer", @selector(setString:), (IMP)new_ext_layerStr, &orig_ext_layerStr);
    AACExtHookC("UIAlertAction", @selector(actionWithTitle:style:handler:), (IMP)new_ext_alertAct, &orig_ext_alertAct);
    AACExtHookC("UIAlertController", @selector(alertControllerWithTitle:message:preferredStyle:), (IMP)new_ext_alertCtl, &orig_ext_alertCtl);
    AACExtHookC("UIAction", @selector(actionWithTitle:image:identifier:handler:), (IMP)new_ext_uiAction, &orig_ext_uiAction);
    AACExtHookC("UIMenu", @selector(menuWithTitle:image:identifier:options:children:), (IMP)new_ext_uiMenu, &orig_ext_uiMenu);
    AACExtHookC("UIMenu", @selector(menuWithTitle:children:), (IMP)new_ext_uiMenu2, &orig_ext_uiMenu2);
    AACExtHookC("UIContextualAction", @selector(contextualActionWithStyle:title:handler:), (IMP)new_ext_ctxAct, &orig_ext_ctxAct);
    AACExtHookI("UIAlertController", @selector(setTitle:), (IMP)new_ext_alertTitle, &orig_ext_alertTitle);
    AACExtHookOwn("UIAction", @selector(setTitle:), (IMP)new_ext_actTitle, &orig_ext_actTitle);
    AACExtHookI("UINavigationItem", @selector(setPrompt:), (IMP)new_ext_navPrompt, &orig_ext_navPrompt);
    AACExtHookI("UISearchBar", @selector(setPlaceholder:), (IMP)new_ext_searchPh, &orig_ext_searchPh);
    AACExtHookOwn("UITabBarItem", @selector(setTitle:), (IMP)new_ext_tabItemTitle, &orig_ext_tabItemTitle);
    AACExtHookOwn("UIBarButtonItem", @selector(setTitle:), (IMP)new_ext_barBtnTitle, &orig_ext_barBtnTitle);
    AACExtHookI("UIBarButtonItem", @selector(initWithTitle:style:target:action:), (IMP)new_ext_barBtnInit, &orig_ext_barBtnInit);
    AACExtHookI("UITabBarItem", @selector(initWithTitle:image:tag:), (IMP)new_ext_tabInit1, &orig_ext_tabInit1);
    AACExtHookI("UITabBarItem", @selector(initWithTitle:image:selectedImage:), (IMP)new_ext_tabInit2, &orig_ext_tabInit2);
    AACExtHookI("UINavigationItem", @selector(initWithTitle:), (IMP)new_ext_navInit, &orig_ext_navInit);
    AACExtHookI("UITableViewCell", @selector(setContentConfiguration:), (IMP)new_ext_cellCfg, &orig_ext_cellCfg);
    AACExtHookI("UICollectionViewCell", @selector(setContentConfiguration:), (IMP)new_ext_collCfg, &orig_ext_collCfg);
    AACExtHookI("UITableViewHeaderFooterView", @selector(setContentConfiguration:), (IMP)new_ext_hfCfg, &orig_ext_hfCfg);
    AACExtHookI("UIListContentView", @selector(setConfiguration:), (IMP)new_ext_lcvCfg, &orig_ext_lcvCfg);
    AACExtHookI("NSConcreteTextStorage", @selector(initWithAttributedString:), (IMP)new_ext_tsInitAttr, &orig_ext_tsInitAttr);
    AACExtHookI("NSConcreteTextStorage", @selector(initWithString:attributes:), (IMP)new_ext_tsInitStr, &orig_ext_tsInitStr);
    AACExtHookI("NSString", @selector(drawAtPoint:withAttributes:), (IMP)new_ext_nsDrawPt, &orig_ext_nsDrawPt);
    AACExtHookI("NSString", @selector(drawInRect:withAttributes:), (IMP)new_ext_nsDrawRect, &orig_ext_nsDrawRect);
    AACExtHookI("NSString", @selector(drawWithRect:options:attributes:context:), (IMP)new_ext_nsDrawOpt, &orig_ext_nsDrawOpt);
    AACExtHookI("NSString", @selector(sizeWithAttributes:), (IMP)new_ext_nsSize, &orig_ext_nsSize);
    AACExtHookI("NSString", @selector(boundingRectWithSize:options:attributes:context:), (IMP)new_ext_nsBound, &orig_ext_nsBound);
    AACExtHookI("NSAttributedString", @selector(drawAtPoint:), (IMP)new_ext_asDrawPt, &orig_ext_asDrawPt);
    AACExtHookI("NSAttributedString", @selector(drawInRect:), (IMP)new_ext_asDrawRect, &orig_ext_asDrawRect);
    AACExtHookI("NSAttributedString", @selector(drawWithRect:options:context:), (IMP)new_ext_asDrawOpt, &orig_ext_asDrawOpt);
    AACExtHookI("NSAttributedString", @selector(size), (IMP)new_ext_asSize, &orig_ext_asSize);
    AACExtHookI("NSAttributedString", @selector(boundingRectWithSize:options:context:), (IMP)new_ext_asBound, &orig_ext_asBound);
    AACExtInstallDeepHooks();
}

// ---------------------------------------------------------------- làm mới giao diện

static void AACExtRefreshButtonConfig(UIButton *b) {
    @try {
        if (![b respondsToSelector:NSSelectorFromString(@"configuration")]) return;
        id cfg = [b valueForKey:@"configuration"];
        if (!cfg) return;
        id cc = [cfg copy];
        BOOL ch = NO;
        for (NSString *k in @[@"title", @"subtitle"]) {
            id t = [cc valueForKey:k];
            if ([t isKindOfClass:NSString.class] && AACExtNeeds(t)) {
                NSString *r = AACExtTr(t);
                if (r && ![r isEqualToString:t]) { [cc setValue:r forKey:k]; ch = YES; }
            }
        }
        if (ch) [b setValue:cc forKey:@"configuration"];
    } @catch (__unused id x) {}
}

static void AACExtRefreshConfig(UIView *v) {
    @try {
        NSString *key = nil;
        if ([v isKindOfClass:UITableViewCell.class] || [v isKindOfClass:UICollectionViewCell.class] ||
            [v isKindOfClass:UITableViewHeaderFooterView.class]) key = @"contentConfiguration";
        else {
            static Class lcv;
            static dispatch_once_t t;
            dispatch_once(&t, ^{ lcv = NSClassFromString(@"UIListContentView"); });
            if (lcv && [v isKindOfClass:lcv]) key = @"configuration";
        }
        if (!key || ![v respondsToSelector:NSSelectorFromString(key)]) return;
        id cfg = [v valueForKey:key];
        if (!cfg) return;
        id n = AACExtTrConfig(cfg);
        if (n && n != cfg) [v setValue:n forKey:key];
    } @catch (__unused id x) {}
}

// View tự vẽ chữ (drawRect:, Texture/AsyncDisplayKit) không thuộc UIKit: cần vẽ lại để chữ đã dịch hiện ngay.
static BOOL AACExtDrawsSelf(UIView *v) {
    static NSMapTable *memo;
    static IMP base;
    static dispatch_once_t t;
    dispatch_once(&t, ^{
        memo = [NSMapTable mapTableWithKeyOptions:NSPointerFunctionsOpaqueMemory | NSPointerFunctionsOpaquePersonality
                                     valueOptions:NSPointerFunctionsStrongMemory];
        base = class_getMethodImplementation(UIView.class, @selector(drawRect:));
    });
    Class c = object_getClass(v);
    if (!c) return NO;
    NSNumber *m = [memo objectForKey:(id)c];
    if (m) return m.boolValue;
    BOOL r = NO;
    const char *img = class_getImageName(c);
    BOOL sys = img && (strncmp(img, "/System/", 8) == 0 || strncmp(img, "/usr/", 5) == 0);
    if (!sys) {
        IMP cur = class_getMethodImplementation(c, @selector(drawRect:));
        if (cur && cur != base) r = YES;
        if (!r) {
            NSString *ln = NSStringFromClass(object_getClass(v.layer));
            if ([ln containsString:@"ASDisplayLayer"] || [ln containsString:@"AsyncLayer"]) r = YES;
        }
    }
    [memo setObject:@(r) forKey:(id)c];
    return r;
}

static void AACExtRefreshView(UIView *v, int depth) {
    if (!v || depth > 60) return;
    AACExtRefreshConfig(v);
    if (AACExtAllMode() && ![v isKindOfClass:UILabel.class] && AACExtDrawsSelf(v)) [v setNeedsDisplay];
    if ([v isKindOfClass:UILabel.class]) {
        AACExtFixLabel((UILabel *)v);
    } else if ([v isKindOfClass:UIButton.class]) {
        UIButton *b = (UIButton *)v;
        UIControlState sts[4] = { UIControlStateNormal, UIControlStateHighlighted, UIControlStateSelected, UIControlStateDisabled };
        for (int i = 0; i < 4; i++) {
            NSAttributedString *at = [b attributedTitleForState:sts[i]];
            if (at.length && AACExtNeeds(at.string)) { [b setAttributedTitle:at forState:sts[i]]; continue; }
            NSString *t = [b titleForState:sts[i]];
            if (t.length && AACExtNeeds(t)) [b setTitle:t forState:sts[i]];
        }
        AACExtRefreshButtonConfig(b);
    } else if ([v isKindOfClass:UITextView.class]) {
        UITextView *tv = (UITextView *)v;
        if (!tv.isEditable && !tv.isFirstResponder) {
            NSAttributedString *a = tv.attributedText;
            if (a.length && AACExtNeeds(a.string)) tv.attributedText = a;
        }
    } else if ([v isKindOfClass:UITextField.class]) {
        UITextField *tf = (UITextField *)v;
        NSString *ph = tf.placeholder;
        if (ph.length && AACExtNeeds(ph) && !tf.isFirstResponder) tf.placeholder = ph;
    } else if ([v isKindOfClass:UISearchBar.class]) {
        UISearchBar *sb = (UISearchBar *)v;
        NSString *ph = sb.placeholder;
        if (ph.length && AACExtNeeds(ph) && !sb.isFirstResponder) sb.placeholder = ph;
    } else if ([v isKindOfClass:UISegmentedControl.class]) {
        UISegmentedControl *sc = (UISegmentedControl *)v;
        for (NSUInteger i = 0; i < sc.numberOfSegments; i++) {
            NSString *t = [sc titleForSegmentAtIndex:i];
            if (t.length && AACExtNeeds(t)) [sc setTitle:t forSegmentAtIndex:i];
        }
    }
    if ([v.layer isKindOfClass:CATextLayer.class]) {
        CATextLayer *tl = (CATextLayer *)v.layer;
        id str = tl.string;
        if ([str isKindOfClass:NSString.class] && AACExtNeeds(str)) tl.string = str;
    }
    for (UIView *s in [v.subviews copy]) AACExtRefreshView(s, depth + 1);
}

static void AACExtForceView(UIView *v, int depth);
static void AACExtForceTitles(UIViewController *vc);
static BOOL gExtSweeping;

// Hộp thoại đang mở: dịch lại nội dung và các nút ngay khi có bản dịch.
static void AACExtRefreshAlert(UIAlertController *ac) {
    @try {
        NSString *m = ac.message;
        if (m.length && AACExtNeeds(m)) ac.message = m;
        for (UIAlertAction *a in [ac.actions copy]) {
            NSString *at = a.title;
            if (!at.length || !AACExtNeeds(at)) continue;
            NSString *r = AACExtTr(at);
            if (r.length && ![r isEqualToString:at]) [a setValue:r forKey:@"title"];
        }
    } @catch (__unused id x) {}
}

static void AACExtRefreshVC(UIViewController *vc, int depth) {
    if (!vc || depth > 20) return;
    if ([vc isKindOfClass:UIAlertController.class]) AACExtRefreshAlert((UIAlertController *)vc);
    if (gExtDylibKeys.count && !gExtSweeping && vc.isViewLoaded && AACExtClassSelected(object_getClass(vc))) {
        gExtSweeping = YES;
        @try {
            AACExtForceTitles(vc);
            AACExtForceView(vc.view, 0);
        } @catch (__unused id x) {}
        gExtSweeping = NO;
    }
    NSString *t = vc.title;
    if (t.length && AACExtNeeds(t)) vc.title = t;
    UINavigationItem *ni = vc.navigationItem;
    NSString *nt = ni.title;
    if (nt.length && AACExtNeeds(nt)) ni.title = nt;
    if ([vc.parentViewController isKindOfClass:UITabBarController.class]) {
        UITabBarItem *ti = vc.tabBarItem;
        NSString *tt = ti.title;
        if (tt.length && AACExtNeeds(tt)) ti.title = tt;
    }
    NSMutableArray *items = [NSMutableArray array];
    [items addObjectsFromArray:ni.leftBarButtonItems ?: @[]];
    [items addObjectsFromArray:ni.rightBarButtonItems ?: @[]];
    for (UIBarButtonItem *bi in items) {
        NSString *x = bi.title;
        if (x.length && AACExtNeeds(x)) bi.title = x;
    }
    for (UIViewController *c in [vc.childViewControllers copy]) AACExtRefreshVC(c, depth + 1);
    if (vc.presentedViewController) AACExtRefreshVC(vc.presentedViewController, depth + 1);
}

// ---------------------------------------------------------------- dịch sâu: quét giao diện của dylib đã chọn

static NSString *AACExtForceStr(NSString *t) {
    if (![t isKindOfClass:NSString.class] || !t.length || t.length > 600) return nil;
    NSString *r = AACExtTr(t);
    if (!r.length || [r isEqualToString:t]) r = AACExtResolveForced(t);
    return (r.length && ![r isEqualToString:t]) ? r : nil;
}

static void AACExtForceLabel(UILabel *lb) {
    @try {
        NSString *s = lb.text;
        if (![s isKindOfClass:NSString.class] || !s.length || s.length > 600) return;
        if (!(AACExtHasForeign(s) || AACExtLatinPhrase(s))) return;
        NSString *t = AACExtForceStr(s);
        if (!t.length) return;
        NSAttributedString *a = lb.attributedText;
        if (!a.length || [a.string containsString:@"\uFFFC"]) return;
        lb.attributedText = [[NSAttributedString alloc] initWithString:t attributes:[a attributesAtIndex:0 effectiveRange:NULL]];
    } @catch (__unused id x) {}
}

static void AACExtForceConfig(UIView *v) {
    @try {
        NSString *key = nil;
        if ([v isKindOfClass:UITableViewCell.class] || [v isKindOfClass:UICollectionViewCell.class] ||
            [v isKindOfClass:UITableViewHeaderFooterView.class]) key = @"contentConfiguration";
        else {
            static Class lcv2;
            static dispatch_once_t t2;
            dispatch_once(&t2, ^{ lcv2 = NSClassFromString(@"UIListContentView"); });
            if (lcv2 && [v isKindOfClass:lcv2]) key = @"configuration";
        }
        if (!key || ![v respondsToSelector:NSSelectorFromString(key)]) return;
        id cfg = [v valueForKey:key];
        if (!cfg) return;
        id n = AACExtForcedConfig(AACExtTrConfig(cfg));
        if (n && n != cfg) [v setValue:n forKey:key];
    } @catch (__unused id x) {}
}

static void AACExtForceView(UIView *v, int depth) {
    if (!v || depth > 40) return;
    @try {
        AACExtForceConfig(v);
        if ([v isKindOfClass:UILabel.class]) {
            AACExtForceLabel((UILabel *)v);
        } else if ([v isKindOfClass:UIButton.class]) {
            UIButton *b = (UIButton *)v;
            UIControlState sts[4] = { UIControlStateNormal, UIControlStateHighlighted, UIControlStateSelected, UIControlStateDisabled };
            for (int i = 0; i < 4; i++) {
                NSString *t = [b titleForState:sts[i]];
                NSString *r = AACExtForceStr(t);
                if (r.length) [b setTitle:r forState:sts[i]];
            }
            AACExtRefreshButtonConfig(b);
        } else if ([v isKindOfClass:UISegmentedControl.class]) {
            UISegmentedControl *sc = (UISegmentedControl *)v;
            for (NSUInteger i = 0; i < sc.numberOfSegments; i++) {
                NSString *r = AACExtForceStr([sc titleForSegmentAtIndex:i]);
                if (r.length) [sc setTitle:r forSegmentAtIndex:i];
            }
        }
        if ([v.layer isKindOfClass:CATextLayer.class]) {
            CATextLayer *tl = (CATextLayer *)v.layer;
            id str = tl.string;
            if ([str isKindOfClass:NSString.class]) {
                NSString *r = AACExtForceStr((NSString *)str);
                if (r.length) tl.string = r;
            }
        }
    } @catch (__unused id x) {}
    for (UIView *s in [v.subviews copy]) AACExtForceView(s, depth + 1);
}

static const void *kAACExtSweepKey = &kAACExtSweepKey;
static const void *kAACExtTrailKey = &kAACExtTrailKey;

// Bảng / danh sách do dylib đã chọn cung cấp dữ liệu: dịch mọi ô, tiêu đề nhóm, chân nhóm đang hiển thị.
static void AACExtSweepScroll(UIScrollView *sv) {
    if (!gExtOn || !gExtDylibKeys.count || gExtSweeping || !NSThread.isMainThread) return;
    if (!AACExtViewOwnedBySelected(sv)) return;
    gExtSweeping = YES;
    @try {
        for (UIView *s in [sv.subviews copy]) AACExtForceView(s, 0);
    } @catch (__unused id x) {}
    gExtSweeping = NO;
}

static void AACExtForceTitles(UIViewController *vc) {
    @try {
        NSString *r = AACExtForceStr(vc.title);
        if (r.length) vc.title = r;
        UINavigationItem *ni = vc.navigationItem;
        r = AACExtForceStr(ni.title);
        if (r.length) ni.title = r;
        r = AACExtForceStr(ni.prompt);
        if (r.length) ni.prompt = r;
        NSMutableArray *items = [NSMutableArray array];
        [items addObjectsFromArray:ni.leftBarButtonItems ?: @[]];
        [items addObjectsFromArray:ni.rightBarButtonItems ?: @[]];
        for (UIBarButtonItem *bi in items) {
            r = AACExtForceStr(bi.title);
            if (r.length) bi.title = r;
        }
        if ([vc.parentViewController isKindOfClass:UITabBarController.class]) {
            r = AACExtForceStr(vc.tabBarItem.title);
            if (r.length) vc.tabBarItem.title = r;
        }
    } @catch (__unused id x) {}
}

// Màn hình (view controller) thuộc dylib đã chọn: dịch toàn bộ cây view, giới hạn tần suất.
static void AACExtSweepVC(UIViewController *vc) {
    if (!vc || !gExtOn || !gExtDylibKeys.count || !NSThread.isMainThread || !vc.isViewLoaded) return;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    NSNumber *last = objc_getAssociatedObject(vc, kAACExtSweepKey);
    if (last && now - last.doubleValue < 0.15) {
        if (!objc_getAssociatedObject(vc, kAACExtTrailKey)) {
            objc_setAssociatedObject(vc, kAACExtTrailKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            __weak UIViewController *wv = vc;
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                UIViewController *sv = wv;
                if (!sv) return;
                objc_setAssociatedObject(sv, kAACExtTrailKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                AACExtSweepVC(sv);
            });
        }
        return;
    }
    objc_setAssociatedObject(vc, kAACExtSweepKey, @(now), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (gExtSweeping) return;
    gExtSweeping = YES;
    @try {
        AACExtForceTitles(vc);
        AACExtForceView(vc.view, 0);
    } @catch (__unused id x) {}
    gExtSweeping = NO;
}

static IMP orig_ext_tvLay, orig_ext_cvLay, orig_ext_vcLay;

static void new_ext_tvLay(id self, SEL _cmd) {
    if (orig_ext_tvLay) ((void (*)(id, SEL))orig_ext_tvLay)(self, _cmd);
    if (gExtOn && gExtDylibKeys.count) AACExtSweepScroll((UIScrollView *)self);
}

static void new_ext_cvLay(id self, SEL _cmd) {
    if (orig_ext_cvLay) ((void (*)(id, SEL))orig_ext_cvLay)(self, _cmd);
    if (gExtOn && gExtDylibKeys.count) AACExtSweepScroll((UIScrollView *)self);
}

static void new_ext_vcLay(id self, SEL _cmd) {
    if (orig_ext_vcLay) ((void (*)(id, SEL))orig_ext_vcLay)(self, _cmd);
    if (gExtOn && gExtDylibKeys.count && AACExtClassSelected(object_getClass(self))) AACExtSweepVC((UIViewController *)self);
}

// Khoá chuỗi của NSBundle (SwiftUI Text("...") và NSLocalizedString). Chỉ dịch chuỗi thuộc dylib đã chọn
// (nằm trong danh sách chuỗi của dylib / đã học / nhập tay) hoặc do chính dylib đó gọi; bỏ qua gói hệ thống.
static NSString *AACExtLocalized(NSString *res, NSBundle *bundle, const void *ra) {
    if (!gExtOn || gExtLocDepth > 0 || ![res isKindOfClass:NSString.class] || !res.length || res.length > 600) return res;
    BOOL foreign = AACExtHasForeign(res);
    if (!foreign && (!gExtDylibKeys.count || !AACExtLatinPhrase(res))) return res;
    NSString *out = res;
    gExtLocDepth++;
    @try {
        NSString *bp = bundle.bundlePath;
        if (!([bp hasPrefix:@"/System/"] || [bp hasPrefix:@"/usr/"] || [bp hasPrefix:@"/Library/"])) {
            NSString *t = AACExtTr(res);
            if ((!t.length || [t isEqualToString:res]) && gExtDylibKeys.count && AACExtAddrSelected(ra)) t = AACExtResolveForced(res);
            if (t.length) out = t;
        }
    } @catch (__unused id x) {}
    gExtLocDepth--;
    return out;
}

static void AACExtInstallDeepHooks(void) {
    AACExtHookI("UITableView", @selector(layoutSubviews), (IMP)new_ext_tvLay, &orig_ext_tvLay);
    AACExtHookI("UICollectionView", @selector(layoutSubviews), (IMP)new_ext_cvLay, &orig_ext_cvLay);
    AACExtHookI("UIViewController", @selector(viewDidLayoutSubviews), (IMP)new_ext_vcLay, &orig_ext_vcLay);
}


static void AACExtRefreshAll(void) {
    if (!gExtOn) return;
    for (UIScene *sc in UIApplication.sharedApplication.connectedScenes) {
        if (![sc isKindOfClass:UIWindowScene.class]) continue;
        for (UIWindow *w in [((UIWindowScene *)sc).windows copy]) {
            AACExtRefreshView(w, 0);
            AACExtRefreshVC(w.rootViewController, 0);
        }
    }
    NSArray *pend = nil;
    @synchronized (AACExtLock()) {
        pend = [gExtPend copy];
        [gExtPend removeAllObjects];
    }
    for (AACWeak *pw in pend) {
        UIView *pv = pw.obj;
        if ([pv isKindOfClass:UIView.class]) AACExtForceView(pv, 0);
    }
}

static void AACExtRefreshNow(void) {
    gExtRefreshLast = CFAbsoluteTimeGetCurrent();
    @try { AACExtRefreshAll(); } @catch (__unused id x) {}
}

// Làm mới ngay khi bản dịch về (không cần thoát ra vào lại), cộng một lần quét bù cho view dựng muộn.
static void AACExtScheduleRefresh(void) {
    @synchronized (AACExtLock()) {
        if (gExtRefreshPending) return;
        gExtRefreshPending = YES;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        CFAbsoluteTime wait = 0.1 - (CFAbsoluteTimeGetCurrent() - gExtRefreshLast);
        if (wait < 0) wait = 0;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(wait * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            @synchronized (AACExtLock()) { gExtRefreshPending = NO; }
            AACExtRefreshNow();
            if (!gExtRefreshTrail) {
                gExtRefreshTrail = YES;
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.7 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    gExtRefreshTrail = NO;
                    AACExtRefreshNow();
                });
            }
        });
    });
}

// ---------------------------------------------------------------- điều khiển từ bảng cài đặt

static void AACExtReload(void) {
    @synchronized (AACExtLock()) {
        [gExtFoundNames removeAllObjects];
        [gExtClsMemo removeAllObjects];
        gExtScanCount = 0;
        gExtAddrGen++;
        [gExtSet removeAllObjects];
        [gExtFmt removeAllObjects];
        [gExtMemo removeAllObjects];
        [gExtMiss removeAllObjects];
        AACExtRebuildSub();
    }
}

static void AACExtAppPrefetch(void);

static void AACExtSetEnabled(BOOL on) {
    [NSUserDefaults.standardUserDefaults setBool:on forKey:kExtOnKey];
    gExtOn = on || gExtApp;
    gExtPatchSrc = on;
    if (on) {
        AACExtInstallHooks();
        AACExtReload();
        AACExtScheduleRefresh();
        AACExtPatchAllSoon();
        AACExtAutoSoon();
    }
}

// Gom chuỗi giao diện của ứng dụng theo ngôn ngữ đang dùng (.lproj/*.strings, *.loctable)
// rồi dịch trước ở nền, để mở màn hình nào cũng có sẵn tiếng Việt.
static NSUInteger AACExtAppCollect(NSMutableArray<NSString *> *out) {
    NSBundle *b = NSBundle.mainBundle;
    NSString *loc = b.preferredLocalizations.firstObject ?: b.developmentLocalization ?: @"en";
    if ([loc.lowercaseString hasPrefix:@"vi"]) return 0;   // ứng dụng đã hiển thị tiếng Việt
    NSMutableSet *seen = [NSMutableSet set];
    void (^add)(id) = ^(id v) {
        if (out.count >= 6000 || ![v isKindOfClass:NSString.class]) return;
        NSString *t = (NSString *)v;
        if (t.length < 2 || t.length > 600 || [t containsString:@"%"] || [seen containsObject:t]) return;
        if (!(AACExtHasForeign(t) || AACExtLatinPhrase(t)) || AACExtOwnText(t)) return;
        [seen addObject:t];
        [out addObject:t];
    };
    NSFileManager *fm = NSFileManager.defaultManager;
    NSMutableArray<NSString *> *dirs = [NSMutableArray array];
    NSString *lp = [b pathForResource:loc ofType:@"lproj"];
    if (lp) [dirs addObject:lp];
    NSString *bp = [b pathForResource:@"Base" ofType:@"lproj"];
    if (bp && [b.developmentLocalization.lowercaseString hasPrefix:loc.lowercaseString]) [dirs addObject:bp];
    for (NSString *dir in dirs) {
        for (NSString *f in [fm contentsOfDirectoryAtPath:dir error:nil]) {
            if (![f.pathExtension isEqualToString:@"strings"]) continue;
            NSDictionary *d = [NSDictionary dictionaryWithContentsOfFile:[dir stringByAppendingPathComponent:f]];
            if (![d isKindOfClass:NSDictionary.class]) continue;
            for (id v in d.allValues) add(v);
        }
    }
    // Xcode 15+: bảng chuỗi gộp nhiều ngôn ngữ (*.loctable) ở gốc gói
    for (NSString *f in [fm contentsOfDirectoryAtPath:b.bundlePath error:nil]) {
        if (![f.pathExtension isEqualToString:@"loctable"]) continue;
        NSDictionary *all = [NSDictionary dictionaryWithContentsOfFile:[b.bundlePath stringByAppendingPathComponent:f]];
        if (![all isKindOfClass:NSDictionary.class]) continue;
        NSDictionary *d = all[loc];
        if (![d isKindOfClass:NSDictionary.class]) {
            NSString *base = [loc componentsSeparatedByString:@"-"].firstObject;
            d = base ? all[base] : nil;
        }
        if (![d isKindOfClass:NSDictionary.class]) continue;
        for (id v in d.allValues) add(v);
    }
    return out.count;
}

static void AACExtAppPrefetch(void) {
    if (!gExtApp) return;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
        @autoreleasepool {
            NSMutableArray<NSString *> *arr = [NSMutableArray array];
            @try { AACExtAppCollect(arr); } @catch (__unused id x) {}
            for (NSString *t in arr) AACExtEnqueueLow(t);
        }
    });
}

static void AACExtSetApp(BOOL on) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d setBool:on forKey:kExtAppKey];
    gExtApp = on;
    gExtOn = on || [d boolForKey:kExtOnKey];
    @synchronized (AACExtLock()) {
        [gExtMemo removeAllObjects];
        [gExtMiss removeAllObjects];
    }
    if (on) {
        AACExtInstallHooks();
        AACExtScheduleRefresh();
        AACExtAppPrefetch();
    }
}

static NSString *AACExtEngineName(NSInteger e) {
    if (e == 1) return @"Yandex Translate";
    if (e == 2) return @"Bing Translator";
    return @"Google Translate";
}

static void AACExtSetEngine(NSInteger e) {
    gExtEngine = (e >= 0 && e <= 2) ? e : 0;
    [NSUserDefaults.standardUserDefaults setInteger:gExtEngine forKey:kExtEngineKey];
    @synchronized (AACExtLock()) {
        [gExtFailed removeAllObjects];
        [gExtRetry removeAllObjects];
    }
    AACExtKick();
}


static void AACExtSetDylibs(NSArray<NSString *> *names) {
    NSMutableArray<NSString *> *clean = [NSMutableArray array];
    NSMutableSet<NSString *> *keys = [NSMutableSet set];
    for (id n in names) {
        if (![n isKindOfClass:NSString.class] || ![(NSString *)n length]) continue;
        NSString *k = [(NSString *)n lowercaseString];
        if ([keys containsObject:k]) continue;
        [keys addObject:k];
        [clean addObject:[(NSString *)n copy]];
    }
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    if (clean.count) [d setObject:clean forKey:kExtDylibsKey];
    else [d removeObjectForKey:kExtDylibsKey];
    [d removeObjectForKey:kExtDylibKey];
    @synchronized (AACExtLock()) {
        gExtDylibs = clean.count ? [clean copy] : nil;
        gExtDylibKeys = clean.count ? [keys copy] : nil;
    }
    AACExtReload();
    if (gExtOn) AACExtScheduleRefresh();
    AACExtPatchAllSoon();
    AACExtAutoSoon();
}

static BOOL AACExtIsSelected(NSString *name) {
    if (!name.length) return NO;
    NSString *k = name.lowercaseString;
    @synchronized (AACExtLock()) { return [gExtDylibKeys containsObject:k]; }
}

static BOOL AACExtSystemPath(NSString *p) {
    for (NSString *pre in @[@"/System/", @"/usr/", @"/Library/Apple/", @"/Developer/", @"/private/preboot/"]) {
        if ([p hasPrefix:pre]) return YES;
    }
    NSString *l = p.lowercaseString;
    for (NSString *k in @[@"substrate", @"ellekit", @"substitute", @"libhooker", @"tweakinject"]) {
        if ([l containsString:k]) return YES;
    }
    return NO;
}

static NSArray<NSDictionary *> *AACExtImages(void) {
    NSString *me = nil;
    Dl_info di;
    memset(&di, 0, sizeof di);
    if (dladdr((const void *)&AACExtHasForeign, &di) && di.dli_fname) me = [NSString stringWithUTF8String:di.dli_fname];
    NSMutableDictionary *by = [NSMutableDictionary dictionary];
    uint32_t cnt = _dyld_image_count();
    for (uint32_t i = 1; i < cnt; i++) {
        const char *nm = _dyld_get_image_name(i);
        if (!nm) continue;
        NSString *p = [NSString stringWithUTF8String:nm];
        if (!p.length || AACExtSystemPath(p) || (me && [p isEqualToString:me])) continue;
        NSString *n = p.lastPathComponent;
        if (!n.length || by[n]) continue;
        by[n] = @{ @"name": n, @"path": p };
    }
    return [by.allValues sortedArrayUsingComparator:^NSComparisonResult(NSDictionary *a, NSDictionary *b) {
        BOOL da = [a[@"name"] hasSuffix:@".dylib"], db = [b[@"name"] hasSuffix:@".dylib"];
        if (da != db) return da ? NSOrderedAscending : NSOrderedDescending;
        return [a[@"name"] localizedCaseInsensitiveCompare:b[@"name"]];
    }];
}

static NSString *AACExtStatus(void) {
    @synchronized (AACExtLock()) {
        if (gExtDylibs.count) {
            AACExtEnsureScan();
            if (!gExtFoundNames.count) return AACL(@"Chưa thấy dylib nào đang chạy trong ứng dụng");
            NSUInteger done = 0;
            for (NSString *str in gExtSet) {
                if (gExtUser[str] || gExtCache[str]) done++;
            }
            return [NSString stringWithFormat:AACL(@"Dylib đã nạp: %lu/%lu · chuỗi cần dịch: %lu · đã dịch: %lu"),
                    (unsigned long)gExtFoundNames.count, (unsigned long)gExtDylibKeys.count,
                    (unsigned long)gExtSet.count, (unsigned long)done];
        }
        return [NSString stringWithFormat:AACL(@"Bộ nhớ dịch: %lu chuỗi · nhập tay: %lu"),
                (unsigned long)gExtCache.count, (unsigned long)gExtUser.count];
    }
}

static NSUInteger AACExtPretranslate(void) {
    NSArray *arr = nil;
    @synchronized (AACExtLock()) {
        AACExtEnsureScan();
        NSMutableSet *pre = [gExtSet mutableCopy];
        [pre unionSet:gExtLearn ?: [NSSet set]];
        arr = pre.allObjects;
    }
    for (NSString *s in arr) AACExtEnqueueLow(s);
    return arr.count;
}

// Tự dịch trước ở nền chuỗi chữ ngoại ngữ của dylib đã chọn (và chuỗi đã học) ngay khi dylib được nạp,
// để lúc mở màn hình là đã có sẵn tiếng Việt.
static void AACExtAutoPretranslate(void) {
    if (!gExtOn) return;
    NSMutableArray<NSString *> *arr = [NSMutableArray array];
    @synchronized (AACExtLock()) {
        if (!gExtDylibKeys.count) return;
        AACExtEnsureScan();
        for (NSString *s in gExtSet) {
            if (gExtCache[s] || gExtUser[s] || !AACExtHasForeign(s)) continue;
            [arr addObject:s];
        }
        for (NSString *s in gExtLearn) {
            if (gExtCache[s] || gExtUser[s]) continue;
            [arr addObject:s];
        }
    }
    for (NSString *s in arr) AACExtEnqueueLow(s);
}

static void AACExtAutoSoon(void) {
    @synchronized (AACExtLock()) {
        if (gExtAutoPending) return;
        gExtAutoPending = YES;
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        @synchronized (AACExtLock()) { gExtAutoPending = NO; }
        @try { AACExtAutoPretranslate(); } @catch (__unused id x) {}
    });
}

static NSUInteger AACExtImportFile(NSURL *u) {
    NSData *data = [NSData dataWithContentsOfURL:u];
    if (!data.length) return 0;
    NSString *txt = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    if (!txt) txt = [[NSString alloc] initWithData:data encoding:NSUTF16StringEncoding];
    if (!txt.length) return 0;
    id obj = nil;
    NSString *tr = [txt stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if ([tr hasPrefix:@"{"]) {
        NSData *jd = [txt dataUsingEncoding:NSUTF8StringEncoding];
        obj = jd ? [NSJSONSerialization JSONObjectWithData:jd options:0 error:nil] : nil;
    }
    if (![obj isKindOfClass:NSDictionary.class]) obj = [txt propertyListFromStringsFileFormat];
    if (![obj isKindOfClass:NSDictionary.class]) return 0;
    NSUInteger n = 0;
    for (id k in (NSDictionary *)obj) {
        id v = ((NSDictionary *)obj)[k];
        if ([k isKindOfClass:NSString.class] && [v isKindOfClass:NSString.class] && [(NSString *)v length] && [(NSString *)k length] && [(NSString *)k length] <= 600) {
            @synchronized (AACExtLock()) { gExtUser[k] = v; }
            n++;
        }
    }
    if (n) {
        @synchronized (AACExtLock()) {
            [gExtMemo removeAllObjects];
            [gExtMiss removeAllObjects];
            AACExtRebuildSub();
        }
        AACExtSaveSoon();
        AACExtScheduleRefresh();
    }
    return n;
}

// ---------------------------------------------------------------- xuất file dịch

static NSDictionary<NSString *, NSString *> *AACExtExportDict(void) {
    NSMutableDictionary *all = [NSMutableDictionary dictionary];
    @synchronized (AACExtLock()) {
        AACExtEnsureScan();
        [all addEntriesFromDictionary:gExtCache];
        [all addEntriesFromDictionary:gExtUser];
        if (gExtDylibs.count && (gExtSet.count || gExtLearn.count)) {
            NSMutableDictionary *f = [NSMutableDictionary dictionary];
            for (NSString *k in all) {
                if ([gExtSet containsObject:k] || [gExtLearn containsObject:k]) f[k] = all[k];
            }
            if (f.count) return [f copy];
        }
    }
    return [all copy];
}

static NSString *AACExtStringsQuote(NSString *s) {
    NSMutableString *m = [NSMutableString stringWithString:s];
    [m replaceOccurrencesOfString:@"\\" withString:@"\\\\" options:0 range:NSMakeRange(0, m.length)];
    [m replaceOccurrencesOfString:@"\"" withString:@"\\\"" options:0 range:NSMakeRange(0, m.length)];
    [m replaceOccurrencesOfString:@"\n" withString:@"\\n" options:0 range:NSMakeRange(0, m.length)];
    [m replaceOccurrencesOfString:@"\r" withString:@"\\r" options:0 range:NSMakeRange(0, m.length)];
    [m replaceOccurrencesOfString:@"\t" withString:@"\\t" options:0 range:NSMakeRange(0, m.length)];
    return m;
}

static NSURL *AACExtWriteExport(NSDictionary<NSString *, NSString *> *d, BOOL json) {
    NSString *base = @"AccentColorAll";
    if (gExtDylibs.count == 1) {
        NSString *b = [gExtDylibs.firstObject stringByDeletingPathExtension];
        if (b.length) base = b;
    }
    base = [base stringByReplacingOccurrencesOfString:@"/" withString:@"_"];
    NSString *file = [NSString stringWithFormat:@"%@_vi.%@", base, json ? @"json" : @"strings"];
    NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent:file];
    NSData *data = nil;
    if (json) {
        data = [NSJSONSerialization dataWithJSONObject:d options:NSJSONWritingPrettyPrinted | NSJSONWritingSortedKeys error:nil];
    } else {
        NSMutableString *out = [NSMutableString string];
        for (NSString *k in [d.allKeys sortedArrayUsingSelector:@selector(compare:)]) {
            [out appendFormat:@"\"%@\" = \"%@\";\n", AACExtStringsQuote(k), AACExtStringsQuote(d[k])];
        }
        data = [out dataUsingEncoding:NSUTF8StringEncoding];
    }
    if (!data.length) return nil;
    [NSFileManager.defaultManager removeItemAtPath:path error:nil];
    if (![data writeToFile:path atomically:YES]) return nil;
    return [NSURL fileURLWithPath:path];
}

static void AACExtClear(BOOL includeUser) {
    @synchronized (AACExtLock()) {
        [gExtCache removeAllObjects];
        [gExtFailed removeAllObjects];
        [gExtMemo removeAllObjects];
        [gExtMiss removeAllObjects];
        [gExtQueue removeAllObjects];
        [gExtQueued removeAllObjects];
        if (includeUser) [gExtUser removeAllObjects];
        AACExtRebuildSub();
    }
    AACExtSaveSoon();
}

static void AACExtInit(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    gExtCache = AACExtLoadFile(@"ExtTrans.json");
    gExtUser = AACExtLoadFile(@"ExtUser.json");
    gExtSet = [NSMutableSet set];
    gExtLearn = [NSMutableSet setWithArray:AACExtLoadFile(@"ExtLearn.json").allKeys];
    gExtFmt = [NSMutableArray array];
    gExtMemo = [NSMutableDictionary dictionary];
    gExtMiss = [NSMutableSet set];
    gExtQueue = [NSMutableArray array];
    gExtQueued = [NSMutableSet set];
    gExtFailed = [NSMutableDictionary dictionary];
    gExtFoundNames = [NSMutableSet set];
    NSMutableArray<NSString *> *names = [NSMutableArray array];
    id saved = [d objectForKey:kExtDylibsKey];
    if ([saved isKindOfClass:NSArray.class]) {
        for (id n in (NSArray *)saved) {
            if ([n isKindOfClass:NSString.class] && [(NSString *)n length]) [names addObject:n];
        }
    }
    NSString *oldName = [d stringForKey:kExtDylibKey];
    if (!names.count && oldName.length) [names addObject:oldName];
    NSMutableSet<NSString *> *keySet = [NSMutableSet set];
    NSMutableArray<NSString *> *uniq = [NSMutableArray array];
    for (NSString *n in names) {
        NSString *k = n.lowercaseString;
        if ([keySet containsObject:k]) continue;
        [keySet addObject:k];
        [uniq addObject:n];
    }
    gExtDylibs = uniq.count ? [uniq copy] : nil;
    gExtDylibKeys = uniq.count ? [keySet copy] : nil;
    AACExtRebuildSub();
    gExtApp = [d boolForKey:kExtAppKey];
    gExtOn = [d boolForKey:kExtOnKey] || gExtApp;
    gExtAllLang = [d boolForKey:kExtOnKey];   // đã gộp vào công tắc “Dịch dylib ngoài”
    if (gExtOn) AACExtInstallHooks();
    NSInteger eg = [d integerForKey:kExtEngineKey];
    gExtEngine = (eg >= 0 && eg <= 2) ? eg : 0;
    gExtRetry = [NSMutableDictionary dictionary];
    gExtPatchSrc = [d boolForKey:kExtOnKey];
    gExtPatched = [NSMutableSet set];
    static dispatch_once_t patchOnce;
    dispatch_once(&patchOnce, ^{ _dyld_register_func_for_add_image(AACExtImageAdded); });
    AACExtPatchAllSoon();
    if (gExtOn) AACExtAutoSoon();
    if (gExtApp) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ AACExtAppPrefetch(); });
}

static UIColor *ColorFromHex(NSString *s) {
    s = [[s stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet] uppercaseString];
    if ([s hasPrefix:@"#"]) s = [s substringFromIndex:1];
    if (s.length != 6) return nil;
    unsigned v = 0;
    NSScanner *sc = [NSScanner scannerWithString:s];
    if (![sc scanHexInt:&v] || !sc.isAtEnd) return nil;
    gRaw = YES;
    UIColor *c = [UIColor colorWithRed:((v >> 16) & 255) / 255.0
                                 green:((v >> 8) & 255) / 255.0
                                  blue:(v & 255) / 255.0
                                 alpha:1.0];
    gRaw = NO;
    return c;
}

static NSString *HexFromRGB(CGFloat r, CGFloat g, CGFloat b) {
    #define CH(x) ((int)lround(fmax(0, fmin(1, x)) * 255))
    return [NSString stringWithFormat:@"%02X%02X%02X", CH(r), CH(g), CH(b)];
    #undef CH
}

static NSString *HexFromColor(UIColor *c) {
    CGFloat r = 0, g = 0, b = 0, a = 0;
    [c getRed:&r green:&g blue:&b alpha:&a];
    return HexFromRGB(r, g, b);
}

static UIColor *DarkVariant(UIColor *c) {
    CGFloat r = 0, g = 0, b = 0, a = 0;
    [c getRed:&r green:&g blue:&b alpha:&a];
    CGFloat lum = 0.2126 * r + 0.7152 * g + 0.0722 * b;
    const CGFloat target = 0.6;
    if (lum >= target) return c;
    CGFloat f = (target - lum) / (1.0 - lum);
    gRaw = YES;
    UIColor *o = [UIColor colorWithRed:r + (1 - r) * f green:g + (1 - g) * f blue:b + (1 - b) * f alpha:1.0];
    gRaw = NO;
    return o;
}

static inline int BlueClass(CGFloat r, CGFloat g, CGFloat b) {
    CGFloat mx = fmax(r, fmax(g, b)), mn = fmin(r, fmin(g, b));
    if (b < mx || mx - mn < 0.001) return 0;
    CGFloat h = 60.0 * (4.0 + (r - g) / (mx - mn));
    if (h < 195.0 || h > 230.0) return 0;
    CGFloat sat = (mx - mn) / mx;
    if (mx >= 0.75 && sat >= 0.55) return 1;
    if (mx >= 0.90 && sat >= 0.05 && sat <= 0.30) return 2;
    return 0;
}

static BOOL CGRGBA(CGColorRef c, CGFloat *r, CGFloat *g, CGFloat *b, CGFloat *a) {
    if (!c) return NO;
    CGColorSpaceRef cs = CGColorGetColorSpace(c);
    if (!cs) return NO;
    size_t n = CGColorGetNumberOfComponents(c);
    const CGFloat *k = CGColorGetComponents(c);
    if (!k) return NO;
    CGColorSpaceModel m = CGColorSpaceGetModel(cs);
    if (m == kCGColorSpaceModelMonochrome && n >= 2) {
        *r = *g = *b = k[0]; *a = k[1];
        return YES;
    }
    if (m == kCGColorSpaceModelRGB && n >= 4) {
        *r = k[0]; *g = k[1]; *b = k[2]; *a = k[3];
        return YES;
    }
    return NO;
}

static inline BOOL IsOurs(CGColorRef c) {
    return c == gCGLight[0] || c == gCGDark[0] || c == gCGSoftLight[0] || c == gCGSoftDark[0] || c == gCGWhite;
}

static inline CGColorRef CGFor(int cat, BOOL soft) {
    if (gDark) return soft ? gCGSoftDark[cat] : gCGDark[cat];
    return soft ? gCGSoftLight[cat] : gCGLight[cat];
}

static NSString *CurHex(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    return [d stringForKey:kHexKey] ?: [d stringForKey:@"AccentColorAll_Hex_0"] ?: kDefaultHex;
}

static void RefreshCache(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    if (!gKeep) gKeep = [NSMutableArray new];
    gMaster = [d boolForKey:kMasterKey];
    gKbBarOn = [d boolForKey:kKbBarKey];
    gKbTopOn = [d boolForKey:kKbTopKey];
    gClipOn = [d boolForKey:kClipKey];
    gCopyLogOn = [d boolForKey:kCopyLogKey];
    if (gClipOn && gCopyLogOn) { gCopyLogOn = NO; [d setBool:NO forKey:kCopyLogKey]; }
    gClipAutoPaste = [d boolForKey:kClipAutoKey];
    gClipSaveImg = [d boolForKey:kClipImgKey];
    gBgDeclare = [d boolForKey:kBgDeclareKey];
    gHideSB = [d boolForKey:kHideSBKey];
    gHideHome = [d boolForKey:kHideHomeKey];
    UIColor *light = ColorFromHex(CurHex()) ?: ColorFromHex(kDefaultHex);
    UIColor *dark = DarkVariant(light);
    UIColor *dyn = [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *t) {
        return t.userInterfaceStyle == UIUserInterfaceStyleDark ? dark : light;
    }];
    [gKeep addObject:dyn];
    if (gKeep.count > 8) [gKeep removeObjectAtIndex:0];
    if (!gCGWhite) gCGWhite = CGColorCreateGenericRGB(1, 1, 1, 1);
    CGFloat a = 1;
    [light getRed:&gRGBL[0] green:&gRGBL[1] blue:&gRGBL[2] alpha:&a];
    [dark getRed:&gRGBD[0] green:&gRGBD[1] blue:&gRGBD[2] alpha:&a];
    gCGLight[0] = CGColorCreateCopy(light.CGColor);
    gCGDark[0] = CGColorCreateCopy(dark.CGColor);
    gCGSoftLight[0] = CGColorCreateCopyWithAlpha(light.CGColor, 0.2);
    gCGSoftDark[0] = CGColorCreateCopyWithAlpha(dark.CGColor, 0.2);
    gColor[0] = dyn;
    gOn[0] = gMaster;
    gVersion++;
}

static BOOL IsDarkRGBA(CGFloat r, CGFloat g, CGFloat b, CGFloat a, CGFloat thr) {
    return a >= 0.99 && r < thr && g < thr && b < thr;
}

static BOOL IsBlackColor(UIColor *c) {
    CGFloat r = 0, g = 0, b = 0, a = 0;
    return [c getRed:&r green:&g blue:&b alpha:&a] && IsDarkRGBA(r, g, b, a, 0.03);
}
static BOOL IsInkColor(UIColor *c) {
    CGFloat r = 0, g = 0, b = 0, a = 0;
    return [c getRed:&r green:&g blue:&b alpha:&a] && IsDarkRGBA(r, g, b, a, 0.16);
}
static BOOL IsWhiteColor(UIColor *c) {
    CGFloat r = 0, g = 0, b = 0, a = 0;
    return [c getRed:&r green:&g blue:&b alpha:&a] && a >= 0.99 && r > 0.97 && g > 0.97 && b > 0.97;
}

static BOOL IsBlackCG(CGColorRef c) {
    CGFloat r, g, b, a;
    return CGRGBA(c, &r, &g, &b, &a) && IsDarkRGBA(r, g, b, a, 0.03);
}
static BOOL IsInkCG(CGColorRef c) {
    CGFloat r, g, b, a;
    return CGRGBA(c, &r, &g, &b, &a) && IsDarkRGBA(r, g, b, a, 0.16);
}
static BOOL IsWhiteCG(CGColorRef c) {
    CGFloat r, g, b, a;
    return CGRGBA(c, &r, &g, &b, &a) && a >= 0.99 && r > 0.97 && g > 0.97 && b > 0.97;
}

static BOOL IsFillCandidateCG(CGColorRef c)    { return IsBlackCG(c) || (gDark && IsWhiteCG(c)); }
static BOOL IsFillCandidateColor(UIColor *c)   { return IsBlackColor(c) || (gDark && IsWhiteColor(c)); }

static BOOL IsAccentCG(CGColorRef c) {
    if (!c || !gColor[0]) return NO;
    CGFloat r, g, b, a;
    if (!CGRGBA(c, &r, &g, &b, &a) || a < 0.99) return NO;
    for (int d = 0; d < 2; d++) {
        const CGFloat *q = d ? gRGBD : gRGBL;
        if (fabs(r - q[0]) < 0.02 && fabs(g - q[1]) < 0.02 && fabs(b - q[2]) < 0.02) return YES;
    }
    return NO;
}

static BOOL FillValid(CALayer *a) {
    if (!a || !IsAccentCG(a.backgroundColor)) return NO;
    CGSize sz = a.bounds.size;
    if (sz.width < 1 || sz.height < 1) return NO;
    CALayer *p = a;
    for (int i = 0; i < 6 && p; i++, p = p.superlayer) {
        if (p.hidden || p.opacity < 0.5f) return NO;
    }
    return YES;
}

static BOOL LayerUnderFill(CALayer *l) {
    for (int i = 0; i < 4 && l; i++, l = l.superlayer)
        if (FillValid(l)) return YES;
    return NO;
}

static BOOL LayerInsideFill(CALayer *l) {
    CALayer *p = l.superlayer;
    for (int i = 0; i < 4 && p; i++, p = p.superlayer) {
        if (!FillValid(p)) continue;
        CGRect r = [l convertRect:l.bounds toLayer:p];
        if (CGRectContainsRect(CGRectInset(p.bounds, -6, -6), r)) return YES;
    }
    return NO;
}

static CGColorRef IconShapeColor(CALayer *l) {
    if (gCGWhite && LayerInsideFill(l)) return gCGWhite;
    return CGFor(AACIcon, NO);
}

static CGColorRef LayerRemap(CGColorRef c, int cat, int *clsOut) {
    if (!c || !gOn[cat] || IsOurs(c)) return NULL;
    CGColorSpaceRef cs = CGColorGetColorSpace(c);
    if (!cs || CGColorSpaceGetModel(cs) != kCGColorSpaceModelRGB) return NULL;
    CGFloat r, g, b, a;
    if (!CGRGBA(c, &r, &g, &b, &a)) return NULL;
    int cls = BlueClass(r, g, b);
    if (cls == 0) return NULL;
    if (clsOut) *clsOut = cls;
    return CGFor(cat, cls == 2);
}

static UIColor *ColorRemap(UIColor *c, int cat, int *clsOut) {
    if (!c || !gOn[cat] || gRaw) return nil;
    CGFloat r = 0, g = 0, b = 0, a = 0;
    if (![c getRed:&r green:&g blue:&b alpha:&a]) return nil;
    int cls = BlueClass(r, g, b);
    if (cls == 0) return nil;
    if (clsOut) *clsOut = cls;
    return cls == 2 ? [gColor[cat] colorWithAlphaComponent:0.2] : gColor[cat];
}

static UIColor *RemapRGBA(CGFloat r, CGFloat g, CGFloat b, CGFloat a) {
    if (gRaw || !gMaster || !gOn[AACFill] || !gColor[AACFill]) return nil;
    int cls = BlueClass(r, g, b);
    if (!cls) return nil;
    CGFloat al = (cls == 2 ? 0.2 : 1.0) * a;
    if (al >= 0.99) return gColor[AACFill];
    gRaw = YES;
    UIColor *res = [gColor[AACFill] colorWithAlphaComponent:al];
    gRaw = NO;
    return res;
}

static BOOL RemapComps(CGFloat *r, CGFloat *g, CGFloat *b, CGFloat *a) {
    if (gRaw || !gMaster || !gOn[AACFill]) return NO;
    int cls = BlueClass(*r, *g, *b);
    if (!cls) return NO;
    const CGFloat *q = AccRGB();
    *a = *a * (cls == 2 ? 0.2 : 1.0);
    *r = q[0]; *g = q[1]; *b = q[2];
    return YES;
}

static inline void Unpre(const uint8_t *px, CGFloat *r, CGFloat *g, CGFloat *b) {
    CGFloat a = px[3];
    *r = fmin(1, px[0] / a); *g = fmin(1, px[1] / a); *b = fmin(1, px[2] / a);
}

static uint8_t *FlatBuf(UIImage *img, size_t *pw, size_t *ph, CGContextRef *pctx) {
    CGSize sz = img.size;
    UIGraphicsImageRendererFormat *fmt = [UIGraphicsImageRendererFormat preferredFormat];
    fmt.scale = img.scale > 0 ? img.scale : 1;
    fmt.opaque = NO;
    UIImage *flat = [[[UIGraphicsImageRenderer alloc] initWithSize:sz format:fmt]
        imageWithActions:^(UIGraphicsImageRendererContext *rc) {
            [img drawInRect:CGRectMake(0, 0, sz.width, sz.height)];
        }];
    CGImageRef cg = flat.CGImage;
    size_t w = cg ? CGImageGetWidth(cg) : 0, h = cg ? CGImageGetHeight(cg) : 0;
    if (!cg || w == 0 || h == 0 || w > 256 || h > 256) return NULL;
    uint8_t *buf = calloc(w * h, 4);
    if (!buf) return NULL;
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(buf, w, h, 8, w * 4, cs,
        kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(cs);
    if (!ctx) { free(buf); return NULL; }
    CGContextDrawImage(ctx, CGRectMake(0, 0, w, h), cg);
    *pw = w; *ph = h; *pctx = ctx;
    return buf;
}

static UIImage *FlatFinish(CGContextRef ctx, uint8_t *buf, CGFloat scale) {
    CGImageRef o = CGBitmapContextCreateImage(ctx);
    CGContextRelease(ctx);
    free(buf);
    if (!o) return nil;
    UIImage *out = [UIImage imageWithCGImage:o scale:scale orientation:UIImageOrientationUp];
    CGImageRelease(o);
    return out;
}

#define AAC_MONO_N 64
static struct { CGImageRef img; int res; } gMonoRing[AAC_MONO_N];
static int gMonoNext;
static os_unfair_lock gMonoLock = OS_UNFAIR_LOCK_INIT;

static int CGImageIsBlackMono(CGImageRef cg) {
    if (!cg) return 0;
    os_unfair_lock_lock(&gMonoLock);
    for (int i = 0; i < AAC_MONO_N; i++) {
        if (gMonoRing[i].img == cg) { int r = gMonoRing[i].res; os_unfair_lock_unlock(&gMonoLock); return r; }
    }
    os_unfair_lock_unlock(&gMonoLock);
    if (!RATE_LIMIT(120)) return -1;
    int res = 0;
    enum { N = 24 };
    uint8_t buf[N * N * 4];
    memset(buf, 0, sizeof buf);
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(buf, N, N, 8, N * 4, cs,
        kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(cs);
    if (ctx) {
        CGContextDrawImage(ctx, CGRectMake(0, 0, N, N), cg);
        CGContextRelease(ctx);
        int solid = 0, clear = 0, bad = 0;
        for (int i = 0; i < N * N; i++) {
            const uint8_t *px = buf + i * 4;
            if (px[3] < 40) { clear++; continue; }
            solid++;
            int mxc = MAX(px[0], MAX(px[1], px[2]));
            if (mxc * 100 > 30 * px[3]) { bad++; break; }
        }
        res = (solid >= 6 && clear >= 1 && bad == 0 && solid * 100 <= N * N * 62) ? 1 : 0;
        if (CGImageGetWidth(cg) <= 256 && CGImageGetHeight(cg) <= 256) {
            CGImageRef keep = CGImageRetain(cg);
            os_unfair_lock_lock(&gMonoLock);
            CGImageRef old = gMonoRing[gMonoNext].img;
            gMonoRing[gMonoNext].img = keep;
            gMonoRing[gMonoNext].res = res;
            gMonoNext = (gMonoNext + 1) % AAC_MONO_N;
            os_unfair_lock_unlock(&gMonoLock);
            if (old) CGImageRelease(old);
        }
    }
    return res;
}

static BOOL ImageIsBlackMono(UIImage *img) {
    NSNumber *cached = objc_getAssociatedObject(img, kMonoBlack);
    if (cached) return cached.boolValue;
    if (!img.CGImage || img.images.count > 1) return NO;
    int r = CGImageIsBlackMono(img.CGImage);
    if (r < 0) return NO;
    objc_setAssociatedObject(img, kMonoBlack, @(r == 1), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return r == 1;
}

static CGImageRef CopyTintedCG(CGImageRef src, CGColorRef color) {
    if (!src || !color) return NULL;
    size_t w = CGImageGetWidth(src), h = CGImageGetHeight(src);
    if (w == 0 || h == 0 || w > 512 || h > 512) return NULL;
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(NULL, w, h, 8, 0, cs,
        kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(cs);
    if (!ctx) return NULL;
    CGRect r = CGRectMake(0, 0, w, h);
    CGContextDrawImage(ctx, r, src);
    CGContextSetBlendMode(ctx, kCGBlendModeSourceIn);
    CGContextSetFillColorWithColor(ctx, color);
    CGContextFillRect(ctx, r);
    CGImageRef out = CGBitmapContextCreateImage(ctx);
    CGContextRelease(ctx);
    return out;
}

static BOOL KbName(NSString *cn) {
    return [cn hasPrefix:@"UIKB"] || [cn containsString:@"Keyboard"] || [cn containsString:@"UIInputWindow"];
}

static BOOL ViewInKeyboard(UIView *v) {
    if (!v) return NO;
    if (gOwnUI > 0) {
        UIView *p = v;
        for (int i = 0; i < 20 && p; i++, p = p.superview)
            if (objc_getAssociatedObject(p, kNoTouch)) return NO;
    }
    UIWindow *w = v.window;
    if (w && AAC_CLS_KB(w.class)) return YES;
    for (int i = 0; i < 10 && v; i++, v = v.superview)
        if (AAC_CLS_KB(v.class)) return YES;
    return NO;
}

static BOOL IsKeyboardLayer(CALayer *l) {
    BOOL checked = NO;
    for (int i = 0; i < 10 && l; i++, l = l.superlayer) {
        if (gOwnUI > 0 && objc_getAssociatedObject(l, kNoTouch)) return NO;
        if (AAC_CLS_KB(l.class)) return YES;
        id d = l.delegate;
        if (d) {
            if (AAC_CLS_KB([d class])) return YES;
            if (!checked && [d isKindOfClass:UIView.class]) {
                checked = YES;
                if (ViewInKeyboard((UIView *)d)) return YES;
            }
        }
    }
    return NO;
}

static BOOL OnAccentKey(CALayer *l) {
    CGSize s = l.bounds.size;
    CALayer *p = l.superlayer;
    for (int i = 0; i < 2 && p; i++, p = p.superlayer) {
        CGPoint c = [l convertPoint:CGPointMake(s.width / 2, s.height / 2) toLayer:p];
        int n = 0;
        for (CALayer *o in p.sublayers) {
            if (++n > 24) break;
            if (o != l && objc_getAssociatedObject(o, kKbBlue) && CGRectContainsPoint(o.frame, c)) return YES;
        }
    }
    return NO;
}

__attribute__((unused)) static BOOL KbBadName(NSString *cn) {
    return [cn containsString:@"Candidate"] || [cn containsString:@"Prediction"] ||
           [cn containsString:@"Suggestion"] || [cn containsString:@"Autocorrect"] ||
           [cn containsString:@"QuickType"];
}

static BOOL SpaceGeom(CGPoint c, CGFloat lw) {
    CGSize ss = UIScreen.mainScreen.bounds.size;
    if (ss.width <= 0 || lw < 24 || lw > ss.width * 0.8) return NO;
    return fabs(c.x - ss.width / 2) <= ss.width * 0.22 && c.y >= ss.height * 0.6;
}

static BOOL SpaceKeyLabel(UIView *lb) {
    UIWindow *w = lb.window;
    if (!w) return NO;
    UIView *p = lb;
    for (int i = 0; i < 8 && p; i++, p = p.superview)
        if (AAC_CLS_BAD(p.class)) return NO;
    CGSize b = lb.bounds.size;
    CGPoint c = [lb convertPoint:CGPointMake(b.width / 2, b.height / 2) toView:nil];
    c = [w convertPoint:c toCoordinateSpace:UIScreen.mainScreen.coordinateSpace];
    return SpaceGeom(c, b.width);
}

static BOOL SpaceKeyLayer(CALayer *l) {
    CGSize b = l.bounds.size;
    CGPoint pt = CGPointMake(b.width / 2, b.height / 2);
    CALayer *p = l;
    for (int i = 0; i < 30 && p; i++) {
        if (AAC_CLS_BAD(p.class)) return NO;
        id d = p.delegate;
        if (d && AAC_CLS_BAD([d class])) return NO;
        CALayer *sup = p.superlayer;
        if (!sup) break;
        pt = [p convertPoint:pt toLayer:sup];
        p = sup;
    }
    return SpaceGeom(pt, b.width);
}

static CGImageRef KbRender(CGImageRef src, size_t w, size_t h, BOOL spaceOK, int *pmode) {
    uint8_t *buf = calloc(w * h, 4);
    if (!buf) return NULL;
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(buf, w, h, 8, w * 4, cs,
        kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(cs);
    if (!ctx) { free(buf); return NULL; }
    CGContextDrawImage(ctx, CGRectMake(0, 0, w, h), src);

    size_t total = w * h;
    int solid = 0, blue = 0, gray = 0, blk = 0, lt = 0, clear = 0, lo = 0, hi = 0;
    for (size_t i = 0; i < total; i++) {
        const uint8_t *px = buf + i * 4;
        if (px[3] < 24) { clear++; continue; }
        solid++;
        CGFloat r, g, b;
        Unpre(px, &r, &g, &b);
        if (BlueClass(r, g, b) == 1) { blue++; continue; }
        CGFloat mx = fmax(r, fmax(g, b)), mn = fmin(r, fmin(g, b));
        if (mx - mn > 0.12) continue;
        gray++;
        CGFloat lum = (r + g + b) / 3.0;
        if (lum < 0.3) blk++;
        else if (lum > 0.75) lt++;
        if (lum < 0.6) lo++;
        if (lum > 0.8) hi++;
    }

    BOOL glyph = (size_t)clear * 100 >= 30 * total;
    int mode = 0;
    if (solid >= 30 && blue * 100 >= 35 * solid) mode = 1;
    else if (solid >= 20 && gray * 100 >= 85 * solid && glyph && lt * 100 >= 55 * solid && blk * 100 <= 20 * solid) mode = 3;
    else if (solid >= 20 && gray * 100 >= 85 * solid && blk >= 6 &&
             (blk * 100 <= 45 * solid || (size_t)clear * 100 >= 40 * total) &&
             (lt * 100 >= 20 * solid || (size_t)clear * 100 >= 30 * total)) mode = 2;
    else if (spaceOK && solid >= 200 && gray * 100 >= 85 * solid && hi >= 8 && hi * 100 <= 30 * solid &&
             lo * 100 >= 60 * solid) mode = 4;
    *pmode = mode;
    if (!mode) { CGContextRelease(ctx); free(buf); return NULL; }

    const CGFloat *q = AccRGB();
    for (size_t i = 0; i < total; i++) {
        uint8_t *px = buf + i * 4;
        if (px[3] == 0) continue;
        CGFloat a = px[3], r, g, b, n[3];
        Unpre(px, &r, &g, &b);
        if (mode == 1) {
            if (BlueClass(r, g, b) != 1) continue;
            n[0] = q[0]; n[1] = q[1]; n[2] = q[2];
        } else if (mode == 4) {
            CGFloat mx = fmax(r, fmax(g, b)), mn = fmin(r, fmin(g, b));
            if (mx - mn > 0.12) continue;
            CGFloat lum = (r + g + b) / 3.0;
            if (lum < 0.55) continue;
            CGFloat t = fmin(1, (lum - 0.55) / 0.3);
            CGFloat o[3] = { r, g, b };
            for (int k = 0; k < 3; k++) n[k] = o[k] * (1 - t) + q[k] * t;
        } else {
            CGFloat mx = fmax(r, fmax(g, b)), mn = fmin(r, fmin(g, b));
            if (mx - mn > 0.12) continue;
            CGFloat t = fmax(0, fmin(1, (r + g + b) / 3.0));
            for (int k = 0; k < 3; k++) n[k] = mode == 2 ? q[k] * (1 - t) + t : q[k] * t;
        }
        for (int k = 0; k < 3; k++) px[k] = (uint8_t)lround(fmax(0, fmin(1, n[k])) * a);
    }
    CGImageRef out = CGBitmapContextCreateImage(ctx);
    CGContextRelease(ctx);
    free(buf);
    return out;
}

static CGImageRef KbRecolor(CGImageRef src, CALayer *l) {
    if (!src || !gMaster || !gOn[AACIcon]) return NULL;
    size_t w = CGImageGetWidth(src), h = CGImageGetHeight(src);
    if (w < 8 || h < 8 || w > 1600 || h > 500) return NULL;
    BOOL big = w > 400;
    BOOL spaceOK = big && l && SpaceKeyLayer(l);
    if (!gKbCache) { gKbCache = [NSCache new]; gKbCache.countLimit = 400; }
    NSString *key = [NSString stringWithFormat:@"%p:%d:%d", src, gVersion * 2 + (gDark ? 1 : 0), spaceOK ? 1 : 0];
    NSArray *e = [gKbCache objectForKey:key];
    if (!e) {
        if (big) { if (!RATE_LIMIT(30)) return NULL; }
        else     { if (!RATE_LIMIT(400)) return NULL; }
        int mode = 0;
        CGImageRef o = KbRender(src, w, h, spaceOK, &mode);
        e = @[(__bridge id)src, o ? (__bridge id)o : (id)NSNull.null, @(mode)];
        if (o) CGImageRelease(o);
        [gKbCache setObject:e forKey:key];
    }
    int mode = [e[2] intValue];
    if (!mode) return NULL;
    if (big && !(mode == 2 || (spaceOK && (mode == 3 || mode == 4)))) return NULL;
    if (mode == 3 && l && OnAccentKey(l)) return NULL;
    if (mode == 1 && l) objc_setAssociatedObject(l, kKbBlue, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return CGImageRetain((__bridge CGImageRef)e[1]);
}

static void FixDoubleTint(CALayer *l) {
    if (!l || !gCGWhite) return;
    @try {
        id m = [l valueForKey:@"contentsMultiplyColor"];
        if (m && CFGetTypeID((__bridge CFTypeRef)m) == CGColorGetTypeID() &&
            !IsWhiteCG((__bridge CGColorRef)m)) {
            [l setContentsMultiplyColor:gCGWhite];
        }
    } @catch (NSException *e) {}
}

static void SetKbContents(CALayer *l, CGImageRef k) {
    gInContents = YES;
    l.contents = (__bridge id)k;
    gInContents = NO;
    FixDoubleTint(l);
}

static void KbLate(CALayer *l) {
    if (!l || !gMaster || !gOn[AACIcon] || !OnMain() || !l.superlayer) return;
    if (objc_getAssociatedObject(l, kKbSrc) || objc_getAssociatedObject(l, kContentsSrc) || objc_getAssociatedObject(l, kImgView)) return;
    id c = l.contents;
    if (!c || CFGetTypeID((__bridge CFTypeRef)c) != CGImageGetTypeID() || [l isKindOfClass:CAShapeLayer.class]) return;
    CGSize s = l.bounds.size;
    if (s.width > 800 || s.height > 240) return;
    NSNumber *n = objc_getAssociatedObject(l, kKbTries);
    if (objc_getAssociatedObject(l, kKbTried) != c) {
        objc_setAssociatedObject(l, kKbTried, c, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        n = nil;
    }
    if (n.intValue >= 4) return;
    objc_setAssociatedObject(l, kKbTries, @(n.intValue + 1), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (!IsKeyboardLayer(l)) return;
    CGImageRef k = KbRecolor((__bridge CGImageRef)c, l);
    if (!k) return;
    objc_setAssociatedObject(l, kKbSrc, c, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    SetKbContents(l, k);
    CGImageRelease(k);
}

static NSString *TextOf(id s) {
    if ([s isKindOfClass:NSAttributedString.class]) return [(NSAttributedString *)s string];
    return [s isKindOfClass:NSString.class] ? s : nil;
}

static BOOL KbCol(UIColor *c, BOOL one) { return c && (IsInkColor(c) || (one && IsWhiteColor(c))); }

static BOOL KbGrayLum(CGFloat r, CGFloat g, CGFloat b, CGFloat a, BOOL allowLight) {
    if (a < 0.3) return NO;
    CGFloat mx = fmax(r, fmax(g, b)), mn = fmin(r, fmin(g, b));
    if (mx - mn > 0.12) return NO;
    CGFloat lum = (r + g + b) / 3.0;
    return lum < 0.4 || (allowLight && lum > 0.7);
}

static BOOL KbColSpace(UIColor *c, UITraitCollection *tc, BOOL allowLight) {
    if (!c) return NO;
    UIColor *rc = tc ? [c resolvedColorWithTraitCollection:tc] : c;
    CGFloat r = 0, g = 0, b = 0, a = 0;
    if (![rc getRed:&r green:&g blue:&b alpha:&a]) return NO;
    return KbGrayLum(r, g, b, a, allowLight);
}

static BOOL KbCGSpaceCol(CGColorRef c, BOOL allowLight) {
    if (!c || IsOurs(c)) return NO;
    CGFloat r, g, b, a;
    if (!CGRGBA(c, &r, &g, &b, &a)) return NO;
    return KbGrayLum(r, g, b, a, allowLight);
}

static BOOL KbColAny(UIColor *c, BOOL space, BOOL one, UITraitCollection *tc) {
    if (!c || c == gColor[AACIcon]) return NO;
    if (space) return KbColSpace(c, tc, one);
    return KbCol(c, one);
}

static NSMutableAttributedString *KbAttrFix(NSAttributedString *as, BOOL space, BOOL one, UITraitCollection *tc) {
    if (!as || as.length == 0 || !gColor[AACIcon]) return nil;
    __block NSMutableAttributedString *m = nil;
    [as enumerateAttribute:NSForegroundColorAttributeName
                   inRange:NSMakeRange(0, as.length)
                   options:0
                usingBlock:^(id v, NSRange r, BOOL *stop) {
        if ([v isKindOfClass:UIColor.class] && KbColAny((UIColor *)v, space, one, tc)) {
            if (!m) m = [as mutableCopy];
            [m addAttribute:NSForegroundColorAttributeName value:gColor[AACIcon] range:r];
        }
    }];
    return m;
}

static CGColorRef KbTextColor(CGColorRef c, id str, CALayer *l) {
    NSString *t = TextOf(str);
    if (!c || t.length == 0 || t.length > 40) return NULL;
    BOOL space = NO;
    if (t.length > 3) {
        if (!l || !(IsInkCG(c) || (gDark && IsWhiteCG(c)) || KbCGSpaceCol(c, gDark)) || !SpaceKeyLayer(l)) return NULL;
        space = YES;
    }
    if (IsInkCG(c) || (gDark && (t.length == 1 || space) && IsWhiteCG(c)) || (space && KbCGSpaceCol(c, gDark)))
        return CGFor(AACIcon, NO);
    return NULL;
}

static void KbTextFix(CALayer *l) {
    if (!gOn[AACIcon] || ![l isKindOfClass:CATextLayer.class]) return;
    CATextLayer *t = (CATextLayer *)l;
    id str = t.string;
    NSString *s = TextOf(str);
    if (s.length == 0 || s.length > 40) return;
    CGColorRef fg = t.foregroundColor;
    BOOL isAttr = [str isKindOfClass:NSAttributedString.class];
    BOOL longTxt = s.length > 3;
    BOOL fgHit = fg && (IsInkCG(fg) || (gDark && IsWhiteCG(fg)) || (longTxt && KbCGSpaceCol(fg, gDark)));
    if (!fgHit && !isAttr) return;
    if (!IsKeyboardLayer(l)) return;
    BOOL space = NO;
    if (longTxt) {
        if (!SpaceKeyLayer(l)) return;
        space = YES;
    }
    BOOL one = gDark && (s.length == 1 || space);
    if (fg && (IsInkCG(fg) || (one && IsWhiteCG(fg)) || (space && KbCGSpaceCol(fg, gDark)))) t.foregroundColor = CGFor(AACIcon, NO);
    if (isAttr && gColor[AACIcon]) {
        NSMutableAttributedString *m = KbAttrFix((NSAttributedString *)str, space, one, nil);
        if (m) t.string = m;
    }
}

static void KbLabelFix(UILabel *lb) {
    if (!gMaster || !gOn[AACIcon] || !gColor[AACIcon] || !OnMain()) return;
    NSString *t = lb.text ?: lb.attributedText.string;
    if (t.length == 0 || t.length > 40 || !ViewInKeyboard(lb)) return;
    BOOL space = NO;
    if (t.length > 3) {
        if (!SpaceKeyLabel(lb)) return;
        space = YES;
    }
    UITraitCollection *tc = lb.traitCollection;
    BOOL dk = gDark || tc.userInterfaceStyle == UIUserInterfaceStyleDark;
    BOOL one = dk && (t.length == 1 || space);
    if (KbColAny(lb.textColor, space, one, tc)) lb.textColor = gColor[AACIcon];
    NSMutableAttributedString *m = KbAttrFix(lb.attributedText, space, one, tc);
    if (m) lb.attributedText = m;
}

static void KbImageFix(UIImageView *iv) {
    if (gInKbFix || !gMaster || !gOn[AACIcon] || !OnMain()) return;
    UIImage *im = iv.image;
    if (!im || !im.CGImage || objc_getAssociatedObject(im, kKbImg) || objc_getAssociatedObject(im, kNoTouch)) return;
    if (im.isSymbolImage || im.renderingMode == UIImageRenderingModeAlwaysTemplate || im.images.count > 1) return;
    if (im.size.width > 96 || im.size.height > 96) {
        if (im.size.width > 600 || im.size.height > 120 || !SpaceKeyLayer(iv.layer)) return;
    }
    if (!ViewInKeyboard(iv)) return;
    CGImageRef k = KbRecolor(im.CGImage, iv.layer);
    if (!k) return;
    UIImage *out = [UIImage imageWithCGImage:k scale:im.scale orientation:im.imageOrientation];
    CGImageRelease(k);
    if (!out) return;
    objc_setAssociatedObject(out, kKbImg, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    gInKbFix = YES;
    iv.image = out;
    gInKbFix = NO;
}

static BOOL NearControl(CALayer *l) {
    for (int i = 0; i < 4 && l; i++, l = l.superlayer) {
        if (AAC_CLS_CONTROL(l.class)) return YES;
    }
    return NO;
}

static BOOL HasAccentMark(CALayer *l) {
    return objc_getAssociatedObject(l, kFill) || objc_getAssociatedObject(l, kIconShape) ||
           objc_getAssociatedObject(l, kContentsSrc) || objc_getAssociatedObject(l, kKbSrc) ||
           IsAccentCG(l.backgroundColor);
}

static void KillShadowDown(CALayer *l, int depth) {
    if (!l || depth > 4 || !OnMain() || IsKeyboardLayer(l)) return;
    for (CALayer *s in [l.sublayers copy]) {
        CGSize z = s.bounds.size;
        if (z.height > 120 || z.width > 200 || NearControl(s)) continue;
        objc_setAssociatedObject(s, kNoShadow, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        if (s.shadowOpacity > 0) s.shadowOpacity = 0;
        KillShadowDown(s, depth + 1);
    }
}

static void KillShadowUp(CALayer *l, int levels) {
    if (!l || !OnMain()) return;
    for (int i = 0; i < levels && l; i++, l = l.superlayer) {
        if (IsKeyboardLayer(l)) break;
        CGSize s = l.bounds.size;
        if (s.height > 120) break;
        if (i > 0 && s.width > 120) break;
        if (NearControl(l)) break;
        objc_setAssociatedObject(l, kNoShadow, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        if (l.shadowOpacity > 0) l.shadowOpacity = 0;
    }
}

static BOOL SubtreeAccent(CALayer *l, int depth, int *budget) {
    if (!l || depth > 5 || *budget <= 0) return NO;
    for (CALayer *sub in l.sublayers) {
        if ((*budget)-- <= 0) break;
        if (HasAccentMark(sub)) return YES;
        if (SubtreeAccent(sub, depth + 1, budget)) return YES;
    }
    return NO;
}

static BOOL ShadowNamed(CALayer *l) {
    if (AAC_CLS_SHADOW(l.class)) return YES;
    id d = l.delegate;
    return d && AAC_CLS_SHADOW([d class]);
}

static BOOL ShadowEligible(CALayer *l) {
    if (!gMaster || !OnMain()) return NO;
    if (IsKeyboardLayer(l)) return NO;
    if (objc_getAssociatedObject(l, kNoShadow)) return YES;
    if (ShadowNamed(l)) {
        CGSize z = l.bounds.size;
        if (z.height <= 160 && z.width <= 800) return YES;
    }
    CGSize s = l.bounds.size;
    if (s.height > 120 || s.width > 200) return NO;
    if (NearControl(l)) return NO;
    if (HasAccentMark(l)) return YES;
    CGColorRef sc = l.shadowColor;
    if (sc && (IsAccentCG(sc) || IsOurs(sc))) return YES;
    CALayer *p = l.superlayer;
    for (int i = 0; i < 6 && p; i++, p = p.superlayer) {
        CGSize ps = p.bounds.size;
        if (ps.height > 120 || ps.width > 200) break;
        if (HasAccentMark(p)) return YES;
    }
    int budget = 60;
    return SubtreeAccent(l, 0, &budget);
}

static BOOL HasTwinSibling(CALayer *l) {
    CALayer *p = l.superlayer;
    if (!p) return NO;
    CGSize s = l.bounds.size;
    if (s.width < 6 || s.height < 6 || s.width > 64 || s.height > 64) return NO;
    int n = 0;
    for (CALayer *o in p.sublayers) {
        if (++n > 12) break;
        if (o == l || o.hidden || objc_getAssociatedObject(o, kInkTint)) continue;
        CGSize t = o.bounds.size;
        if (fabs(t.width - s.width) > 10 || fabs(t.height - s.height) > 10) continue;
        if (o.contents || [o isKindOfClass:CAShapeLayer.class] || o.sublayers.count > 0) return YES;
    }
    return NO;
}

static void GlowCheck(CALayer *l) {
    if (!l || !gMaster || !OnMain() || l.hidden) return;
    if (!objc_getAssociatedObject(l, kInkTint) || IsKeyboardLayer(l)) return;
    if (HasTwinSibling(l)) l.hidden = YES;
}

static void MarkInk(CALayer *l) {
    if (!l || !OnMain()) return;
    objc_setAssociatedObject(l, kInkTint, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    __weak CALayer *wl = l;
    double delays[3] = { 0.0, 0.3, 1.0 };
    for (int i = 0; i < 3; i++) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delays[i] * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            GlowCheck(wl);
        });
    }
}

static void NoteTint(CALayer *l, CGColorRef c) {
    objc_setAssociatedObject(l, kTintWhite, @(c == gCGWhite), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

static void ReapplyContents(CALayer *l) {
    if (!OnMain()) return;
    id src = objc_getAssociatedObject(l, kContentsSrc);
    if (src) {
        CGColorRef ic = IconShapeColor(l);
        CGImageRef t = CopyTintedCG((__bridge CGImageRef)src, ic);
        if (t) { NoteTint(l, ic); SetKbContents(l, t); CGImageRelease(t); }
        return;
    }
    id ks = objc_getAssociatedObject(l, kKbSrc);
    if (ks) {
        CGImageRef t = KbRecolor((__bridge CGImageRef)ks, l);
        if (t) { SetKbContents(l, t); CGImageRelease(t); }
    }
}

static void RecheckContents(CALayer *l) {
    NSNumber *w = objc_getAssociatedObject(l, kTintWhite);
    if (!w || !objc_getAssociatedObject(l, kContentsSrc)) return;
    BOOL want = (IconShapeColor(l) == gCGWhite);
    if (want != w.boolValue) ReapplyContents(l);
}

static void ApplyShapeColor(CALayer *l) {
    NSNumber *m = objc_getAssociatedObject(l, kIconShape);
    if (!m || ![l isKindOfClass:CAShapeLayer.class]) return;
    CAShapeLayer *sh = (CAShapeLayer *)l;
    CGColorRef c = IconShapeColor(l);
    gInTry = YES;
    if (m.intValue & 1) sh.fillColor   = c;
    if (m.intValue & 2) sh.strokeColor = c;
    gInTry = NO;
}

static void RefreshLayerTree(CALayer *l, int depth) {
    if (depth > 40) return;
    if (gOn[AACIcon]) ApplyShapeColor(l);
    ReapplyContents(l);
    for (CALayer *sub in [l.sublayers copy]) RefreshLayerTree(sub, depth + 1);
}

static void RefreshViewTree(UIView *v, int depth) {
    if (depth > 40) return;
    if (gOn[AACFill]) {
        if ([v isKindOfClass:UISwitch.class]) ((UISwitch *)v).onTintColor = gColor[AACFill];
        else if ([v isKindOfClass:UISlider.class]) ((UISlider *)v).minimumTrackTintColor = gColor[AACFill];
    }
    if ([v isKindOfClass:UITabBar.class]) TabBarFix((UITabBar *)v);
    [v tintColorDidChange];
    [v setNeedsDisplay];
    for (UIView *s in [v.subviews copy]) RefreshViewTree(s, depth + 1);
}

static void ApplyAll(void) {
    RefreshCache();
    if (gOn[AACFill]) {
        [UISwitch appearance].onTintColor = gColor[AACFill];
        [UISlider appearance].minimumTrackTintColor = gColor[AACFill];
    }
    for (UIScene *s in UIApplication.sharedApplication.connectedScenes) {
        if (![s isKindOfClass:UIWindowScene.class]) continue;
        for (UIWindow *w in [((UIWindowScene *)s).windows copy]) {
            gDark = (w.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark);
            w.tintColor = gOn[AACIcon] ? gColor[AACIcon] : nil;
            objc_setAssociatedObject(w, kTintVer, @(gVersion), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            RefreshViewTree(w, 0);
            RefreshLayerTree(w.layer, 0);
        }
    }
}

static void FixUnderFill(CALayer *l, int depth) {
    if (!l || depth > 6) return;
    for (CALayer *s in [l.sublayers copy]) {
        ApplyShapeColor(s);
        ReapplyContents(s);
        FixUnderFill(s, depth + 1);
    }
}

static void FixUnderFillView(UIView *v, int depth) {
    if (!v || depth > 6) return;
    for (UIView *sv in [v.subviews copy]) {
        [sv tintColorDidChange];
        [sv setNeedsDisplay];
        FixUnderFillView(sv, depth + 1);
    }
}

static void MarkFill(CALayer *l, UIView *v) {
    if (!OnMain() || l.bounds.size.height > 120) return;
    if (objc_getAssociatedObject(l, kFill)) return;
    objc_setAssociatedObject(l, kFill, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    gFillCount++;
    KillShadowUp(l, 5);
    KillShadowDown(l, 0);
    if (gSafe) {
        dispatch_async(dispatch_get_main_queue(), ^{ FixUnderFill(l, 0); });
        return;
    }
    if (!v) v = ((AACWeak *)objc_getAssociatedObject(l, kOwner)).obj;
    __weak UIView *wv = v;
    dispatch_async(dispatch_get_main_queue(), ^{
        FixUnderFill(l, 0);
        UIView *sv = wv;
        if (sv) FixUnderFillView(sv, 0);
    });
}

static BOOL UnderFill(UIView *v) {
    for (int i = 0; i < 4 && v; i++) {
        CALayer *l = v.layer;
        if (objc_getAssociatedObject(l, kFill) && FillValid(l)) return YES;
        v = v.superview;
    }
    return NO;
}

static BOOL TintOnFill(UIView *v) {
    UIView *p = v;
    for (int i = 0; i < 4 && p; i++, p = p.superview) {
        CALayer *pl = p.layer;
        if (!objc_getAssociatedObject(pl, kFill) || !FillValid(pl)) continue;
        if (p == v) return YES;
        CGRect r = [v convertRect:v.bounds toView:p];
        if (CGRectContainsRect(CGRectInset(p.bounds, -6, -6), r)) return YES;
    }
    return NO;
}

static BOOL InControlKnob(CALayer *l) {
    for (int i = 0; i < 8 && l; i++, l = l.superlayer)
        if (objc_getAssociatedObject(l, kCtl)) return YES;
    return NO;
}

__attribute__((unused)) static BOOL GlassName(NSString *cn) {
    return [cn containsString:@"Glass"] || [cn containsString:@"Backdrop"] ||
           [cn containsString:@"Material"] || [cn containsString:@"VisualEffect"] ||
           [cn containsString:@"UISwitch"];
}

static BOOL InGlassLayer(CALayer *l) {
    for (int i = 0; i < 8 && l; i++, l = l.superlayer) {
        if (objc_getAssociatedObject(l, kCtl)) return YES;
        if (AAC_CLS_GLASS(l.class)) return YES;
    }
    return NO;
}

static BOOL InBackdropLayer(CALayer *l) {
    for (int i = 0; i < 3 && l; i++, l = l.superlayer) {
        if (AAC_CLS_BACKDROP(l.class)) return YES;
    }
    return NO;
}

static BOOL InControlView(UIView *v) {
    for (int i = 0; i < 6 && v; i++, v = v.superview) {
        if ([v isKindOfClass:UISwitch.class] || [v isKindOfClass:UISlider.class] ||
            [v isKindOfClass:UIVisualEffectView.class]) return YES;
        if (AAC_CLS_GLASS(v.class)) return YES;
    }
    return NO;
}

static void TagControl(UIView *v) {
    if (v && !objc_getAssociatedObject(v.layer, kCtl))
        objc_setAssociatedObject(v.layer, kCtl, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

static void SetOwner(UIView *v) {
    if (gSafe) return;
    CALayer *l = v.layer;
    if (objc_getAssociatedObject(l, kOwner)) return;
    AACWeak *w = [AACWeak new];
    w.obj = v;
    objc_setAssociatedObject(l, kOwner, w, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

static BOOL LooksLikeAvatarView(UIView *v) {
    if (!v) return NO;
    CALayer *l = v.layer;
    if (!l.masksToBounds || l.cornerRadius <= 0) return NO;
    CGSize s = v.bounds.size;
    if (s.width <= 0 || s.height <= 0) return YES;
    return l.cornerRadius >= fmin(s.width, s.height) * 0.25;
}

static void ArrowFixView(UIView *v, int depth) {
    if (!v || depth > 3) return;
    for (UIView *sv in [v.subviews copy]) {
        if ([sv isKindOfClass:UIImageView.class]) {
            UIImageView *iv = (UIImageView *)sv;
            UIImage *im = iv.image;
            if (im && im.renderingMode != UIImageRenderingModeAlwaysTemplate &&
                !objc_getAssociatedObject(im, kArrowDone)) {
                UIImage *t = [im imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
                if (t) {
                    objc_setAssociatedObject(t, kArrowDone, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                    iv.image = t;
                }
            }
            iv.tintColor = UIColor.whiteColor;
        }
        [sv tintColorDidChange];
        ArrowFixView(sv, depth + 1);
    }
}

static void ArrowFix(CALayer *l) {
    if (!OnMain() || !l) return;
    __weak CALayer *wl = l;
    void (^work)(void) = ^{
        CALayer *ly = wl;
        if (!ly) return;
        FixUnderFill(ly, 0);
        id d = ly.delegate;
        if ([d isKindOfClass:UIView.class]) ArrowFixView((UIView *)d, 0);
    };
    dispatch_async(dispatch_get_main_queue(), work);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.35 * NSEC_PER_SEC)), dispatch_get_main_queue(), work);
}

static void TryBlack(CALayer *l) {
    if (!gOn[AACFill] || !OnMain()) return;
    if (InGlassLayer(l)) return;
    CGSize sz = l.bounds.size;
    if (l.contents || objc_getAssociatedObject(l, kImgView)) return;
    BOOL round = sz.width > 0 && fabs(sz.width - sz.height) < 2 && l.cornerRadius >= sz.width * 0.45;
    BOOL arrowBtn = round && sz.width >= 10 && sz.width <= 56 && l.sublayers.count > 0 &&
                    IsBlackCG(l.backgroundColor) && !IsKeyboardLayer(l);
    if (round && sz.width >= 40 && !arrowBtn) return;
    BOOL nested = LayerUnderFill(l.superlayer);
    CGColorRef bg = l.backgroundColor;
    BOOL cand = IsFillCandidateCG(bg) && !(IsWhiteCG(bg) && InControlKnob(l));
    if (cand && ((sz.height >= 14 && sz.height <= 64 && sz.width >= 14 && (l.cornerRadius >= 6 || nested)) || arrowBtn)) {
        l.backgroundColor = CGFor(AACFill, NO);
        MarkFill(l, nil);
        if (arrowBtn) ArrowFix(l);
    }
    if (l.borderWidth > 0 && IsBlackCG(l.borderColor) && (nested || LayerUnderFill(l))) {
        l.borderColor = CGFor(AACFill, NO);
    }
}

static void FixLabelBG(UILabel *lb) {
    if (!gMaster || !gOn[AACFill] || !OnMain()) return;
    UIColor *bg = lb.backgroundColor;
    if (!bg || !IsFillCandidateColor(bg) || lb.bounds.size.height > 64) return;
    if (UnderFill(lb.superview) || LayerUnderFill(lb.layer.superlayer)) lb.backgroundColor = UIColor.clearColor;
}

static void TryBlackShape(CAShapeLayer *sh) {
    if (!gOn[AACFill] || !OnMain() || !IsBlackCG(sh.fillColor)) return;
    CGPathRef path = sh.path;
    if (!path || CGPathIsEmpty(path)) return;
    CGRect b = CGPathGetBoundingBox(path);
    if (CGRectIsNull(b) || CGRectIsInfinite(b) || isnan(b.size.width) || isnan(b.size.height)) return;
    if (b.size.height < 20 || b.size.height > 64 || b.size.width < b.size.height * 1.6) return;
    sh.fillColor = CGFor(AACFill, NO);
}

static void StripWhiteShapeOutline(CAShapeLayer *sh) {
    if (gInTry || !gMaster || !OnMain()) return;
    CGColorRef st = sh.strokeColor;
    if (!st || sh.lineWidth > 3) return;
    CGFloat r, g, b, a;
    if (!CGRGBA(sh.fillColor, &r, &g, &b, &a) || a < 0.99 || r <= 0.97 || g <= 0.97 || b <= 0.97) return;
    NSNumber *m = objc_getAssociatedObject(sh, kIconShape);
    BOOL ours = (m.intValue & 2) != 0;
    BOOL dark = CGRGBA(st, &r, &g, &b, &a) && r < 0.3 && g < 0.3 && b < 0.3;
    if (!dark && !ours) return;
    CGPathRef path = sh.path;
    if (path && !CGPathIsEmpty(path)) {
        CGRect bb = CGPathGetBoundingBox(path);
        if (!CGRectIsNull(bb) && !CGRectIsInfinite(bb) && fmax(bb.size.width, bb.size.height) > 64) return;
    }
    gInTry = YES;
    sh.strokeColor = NULL;
    gInTry = NO;
    if (m) objc_setAssociatedObject(sh, kIconShape, @(m.intValue & ~2), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

static void TryBlackIconShape(CAShapeLayer *sh) {
    if (!gOn[AACIcon] || gInTry || !OnMain() || InGlassLayer(sh)) return;
    StripWhiteShapeOutline(sh);
    BOOL fill = IsInkCG(sh.fillColor), stroke = IsInkCG(sh.strokeColor);
    if (!fill && !stroke) return;
    CGPathRef path = sh.path;
    if (!path || CGPathIsEmpty(path)) return;
    CGRect b = CGPathGetBoundingBox(path);
    if (CGRectIsNull(b) || CGRectIsInfinite(b) || isnan(b.size.width) || isnan(b.size.height)) return;
    CGFloat mx = fmax(b.size.width, b.size.height);
    if (mx < 6 || mx > 48) return;
    gInTry = YES;
    int bits = 0;
    CGColorRef c = IconShapeColor(sh);
    if (fill)   { sh.fillColor   = c; bits |= 1; }
    if (stroke) { sh.strokeColor = c; bits |= 2; }
    gInTry = NO;
    NSNumber *old = objc_getAssociatedObject(sh, kIconShape);
    objc_setAssociatedObject(sh, kIconShape, @(bits | old.intValue), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    KillShadowUp(sh, 2);
    MarkInk(sh);
}

static NSHashTable *gPend;
static volatile int32_t gHasPend;
static os_unfair_lock gPendLock = OS_UNFAIR_LOCK_INIT;

static void RunCheck(CALayer *l, BOOL shape) {
    if (shape && [l isKindOfClass:CAShapeLayer.class]) {
        TryBlackShape((CAShapeLayer *)l);
        TryBlackIconShape((CAShapeLayer *)l);
    } else {
        TryBlack(l);
    }
}

static BOOL CheckDone(CALayer *l, BOOL shape) {
    if (shape && [l isKindOfClass:CAShapeLayer.class]) {
        CAShapeLayer *sh = (CAShapeLayer *)l;
        return !IsInkCG(sh.fillColor) && !IsInkCG(sh.strokeColor);
    }
    return !IsFillCandidateCG(l.backgroundColor) && !(l.borderWidth > 0 && IsBlackCG(l.borderColor));
}

static void AddPending(CALayer *l, BOOL shape) {
    os_unfair_lock_lock(&gPendLock);
    if (!gPend) gPend = [NSHashTable hashTableWithOptions:NSPointerFunctionsWeakMemory | NSPointerFunctionsObjectPointerPersonality];
    if (gPend.count > 400) { os_unfair_lock_unlock(&gPendLock); return; }
    [gPend addObject:l];
    gHasPend = 1;
    os_unfair_lock_unlock(&gPendLock);
    objc_setAssociatedObject(l, kPendShape, @(shape), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

static void PendingRun(CALayer *l) {
    BOOL has;
    os_unfair_lock_lock(&gPendLock);
    has = [gPend containsObject:l];
    os_unfair_lock_unlock(&gPendLock);
    if (!has) return;
    BOOL shape = [objc_getAssociatedObject(l, kPendShape) boolValue];
    RunCheck(l, shape);
    int n = [objc_getAssociatedObject(l, kAttempts) intValue] + 1;
    objc_setAssociatedObject(l, kAttempts, @(n), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (n >= 8 || CheckDone(l, shape)) {
        os_unfair_lock_lock(&gPendLock);
        [gPend removeObject:l];
        if (!gPend.count) gHasPend = 0;
        os_unfair_lock_unlock(&gPendLock);
    }
}

static void ScheduleCheck(CALayer *l, BOOL shape) {
    if (!l) return;
    if (OnMain()) {
        RunCheck(l, shape);
        if (CheckDone(l, shape)) return;
    }
    if (gSafe) return;
    AddPending(l, shape);
    if (gPending > 96) return;
    __sync_fetch_and_add(&gPending, 1);
    dispatch_async(dispatch_get_main_queue(), ^{
        RunCheck(l, shape);
        __sync_fetch_and_sub(&gPending, 1);
    });
}

static UIImage *ShadowStripImage(UIImage *img) {
    if (!img || !gMaster || !gOn[AACIcon] || !OnMain()) return img;
    if (objc_getAssociatedObject(img, kStripSrc)) return img;
    if (img.isSymbolImage || img.renderingMode == UIImageRenderingModeAlwaysTemplate || img.images.count > 1) return img;
    if (!UIEdgeInsetsEqualToEdgeInsets(img.capInsets, UIEdgeInsetsZero)) return img;
    CGSize sz = img.size;
    if (sz.width < 14 || sz.height < 14 || sz.width > 64 || sz.height > 64) return img;
    NSNumber *state = objc_getAssociatedObject(img, kStripState);
    if (state) return state.boolValue ? (objc_getAssociatedObject(img, kStripOut) ?: img) : img;
    if (!RATE_LIMIT(50)) return img;

    size_t w = 0, h = 0; CGContextRef ctx = NULL;
    uint8_t *buf = FlatBuf(img, &w, &h, &ctx);
    if (!buf) {
        objc_setAssociatedObject(img, kStripState, @NO, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        return img;
    }
    int solid = 0, light = 0, dark = 0, darkOpq = 0, colored = 0, clear = 0;
    for (size_t i = 0; i < w * h; i++) {
        const uint8_t *px = buf + i * 4;
        if (px[3] < 24) { clear++; continue; }
        solid++;
        CGFloat r, g, b;
        Unpre(px, &r, &g, &b);
        CGFloat mx = fmax(r, fmax(g, b)), mn = fmin(r, fmin(g, b));
        if (mx - mn > 0.15) { colored++; continue; }
        CGFloat lum = (r + g + b) / 3.0;
        if (lum < 0.35) { dark++; if (px[3] >= 200) darkOpq++; }
        else if (lum > 0.8 && px[3] >= 200) light++;
    }
    BOOL ok = solid >= 20 && colored * 10 <= solid && light * 100 >= 20 * solid &&
              dark * 100 >= 5 * solid && darkOpq <= light &&
              (size_t)clear * 100 >= 25 * w * h;
    if (!ok) {
        CGContextRelease(ctx);
        free(buf);
        objc_setAssociatedObject(img, kStripState, @NO, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        return img;
    }
    for (size_t i = 0; i < w * h; i++) {
        uint8_t *px = buf + i * 4;
        if (px[3] == 0) continue;
        CGFloat r, g, b;
        Unpre(px, &r, &g, &b);
        CGFloat mx = fmax(r, fmax(g, b)), mn = fmin(r, fmin(g, b));
        if (mx - mn > 0.15) continue;
        if ((r + g + b) / 3.0 < 0.4) px[0] = px[1] = px[2] = px[3] = 0;
    }
    UIImage *out = FlatFinish(ctx, buf, img.scale > 0 ? img.scale : 1);
    if (!out) return img;
    objc_setAssociatedObject(out, kStripSrc, img, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(img, kStripState, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(img, kStripOut, out, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return out;
}

static UIImage *IconRemapImage(UIImage *img) {
    if (!img || !gMaster || !gOn[AACIcon] || !OnMain()) return img;
    if (img.renderingMode == UIImageRenderingModeAlwaysTemplate || img.isSymbolImage) return img;
    CGSize sz = img.size;
    if (sz.width < 8 || sz.height < 8 || sz.width > 64 || sz.height > 64) return img;
    if (!ImageIsBlackMono(img)) return img;
    return [img imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
}

static UIImage *BlueImageRemap(UIImage *img) {
    if (!img || !gMaster || !gOn[AACIcon] || !OnMain()) return img;
    if (objc_getAssociatedObject(img, kBlueSrc) || objc_getAssociatedObject(img, kAccentSrc)) return img;
    if (img.renderingMode == UIImageRenderingModeAlwaysTemplate) return img;
    CGSize sz = img.size;
    if (sz.width < 8 || sz.height < 8 || sz.width > 64 || sz.height > 64 || img.images.count > 1) return img;

    NSNumber *state = objc_getAssociatedObject(img, kBlueState);
    if (state && !state.boolValue) return img;
    int want = gVersion * 2 + (gDark ? 1 : 0);
    if (state) {
        UIImage *cached = objc_getAssociatedObject(img, kBlueOut);
        if (cached && [objc_getAssociatedObject(img, kBlueStamp) intValue] == want) return cached;
    } else if (!RATE_LIMIT(60)) {
        return img;
    }

    size_t w = 0, h = 0; CGContextRef ctx = NULL;
    uint8_t *buf = FlatBuf(img, &w, &h, &ctx);
    if (!buf) {
        objc_setAssociatedObject(img, kBlueState, @NO, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        return img;
    }
    int solid = 0, blue = 0, other = 0;
    for (size_t i = 0; i < w * h; i++) {
        const uint8_t *px = buf + i * 4;
        if (px[3] < 24) continue;
        solid++;
        CGFloat r, g, b;
        Unpre(px, &r, &g, &b);
        if (BlueClass(r, g, b)) blue++; else other++;
    }
    if (!(solid >= 6 && blue > 0 && other * 40 <= solid)) {
        CGContextRelease(ctx);
        free(buf);
        objc_setAssociatedObject(img, kBlueState, @NO, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        return img;
    }
    const CGFloat *q = AccRGB();
    for (size_t i = 0; i < w * h; i++) {
        uint8_t *px = buf + i * 4;
        if (px[3] < 24) continue;
        CGFloat r, g, b;
        Unpre(px, &r, &g, &b);
        int cls = BlueClass(r, g, b);
        if (!cls) continue;
        CGFloat al = (px[3] / 255.0) * (cls == 2 ? 0.2 : 1.0);
        for (int k = 0; k < 3; k++) px[k] = (uint8_t)lround(fmax(0, fmin(1, q[k])) * al * 255);
        px[3] = (uint8_t)lround(al * 255);
    }
    UIImage *out = FlatFinish(ctx, buf, img.scale > 0 ? img.scale : 1);
    if (!out) return img;
    objc_setAssociatedObject(out, kBlueSrc, img, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(img, kBlueState, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(img, kBlueOut, out, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(img, kBlueStamp, @(want), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return out;
}

static UIImage *DualImageRemap(UIImage *img) {
    if (!img || !gMaster || !gOn[AACIcon] || !OnMain()) return img;
    if (objc_getAssociatedObject(img, kDualSrc) || objc_getAssociatedObject(img, kBlueSrc) || objc_getAssociatedObject(img, kAccentSrc)) return img;
    if (img.renderingMode == UIImageRenderingModeAlwaysTemplate || img.isSymbolImage) return img;
    CGSize sz = img.size;
    if (sz.width < 18 || sz.height < 18 || sz.width > 44 || sz.height > 44 || img.images.count > 1) return img;

    NSNumber *state = objc_getAssociatedObject(img, kDualState);
    if (state && !state.boolValue) return img;
    int want = gVersion * 2 + (gDark ? 1 : 0);
    if (state) {
        UIImage *cached = objc_getAssociatedObject(img, kDualOut);
        if (cached && [objc_getAssociatedObject(img, kDualStamp) intValue] == want) return cached;
    } else if (!RATE_LIMIT(40)) {
        return img;
    }

    size_t w = 0, h = 0; CGContextRef ctx = NULL;
    uint8_t *buf = FlatBuf(img, &w, &h, &ctx);
    if (!buf) {
        objc_setAssociatedObject(img, kDualState, @NO, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        return img;
    }
    int solid = 0, blk = 0, mid = 0, other = 0, opq = 0, opqBlk = 0;
    for (size_t i = 0; i < w * h; i++) {
        const uint8_t *px = buf + i * 4;
        if (px[3] < 24) continue;
        solid++;
        CGFloat r, g, b;
        Unpre(px, &r, &g, &b);
        CGFloat mx = fmax(r, fmax(g, b)), mn = fmin(r, fmin(g, b));
        if (mx - mn > 0.12) { other++; continue; }
        CGFloat lum = (r + g + b) / 3.0;
        if (px[3] >= 200) { opq++; if (lum < 0.16) opqBlk++; }
        if (lum < 0.16) blk++;
        else if (lum > 0.25 && lum < 0.75) mid++;
    }
    BOOL ok = solid >= 30 && other * 30 <= solid && blk * 100 >= 30 * solid && mid * 100 <= 18 * solid &&
              opq > 0 && opqBlk * 100 >= 40 * opq;
    if (!ok) {
        CGContextRelease(ctx);
        free(buf);
        objc_setAssociatedObject(img, kDualState, @NO, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        return img;
    }
    const CGFloat *q = AccRGB();
    for (size_t i = 0; i < w * h; i++) {
        uint8_t *px = buf + i * 4;
        if (px[3] == 0) continue;
        CGFloat a = px[3], r, g, b;
        Unpre(px, &r, &g, &b);
        CGFloat mx = fmax(r, fmax(g, b)), mn = fmin(r, fmin(g, b));
        if (mx - mn > 0.12) continue;
        CGFloat t = fmax(0, fmin(1, (r + g + b) / 3.0));
        for (int k = 0; k < 3; k++) px[k] = (uint8_t)lround((q[k] * (1 - t) + t) * a);
    }
    UIImage *out = FlatFinish(ctx, buf, img.scale > 0 ? img.scale : 1);
    if (!out) return img;
    objc_setAssociatedObject(out, kDualSrc, img, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(img, kDualState, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(img, kDualOut, out, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(img, kDualStamp, @(want), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return out;
}

static UIImage *IconFix(UIImage *img) {
    if (img && objc_getAssociatedObject(img, kNoTouch)) return img;
    return DualImageRemap(BlueImageRemap(IconRemapImage(ShadowStripImage(img))));
}

static UIColor *IconTintFix(UIColor *c) {
    if (gTintBypass) return c;
    if (gMaster && gOn[AACIcon] && c && OnMain()) {
        if (IsInkColor(c)) return gColor[AACIcon];
        UIColor *n = ColorRemap(c, AACIcon, NULL);
        if (n) return n;
    }
    return c;
}

static BOOL BigImageView(UIView *v) {
    if (![v isKindOfClass:UIImageView.class]) return NO;
    CGSize b = v.bounds.size;
    if (b.width > 0 && b.height > 0) return b.width > 120 && b.height > 120;
    UIImage *im = ((UIImageView *)v).image;
    return im && im.size.width > 120 && im.size.height > 120;
}

static void KeepInkOrig(UIImage *out, UIImage *base, UIColor *c, NSInteger mode) {
    if (!out || !base || !c || !IsInkColor(c)) return;
    objc_setAssociatedObject(out, kInkOrig, c, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(out, kInkBase, base, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(out, kInkMode, @(mode), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

static void BigInkFix(UIImageView *iv) {
    if (!gDark || !gMaster || !OnMain()) return;
    CGSize b = iv.bounds.size;
    if (b.width <= 120 || b.height <= 120) return;
    UIImage *im = iv.image;
    if (!im) return;
    UIImage *base = objc_getAssociatedObject(im, kInkBase);
    UIColor *orig = objc_getAssociatedObject(im, kInkOrig);
    if (!base || !orig) return;
    NSInteger mode = [objc_getAssociatedObject(im, kInkMode) integerValue];
    gTintBypass = YES;
    UIImage *r = [base imageWithTintColor:orig renderingMode:(UIImageRenderingMode)mode];
    gTintBypass = NO;
    if (r) iv.image = r;
}

static BOOL gInLargeFix;
static void LargeAccentFix(CALayer *l) {
    if (!gSafe || !gDark || !gMaster || !OnMain() || gInLargeFix || !l) return;
    CGSize s = l.bounds.size;
    if (s.width < 200 || s.height < 200) return;
    gInLargeFix = YES;
    @try {
        if ([l isKindOfClass:CAGradientLayer.class]) {
            CAGradientLayer *g = (CAGradientLayer *)l;
            NSArray *cols = g.colors;
            if (cols.count) {
                BOOL hit = NO;
                NSMutableArray *m = [NSMutableArray arrayWithCapacity:cols.count];
                for (id c in cols) {
                    if (c && CFGetTypeID((__bridge CFTypeRef)c) == CGColorGetTypeID() && IsAccentCG((__bridge CGColorRef)c)) {
                        CGColorRef clr = CGColorCreateCopyWithAlpha((__bridge CGColorRef)c, 0);
                        if (clr) { [m addObject:(__bridge_transfer id)clr]; hit = YES; continue; }
                    }
                    [m addObject:c];
                }
                if (hit) g.colors = m;
            }
        }
        if (l.contents && gCGWhite) {
            id mc = [l valueForKey:@"contentsMultiplyColor"];
            if (mc && CFGetTypeID((__bridge CFTypeRef)mc) == CGColorGetTypeID() && IsAccentCG((__bridge CGColorRef)mc))
                [l setContentsMultiplyColor:gCGWhite];
        }
        if (l.mask && l.backgroundColor && IsAccentCG(l.backgroundColor)) l.backgroundColor = NULL;
    } @catch (NSException *e) {}
    gInLargeFix = NO;
}

static BOOL InTabBar(UIView *v) {
    for (int i = 0; i < 10 && v; i++, v = v.superview)
        if ([v isKindOfClass:UITabBar.class]) return YES;
    return NO;
}

static UIImage *TabColorize(UIImage *im) {
    if (!im || !gMaster || !gOn[AACIcon] || !OnMain()) return im;
    int want = gVersion * 2 + (gDark ? 1 : 0);
    UIImage *src = objc_getAssociatedObject(im, kAccentSrc);
    NSNumber *stamp = objc_getAssociatedObject(im, kAccentStamp);
    if (src && stamp.intValue == want) return im;
    UIImage *base = src ?: im;
    CGSize sz = base.size;
    if (sz.width > 80 || sz.height > 80) return im;
    BOOL ok = base.renderingMode == UIImageRenderingModeAlwaysTemplate || base.isSymbolImage || ImageIsBlackMono(base);
    if (!ok) return im;
    UIColor *c = [UIColor colorWithCGColor:CGFor(AACIcon, NO)];
    UIImage *out = [base imageWithTintColor:c renderingMode:UIImageRenderingModeAlwaysOriginal];
    if (!out) return im;
    objc_setAssociatedObject(out, kAccentSrc, base, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(out, kAccentStamp, @(want), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return out;
}

static void TabFixView(UIView *v, int depth) {
    if (depth > 10) return;
    if ([v isKindOfClass:UIImageView.class]) {
        UIImageView *iv = (UIImageView *)v;
        UIImage *im = iv.image;
        if (im && !LooksLikeAvatarView(iv)) {
            UIImage *n = TabColorize(IconRemapImage(im));
            if (n != im) iv.image = n;
        }
    }
    for (UIView *s in [v.subviews copy]) TabFixView(s, depth + 1);
}

static void TabBarFix(UITabBar *bar) {
    if (!bar || !gMaster || !gOn[AACIcon] || gInTabFix || !OnMain()) return;
    gInTabFix = YES;
    TabFixView(bar, 0);
    gInTabFix = NO;
}

static void TabBarFixLater(UITabBar *bar) {
    dispatch_async(dispatch_get_main_queue(), ^{ TabBarFix(bar); });
}

static void TabLabelFix(UILabel *lb) {
    if (!gMaster || !gOn[AACIcon] || !gColor[AACIcon] || !OnMain()) return;
    if (lb.textColor == gColor[AACIcon] || !InTabBar(lb)) return;
    lb.textColor = gColor[AACIcon];
}

static BOOL gPanelShown;
static BOOL gPanelPending;

// Bảng Accent nằm trong cửa sổ riêng ở lớp cao nhất: không bị tweak khác che, không bị ứng dụng tự đóng mất.
@interface AACPanelHostVC : UIViewController
@property (nonatomic, weak) UIViewController *aacHostTop;
@end
@implementation AACPanelHostVC
- (void)viewDidLoad { [super viewDidLoad]; self.view.backgroundColor = UIColor.clearColor; }
- (BOOL)prefersStatusBarHidden { return self.aacHostTop ? self.aacHostTop.prefersStatusBarHidden : NO; }
- (UIStatusBarStyle)preferredStatusBarStyle { return self.aacHostTop ? self.aacHostTop.preferredStatusBarStyle : UIStatusBarStyleDefault; }
@end

@interface AACPanelWindow : UIWindow
@end
@implementation AACPanelWindow
// Vùng trống của cửa sổ cho chạm xuyên qua ứng dụng bên dưới.
- (UIView *)hitTest:(CGPoint)p withEvent:(UIEvent *)e {
    UIView *v = [super hitTest:p withEvent:e];
    return (v == self.rootViewController.view) ? nil : v;
}
@end

static UIWindow *gPanelWin;
static __weak UIViewController *gPanelNav;
static __weak UIWindow *gPanelPrevKey;

static void ClosePanelWindow(void) {
    gPanelShown = NO;
    gPanelPending = NO;
    gAACPanelOpen = NO;
    UIWindow *w = gPanelWin;
    gPanelWin = nil;
    gPanelNav = nil;
    if (w) {
        w.hidden = YES;
        w.rootViewController = nil;
    }
    UIWindow *pk = gPanelPrevKey;
    gPanelPrevKey = nil;
    if (pk && !pk.hidden) [pk makeKeyWindow];
}


static BOOL VCBusy(UIViewController *vc) {
    if (!vc || !vc.viewIfLoaded.window) return YES;
    if (vc.isBeingPresented || vc.isBeingDismissed || vc.isMovingToParentViewController || vc.isMovingFromParentViewController) return YES;
    if (vc.transitionCoordinator != nil) return YES;
    return [vc isKindOfClass:UIAlertController.class];
}

static UIViewController *TopVC(void) {
    UIWindow *best = nil;
    for (UIScene *sc in UIApplication.sharedApplication.connectedScenes) {
        if (![sc isKindOfClass:UIWindowScene.class]) continue;
        if (sc.activationState != UISceneActivationStateForegroundActive) continue;
        for (UIWindow *w in [((UIWindowScene *)sc).windows copy]) {
            if (w.hidden || w.windowLevel != UIWindowLevelNormal || !w.rootViewController) continue;
            if (w.isKeyWindow) { best = w; break; }
            if (!best) best = w;
        }
        if (best && best.isKeyWindow) break;
    }
    UIViewController *vc = best.rootViewController;
    for (int i = 0; i < 20 && vc; i++) {
        UIViewController *next = nil;
        UIViewController *pr = vc.presentedViewController;
        if (pr && !pr.isBeingDismissed) next = pr;
        else if ([vc isKindOfClass:UINavigationController.class]) {
            UIViewController *vis = ((UINavigationController *)vc).visibleViewController;
            if (vis && vis != vc) next = vis;
        } else if ([vc isKindOfClass:UITabBarController.class]) {
            UIViewController *sel = ((UITabBarController *)vc).selectedViewController;
            if (sel && sel != vc) next = sel;
        }
        if (!next) break;
        vc = next;
    }
    return vc;
}

static NSString *PeekCrash(void);
static void ClearCrash(void);
static void KbBarRefreshAll(void);
static void IPATweaksSetBackgroundKeepAliveEnabled(BOOL on);
static void IPATweaksRefreshBackgroundKeepAlive(void);

static void ClipHide(BOOL restore, void (^done)(void));
static void ClipClear(int mode);
static void AACApplySystemBars(void);

static BOOL HostDeclaresAudioRaw(void) {
    static int cached = -1;
    if (cached < 0) {
        NSString *p = [NSBundle.mainBundle.bundlePath stringByAppendingPathComponent:@"Info.plist"];
        NSDictionary *d = [NSDictionary dictionaryWithContentsOfURL:[NSURL fileURLWithPath:p] error:nil];
        id m = d[@"UIBackgroundModes"];
        cached = ([m isKindOfClass:NSArray.class] && [(NSArray *)m containsObject:@"audio"]) ? 1 : 0;
    }
    return cached == 1;
}

// ======================= Giao diện bảng cài đặt (Accent) =======================
static NSString *const kThemeKey = @"AccentColorAll_PanelTheme"; // 0 theo hệ thống · 1 sáng · 2 tối
static const void *kAACInfoText = &kAACInfoText;
static const void *kAACInfoPrev = &kAACInfoPrev;
static const void *kAACInfoCtl = &kAACInfoCtl;
static const void *kAACSlKey = &kAACSlKey;
static const void *kAACSlFmt = &kAACSlFmt;
static const void *kAACSlMul = &kAACSlMul;

static UIColor *AACDyn(UIColor *light, UIColor *dark) {
    return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *tc) {
        return tc.userInterfaceStyle == UIUserInterfaceStyleDark ? dark : light;
    }];
}
static UIColor *AACBgColor(void)   { return AACDyn([UIColor colorWithRed:0.949 green:0.949 blue:0.969 alpha:1], UIColor.blackColor); }
static UIColor *AACCardColor(void) { return AACDyn(UIColor.whiteColor, [UIColor colorWithRed:0.106 green:0.106 blue:0.114 alpha:1]); }
static UIColor *AACSepColor(void)  { return AACDyn([UIColor colorWithWhite:0 alpha:0.10], [UIColor colorWithWhite:1 alpha:0.10]); }
static UIColor *AACChipColor(void) { return AACDyn([UIColor colorWithWhite:0 alpha:0.06], [UIColor colorWithWhite:1 alpha:0.14]); }

static UIUserInterfaceStyle AACThemeStyle(void) {
    NSInteger t = [NSUserDefaults.standardUserDefaults integerForKey:kThemeKey];
    return t == 1 ? UIUserInterfaceStyleLight : (t == 2 ? UIUserInterfaceStyleDark : UIUserInterfaceStyleUnspecified);
}

// Nút tròn kiểu "liquid glass" — giống nhau ở mọi ứng dụng (iOS 26 dùng kính hệ thống, bản cũ hơn dùng vật liệu mờ).
@interface AACGlassButton : UIButton
@property (nonatomic, strong) UIView *aacDisc;
@property (nonatomic, strong) CALayer *aacRim;
@end

@implementation AACGlassButton
- (void)aacUpdateColors {
    UITraitCollection *tc = self.traitCollection;
    BOOL dark = tc.userInterfaceStyle == UIUserInterfaceStyleDark;
    self.layer.borderColor = (dark ? [UIColor colorWithWhite:1 alpha:0.16] : [UIColor colorWithWhite:0 alpha:0.10]).CGColor;
    self.aacRim.borderColor = (dark ? [UIColor colorWithWhite:1 alpha:0.10] : [UIColor colorWithWhite:1 alpha:0.95]).CGColor;
    self.layer.shadowOpacity = dark ? 0.35 : 0.10;
}
- (void)traitCollectionDidChange:(UITraitCollection *)prev {
    [super traitCollectionDidChange:prev];
    [self aacUpdateColors];
}
- (void)layoutSubviews {
    [super layoutSubviews];
    self.aacRim.frame = CGRectInset(self.bounds, 0.75, 0.75);
    if (self.imageView) [self bringSubviewToFront:self.imageView];
}
- (void)setHighlighted:(BOOL)h {
    [super setHighlighted:h];
    [UIView animateWithDuration:0.35 delay:0 usingSpringWithDamping:0.6 initialSpringVelocity:0.6
                        options:(UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState)
                     animations:^{ self.transform = h ? CGAffineTransformMakeScale(0.9, 0.9) : CGAffineTransformIdentity; } completion:nil];
}
@end

static UIButton *AACCircleButton(NSString *symbol, id target, SEL action) {
    const CGFloat d = 44;
    AACGlassButton *b = [AACGlassButton buttonWithType:UIButtonTypeCustom];
    b.frame = CGRectMake(0, 0, d, d);
    b.layer.cornerRadius = d / 2;
    b.layer.borderWidth = 0.75;
    b.layer.shadowColor = UIColor.blackColor.CGColor;
    b.layer.shadowRadius = 7;
    b.layer.shadowOffset = CGSizeMake(0, 2);
    b.layer.shadowPath = [UIBezierPath bezierPathWithOvalInRect:b.bounds].CGPath;
    // Lớp kính
    UIVisualEffect *eff = nil;
    Class gc = NSClassFromString(@"UIGlassEffect");
    SEL gs = NSSelectorFromString(@"effectWithStyle:");
    if (gc && [gc respondsToSelector:gs]) eff = ((id (*)(Class, SEL, NSInteger))objc_msgSend)(gc, gs, 0);
    if (!eff) eff = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial];
    UIVisualEffectView *ev = [[UIVisualEffectView alloc] initWithEffect:eff];
    ev.frame = b.bounds;
    ev.userInteractionEnabled = NO;
    ev.layer.cornerRadius = d / 2;
    ev.clipsToBounds = YES;
    UIView *tint = [[UIView alloc] initWithFrame:ev.bounds];
    tint.backgroundColor = AACDyn([UIColor colorWithWhite:1 alpha:0.62], [UIColor colorWithWhite:1 alpha:0.06]);
    tint.userInteractionEnabled = NO;
    [ev.contentView addSubview:tint];
    [b insertSubview:ev atIndex:0];
    // Đĩa bên trong (lõm nhẹ) và viền sáng phía trong
    UIView *disc = [[UIView alloc] initWithFrame:CGRectInset(b.bounds, 5, 5)];
    disc.backgroundColor = AACDyn([UIColor colorWithRed:0.90 green:0.90 blue:0.92 alpha:0.92], [UIColor colorWithWhite:0.20 alpha:0.85]);
    disc.layer.cornerRadius = (d - 10) / 2;
    disc.userInteractionEnabled = NO;
    [b insertSubview:disc aboveSubview:ev];
    b.aacDisc = disc;
    CALayer *rim = [CALayer layer];
    rim.cornerRadius = d / 2 - 0.75;
    rim.borderWidth = 1;
    [b.layer addSublayer:rim];
    b.aacRim = rim;
    [b aacUpdateColors];
    UIColor *ic = ColorFromHex(CurHex()) ?: UIColor.labelColor;
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:17 weight:UIImageSymbolWeightSemibold];
    [b setImage:[[UIImage systemImageNamed:symbol withConfiguration:cfg] imageWithTintColor:ic renderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    b.adjustsImageWhenHighlighted = NO;
#pragma clang diagnostic pop
    [b addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
    [b.widthAnchor constraintEqualToConstant:d].active = YES;
    [b.heightAnchor constraintEqualToConstant:d].active = YES;
    return b;
}

static void AACGlassSetSymbol(UIButton *b, NSString *symbol) {
    if (![b isKindOfClass:UIButton.class]) return;
    UIColor *ic = ColorFromHex(CurHex()) ?: UIColor.labelColor;
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:17 weight:UIImageSymbolWeightSemibold];
    [b setImage:[[UIImage systemImageNamed:symbol withConfiguration:cfg] imageWithTintColor:ic renderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
    [b layoutIfNeeded];
}

// Nút trên thanh điều hướng: tắt nền kính chung của iOS 26 để không bị lồng hai lớp kính.
static UIBarButtonItem *AACGlassItem(UIView *v) {
    UIBarButtonItem *it = [[UIBarButtonItem alloc] initWithCustomView:v];
    SEL s = NSSelectorFromString(@"setHidesSharedBackground:");
    if ([it respondsToSelector:s]) ((void (*)(id, SEL, BOOL))objc_msgSend)(it, s, YES);
    return it;
}

static UIColor *AACLavender(void) { return [UIColor colorWithRed:0.725 green:0.647 blue:0.969 alpha:1]; }

// ---- Kiểu chữ của Accent: 0 Đậm (SF Rounded) · 1 Thường (phông gốc iOS) · 2 Google Sans Flex · 3 Plus Jakarta Sans.
// Hai phông Google Fonts (giấy phép SIL OFL 1.1) được tải về một lần từ fonts.googleapis.com khi chọn, lưu riêng
// (không lẫn vào danh sách phông nhập của mục Phông chữ) và chỉ đăng ký trong tiến trình ứng dụng.
#define AAC_PANEL_FONTS 4
static NSString *const kAACPanelFontReady = @"AccentColorAll.PanelFontReady";
static const int kAACPanelWeights[5] = {400, 500, 600, 700, 800};
static NSMutableDictionary<NSString *, NSString *> *gPanelPS;    // "mode-weight" → tên PostScript đã đăng ký
static BOOL gPanelLoading[AAC_PANEL_FONTS], gPanelLocalOK[AAC_PANEL_FONTS];
static CFTimeInterval gPanelLastTry[AAC_PANEL_FONTS];

static NSString *AACPanelFontFamily(int mode) {
    return mode == 2 ? @"Google Sans Flex" : (mode == 3 ? @"Plus Jakarta Sans" : nil);
}
static NSString *AACPanelFontDir(int mode) {
    NSString *dir = [[[AACFontsDir() stringByDeletingLastPathComponent] stringByAppendingPathComponent:@"PanelFonts"]
                     stringByAppendingPathComponent:[NSString stringWithFormat:@"m%d", mode]];
    [NSFileManager.defaultManager createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
    return dir;
}
// Đăng ký các tệp đã tải; trả về YES nếu có ít nhất một độ đậm dùng được
static BOOL AACPanelFontLoadLocal(int mode) {
    if (!gPanelPS) gPanelPS = [NSMutableDictionary dictionary];
    BOOL any = NO;
    for (int i = 0; i < 5; i++) {
        int w = kAACPanelWeights[i];
        NSString *key = [NSString stringWithFormat:@"%d-%d", mode, w];
        if (gPanelPS[key]) { any = YES; continue; }
        NSString *p = [AACPanelFontDir(mode) stringByAppendingPathComponent:[NSString stringWithFormat:@"w%d.ttf", w]];
        if (![NSFileManager.defaultManager fileExistsAtPath:p]) continue;
        NSString *ps = AACFontPSName(p);
        if (!ps.length) continue;
        AACFontRegister(p);   // đã đăng ký từ trước thì báo lỗi nhưng phông vẫn dùng được
        gPanelPS[key] = ps;
        any = YES;
    }
    return any;
}

static void AACPanelFontDownload(int mode) {
    NSString *fam = AACPanelFontFamily(mode);
    if (!fam || gPanelLoading[mode]) return;
    CFTimeInterval now = CACurrentMediaTime();
    if (gPanelLastTry[mode] > 0 && now - gPanelLastTry[mode] < 30) return;   // lỗi mạng: thử lại sau 30 giây
    gPanelLastTry[mode] = now;
    gPanelLoading[mode] = YES;
    NSString *q = [NSString stringWithFormat:@"https://fonts.googleapis.com/css2?family=%@:wght@400;500;600;700;800",
                   [fam stringByReplacingOccurrencesOfString:@" " withString:@"+"]];
    NSMutableURLRequest *rq = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:q]];
    [rq setValue:@"curl/8.4.0" forHTTPHeaderField:@"User-Agent"];   // tác nhân đơn giản → Google trả về tệp TTF
    rq.timeoutInterval = 20;
    void (^finish)(BOOL) = ^(BOOL ok) {
        dispatch_async(dispatch_get_main_queue(), ^{
            gPanelLoading[mode] = NO;
            if (ok) gPanelLocalOK[mode] = AACPanelFontLoadLocal(mode);
            if (gPanelLocalOK[mode])
                [NSNotificationCenter.defaultCenter postNotificationName:kAACPanelFontReady object:nil];
        });
    };
    [[NSURLSession.sharedSession dataTaskWithRequest:rq completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
        NSString *css = data.length ? [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding] : nil;
        if (!css.length) { finish(NO); return; }
        // Mỗi khối @font-face: font-weight + url(...)
        NSMutableDictionary<NSNumber *, NSString *> *urls = [NSMutableDictionary dictionary];
        for (NSString *blk in [css componentsSeparatedByString:@"@font-face"]) {
            NSRange wr = [blk rangeOfString:@"font-weight:"];
            NSRange ur = [blk rangeOfString:@"url("];
            if (wr.location == NSNotFound || ur.location == NSNotFound) continue;
            int w = [[blk substringFromIndex:NSMaxRange(wr)] stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet].intValue;
            NSString *rest = [blk substringFromIndex:NSMaxRange(ur)];
            NSRange end = [rest rangeOfString:@")"];
            if (end.location == NSNotFound || w <= 0) continue;
            NSString *u = [[rest substringToIndex:end.location] stringByTrimmingCharactersInSet:[NSCharacterSet characterSetWithCharactersInString:@"'\" "]];
            // Khối latin (không có unicode-range) hoặc khối đầu tiên của độ đậm đó
            BOOL latinOnly = [blk rangeOfString:@"unicode-range"].location == NSNotFound;
            if (!urls[@(w)] || latinOnly) urls[@(w)] = u;
        }
        if (!urls.count) { finish(NO); return; }
        dispatch_group_t g = dispatch_group_create();
        __block BOOL any = NO;
        NSObject *lock = [NSObject new];
        for (NSNumber *wn in urls) {
            NSURL *fu = [NSURL URLWithString:urls[wn]];
            if (!fu) continue;
            dispatch_group_enter(g);
            [[NSURLSession.sharedSession dataTaskWithURL:fu completionHandler:^(NSData *fd, NSURLResponse *r2, NSError *e2) {
                if (fd.length > 1000) {
                    NSString *p = [AACPanelFontDir(mode) stringByAppendingPathComponent:[NSString stringWithFormat:@"w%d.ttf", wn.intValue]];
                    if ([fd writeToFile:p atomically:YES]) { @synchronized (lock) { any = YES; } }
                }
                dispatch_group_leave(g);
            }] resume];
        }
        dispatch_group_notify(g, dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{ finish(any); });
    }] resume];
}

// Phông của kiểu đang chọn ở độ đậm gần nhất; chưa có thì tải về (trong lúc chờ dùng SF Rounded)
static UIFont *AACPanelWebFont(int mode, CGFloat size, UIFontWeight w) {
    if (!AACPanelFontFamily(mode)) return nil;
    if (!gPanelLocalOK[mode]) {
        gPanelLocalOK[mode] = AACPanelFontLoadLocal(mode);
        if (!gPanelLocalOK[mode]) { AACPanelFontDownload(mode); return nil; }
    }
    int want = w >= UIFontWeightHeavy - 0.01 ? 800 : w >= UIFontWeightBold - 0.01 ? 700 : w >= UIFontWeightSemibold - 0.01 ? 600
             : w >= UIFontWeightMedium - 0.01 ? 500 : 400;
    NSString *ps = nil;
    for (int d = 0; d <= 400 && !ps; d += 100) {
        ps = gPanelPS[[NSString stringWithFormat:@"%d-%d", mode, want - d]] ?: gPanelPS[[NSString stringWithFormat:@"%d-%d", mode, want + d]];
    }
    if (!ps) return nil;
    AAC_FONT_INNER_SCOPE;
    return [UIFont fontWithName:ps size:size];
}

static NSString *AACPanelFontLabel(int mode) {
    switch (mode) {
        case 1: return AACL(@"Thường");
        case 2: return @"Google Sans Flex";
        case 3: return @"Plus Jakarta Sans";
        default: return AACL(@"Đậm");
    }
}
static NSArray<NSString *> *AACPanelFontChoices(void) {
    return @[AACL(@"Đậm — phông hiện tại"), AACL(@"Thường — phông gốc iOS, không đậm"),
             AACL(@"Google Sans Flex — tải về lần đầu"), AACL(@"Plus Jakarta Sans — tải về lần đầu")];
}

// Phông của bảng Accent: theo "Kiểu chữ của Accent" (không bị phông tuỳ chỉnh / cỡ chữ của ứng dụng thay đổi).
static int gPanelFontMode = -1;
static int AACPanelFontMode(void) {
    if (gPanelFontMode < 0) {
        NSInteger m = [NSUserDefaults.standardUserDefaults integerForKey:kPanelFontKey];
        gPanelFontMode = (m >= 0 && m < AAC_PANEL_FONTS) ? (int)m : 0;
    }
    return gPanelFontMode;
}
static BOOL AACPanelPlain(void) { return AACPanelFontMode() == 1; }

static UIFont *AACRoundedFont(CGFloat size, UIFontWeight w) {
    AAC_FONT_INNER_SCOPE;
    // Kiểu "Thường": phông gốc của iOS, không đậm.
    if (AACPanelPlain()) return [UIFont systemFontOfSize:size weight:(w > UIFontWeightRegular ? UIFontWeightRegular : w)];
    if (AACPanelFontMode() >= 2) { UIFont *wf = AACPanelWebFont(AACPanelFontMode(), size, w); if (wf) return wf; }
    UIFont *f = [UIFont systemFontOfSize:size weight:w];
    UIFontDescriptor *d = [f.fontDescriptor fontDescriptorWithDesign:UIFontDescriptorSystemDesignRounded];
    return d ? [UIFont fontWithDescriptor:d size:size] : f;
}

// Chữ mô tả (chân mục, dòng phụ, ghi chú): theo Kiểu chữ của Accent, không theo phông nhập ở mục Phông chữ
static UIFont *AACDescFont(CGFloat size) { return AACRoundedFont(size, UIFontWeightRegular); }

static void AACStyleNavBar(UINavigationController *nav) {
    UINavigationBarAppearance *ap = [UINavigationBarAppearance new];
    [ap configureWithOpaqueBackground];
    ap.backgroundColor = AACBgColor();
    ap.shadowColor = UIColor.clearColor;
    ap.titleTextAttributes = @{ NSForegroundColorAttributeName: UIColor.labelColor,
                                NSFontAttributeName: AACPanelPlain() ? ({ AAC_FONT_INNER_SCOPE; [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold]; }) : AACRoundedFont(18, UIFontWeightBold) };
    nav.navigationBar.standardAppearance = ap;
    nav.navigationBar.scrollEdgeAppearance = ap;
    nav.navigationBar.compactAppearance = ap;
    nav.navigationBar.prefersLargeTitles = NO;
    nav.view.backgroundColor = AACBgColor();
}

// Nút (i): chạm để xem mô tả (và hình xem trước) trong bong bóng nhỏ. pv: 0 không · 1 màu nhấn · 2 phông chữ · 3 cỡ chữ.
static UIButton *AACInfoButton(NSString *info, NSInteger pv, id target) {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:19 weight:UIImageSymbolWeightRegular];
    [b setImage:[UIImage systemImageNamed:@"info.circle" withConfiguration:cfg] forState:UIControlStateNormal];
    b.tintColor = UIColor.secondaryLabelColor;
    objc_setAssociatedObject(b, kAACInfoText, info, OBJC_ASSOCIATION_COPY_NONATOMIC);
    objc_setAssociatedObject(b, kAACInfoPrev, @(pv), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [b addTarget:target action:@selector(aacShowInfo:) forControlEvents:UIControlEventTouchUpInside];
    return b;
}

static UILabel *AACMockLabel(NSString *t, UIFont *f, UIColor *c, CGRect fr) {
    UILabel *l = [[UILabel alloc] initWithFrame:fr];
    l.text = t;
    l.font = f;
    l.textColor = c;
    l.textAlignment = NSTextAlignmentCenter;
    return l;
}

@interface AACInfoVC : UIViewController
@property (nonatomic, copy) NSString *text;
@property (nonatomic) NSInteger preview;
@property (nonatomic) BOOL aacDark;
@property (nonatomic, weak) UIControl *control;                 // công tắc gắn với tooltip (đồng bộ hai chiều)
@property (nonatomic, copy) NSInteger (^current)(void);         // trạng thái hiện tại khi không có công tắc
@property (nonatomic, copy) void (^onPick)(NSInteger idx);      // chọn khi không có công tắc
@end

// Một ô xem trước 78x78 theo chế độ sáng/tối: st 0 = trước (tắt), 1 = sau (bật).
// kind: 1 màu nhấn · 2 phông · 3 cỡ chữ · 4 chạy nền · 5 thanh trạng thái · 6 thanh Home · 7 dịch · 8 hiển thị chạm · 9 chỉ khi quay.
static UIView *AACThumb(NSInteger kind, NSInteger st, BOOL dark) {
    UIView *t = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 78, 78)];
    t.backgroundColor = dark ? [UIColor colorWithWhite:0.17 alpha:1] : UIColor.whiteColor;
    t.layer.cornerRadius = 14;
    t.layer.borderWidth = dark ? 0 : 0.5;
    t.layer.borderColor = [UIColor colorWithWhite:0 alpha:0.10].CGColor;
    t.clipsToBounds = YES;
    t.userInteractionEnabled = NO;
    UIColor *fg = dark ? UIColor.whiteColor : [UIColor colorWithWhite:0.08 alpha:1];
    UIColor *dim = dark ? [UIColor colorWithWhite:0.45 alpha:1] : [UIColor colorWithWhite:0.70 alpha:1];
    UIColor *panel = dark ? [UIColor colorWithWhite:0.26 alpha:1] : [UIColor colorWithWhite:0.92 alpha:1];
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:11 weight:UIImageSymbolWeightBold];
    UIColor *ac = ColorFromHex(CurHex()) ?: ColorFromHex(kDefaultHex);
    if (kind == 1) {
        UIColor *c = st ? ac : dim;
        UIView *track = [[UIView alloc] initWithFrame:CGRectMake(20, 14, 38, 22)];
        track.backgroundColor = c;
        track.layer.cornerRadius = 11;
        UIView *knob = [[UIView alloc] initWithFrame:CGRectMake(st ? 18 : 2, 2, 18, 18)];
        knob.backgroundColor = UIColor.whiteColor;
        knob.layer.cornerRadius = 9;
        [track addSubview:knob];
        [t addSubview:track];
        [t addSubview:AACMockLabel(@"Aa", AACRoundedFont(26, UIFontWeightBold), c, CGRectMake(0, 40, 78, 32))];
    } else if (kind == 2) {
        UIFont *f = st ? (AACPreviewFont(AACFontSelectedPS(), 34) ?: [UIFont systemFontOfSize:34 weight:UIFontWeightBold]) : [UIFont systemFontOfSize:34 weight:UIFontWeightSemibold];
        [t addSubview:AACMockLabel(@"Aa", f, fg, CGRectMake(0, 16, 78, 46))];
    } else if (kind == 3) {
        [t addSubview:AACMockLabel(@"Aa", AACRoundedFont(st ? 38 : 26, UIFontWeightBold), fg, CGRectMake(0, 14, 78, 50))];
    } else if (kind == 4) {
        UIColor *c = st ? AACLavender() : dim;
        if (st) {
            for (int i = 0; i < 2; i++) {
                UIView *r = [[UIView alloc] initWithFrame:CGRectMake(26, 26, 26, 26)];
                r.layer.cornerRadius = 13;
                r.layer.borderWidth = 1.5;
                r.layer.borderColor = c.CGColor;
                r.alpha = 0.9;
                [t addSubview:r];
                [UIView animateWithDuration:1.4 delay:0.7 * i options:(UIViewAnimationOptionRepeat | UIViewAnimationOptionCurveEaseOut) animations:^{
                    r.transform = CGAffineTransformMakeScale(2.3, 2.3);
                    r.alpha = 0.0;
                } completion:nil];
            }
        }
        UIView *dot = [[UIView alloc] initWithFrame:CGRectMake(26, 26, 26, 26)];
        dot.backgroundColor = c;
        dot.layer.cornerRadius = 13;
        UIImageView *iv = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"music.note" withConfiguration:cfg]];
        iv.tintColor = UIColor.whiteColor;
        iv.frame = dot.bounds;
        iv.contentMode = UIViewContentModeCenter;
        [dot addSubview:iv];
        [t addSubview:dot];
    } else if (kind == 5 || kind == 6) {
        UIView *ph = [[UIView alloc] initWithFrame:CGRectMake(14, 8, 50, 74)];
        ph.layer.cornerRadius = 11;
        ph.layer.borderWidth = 2;
        ph.layer.borderColor = dim.CGColor;
        [t addSubview:ph];
        UIView *body = [[UIView alloc] initWithFrame:CGRectMake(5, 18, 40, 32)];
        body.backgroundColor = panel;
        body.layer.cornerRadius = 5;
        [ph addSubview:body];
        if (kind == 5 && !st) {
            [ph addSubview:AACMockLabel(@"9:41", AACRoundedFont(8, UIFontWeightBold), fg, CGRectMake(3, 5, 22, 10))];
            UIView *b = [[UIView alloc] initWithFrame:CGRectMake(30, 7, 14, 6)];
            b.backgroundColor = fg;
            b.layer.cornerRadius = 2;
            [ph addSubview:b];
        }
        if (kind == 6 && !st) {
            UIView *c = [[UIView alloc] initWithFrame:CGRectMake(12, 63, 26, 3)];
            c.backgroundColor = fg;
            c.layer.cornerRadius = 1.5;
            [ph addSubview:c];
        }
    } else if (kind == 8 || kind == 9) {
        UIView *ph = [[UIView alloc] initWithFrame:CGRectMake(14, 8, 50, 74)];
        ph.layer.cornerRadius = 11;
        ph.layer.borderWidth = 2;
        ph.layer.borderColor = dim.CGColor;
        [t addSubview:ph];
        BOOL show = (kind == 8) ? (st != 0) : YES;
        if (show) {
            UIView *c = [[UIView alloc] initWithFrame:CGRectMake(13, 24, 24, 24)];
            c.backgroundColor = [AACLavender() colorWithAlphaComponent:0.55];
            c.layer.cornerRadius = 12;
            c.layer.borderWidth = 1.5;
            c.layer.borderColor = UIColor.whiteColor.CGColor;
            [ph addSubview:c];
        }
        UIImageView *hand = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"hand.point.up.left.fill" withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:18 weight:UIImageSymbolWeightRegular]]];
        hand.tintColor = fg;
        hand.frame = CGRectMake(20, 34, 26, 26);
        hand.contentMode = UIViewContentModeScaleAspectFit;
        [ph addSubview:hand];
        if (kind == 9 && st) {
            UIView *rec = [[UIView alloc] initWithFrame:CGRectMake(36, 6, 8, 8)];
            rec.backgroundColor = UIColor.systemRedColor;
            rec.layer.cornerRadius = 4;
            [ph addSubview:rec];
        }
    } else {
        [t addSubview:AACMockLabel(st ? @"Cài đặt" : @"Settings", AACRoundedFont(16, UIFontWeightBold), st ? AACLavender() : fg, CGRectMake(0, 20, 78, 22))];
        UIImageView *g = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"globe" withConfiguration:cfg]];
        g.tintColor = dim;
        g.frame = CGRectMake(29, 46, 20, 20);
        g.contentMode = UIViewContentModeScaleAspectFit;
        [t addSubview:g];
    }
    return t;
}

static NSString *AACThumbLabel(NSInteger kind, NSInteger st) {
    switch (kind) {
        case 1: return st ? AACL(@"Màu nhấn") : AACL(@"Mặc định");
        case 2: return st ? AACL(@"Tuỳ chỉnh") : AACL(@"Mặc định");
        case 3: return st ? AACL(@"Lớn") : AACL(@"Mặc định");
        case 4: case 8: return st ? AACL(@"Bật") : AACL(@"Tắt");
        case 7: return st ? AACL(@"Đã dịch") : AACL(@"Gốc");
        case 9: return st ? AACL(@"Khi quay") : AACL(@"Luôn hiện");
        default: return st ? AACL(@"Ẩn") : AACL(@"Hiện");
    }
}

@implementation AACInfoVC {
    UIView *_wrap[2];
    UIView *_ring[2];
    UILabel *_lab[2];
    NSInteger _sel;
}

- (void)aacSelect:(NSInteger)i animated:(BOOL)anim {
    if (i < 0 || i > 1) return;
    _sel = i;
    void (^apply)(void) = ^{
        for (int k = 0; k < 2; k++) {
            BOOL on = (k == i);
            self->_ring[k].alpha = on ? 1 : 0;
            self->_wrap[k].alpha = on ? 1 : 0.5;
            self->_wrap[k].transform = on ? CGAffineTransformIdentity : CGAffineTransformMakeScale(0.94, 0.94);
            self->_lab[k].textColor = on ? UIColor.labelColor : UIColor.secondaryLabelColor;
        }
    };
    if (anim) [UIView animateWithDuration:0.45 delay:0 usingSpringWithDamping:0.7 initialSpringVelocity:0.5 options:UIViewAnimationOptionAllowUserInteraction animations:apply completion:nil];
    else apply();
}

- (NSInteger)aacCurrent {
    if ([self.control isKindOfClass:UISwitch.class]) return ((UISwitch *)self.control).isOn ? 1 : 0;
    return self.current ? self.current() : 0;
}

// Chỉ chuyển khi người dùng chạm: chạm ô nào thì bật/tắt công tắc theo ô đó.
- (void)aacTapItem:(UITapGestureRecognizer *)g {
    NSInteger k = g.view.tag;
    if (k == _sel) return;
    if ([self.control isKindOfClass:UISwitch.class]) {
        UISwitch *sw = (UISwitch *)self.control;
        [sw setOn:(k == 1) animated:YES];
        [sw sendActionsForControlEvents:UIControlEventValueChanged];
    } else if (self.onPick) {
        self.onPick(k);
    }
    [self aacSelect:k animated:YES];
}

- (void)aacClearTap:(UIButton *)b {
    ClipClear((int)b.tag);
    [[UINotificationFeedbackGenerator new] notificationOccurred:UINotificationFeedbackTypeSuccess];
    [b setTitle:AACL(@"Đã xoá ✓") forState:UIControlStateNormal];
    [b setTitleColor:UIColor.systemGreenColor forState:UIControlStateNormal];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.6 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self dismissViewControllerAnimated:YES completion:nil];
    });
}

// Ngược lại: bật/tắt công tắc ngoài bảng thì tooltip đổi theo.
- (void)aacControlChanged:(UIControl *)c {
    [self aacSelect:[self aacCurrent] animated:YES];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.clearColor;
    UIView *content = nil;
    CGSize size;
    if (self.preview == 10) {
        // Tooltip của Kayoko / CopyLog: xoá lịch sử bảng tạm
        UIStackView *st = [UIStackView new];
        st.axis = UILayoutConstraintAxisVertical;
        st.spacing = 10;
        st.translatesAutoresizingMaskIntoConstraints = NO;
        UILabel *t = [UILabel new];
        t.text = AACL(@"Xoá lịch sử bảng tạm");
        t.font = AACRoundedFont(17, UIFontWeightBold);
        t.textColor = UIColor.labelColor;
        UILabel *m = [UILabel new];
        m.text = AACL(@"Lịch sử chỉ lưu trong ứng dụng này.");
        m.font = AACDescFont(14);
        m.textColor = UIColor.secondaryLabelColor;
        m.numberOfLines = 0;
        [st addArrangedSubview:t];
        [st addArrangedSubview:m];
        [st setCustomSpacing:14 afterView:m];
        NSArray *titles = @[AACL(@"Xoá lịch sử (giữ yêu thích)"), AACL(@"Xoá tất cả (kể cả yêu thích)")];
        for (NSUInteger i = 0; i < titles.count; i++) {
            UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
            b.tag = (NSInteger)i;
            [b setTitle:titles[i] forState:UIControlStateNormal];
            [b setTitleColor:UIColor.systemRedColor forState:UIControlStateNormal];
            b.titleLabel.font = AACRoundedFont(15.5, UIFontWeightSemibold);
            b.titleLabel.adjustsFontSizeToFitWidth = YES;
            b.titleLabel.minimumScaleFactor = 0.8;
            b.backgroundColor = UIColor.tertiarySystemFillColor;
            b.layer.cornerRadius = 22;
            b.layer.cornerCurve = kCACornerCurveContinuous;
            [b.heightAnchor constraintEqualToConstant:44].active = YES;
            [b addTarget:self action:@selector(aacClearTap:) forControlEvents:UIControlEventTouchUpInside];
            [st addArrangedSubview:b];
        }
        [st.widthAnchor constraintEqualToConstant:252].active = YES;
        content = st;
        CGSize fs = [st systemLayoutSizeFittingSize:CGSizeMake(252, UILayoutFittingCompressedSize.height)
                      withHorizontalFittingPriority:UILayoutPriorityRequired verticalFittingPriority:UILayoutPriorityFittingSizeLevel];
        size = CGSizeMake(252 + 36, fs.height + 34);
    } else if (self.preview >= 1 && self.preview <= 9) {
        UIStackView *row = [UIStackView new];
        row.axis = UILayoutConstraintAxisHorizontal;
        row.spacing = 14;
        row.alignment = UIStackViewAlignmentTop;
        row.translatesAutoresizingMaskIntoConstraints = NO;
        for (int k = 0; k < 2; k++) {
            UIView *item = [UIView new];
            item.tag = k;
            item.translatesAutoresizingMaskIntoConstraints = NO;
            [item.widthAnchor constraintEqualToConstant:78].active = YES;
            [item.heightAnchor constraintEqualToConstant:102].active = YES;
            [item addSubview:AACThumb(self.preview, k, self.aacDark)];
            UIView *ring = [[UIView alloc] initWithFrame:CGRectMake(-3, -3, 84, 84)];
            ring.layer.cornerRadius = 17;
            ring.layer.borderWidth = 2.5;
            ring.layer.borderColor = AACLavender().CGColor;
            ring.userInteractionEnabled = NO;
            [item addSubview:ring];
            UILabel *lb = AACMockLabel(AACThumbLabel(self.preview, k), AACRoundedFont(12.5, UIFontWeightSemibold), UIColor.secondaryLabelColor, CGRectMake(-6, 84, 90, 16));
            [item addSubview:lb];
            [item addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(aacTapItem:)]];
            _wrap[k] = item; _ring[k] = ring; _lab[k] = lb;
            [row addArrangedSubview:item];
        }
        content = row;
        size = CGSizeMake(2 * 78 + 14 + 40, 102 + 36);
        [self aacSelect:[self aacCurrent] animated:NO];
    } else {
        UILabel *lb = [UILabel new];
        lb.text = self.text;
        lb.numberOfLines = 0;
        lb.font = AACRoundedFont(14, UIFontWeightSemibold);
        lb.textColor = UIColor.labelColor;
        lb.translatesAutoresizingMaskIntoConstraints = NO;
        content = lb;
        // Chữ dài tự xuống dòng: giới hạn chiều rộng, tính chiều cao theo số dòng.
        CGFloat maxW = MIN(250.0, UIScreen.mainScreen.bounds.size.width - 90);
        lb.preferredMaxLayoutWidth = maxW;
        lb.lineBreakMode = NSLineBreakByWordWrapping;
        CGSize one = [lb sizeThatFits:CGSizeMake(CGFLOAT_MAX, CGFLOAT_MAX)];
        CGFloat w = MIN(maxW, ceil(one.width));
        CGSize fit = [lb sizeThatFits:CGSizeMake(w, CGFLOAT_MAX)];
        [lb.widthAnchor constraintEqualToConstant:w].active = YES;
        size = CGSizeMake(w + 36, ceil(fit.height) + 32);
    }
    [self.view addSubview:content];
    [NSLayoutConstraint activateConstraints:@[
        [content.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [content.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
    ]];
    self.preferredContentSize = size;
    if (self.control) [self.control addTarget:self action:@selector(aacControlChanged:) forControlEvents:UIControlEventValueChanged];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.control removeTarget:self action:@selector(aacControlChanged:) forControlEvents:UIControlEventValueChanged];
}

@end

// ---- Giao diện kiểu Chroma: biểu tượng ô vuông màu, huy hiệu, mũi tên đậm, thẻ xem trước

// ---- Trình đọc đường SVG (path d) tối giản: M L H V C S Q T A Z (hoa/thường) → move/line/cubic/close.
// Dùng để vẽ bộ icon Phosphor (MIT) mà không cần thư viện ngoài.
typedef void (*AACSvgEmit)(void *ctx, int op, const double *p);   // 0 move(x,y) · 1 line(x,y) · 2 cubic(x1,y1,x2,y2,x,y) · 3 close
typedef struct { const char *s; } AACSvgTok;

static int AACSvgSkip(AACSvgTok *t) {
    while (*t->s == ' ' || *t->s == ',' || *t->s == '\n' || *t->s == '\t' || *t->s == '\r') t->s++;
    return *t->s;
}
static int AACSvgIsNum(AACSvgTok *t) {
    char c = (char)AACSvgSkip(t);
    return (c >= '0' && c <= '9') || c == '-' || c == '+' || c == '.';
}
static double AACSvgNum(AACSvgTok *t) {
    AACSvgSkip(t);
    const char *p = t->s;
    char buf[64];
    int n = 0, dot = 0, exp = 0;
    if (*p == '-' || *p == '+') buf[n++] = *p++;
    while (*p && n < 62) {
        char c = *p;
        if (c >= '0' && c <= '9') { buf[n++] = c; p++; }
        else if (c == '.' && !dot && !exp) { dot = 1; buf[n++] = c; p++; }
        else if ((c == 'e' || c == 'E') && !exp) { exp = 1; buf[n++] = c; p++; if (*p == '-' || *p == '+') buf[n++] = *p++; }
        else break;
    }
    buf[n] = 0;
    t->s = p;
    return n ? atof(buf) : 0;
}
static int AACSvgFlag(AACSvgTok *t) {
    AACSvgSkip(t);
    int v = *t->s == '1';
    if (*t->s == '0' || *t->s == '1') t->s++;
    return v;
}

// Cung elip SVG → các đoạn bezier bậc ba (theo phụ lục F.6 của SVG)
static void AACSvgArc(AACSvgEmit emit, void *ctx, double x1, double y1, double rx, double ry, double phi, int fa, int fs, double x2, double y2) {
    if (rx == 0 || ry == 0) { double p[2] = {x2, y2}; emit(ctx, 1, p); return; }
    rx = fabs(rx); ry = fabs(ry);
    double cp = cos(phi), sp = sin(phi);
    double dx = (x1 - x2) / 2, dy = (y1 - y2) / 2;
    double x1p = cp * dx + sp * dy, y1p = -sp * dx + cp * dy;
    double lam = (x1p * x1p) / (rx * rx) + (y1p * y1p) / (ry * ry);
    if (lam > 1) { double s = sqrt(lam); rx *= s; ry *= s; }
    double num = rx * rx * ry * ry - rx * rx * y1p * y1p - ry * ry * x1p * x1p;
    double den = rx * rx * y1p * y1p + ry * ry * x1p * x1p;
    double co = den > 0 ? sqrt(fmax(0, num / den)) : 0;
    if (fa == fs) co = -co;
    double cxp = co * rx * y1p / ry, cyp = -co * ry * x1p / rx;
    double cx = cp * cxp - sp * cyp + (x1 + x2) / 2, cy = sp * cxp + cp * cyp + (y1 + y2) / 2;
    double ux = (x1p - cxp) / rx, uy = (y1p - cyp) / ry, vx = (-x1p - cxp) / rx, vy = (-y1p - cyp) / ry;
    double th1 = atan2(uy, ux);
    double dth = atan2(ux * vy - uy * vx, ux * vx + uy * vy);
    if (!fs && dth > 0) dth -= 2 * M_PI;
    else if (fs && dth < 0) dth += 2 * M_PI;
    int segs = (int)ceil(fabs(dth) / (M_PI / 2));
    if (segs < 1) segs = 1;
    double d = dth / segs, k = 4.0 / 3.0 * tan(d / 4);
    for (int i = 0; i < segs; i++) {
        double a1 = th1 + i * d, a2 = a1 + d;
        double c1 = cos(a1), s1 = sin(a1), c2 = cos(a2), s2 = sin(a2);
        double ex1 = c1 - k * s1, ey1 = s1 + k * c1, ex2 = c2 + k * s2, ey2 = s2 - k * c2;
        double pts[6] = {ex1, ey1, ex2, ey2, c2, s2};
        double o[6];
        for (int j = 0; j < 3; j++) {
            double px = pts[j * 2] * rx, py = pts[j * 2 + 1] * ry;
            o[j * 2] = cp * px - sp * py + cx;
            o[j * 2 + 1] = sp * px + cp * py + cy;
        }
        emit(ctx, 2, o);
    }
}

static void AACSvgParse(const char *d, AACSvgEmit emit, void *ctx) {
    AACSvgTok t = { d };
    double cx = 0, cy = 0, sx = 0, sy = 0, lcx = 0, lcy = 0, lqx = 0, lqy = 0;
    char cmd = 0, prev = 0;
    while (AACSvgSkip(&t)) {
        char c = *t.s;
        if ((c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z')) { cmd = c; t.s++; }
        else if (!cmd) { t.s++; continue; }
        int rel = cmd >= 'a';
        char C = (char)(rel ? cmd - 32 : cmd);
        double ox = rel ? cx : 0, oy = rel ? cy : 0;
        if (C == 'Z') {
            emit(ctx, 3, NULL);
            cx = sx; cy = sy;
            prev = 'Z';
            cmd = 0;
            continue;
        }
        if (!AACSvgIsNum(&t)) { if (*t.s && !((*t.s >= 'A' && *t.s <= 'Z') || (*t.s >= 'a' && *t.s <= 'z'))) t.s++; continue; }
        double p[6];
        switch (C) {
            case 'M':
                cx = ox + AACSvgNum(&t); cy = oy + AACSvgNum(&t);
                sx = cx; sy = cy;
                p[0] = cx; p[1] = cy; emit(ctx, 0, p);
                cmd = rel ? 'l' : 'L';   // các cặp số tiếp theo là lệnh L
                break;
            case 'L': cx = ox + AACSvgNum(&t); cy = oy + AACSvgNum(&t); p[0] = cx; p[1] = cy; emit(ctx, 1, p); break;
            case 'H': cx = (rel ? cx : 0) + AACSvgNum(&t); p[0] = cx; p[1] = cy; emit(ctx, 1, p); break;
            case 'V': cy = (rel ? cy : 0) + AACSvgNum(&t); p[0] = cx; p[1] = cy; emit(ctx, 1, p); break;
            case 'C':
                for (int i = 0; i < 3; i++) { p[i * 2] = ox + AACSvgNum(&t); p[i * 2 + 1] = oy + AACSvgNum(&t); }
                emit(ctx, 2, p); lcx = p[2]; lcy = p[3]; cx = p[4]; cy = p[5];
                break;
            case 'S': {
                double rx1 = (prev == 'C' || prev == 'S') ? 2 * cx - lcx : cx, ry1 = (prev == 'C' || prev == 'S') ? 2 * cy - lcy : cy;
                p[0] = rx1; p[1] = ry1;
                for (int i = 1; i < 3; i++) { p[i * 2] = ox + AACSvgNum(&t); p[i * 2 + 1] = oy + AACSvgNum(&t); }
                emit(ctx, 2, p); lcx = p[2]; lcy = p[3]; cx = p[4]; cy = p[5];
                break;
            }
            case 'Q': case 'T': {
                double qx, qy;
                if (C == 'Q') { qx = ox + AACSvgNum(&t); qy = oy + AACSvgNum(&t); }
                else { qx = (prev == 'Q' || prev == 'T') ? 2 * cx - lqx : cx; qy = (prev == 'Q' || prev == 'T') ? 2 * cy - lqy : cy; }
                double ex = ox + AACSvgNum(&t), ey = oy + AACSvgNum(&t);
                p[0] = cx + 2.0 / 3 * (qx - cx); p[1] = cy + 2.0 / 3 * (qy - cy);
                p[2] = ex + 2.0 / 3 * (qx - ex); p[3] = ey + 2.0 / 3 * (qy - ey);
                p[4] = ex; p[5] = ey;
                emit(ctx, 2, p); lqx = qx; lqy = qy; cx = ex; cy = ey;
                break;
            }
            case 'A': {
                double rx = AACSvgNum(&t), ry = AACSvgNum(&t), rot = AACSvgNum(&t) * M_PI / 180;
                int fa = AACSvgFlag(&t), fs = AACSvgFlag(&t);
                double ex = ox + AACSvgNum(&t), ey = oy + AACSvgNum(&t);
                AACSvgArc(emit, ctx, cx, cy, rx, ry, rot, fa, fs, ex, ey);
                cx = ex; cy = ey;
                break;
            }
            default: t.s++; break;
        }
        prev = C;
    }
}

// ---- Bộ icon Phosphor (phosphoricons.com · MIT License © 2020-2024 Phosphor Icons), kiểu Fill, khung 256×256
/*
MIT License

Copyright (c) 2020-2024 Phosphor Icons

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
*/
static NSDictionary<NSString *, NSString *> *AACPhosphorPaths(void) {
    static NSDictionary *d;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ d = @{
        @"palette": @"M200.77,53.89A103.27,103.27,0,0,0,128,24h-1.07A104,104,0,0,0,24,128c0,43,26.58,79.06,69.36,94.17A32,32,0,0,0,136,192a16,16,0,0,1,16-16h46.21a31.81,31.81,0,0,0,31.2-24.88,104.43,104.43,0,0,0,2.59-24A103.28,103.28,0,0,0,200.77,53.89ZM84,168a12,12,0,1,1,12-12A12,12,0,0,1,84,168Zm0-56a12,12,0,1,1,12-12A12,12,0,0,1,84,112Zm44-24a12,12,0,1,1,12-12A12,12,0,0,1,128,88Zm44,24a12,12,0,1,1,12-12A12,12,0,0,1,172,112Z",
        @"drop": @"M174,47.75a254.19,254.19,0,0,0-41.45-38.3,8,8,0,0,0-9.18,0A254.19,254.19,0,0,0,82,47.75C54.51,79.32,40,112.6,40,144a88,88,0,0,0,176,0C216,112.6,201.49,79.32,174,47.75Zm9.85,105.59a57.6,57.6,0,0,1-46.56,46.55A8.75,8.75,0,0,1,136,200a8,8,0,0,1-1.32-15.89c16.57-2.79,30.63-16.85,33.44-33.45a8,8,0,0,1,15.78,2.68Z",
        @"keyboard": @"M224,48H32A16,16,0,0,0,16,64V192a16,16,0,0,0,16,16H224a16,16,0,0,0,16-16V64A16,16,0,0,0,224,48ZM64,168H48a8,8,0,0,1,0-16H64a8,8,0,0,1,0,16Zm96,0H96a8,8,0,0,1,0-16h64a8,8,0,0,1,0,16Zm48,0H192a8,8,0,0,1,0-16h16a8,8,0,0,1,0,16Zm0-32H48a8,8,0,0,1,0-16H208a8,8,0,0,1,0,16Zm0-32H48a8,8,0,0,1,0-16H208a8,8,0,0,1,0,16Z",
        @"lightning": @"M213.85,125.46l-112,120a8,8,0,0,1-13.69-7l14.66-73.33L45.19,143.49a8,8,0,0,1-3-13l112-120a8,8,0,0,1,13.69,7L153.18,90.9l57.63,21.61a8,8,0,0,1,3,12.95Z",
        @"text-aa": @"M200,156c0,6.5-7.33,12-16,12s-16-5.5-16-12,7.33-12,16-12S200,149.5,200,156ZM232,56V200a16,16,0,0,1-16,16H40a16,16,0,0,1-16-16V56A16,16,0,0,1,40,40H216A16,16,0,0,1,232,56ZM143.37,172.88l-44-104a8,8,0,0,0-14.74,0l-44,104a8,8,0,0,0,14.74,6.24L66.84,152h50.32l11.47,27.12a8,8,0,0,0,14.74-6.24ZM216,124c0-15.44-14.36-28-32-28a34.86,34.86,0,0,0-20.78,6.68,8,8,0,0,0,9.56,12.83A18.84,18.84,0,0,1,184,112c8.56,0,15.8,5.36,16,11.76v8A35.24,35.24,0,0,0,184,128c-17.64,0-32,12.56-32,28s14.36,28,32,28a35.13,35.13,0,0,0,16.93-4.26A8,8,0,0,0,216,176ZM73.61,136h36.78L92,92.53Z",
        @"magic-wand": @"M248,152a8,8,0,0,1-8,8H224v16a8,8,0,0,1-16,0V160H192a8,8,0,0,1,0-16h16V128a8,8,0,0,1,16,0v16h16A8,8,0,0,1,248,152ZM56,72H72V88a8,8,0,0,0,16,0V72h16a8,8,0,0,0,0-16H88V40a8,8,0,0,0-16,0V56H56a8,8,0,0,0,0,16ZM184,192h-8v-8a8,8,0,0,0-16,0v8h-8a8,8,0,0,0,0,16h8v8a8,8,0,0,0,16,0v-8h8a8,8,0,0,0,0-16ZM219.31,80,80,219.31a16,16,0,0,1-22.62,0L36.68,198.63a16,16,0,0,1,0-22.63L176,36.69a16,16,0,0,1,22.63,0l20.68,20.68A16,16,0,0,1,219.31,80ZM208,68.69,187.31,48l-32,32L176,100.69Z",
        @"hand-tap": @"M64,64a48,48,0,0,1,96,0,8,8,0,0,1-16,0,32,32,0,0,0-64,0,8,8,0,0,1-16,0Zm143.23,56c-8.61.4-15.23,7.82-15.23,16.43v7.28a8.17,8.17,0,0,1-7.47,8.25,8,8,0,0,1-8.53-8V120.45c0-8.61-6.62-16-15.23-16.43A16,16,0,0,0,144,120v15.73a8.17,8.17,0,0,1-7.47,8.25,8,8,0,0,1-8.53-8V64.45c0-8.61-6.62-16-15.23-16.43A16,16,0,0,0,96,64V183.74a8.19,8.19,0,0,1-6.72,8.16l-.12,0a6.09,6.09,0,0,1-6-3.09l-21-36.44c-4.3-7.46-13.74-10.57-21.4-6.62A16,16,0,0,0,34.15,168L65.1,228.05A8,8,0,0,0,72,232H208a8,8,0,0,0,7.16-4.42c.36-.72,8.84-15.06,8.84-40.65V136A16,16,0,0,0,207.23,120Z",
        @"translate": @"M160,129.89,175.06,160H144.94l6.36-12.7v0ZM224,48V208a16,16,0,0,1-16,16H48a16,16,0,0,1-16-16V48A16,16,0,0,1,48,32H208A16,16,0,0,1,224,48ZM207.16,188.42l-40-80a8,8,0,0,0-14.32,0L139.66,134.8a62.31,62.31,0,0,1-23.61-10A79.61,79.61,0,0,0,135.6,80H152a8,8,0,0,0,0-16H112V56a8,8,0,0,0-16,0v8H56a8,8,0,0,0,0,16h63.48a63.73,63.73,0,0,1-15.3,34.05,65.93,65.93,0,0,1-9-13.61,8,8,0,0,0-14.32,7.12,81.75,81.75,0,0,0,11.4,17.15A63.62,63.62,0,0,1,56,136a8,8,0,0,0,0,16,79.56,79.56,0,0,0,48.11-16.13,78.33,78.33,0,0,0,28.18,13.66l-19.45,38.89a8,8,0,0,0,14.32,7.16L136.94,176h46.12l9.78,19.58a8,8,0,1,0,14.32-7.16Z",
        @"game-controller": @"M247.44,173.75a.68.68,0,0,0,0-.14L231.05,89.44c0-.06,0-.12,0-.18A60.08,60.08,0,0,0,172,40H83.89a59.88,59.88,0,0,0-59,49.52L8.58,173.61a.68.68,0,0,0,0,.14,36,36,0,0,0,60.9,31.71l.35-.37L109.52,160h37l39.71,45.09c.11.13.23.25.35.37A36.08,36.08,0,0,0,212,216a36,36,0,0,0,35.43-42.25ZM104,112H96v8a8,8,0,0,1-16,0v-8H72a8,8,0,0,1,0-16h8V88a8,8,0,0,1,16,0v8h8a8,8,0,0,1,0,16Zm40-8a8,8,0,0,1,8-8h24a8,8,0,0,1,0,16H152A8,8,0,0,1,144,104Zm84.37,87.47a19.84,19.84,0,0,1-12.9,8.23A20.09,20.09,0,0,1,198,194.31L167.8,160H172a60,60,0,0,0,51-28.38l8.74,45A19.82,19.82,0,0,1,228.37,191.47Z",
        @"globe": @"M128,24h0A104,104,0,1,0,232,128,104.12,104.12,0,0,0,128,24Zm78.36,64H170.71a135.28,135.28,0,0,0-22.3-45.6A88.29,88.29,0,0,1,206.37,88ZM216,128a87.61,87.61,0,0,1-3.33,24H174.16a157.44,157.44,0,0,0,0-48h38.51A87.61,87.61,0,0,1,216,128ZM128,43a115.27,115.27,0,0,1,26,45H102A115.11,115.11,0,0,1,128,43ZM102,168H154a115.11,115.11,0,0,1-26,45A115.27,115.27,0,0,1,102,168Zm-3.9-16a140.84,140.84,0,0,1,0-48h59.88a140.84,140.84,0,0,1,0,48Zm50.35,61.6a135.28,135.28,0,0,0,22.3-45.6h35.66A88.29,88.29,0,0,1,148.41,213.6Z",
        @"gift": @"M216,72H180.92c.39-.33.79-.65,1.17-1A29.53,29.53,0,0,0,192,49.57,32.62,32.62,0,0,0,158.44,16,29.53,29.53,0,0,0,137,25.91a54.94,54.94,0,0,0-9,14.48,54.94,54.94,0,0,0-9-14.48A29.53,29.53,0,0,0,97.56,16,32.62,32.62,0,0,0,64,49.57,29.53,29.53,0,0,0,73.91,71c.38.33.78.65,1.17,1H40A16,16,0,0,0,24,88v32a16,16,0,0,0,16,16v64a16,16,0,0,0,16,16h60a4,4,0,0,0,4-4V120H40V88h80v32h16V88h80v32H136v92a4,4,0,0,0,4,4h60a16,16,0,0,0,16-16V136a16,16,0,0,0,16-16V88A16,16,0,0,0,216,72ZM84.51,59a13.69,13.69,0,0,1-4.5-10A16.62,16.62,0,0,1,96.59,32h.49a13.69,13.69,0,0,1,10,4.5c8.39,9.48,11.35,25.2,12.39,34.92C109.71,70.39,94,67.43,84.51,59Zm87,0c-9.49,8.4-25.24,11.36-35,12.4C137.7,60.89,141,45.5,149,36.51a13.69,13.69,0,0,1,10-4.5h.49A16.62,16.62,0,0,1,176,49.08,13.69,13.69,0,0,1,171.49,59Z",
        @"dots-three-circle": @"M128,24A104,104,0,1,0,232,128,104.13,104.13,0,0,0,128,24ZM84,140a12,12,0,1,1,12-12A12,12,0,0,1,84,140Zm44,0a12,12,0,1,1,12-12A12,12,0,0,1,128,140Zm44,0a12,12,0,1,1,12-12A12,12,0,0,1,172,140Z",
        @"user-circle": @"M172,120a44,44,0,1,1-44-44A44.05,44.05,0,0,1,172,120Zm60,8A104,104,0,1,1,128,24,104.11,104.11,0,0,1,232,128Zm-16,0a88.09,88.09,0,0,0-91.47-87.93C77.43,41.89,39.87,81.12,40,128.25a87.65,87.65,0,0,0,22.24,58.16A79.71,79.71,0,0,1,84,165.1a4,4,0,0,1,4.83.32,59.83,59.83,0,0,0,78.28,0,4,4,0,0,1,4.83-.32,79.71,79.71,0,0,1,21.79,21.31A87.62,87.62,0,0,0,216,128Z",
        @"users": @"M164.47,195.63a8,8,0,0,1-6.7,12.37H10.23a8,8,0,0,1-6.7-12.37,95.83,95.83,0,0,1,47.22-37.71,60,60,0,1,1,66.5,0A95.83,95.83,0,0,1,164.47,195.63Zm87.91-.15a95.87,95.87,0,0,0-47.13-37.56A60,60,0,0,0,144.7,54.59a4,4,0,0,0-1.33,6A75.83,75.83,0,0,1,147,150.53a4,4,0,0,0,1.07,5.53,112.32,112.32,0,0,1,29.85,30.83,23.92,23.92,0,0,1,3.65,16.47,4,4,0,0,0,3.95,4.64h60.3a8,8,0,0,0,7.73-5.93A8.22,8.22,0,0,0,252.38,195.48Z",
        @"paper-plane-tilt": @"M231.4,44.34s0,.1,0,.15l-58.2,191.94a15.88,15.88,0,0,1-14,11.51q-.69.06-1.38.06a15.86,15.86,0,0,1-14.42-9.15L107,164.15a4,4,0,0,1,.77-4.58l57.92-57.92a8,8,0,0,0-11.31-11.31L96.43,148.26a4,4,0,0,1-4.58.77L17.08,112.64a16,16,0,0,1,2.49-29.8l191.94-58.2.15,0A16,16,0,0,1,231.4,44.34Z",
        @"at": @"M232,128c0,.51,0,1,0,1.52-.34,14.26-5.63,30.48-28,30.48-23.14,0-28-17.4-28-32V88a8,8,0,0,0-8.53-8A8.17,8.17,0,0,0,160,88.27v4a48,48,0,1,0,6.73,64.05,40.19,40.19,0,0,0,3.38,5C175.48,168,185.71,176,204,176a54.81,54.81,0,0,0,9.22-.75,4,4,0,0,1,4.09,6A104.05,104.05,0,0,1,125.91,232C71.13,230.9,26.2,186.86,24.08,132.11A104,104,0,1,1,232,128ZM96,128a32,32,0,1,0,32-32A32,32,0,0,0,96,128Z",
        @"camera": @"M208,56H180.28L166.65,35.56A8,8,0,0,0,160,32H96a8,8,0,0,0-6.65,3.56L75.71,56H48A24,24,0,0,0,24,80V192a24,24,0,0,0,24,24H208a24,24,0,0,0,24-24V80A24,24,0,0,0,208,56Zm-44,76a36,36,0,1,1-36-36A36,36,0,0,1,164,132Z",
        @"phone": @"M231.88,175.08A56.26,56.26,0,0,1,176,224C96.6,224,32,159.4,32,80A56.26,56.26,0,0,1,80.92,24.12a16,16,0,0,1,16.62,9.52l21.12,47.15,0,.12A16,16,0,0,1,117.39,96c-.18.27-.37.52-.57.77L96,121.45c7.49,15.22,23.41,31,38.83,38.51l24.34-20.71a8.12,8.12,0,0,1,.75-.56,16,16,0,0,1,15.17-1.4l.13.06,47.11,21.11A16,16,0,0,1,231.88,175.08Z",
        @"paint-brush": @"M232,32a8,8,0,0,0-8-8c-44.08,0-89.31,49.71-114.43,82.63A60,60,0,0,0,32,164c0,30.88-19.54,44.73-20.47,45.37A8,8,0,0,0,16,224H92a60,60,0,0,0,57.37-77.57C182.3,121.31,232,76.08,232,32ZM124.42,113.55q5.14-6.66,10.09-12.55A76.23,76.23,0,0,1,155,121.49q-5.9,4.94-12.55,10.09A60.54,60.54,0,0,0,124.42,113.55Zm42.7-2.68a92.57,92.57,0,0,0-22-22c31.78-34.53,55.75-45,69.9-47.91C212.17,55.12,201.65,79.09,167.12,110.87Z",
        @"stack": @"M220,169.09l-92,53.65L36,169.09A8,8,0,0,0,28,182.91l96,56a8,8,0,0,0,8.06,0l96-56A8,8,0,1,0,220,169.09ZM220,121.09l-92,53.65L36,121.09A8,8,0,0,0,28,134.91l96,56a8,8,0,0,0,8.06,0l96-56A8,8,0,1,0,220,121.09ZM28,86.91l96,56a8,8,0,0,0,8.06,0l96-56a8,8,0,0,0,0-13.82l-96-56a8,8,0,0,0-8.06,0l-96,56a8,8,0,0,0,0,13.82Z",
        @"circle-dashed": @"M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24Zm54.59,45a8,8,0,0,1,11.29.7,88,88,0,0,1,17.6,30.47,8,8,0,0,1-15.18,5.08,71.87,71.87,0,0,0-14.4-25A8,8,0,0,1,182.59,69ZM73.41,187.05a8,8,0,0,1-11.29-.7,88,88,0,0,1-17.6-30.47A8,8,0,1,1,59.7,150.8a71.87,71.87,0,0,0,14.4,24.95A8,8,0,0,1,73.41,187.05Zm.69-106.8a71.87,71.87,0,0,0-14.4,25,8,8,0,1,1-15.18-5.08,88,88,0,0,1,17.6-30.47,8,8,0,1,1,12,10.6Zm71.49,134a87.8,87.8,0,0,1-35.18,0,8,8,0,0,1,3.18-15.68,72.08,72.08,0,0,0,28.82,0,8,8,0,0,1,3.18,15.68Zm6.25-163A8,8,0,0,1,144,57.61a7.89,7.89,0,0,1-1.6-.16,72.08,72.08,0,0,0-28.82,0,8,8,0,1,1-3.18-15.68,87.92,87.92,0,0,1,35.18,0A8,8,0,0,1,151.84,51.2Zm59.64,104.68a88,88,0,0,1-17.6,30.47,8,8,0,1,1-12-10.6,71.87,71.87,0,0,0,14.4-24.95,8,8,0,0,1,15.18,5.08Z",
        @"power": @"M128,24A104,104,0,1,0,232,128,104,104,0,0,0,128,24Zm-8,40a8,8,0,0,1,16,0v64a8,8,0,0,1-16,0Zm8,144A80,80,0,0,1,83.55,61.48a8,8,0,1,1,8.9,13.29,64,64,0,1,0,71.1,0,8,8,0,1,1,8.9-13.29A80,80,0,0,1,128,208Z",
        @"record": @"M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24Zm0,192a88,88,0,1,1,88-88A88.1,88.1,0,0,1,128,216Zm72-88a72,72,0,1,1-72-72A72.08,72.08,0,0,1,200,128Z",
        @"sparkle": @"M208,144a15.78,15.78,0,0,1-10.42,14.94L146,178l-19,51.62a15.92,15.92,0,0,1-29.88,0L78,178l-51.62-19a15.92,15.92,0,0,1,0-29.88L78,110l19-51.62a15.92,15.92,0,0,1,29.88,0L146,110l51.62,19A15.78,15.78,0,0,1,208,144ZM152,48h16V64a8,8,0,0,0,16,0V48h16a8,8,0,0,0,0-16H184V16a8,8,0,0,0-16,0V32H152a8,8,0,0,0,0,16Zm88,32h-8V72a8,8,0,0,0-16,0v8h-8a8,8,0,0,0,0,16h8v8a8,8,0,0,0,16,0V96h8a8,8,0,0,0,0-16Z",
        @"image": @"M216,40H40A16,16,0,0,0,24,56V200a16,16,0,0,0,16,16H216a16,16,0,0,0,16-16V56A16,16,0,0,0,216,40ZM156,88a12,12,0,1,1-12,12A12,12,0,0,1,156,88Zm60,112H40V160.69l46.34-46.35a8,8,0,0,1,11.32,0h0L165,181.66a8,8,0,0,0,11.32-11.32l-17.66-17.65L173,138.34a8,8,0,0,1,11.31,0L216,170.07V200Z",
        @"smiley": @"M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24ZM92,96a12,12,0,1,1-12,12A12,12,0,0,1,92,96Zm82.92,60c-10.29,17.79-27.39,28-46.92,28s-36.63-10.2-46.92-28a8,8,0,1,1,13.84-8c7.47,12.91,19.21,20,33.08,20s25.61-7.1,33.08-20a8,8,0,1,1,13.84,8ZM164,120a12,12,0,1,1,12-12A12,12,0,0,1,164,120Z",
        @"hand-pointing": @"M224,104v50.93c0,46.2-36.85,84.55-83,85.06A83.71,83.71,0,0,1,80.6,215.4C58.79,192.33,34.15,136,34.15,136a16,16,0,0,1,6.53-22.23c7.66-4,17.1-.84,21.4,6.62l21,36.44a6.09,6.09,0,0,0,6,3.09l.12,0A8.19,8.19,0,0,0,96,151.74V32a16,16,0,0,1,16.77-16c8.61.4,15.23,7.82,15.23,16.43V104a8,8,0,0,0,8.53,8,8.17,8.17,0,0,0,7.47-8.25V88a16,16,0,0,1,16.77-16c8.61.4,15.23,7.82,15.23,16.43V112a8,8,0,0,0,8.53,8,8.17,8.17,0,0,0,7.47-8.25v-7.28c0-8.61,6.62-16,15.23-16.43A16,16,0,0,1,224,104Z",
        @"circle": @"M232,128A104,104,0,1,1,128,24,104.13,104.13,0,0,1,232,128Z",
        @"cursor-text": @"M208,32H48A16,16,0,0,0,32,48V208a16,16,0,0,0,16,16H208a16,16,0,0,0,16-16V48A16,16,0,0,0,208,32Zm-64,88a8,8,0,0,1,0,16h-8v24a16,16,0,0,0,16,16h8a8,8,0,0,1,0,16h-8a31.92,31.92,0,0,1-24-10.87A31.92,31.92,0,0,1,104,192H96a8,8,0,0,1,0-16h8a16,16,0,0,0,16-16V136h-8a8,8,0,0,1,0-16h8V96a16,16,0,0,0-16-16H96a8,8,0,0,1,0-16h8a31.92,31.92,0,0,1,24,10.87A31.92,31.92,0,0,1,152,64h8a8,8,0,0,1,0,16h-8a16,16,0,0,0-16,16v24Z",
        @"images": @"M216,40H72A16,16,0,0,0,56,56V72H40A16,16,0,0,0,24,88V200a16,16,0,0,0,16,16H184a16,16,0,0,0,16-16V184h16a16,16,0,0,0,16-16V56A16,16,0,0,0,216,40ZM172,72a12,12,0,1,1-12,12A12,12,0,0,1,172,72Zm12,128H40V88H56v80a16,16,0,0,0,16,16H184Zm32-32H72V120.69l30.34-30.35a8,8,0,0,1,11.32,0L163.31,140,189,114.34a8,8,0,0,1,11.31,0L216,130.07V168Z",
        @"squares-four": @"M120,56v48a16,16,0,0,1-16,16H56a16,16,0,0,1-16-16V56A16,16,0,0,1,56,40h48A16,16,0,0,1,120,56Zm80-16H152a16,16,0,0,0-16,16v48a16,16,0,0,0,16,16h48a16,16,0,0,0,16-16V56A16,16,0,0,0,200,40Zm-96,96H56a16,16,0,0,0-16,16v48a16,16,0,0,0,16,16h48a16,16,0,0,0,16-16V152A16,16,0,0,0,104,136Zm96,0H152a16,16,0,0,0-16,16v48a16,16,0,0,0,16,16h48a16,16,0,0,0,16-16V152A16,16,0,0,0,200,136Z",
        @"trash": @"M216,48H176V40a24,24,0,0,0-24-24H104A24,24,0,0,0,80,40v8H40a8,8,0,0,0,0,16h8V208a16,16,0,0,0,16,16H192a16,16,0,0,0,16-16V64h8a8,8,0,0,0,0-16ZM112,168a8,8,0,0,1-16,0V104a8,8,0,0,1,16,0Zm48,0a8,8,0,0,1-16,0V104a8,8,0,0,1,16,0Zm0-120H96V40a8,8,0,0,1,8-8h48a8,8,0,0,1,8,8Z",
        @"hand-palm": @"M216,104v48a88,88,0,0,1-176,0V64a16,16,0,0,1,32,0v56a8,8,0,0,0,16,0V32a16,16,0,0,1,32,0v80a8,8,0,0,0,16,0V48a16,16,0,0,1,32,0v80.67A48.08,48.08,0,0,0,128,176a8,8,0,0,0,16,0,32,32,0,0,1,32-32,8,8,0,0,0,8-8V104a16,16,0,0,1,32,0Z",
        @"vibrate": @"M184,56V200a24,24,0,0,1-24,24H96a24,24,0,0,1-24-24V56A24,24,0,0,1,96,32h64A24,24,0,0,1,184,56Zm24,24a8,8,0,0,0-8,8v80a8,8,0,0,0,16,0V88A8,8,0,0,0,208,80Zm32,16a8,8,0,0,0-8,8v48a8,8,0,0,0,16,0V104A8,8,0,0,0,240,96ZM48,80a8,8,0,0,0-8,8v80a8,8,0,0,0,16,0V88A8,8,0,0,0,48,80ZM16,96a8,8,0,0,0-8,8v48a8,8,0,0,0,16,0V104A8,8,0,0,0,16,96Z",
        @"hand-waving": @"M219.31,98.46A88,88,0,1,1,67.08,186.77h0L26.15,115.88a16,16,0,0,1,27.69-16L72.4,132a8,8,0,0,0,13.86-8L47,56A16,16,0,0,1,74.69,40L114,108a8,8,0,1,0,13.85-8l-30-52a16,16,0,0,1,27.71-16L166,102.12A48.25,48.25,0,0,0,152,136a47.59,47.59,0,0,0,9.6,28.8,8,8,0,1,0,12.79-9.61A32,32,0,0,1,181,110.26a8,8,0,0,0,2.17-10.43L171.71,80a16,16,0,0,1,27.71-16l19.89,34.46Zm-29.37-57A43.74,43.74,0,0,1,216.74,62l.33.57a8,8,0,0,0,13.86-8L230.6,54a59.64,59.64,0,0,0-36.54-28,8,8,0,0,0-4.12,15.46ZM79.58,225.72A103.58,103.58,0,0,1,53.93,196a8,8,0,0,0-13.86,8,119.56,119.56,0,0,0,29.6,34.28,8,8,0,0,0,9.91-12.56Z",
        @"arrow-circle-down": @"M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24Zm37.66,117.66-32,32a8,8,0,0,1-11.32,0l-32-32a8,8,0,0,1,11.32-11.32L120,148.69V88a8,8,0,0,1,16,0v60.69l18.34-18.35a8,8,0,0,1,11.32,11.32Z",
        @"arrow-circle-up": @"M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24Zm37.66,101.66a8,8,0,0,1-11.32,0L136,107.31V168a8,8,0,0,1-16,0V107.31l-18.34,18.35a8,8,0,0,1-11.32-11.32l32-32a8,8,0,0,1,11.32,0l32,32A8,8,0,0,1,165.66,125.66Z",
        @"hand-heart": @"M230.33,141.06a24.34,24.34,0,0,0-18.61-4.77C230.5,117.33,240,98.48,240,80c0-26.47-21.29-48-47.46-48A47.58,47.58,0,0,0,156,48.75,47.58,47.58,0,0,0,119.46,32C93.29,32,72,53.53,72,80c0,11,3.24,21.69,10.06,33a31.87,31.87,0,0,0-14.75,8.4L44.69,144H16A16,16,0,0,0,0,160v40a16,16,0,0,0,16,16H120a7.93,7.93,0,0,0,1.94-.24l64-16a6.94,6.94,0,0,0,1.19-.4L226,182.82l.44-.2a24.6,24.6,0,0,0,3.93-41.56Zm-10.9,27.15-38,16.18L119,200H56V155.31l22.63-22.62A15.86,15.86,0,0,1,89.94,128H140a12,12,0,0,1,0,24H112a8,8,0,0,0,0,16h32a8.32,8.32,0,0,0,1.79-.2l67-15.41.31-.08a8.6,8.6,0,0,1,6.3,15.9Z",
        @"circles-three": @"M128,120a44,44,0,1,1,44-44A44.05,44.05,0,0,1,128,120Zm60,8a44,44,0,1,0,44,44A44.05,44.05,0,0,0,188,128ZM68,128a44,44,0,1,0,44,44A44.05,44.05,0,0,0,68,128Z",
        @"scribble-loop": @"M128,128a81.4,81.4,0,0,1,25.69,4.28C151.56,154.87,137.33,176,112,176c-15.8,0-24.06-10.85-24.06-21.58,0-6.59,3-12.75,8.56-17.35C103.62,131.14,114.52,128,128,128Zm96-80V208a16,16,0,0,1-16,16H48a16,16,0,0,1-16-16V48A16,16,0,0,1,48,32H208A16,16,0,0,1,224,48Zm-18.11,98.59a120.21,120.21,0,0,0-36.08-25.21c-.9-14.35-5.75-27.54-13.89-37.55C145.38,70.86,130.19,64,112,64,76.44,64,50.68,97.76,49.6,99.2a8,8,0,0,0,12.79,9.62C62.61,108.53,84.51,80,112,80c13.4,0,24,4.68,31.5,13.92a47.54,47.54,0,0,1,9.48,21.4A96.75,96.75,0,0,0,128,112c-17.27,0-31.71,4.42-41.74,12.78C77,132.47,71.94,143,71.94,154.42,71.94,172.64,86,192,112,192a54,54,0,0,0,43.53-21.23A70,70,0,0,0,169,138.89a106.24,106.24,0,0,1,25.13,18.52,8,8,0,1,0,11.78-10.82Z",
        @"arrows-clockwise": @"M224,48V96a8,8,0,0,1-8,8H168a8,8,0,0,1-5.66-13.66L180.65,72a79.48,79.48,0,0,0-54.72-22.09h-.45A79.52,79.52,0,0,0,69.59,72.71,8,8,0,0,1,58.41,61.27,96,96,0,0,1,192,60.7l18.36-18.36A8,8,0,0,1,224,48ZM186.41,183.29A80,80,0,0,1,75.35,184l18.31-18.31A8,8,0,0,0,88,152H40a8,8,0,0,0-8,8v48a8,8,0,0,0,13.66,5.66L64,195.3a95.42,95.42,0,0,0,66,26.76h.53a95.36,95.36,0,0,0,67.07-27.33,8,8,0,0,0-11.18-11.44Z",
        @"copy": @"M216,32H88a8,8,0,0,0-8,8V80H40a8,8,0,0,0-8,8V216a8,8,0,0,0,8,8H168a8,8,0,0,0,8-8V176h40a8,8,0,0,0,8-8V40A8,8,0,0,0,216,32Zm-8,128H176V88a8,8,0,0,0-8-8H96V48H208Z",
        @"caret-circle-down": @"M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24Zm45.66,93.66-40,40a8,8,0,0,1-11.32,0l-40-40a8,8,0,0,1,11.32-11.32L128,140.69l34.34-34.35a8,8,0,0,1,11.32,11.32Z",
        @"caret-circle-up": @"M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24Zm45.66,125.66a8,8,0,0,1-11.32,0L128,115.31,93.66,149.66a8,8,0,0,1-11.32-11.32l40-40a8,8,0,0,1,11.32,0l40,40A8,8,0,0,1,173.66,149.66Z",
        @"caret-circle-left": @"M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24Zm21.66,138.34a8,8,0,0,1-11.32,11.32l-40-40a8,8,0,0,1,0-11.32l40-40a8,8,0,0,1,11.32,11.32L115.31,128Z",
        @"caret-circle-right": @"M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24Zm29.66,109.66-40,40a8,8,0,0,1-11.32-11.32L140.69,128,106.34,93.66a8,8,0,0,1,11.32-11.32l40,40A8,8,0,0,1,157.66,133.66Z",
        @"arrow-circle-left": @"M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24Zm40,112H107.31l18.35,18.34a8,8,0,0,1-11.32,11.32l-32-32a8,8,0,0,1,0-11.32l32-32a8,8,0,0,1,11.32,11.32L107.31,120H168a8,8,0,0,1,0,16Z",
        @"arrow-circle-right": @"M128,24A104,104,0,1,0,232,128,104.11,104.11,0,0,0,128,24Zm45.66,109.66-32,32a8,8,0,0,1-11.32-11.32L148.69,136H88a8,8,0,0,1,0-16h60.69l-18.35-18.34a8,8,0,0,1,11.32-11.32l32,32A8,8,0,0,1,173.66,133.66Z",
        @"arrow-clockwise": @"M240,56v48a8,8,0,0,1-8,8H184a8,8,0,0,1-5.66-13.66l17-17-10.55-9.65-.25-.24a80,80,0,1,0-1.67,114.78,8,8,0,1,1,11,11.63A95.44,95.44,0,0,1,128,224h-1.32A96,96,0,1,1,195.75,60l10.93,10L226.34,50.3A8,8,0,0,1,240,56Z",
        @"github-logo": @"M216,104v8a56.06,56.06,0,0,1-48.44,55.47A39.8,39.8,0,0,1,176,192v40a8,8,0,0,1-8,8H104a8,8,0,0,1-8-8V216H72a40,40,0,0,1-40-40A24,24,0,0,0,8,152a8,8,0,0,1,0-16,40,40,0,0,1,40,40,24,24,0,0,0,24,24H96v-8a39.8,39.8,0,0,1,8.44-24.53A56.06,56.06,0,0,1,56,112v-8a58.14,58.14,0,0,1,7.69-28.32A59.78,59.78,0,0,1,69.07,28,8,8,0,0,1,76,24a59.75,59.75,0,0,1,48,24h24a59.75,59.75,0,0,1,48-24,8,8,0,0,1,6.93,4,59.74,59.74,0,0,1,5.37,47.68A58,58,0,0,1,216,104Z",
        @"code": @"M216,40H40A16,16,0,0,0,24,56V200a16,16,0,0,0,16,16H216a16,16,0,0,0,16-16V56A16,16,0,0,0,216,40ZM92.8,145.6a8,8,0,1,1-9.6,12.8l-32-24a8,8,0,0,1,0-12.8l32-24a8,8,0,0,1,9.6,12.8L69.33,128Zm58.89-71.4-32,112a8,8,0,1,1-15.38-4.4l32-112a8,8,0,0,1,15.38,4.4Zm53.11,60.2-32,24a8,8,0,0,1-9.6-12.8L186.67,128,163.2,110.4a8,8,0,1,1,9.6-12.8l32,24a8,8,0,0,1,0,12.8Z",
        @"heart": @"M240,102c0,70-103.79,126.66-108.21,129a8,8,0,0,1-7.58,0C119.79,228.66,16,172,16,102A62.07,62.07,0,0,1,78,40c20.65,0,38.73,8.88,50,23.89C139.27,48.88,157.35,40,178,40A62.07,62.07,0,0,1,240,102Z",
        @"text-t": @"M208,32H48A16,16,0,0,0,32,48V208a16,16,0,0,0,16,16H208a16,16,0,0,0,16-16V48A16,16,0,0,0,208,32ZM184,96a8,8,0,0,1-16,0V88H136v88h12a8,8,0,0,1,0,16H108a8,8,0,0,1,0-16h12V88H88v8a8,8,0,0,1-16,0V80a8,8,0,0,1,8-8h96a8,8,0,0,1,8,8Z",
        @"star": @"M234.29,114.85l-45,38.83L203,211.75a16.4,16.4,0,0,1-24.5,17.82L128,198.49,77.47,229.57A16.4,16.4,0,0,1,53,211.75l13.76-58.07-45-38.83A16.46,16.46,0,0,1,31.08,86l59-4.76,22.76-55.08a16.36,16.36,0,0,1,30.27,0l22.75,55.08,59,4.76a16.46,16.46,0,0,1,9.37,28.86Z",
        @"bug": @"M168,92a12,12,0,1,1-12-12A12,12,0,0,1,168,92ZM100,80a12,12,0,1,0,12,12A12,12,0,0,0,100,80Zm116,64A87.76,87.76,0,0,1,213,167l22.24,9.72A8,8,0,0,1,232,192a7.89,7.89,0,0,1-3.2-.67L207.38,182a88,88,0,0,1-158.76,0L27.2,191.33A7.89,7.89,0,0,1,24,192a8,8,0,0,1-3.2-15.33L43,167A87.76,87.76,0,0,1,40,144v-8H16a8,8,0,0,1,0-16H40v-8a87.76,87.76,0,0,1,3-23L20.8,79.33a8,8,0,1,1,6.4-14.66L48.62,74a88,88,0,0,1,158.76,0l21.42-9.36a8,8,0,0,1,6.4,14.66L213,89.05a87.76,87.76,0,0,1,3,23v8h24a8,8,0,0,1,0,16H216Zm-80,0a8,8,0,0,0-16,0v64a8,8,0,0,0,16,0Zm64-32a72,72,0,0,0-144,0v8H200Z",
    }; });
    return d;
}

// Tên SF Symbol (bỏ đuôi .fill) → tên icon Phosphor
static NSString *AACPhosphorFor(NSString *sf) {
    static NSDictionary *m;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ m = @{
        @"paintpalette": @"palette", @"drop": @"drop", @"keyboard": @"keyboard", @"bolt": @"lightning", @"textformat": @"text-aa",
        @"wand.and.stars": @"magic-wand", @"hand.tap": @"hand-tap", @"character.bubble": @"translate", @"gamecontroller": @"game-controller",
        @"globe": @"globe", @"gift": @"gift", @"ellipsis.circle": @"dots-three-circle", @"person.crop.circle": @"user-circle",
        @"person.2": @"users", @"paperplane": @"paper-plane-tilt", @"at": @"at", @"camera": @"camera", @"phone": @"phone",
        @"paintbrush": @"paint-brush", @"square.stack": @"stack", @"circle.dashed": @"circle-dashed", @"power": @"power",
        @"record.circle": @"record", @"sparkles": @"sparkle", @"photo": @"image", @"face.smiling": @"smiley",
        @"hand.point.up.left": @"hand-pointing", @"circle": @"circle", @"character.cursor.ibeam": @"cursor-text",
        @"photo.on.rectangle": @"images", @"square.grid.2x2": @"squares-four", @"trash": @"trash", @"hand.raised": @"hand-palm",
        @"iphone.radiowaves.left.and.right": @"vibrate", @"hand.wave": @"hand-waving", @"arrow.down.circle": @"arrow-circle-down",
        @"arrow.up.circle": @"arrow-circle-up", @"ladybug": @"bug", @"heart.hand": @"hand-heart",
        @"circle.hexagonpath": @"circles-three", @"scribble.variable": @"scribble-loop", @"arrow.triangle.2.circlepath": @"arrows-clockwise",
        @"doc.on.doc": @"copy", @"chevron.down.circle": @"caret-circle-down", @"chevron.up.circle": @"caret-circle-up",
        @"chevron.left.circle": @"caret-circle-left", @"chevron.right.circle": @"caret-circle-right", @"arrow.left.circle": @"arrow-circle-left",
        @"arrow.right.circle": @"arrow-circle-right", @"arrow.clockwise.circle": @"arrow-clockwise",
        @"chevron.left.forwardslash.chevron.right": @"code", @"heart": @"heart", @"star": @"star",
    }; });
    NSString *k = [sf hasSuffix:@".fill"] ? [sf substringToIndex:sf.length - 5] : sf;
    return m[k];
}

static void AACPhEmit(void *ctx, int op, const double *p) {
    CGMutablePathRef path = (CGMutablePathRef)ctx;
    if (op == 0) CGPathMoveToPoint(path, NULL, p[0], p[1]);
    else if (op == 1) CGPathAddLineToPoint(path, NULL, p[0], p[1]);
    else if (op == 2) CGPathAddCurveToPoint(path, NULL, p[0], p[1], p[2], p[3], p[4], p[5]);
    else CGPathCloseSubpath(path);
}

// Ảnh icon Phosphor tô một màu, căn giữa trong khung canvas×canvas, icon cỡ glyph điểm
static UIImage *AACPhosphorImage(NSString *name, CGFloat canvas, CGFloat glyph, UIColor *color) {
    NSString *d = AACPhosphorPaths()[name];
    if (!d.length) return nil;
    static NSCache *cache;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ cache = [NSCache new]; });
    CGFloat r = 0, g = 0, b = 0, a = 0;
    [color getRed:&r green:&g blue:&b alpha:&a];
    NSString *key = [NSString stringWithFormat:@"%@|%.1f|%.1f|%.3f%.3f%.3f%.3f", name, canvas, glyph, r, g, b, a];
    UIImage *hit = [cache objectForKey:key];
    if (hit) return hit;
    CGMutablePathRef path = CGPathCreateMutable();
    AACSvgParse(d.UTF8String, AACPhEmit, path);
    UIGraphicsImageRenderer *rr = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(canvas, canvas)];
    UIImage *img = [rr imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        CGContextRef c = ctx.CGContext;
        CGFloat k = glyph / 256.0;
        CGContextTranslateCTM(c, (canvas - glyph) / 2, (canvas - glyph) / 2);
        CGContextScaleCTM(c, k, k);
        CGContextAddPath(c, path);
        CGContextSetFillColorWithColor(c, color.CGColor);
        CGContextFillPath(c);
    }];
    CGPathRelease(path);
    img = [img imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    objc_setAssociatedObject(img, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [cache setObject:img forKey:key];
    return img;
}

// Màu ngẫu nhiên cố định theo tên icon
static UIColor *AACIconRandomColor(NSString *symbol) {
    static const uint32_t pal[14] = {0xFF5C8A, 0xFF8A3D, 0xF5B800, 0x34C759, 0x1EB8A6, 0x2F9BFF, 0x5B6CFF,
                                     0x9B5CFF, 0xD65CF0, 0xFF4F6E, 0x00B3D6, 0x7AC70C, 0xFF7A59, 0x8E7CFF};
    NSUInteger h = 5381;
    for (NSUInteger i = 0; i < symbol.length; i++) h = h * 33 + [symbol characterAtIndex:i];
    uint32_t v = pal[h % 14];
    return [UIColor colorWithRed:((v >> 16) & 255) / 255.0 green:((v >> 8) & 255) / 255.0 blue:(v & 255) / 255.0 alpha:1];
}

// Kiểu icon: 0 = icon màu không nền (mặc định, mỗi mục một màu) · 1 = icon iOS (ô vuông màu như Cài đặt)
static NSString *const kIconStyleKey = @"AccentColorAll_IconStyle";
static int gIconStyle = -1;
static BOOL AACIconStyleIOS(void) {
    if (gIconStyle < 0) gIconStyle = (int)[NSUserDefaults.standardUserDefaults integerForKey:kIconStyleKey] == 1 ? 1 : 0;
    return gIconStyle == 1;
}
static void AACSetIconStyleIOS(BOOL ios) {
    gIconStyle = ios ? 1 : 0;
    [NSUserDefaults.standardUserDefaults setInteger:gIconStyle forKey:kIconStyleKey];
}

static UIImage *AACIconSquare(NSString *symbol, UIColor *color) {
    if (!AACIconStyleIOS()) {
        // Icon màu: icon Phosphor đặc, không nền, màu ngẫu nhiên (cố định theo từng biểu tượng)
        UIColor *c = AACIconRandomColor(symbol);
        NSString *ph = AACPhosphorFor(symbol);
        UIImage *pi = ph ? AACPhosphorImage(ph, 30, 28, c) : nil;
        if (pi) return pi;
        NSString *fill = [symbol hasSuffix:@".fill"] ? symbol : [symbol stringByAppendingString:@".fill"];
        UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:21 weight:UIImageSymbolWeightSemibold];
        UIImage *g = [UIImage systemImageNamed:fill withConfiguration:cfg] ?: [UIImage systemImageNamed:symbol withConfiguration:cfg];
        UIGraphicsImageRenderer *rr = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(30, 30)];
        UIImage *img = [rr imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
            UIImage *t = [g imageWithTintColor:c renderingMode:UIImageRenderingModeAlwaysOriginal];
            CGSize gs = t.size;
            CGFloat k = MIN(1, 28 / MAX(gs.width, gs.height));
            gs = CGSizeMake(gs.width * k, gs.height * k);
            [t drawInRect:CGRectMake((30 - gs.width) / 2, (30 - gs.height) / 2, gs.width, gs.height)];
        }];
        return [img imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    }
    CGSize sz = CGSizeMake(30, 30);
    UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:sz];
    UIImage *img = [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        [color setFill];
        [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, 30, 30) cornerRadius:8] fill];
        UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:15 weight:UIImageSymbolWeightSemibold];
        UIImage *g = [[UIImage systemImageNamed:symbol withConfiguration:cfg] imageWithTintColor:UIColor.whiteColor renderingMode:UIImageRenderingModeAlwaysOriginal];
        if (g) {
            CGSize gs = g.size;
            [g drawInRect:CGRectMake((30 - gs.width) / 2, (30 - gs.height) / 2, gs.width, gs.height)];
        }
    }];
    return [img imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
}

// Biểu tượng món ăn (ảnh mẫu dạng template, tô màu theo tintColor): 0 mỳ tôm · 1 cà phê · 2 phở · 3 buffet.
static UIImage *AACFoodGlyph(NSInteger kind, CGFloat side) {
    if (kind == 1 || kind == 3) {
        UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:side * 0.78 weight:UIImageSymbolWeightSemibold];
        UIImage *i = [UIImage systemImageNamed:(kind == 1 ? @"cup.and.saucer.fill" : @"fork.knife") withConfiguration:cfg];
        if (!i && kind == 3) i = [UIImage systemImageNamed:@"fork.knife.circle.fill" withConfiguration:cfg];
        return [(i ?: [UIImage systemImageNamed:@"gift.fill" withConfiguration:cfg]) imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    }
    UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(side, side)];
    UIImage *img = [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        CGContextRef c = ctx.CGContext;
        CGFloat k = side / 24.0;
        CGContextScaleCTM(c, k, k);
        [UIColor.blackColor setFill];
        [UIColor.blackColor setStroke];
        void (^stick)(CGFloat, CGFloat, CGFloat, CGFloat) = ^(CGFloat x0, CGFloat y0, CGFloat x1, CGFloat y1) {
            UIBezierPath *p = [UIBezierPath bezierPath];
            [p moveToPoint:CGPointMake(x0, y0)];
            [p addLineToPoint:CGPointMake(x1, y1)];
            p.lineWidth = 1.5;
            p.lineCapStyle = kCGLineCapRound;
            [p stroke];
        };
        if (kind == 0) {
            // Ly mỳ tôm: thân ly, nắp, dải nhãn rỗng, đôi đũa
            stick(13, 9, 19.5, 1.5);
            stick(15.2, 9, 21.6, 2.8);
            UIBezierPath *cup = [UIBezierPath bezierPath];
            [cup moveToPoint:CGPointMake(4.5, 10)];
            [cup addLineToPoint:CGPointMake(19.5, 10)];
            [cup addLineToPoint:CGPointMake(17.6, 21.4)];
            [cup addLineToPoint:CGPointMake(6.4, 21.4)];
            [cup closePath];
            [cup fill];
            [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(3, 7.6, 18, 2.8) cornerRadius:1.2] fill];
            CGContextSetBlendMode(c, kCGBlendModeClear);
            UIBezierPath *band = [UIBezierPath bezierPath];
            [band moveToPoint:CGPointMake(5.3, 14.2)];
            [band addLineToPoint:CGPointMake(18.7, 14.2)];
            [band addLineToPoint:CGPointMake(18.4, 16.4)];
            [band addLineToPoint:CGPointMake(5.6, 16.4)];
            [band closePath];
            [band fill];
            CGContextSetBlendMode(c, kCGBlendModeNormal);
        } else {
            // Bát phở: bát, chân bát, đôi đũa, hơi nóng
            stick(8.5, 10.6, 18.8, 2.2);
            stick(10.8, 10.6, 21.4, 3.6);
            UIBezierPath *b = [UIBezierPath bezierPath];
            [b moveToPoint:CGPointMake(1.8, 11)];
            [b addLineToPoint:CGPointMake(22.2, 11)];
            [b addCurveToPoint:CGPointMake(12, 20.8) controlPoint1:CGPointMake(22.2, 17) controlPoint2:CGPointMake(17.5, 20.8)];
            [b addCurveToPoint:CGPointMake(1.8, 11) controlPoint1:CGPointMake(6.5, 20.8) controlPoint2:CGPointMake(1.8, 17)];
            [b closePath];
            [b fill];
            [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(8, 20, 8, 2.4) cornerRadius:1] fill];
            for (int i = 0; i < 2; i++) {
                CGFloat x = i ? 7.4 : 4.2;
                UIBezierPath *s = [UIBezierPath bezierPath];
                [s moveToPoint:CGPointMake(x, 9)];
                [s addCurveToPoint:CGPointMake(x, 4) controlPoint1:CGPointMake(x + 1.6, 7.6) controlPoint2:CGPointMake(x - 1.6, 5.4)];
                s.lineWidth = 1.1;
                s.lineCapStyle = kCGLineCapRound;
                [s stroke];
            }
        }
    }];
    return [img imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
}

// Biểu tượng "bàn tay nâng trái tim" (quyên tặng), màu hồng, không nền.
static UIImage *AACDonateGlyph(void) {
    UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(30, 30)];
    UIImage *img = [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        [[UIColor colorWithRed:0.94 green:0.31 blue:0.54 alpha:1] setFill];
        CGFloat cx = 18, top = 3, k = 1.0;
        UIBezierPath *h = [UIBezierPath bezierPath];
        [h moveToPoint:CGPointMake(cx, top + 10.2 * k)];
        [h addCurveToPoint:CGPointMake(cx - 6 * k, top + 3.2 * k) controlPoint1:CGPointMake(cx - 3 * k, top + 7.8 * k) controlPoint2:CGPointMake(cx - 6 * k, top + 5.6 * k)];
        [h addCurveToPoint:CGPointMake(cx - 3 * k, top) controlPoint1:CGPointMake(cx - 6 * k, top + 1.2 * k) controlPoint2:CGPointMake(cx - 4.6 * k, top)];
        [h addCurveToPoint:CGPointMake(cx, top + 1.8 * k) controlPoint1:CGPointMake(cx - 1.6 * k, top) controlPoint2:CGPointMake(cx - 0.5 * k, top + 0.8 * k)];
        [h addCurveToPoint:CGPointMake(cx + 3 * k, top) controlPoint1:CGPointMake(cx + 0.5 * k, top + 0.8 * k) controlPoint2:CGPointMake(cx + 1.6 * k, top)];
        [h addCurveToPoint:CGPointMake(cx + 6 * k, top + 3.2 * k) controlPoint1:CGPointMake(cx + 4.6 * k, top) controlPoint2:CGPointMake(cx + 6 * k, top + 1.2 * k)];
        [h addCurveToPoint:CGPointMake(cx, top + 10.2 * k) controlPoint1:CGPointMake(cx + 6 * k, top + 5.6 * k) controlPoint2:CGPointMake(cx + 3 * k, top + 7.8 * k)];
        [h closePath];
        [h fill];
        UIBezierPath *p = [UIBezierPath bezierPath];
        [p moveToPoint:CGPointMake(7, 18)];
        [p addLineToPoint:CGPointMake(12.5, 18)];
        [p addCurveToPoint:CGPointMake(15, 20.4) controlPoint1:CGPointMake(14.2, 18) controlPoint2:CGPointMake(15.2, 19.1)];
        [p addLineToPoint:CGPointMake(21.5, 18.6)];
        [p addCurveToPoint:CGPointMake(26.6, 20.3) controlPoint1:CGPointMake(23.8, 18) controlPoint2:CGPointMake(26, 18.8)];
        [p addCurveToPoint:CGPointMake(24.5, 23.6) controlPoint1:CGPointMake(27.2, 21.8) controlPoint2:CGPointMake(26, 23)];
        [p addLineToPoint:CGPointMake(16, 27.4)];
        [p addCurveToPoint:CGPointMake(13, 28) controlPoint1:CGPointMake(15, 27.8) controlPoint2:CGPointMake(14, 28)];
        [p addLineToPoint:CGPointMake(7, 28)];
        [p closePath];
        [p fill];
        [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(2, 16.5, 3.4, 12) cornerRadius:1] fill];
    }];
    return [img imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
}

static UIImage *AACBadgeImage(NSString *text) {
    UIFont *f = AACRoundedFont(12, UIFontWeightBold);
    NSDictionary *at = @{ NSFontAttributeName: f, NSForegroundColorAttributeName: UIColor.blackColor };
    CGSize ts = [text sizeWithAttributes:at];
    CGSize sz = CGSizeMake(ceil(ts.width) + 14, 20);
    UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:sz];
    return [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        [AACLavender() setFill];
        [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, sz.width, sz.height) cornerRadius:10] fill];
        [text drawInRect:CGRectMake(7, (sz.height - ts.height) / 2, ts.width + 2, ts.height) withAttributes:at];
    }];
}

static NSAttributedString *AACTitleWithBadge(NSString *title, NSString *badge, UIFont *font) {
    NSMutableAttributedString *m = [[NSMutableAttributedString alloc] initWithString:title attributes:@{ NSFontAttributeName: font }];
    if (badge.length) {
        NSTextAttachment *ta = [NSTextAttachment new];
        UIImage *bi = AACBadgeImage(badge);
        ta.image = bi;
        ta.bounds = CGRectMake(0, -4, bi.size.width, bi.size.height);
        [m appendAttributedString:[[NSAttributedString alloc] initWithString:@"  " attributes:@{ NSFontAttributeName: font }]];
        [m appendAttributedString:[NSAttributedString attributedStringWithAttachment:ta]];
    }
    return m;
}

// Mũi tên đậm ở cuối dòng, có thể kèm giá trị bên trái ("Tiếng Việt >").
static UIView *AACChevronAccessory(NSString *value) {
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:14 weight:UIImageSymbolWeightHeavy];
    UIImageView *iv = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right" withConfiguration:cfg]];
    iv.tintColor = UIColor.tertiaryLabelColor;
    iv.contentMode = UIViewContentModeCenter;
    CGFloat w = 14;
    UILabel *lb = nil;
    if (value.length) {
        lb = [UILabel new];
        lb.text = value;
        lb.font = AACRoundedFont(15, UIFontWeightSemibold);
        lb.textColor = UIColor.secondaryLabelColor;
        [lb sizeToFit];
        w += lb.bounds.size.width + 8;
    }
    UIView *box = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, 24)];
    if (lb) { lb.frame = CGRectMake(0, (24 - lb.bounds.size.height) / 2, lb.bounds.size.width, lb.bounds.size.height); [box addSubview:lb]; }
    iv.frame = CGRectMake(w - 14, 0, 14, 24);
    [box addSubview:iv];
    return box;
}

static UISwitch *AACFindSwitch(UIView *v) {
    if (!v) return nil;
    if ([v isKindOfClass:UISwitch.class]) return (UISwitch *)v;
    for (UIView *s in v.subviews) { UISwitch *r = AACFindSwitch(s); if (r) return r; }
    return nil;
}

static void AACTintSwitches(UIView *v) {
    if ([v isKindOfClass:UISwitch.class]) { ((UISwitch *)v).onTintColor = AACLavender(); return; }
    for (UIView *s in v.subviews) AACTintSwitches(s);
}

static UIView *AACCardBG(UIColor *c, BOOL top, BOOL bot) {
    UIView *v = [UIView new];
    v.backgroundColor = c;
    CACornerMask m = 0;
    if (top) m |= kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner;
    if (bot) m |= kCALayerMinXMaxYCorner | kCALayerMaxXMaxYCorner;
    v.layer.cornerRadius = m ? 22 : 0;
    v.layer.maskedCorners = m;
    return v;
}

@interface AACBaseTableVC : UITableViewController <UIGestureRecognizerDelegate, UIPopoverPresentationControllerDelegate>
- (UIView *)aacAccessoryInfo:(NSString *)info preview:(NSInteger)pv control:(UIView *)ctl;
- (void)aacShowInfo:(UIButton *)b;
@end

@implementation AACBaseTableVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = AACBgColor();
    self.tableView.backgroundColor = AACBgColor();
    self.tableView.separatorColor = AACSepColor();
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(aacPanelFontReady) name:kAACPanelFontReady object:nil];
}

// Phông Google Fonts vừa tải xong: vẽ lại trang với kiểu chữ mới
- (void)aacPanelFontReady {
    if (self.navigationController) AACStyleNavBar(self.navigationController);
    [self.tableView reloadData];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    UINavigationController *nav = self.navigationController;
    if (nav && nav.viewControllers.firstObject != self && !self.navigationItem.leftBarButtonItem) {
        self.navigationItem.hidesBackButton = YES;
        self.navigationItem.leftBarButtonItem = AACGlassItem(AACCircleButton(@"chevron.left", self, @selector(aacBack)));
    }
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    self.navigationController.interactivePopGestureRecognizer.delegate = self;
}

- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)g {
    return self.navigationController.viewControllers.count > 1;
}

- (void)aacBack { [self.navigationController popViewControllerAnimated:YES]; }

- (void)tableView:(UITableView *)tv willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)ip {
    NSInteger n = [self tableView:tv numberOfRowsInSection:ip.section];
    BOOL top = ip.row == 0, bot = ip.row == n - 1;
    cell.backgroundColor = UIColor.clearColor;
    cell.backgroundView = AACCardBG(AACCardColor(), top, bot);
    cell.selectedBackgroundView = AACCardBG(AACChipColor(), top, bot);
    if (cell.tag == 9002) {
        cell.textLabel.font = AACRoundedFont(17, UIFontWeightBold);
        cell.detailTextLabel.font = AACRoundedFont(12.5, UIFontWeightMedium);
        cell.detailTextLabel.textColor = UIColor.secondaryLabelColor;
        cell.detailTextLabel.numberOfLines = 0;
    } else if (cell.tag != 9001) {
        cell.textLabel.font = AACRoundedFont(17, UIFontWeightBold);
        cell.detailTextLabel.font = AACRoundedFont(15, UIFontWeightSemibold);
    }
    AACTintSwitches(cell.contentView);
    if (cell.accessoryView) AACTintSwitches(cell.accessoryView);
}

- (void)tableView:(UITableView *)tv willDisplayHeaderView:(UIView *)v forSection:(NSInteger)s {
    if (![v isKindOfClass:UITableViewHeaderFooterView.class]) return;
    UITableViewHeaderFooterView *h = (UITableViewHeaderFooterView *)v;
    h.textLabel.font = AACRoundedFont(13, UIFontWeightBold);
    h.textLabel.textColor = UIColor.secondaryLabelColor;
}

- (void)tableView:(UITableView *)tv willDisplayFooterView:(UIView *)v forSection:(NSInteger)s {
    if (![v isKindOfClass:UITableViewHeaderFooterView.class]) return;
    UITableViewHeaderFooterView *h = (UITableViewHeaderFooterView *)v;
    h.textLabel.font = AACDescFont(12.5);
    h.textLabel.textColor = UIColor.secondaryLabelColor;
}

// Gắn nút (i) vào bên trái điều khiển (công tắc, mũi tên…) ở cuối dòng.
- (UIView *)aacAccessoryInfo:(NSString *)info preview:(NSInteger)pv control:(UIView *)ctl {
    if (!info.length) return ctl;
    UIButton *b = AACInfoButton(info, pv, self);
    if ([ctl isKindOfClass:UIControl.class]) objc_setAssociatedObject(b, kAACInfoCtl, ctl, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    CGSize cs = ctl ? ctl.bounds.size : CGSizeZero;
    CGFloat h = MAX(30, cs.height);
    CGFloat w = 30 + (ctl ? 8 + cs.width : 0);
    UIView *box = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, h)];
    b.frame = CGRectMake(0, (h - 30) / 2, 30, 30);
    [box addSubview:b];
    if (ctl) {
        ctl.frame = CGRectMake(38, (h - cs.height) / 2, cs.width, cs.height);
        [box addSubview:ctl];
    }
    return box;
}

- (void)aacShowInfo:(UIButton *)b {
    AACInfoVC *vc = [AACInfoVC new];
    vc.text = objc_getAssociatedObject(b, kAACInfoText);
    vc.preview = [objc_getAssociatedObject(b, kAACInfoPrev) integerValue];
    vc.control = objc_getAssociatedObject(b, kAACInfoCtl);
    vc.aacDark = self.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark;
    if (vc.preview == 3) {
        __weak AACBaseTableVC *ws = self;
        vc.current = ^NSInteger {
            float v = [NSUserDefaults.standardUserDefaults floatForKey:kFontScaleKey];
            return v > 1.02f ? 1 : 0;
        };
        vc.onPick = ^(NSInteger k) {
            [NSUserDefaults.standardUserDefaults setFloat:(k ? 1.2f : 1.0f) forKey:kFontScaleKey];
            [ws.tableView reloadData];
        };
    }
    vc.modalPresentationStyle = UIModalPresentationPopover;
    UIPopoverPresentationController *pp = vc.popoverPresentationController;
    pp.sourceView = b;
    pp.sourceRect = b.bounds;
    pp.permittedArrowDirections = UIPopoverArrowDirectionAny;
    pp.delegate = self;
    if (vc.control) pp.passthroughViews = @[vc.control];
    vc.overrideUserInterfaceStyle = AACThemeStyle();
    [self presentViewController:vc animated:YES completion:nil];
}

- (UIModalPresentationStyle)adaptivePresentationStyleForPresentationController:(UIPresentationController *)c traitCollection:(UITraitCollection *)tc {
    return UIModalPresentationNone;
}

@end

@interface AACLangPickerVC : AACBaseTableVC
@property (nonatomic, copy) NSArray<NSString *> *codes;
@end

@implementation AACLangPickerVC

- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = AACL(@"Thêm bản dịch");
    self.codes = AACLangCodes();
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 1; }

- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return 1 + (NSInteger)self.codes.count; }

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
    if (ip.row == 0) {
        c.textLabel.text = AACL(@"Nhập mã ngôn ngữ…");
        c.textLabel.textColor = self.view.tintColor;
        return c;
    }
    NSString *code = self.codes[(NSUInteger)ip.row - 1];
    c.textLabel.text = AACLangNativeName(code);
    c.detailTextLabel.text = code;
    c.detailTextLabel.textColor = UIColor.secondaryLabelColor;
    return c;
}

- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    if (ip.row == 0) { [self askCode]; return; }
    NSString *code = self.codes[(NSUInteger)ip.row - 1];
    [self translateCode:code name:AACLangNativeName(code)];
}

- (void)notice:(NSString *)title message:(NSString *)msg then:(void (^)(void))then {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:title message:msg preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Đóng") style:UIAlertActionStyleCancel handler:^(UIAlertAction *a) { if (then) then(); }]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)askCode {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Mã ngôn ngữ") message:AACL(@"Ví dụ: ja, de, pt-BR")
                                                         preferredStyle:UIAlertControllerStyleAlert];
    [ac addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.autocapitalizationType = UITextAutocapitalizationTypeNone;
        tf.autocorrectionType = UITextAutocorrectionTypeNo;
    }];
    __weak UIAlertController *wac = ac;
    __weak typeof(self) ws = self;
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Dịch") style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        [ws handleCode:wac.textFields.firstObject.text];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Huỷ") style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)handleCode:(NSString *)raw {
    NSString *t = [[raw stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet]
                   stringByReplacingOccurrencesOfString:@"_" withString:@"-"];
    NSRegularExpression *re = [NSRegularExpression regularExpressionWithPattern:@"^[A-Za-z]{2,3}(-[A-Za-z0-9]{2,8})?$" options:0 error:nil];
    if (!t.length || [re numberOfMatchesInString:t options:0 range:NSMakeRange(0, t.length)] == 0) {
        [self notice:AACL(@"Mã ngôn ngữ") message:AACL(@"Mã ngôn ngữ không hợp lệ.") then:nil];
        return;
    }
    NSArray<NSString *> *parts = [t componentsSeparatedByString:@"-"];
    NSString *code = parts[0].lowercaseString;
    if (parts.count > 1) {
        NSString *r = parts[1];
        code = [code stringByAppendingFormat:@"-%@", r.length == 2 ? r.uppercaseString : r];
    }
    if ([code isEqualToString:@"vi"] || [code isEqualToString:@"en"]) {
        AACLangSelect(code);
        [self.navigationController popViewControllerAnimated:YES];
        return;
    }
    [self translateCode:code name:AACLangNativeName(code)];
}

- (void)translateCode:(NSString *)code name:(NSString *)name {
    UIAlertController *wait = [UIAlertController alertControllerWithTitle:AACL(@"Đang dịch…") message:name preferredStyle:UIAlertControllerStyleAlert];
    [self presentViewController:wait animated:YES completion:nil];
    __weak typeof(self) ws = self;
    AACLangTranslate(code, ^(NSDictionary *table, NSString *err) {
        [wait dismissViewControllerAnimated:YES completion:^{
            AACLangPickerVC *s = ws;
            if (!s) return;
            if (table) {
                AACLangAddCustom(code, name, table);
                AACLangSelect(code);
                [s notice:AACL(@"Đã thêm bản dịch") message:name then:^{ [s.navigationController popViewControllerAnimated:YES]; }];
            } else {
                [s notice:[NSString stringWithFormat:AACL(@"Dịch thất bại: %@"), err ?: @""] message:nil then:nil];
            }
        }];
    });
}

@end

@interface AACLanguageVC : AACBaseTableVC
@property (nonatomic, copy) NSArray<NSDictionary *> *langs;
@end

@implementation AACLanguageVC

- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }

- (void)reloadLangs {
    NSMutableArray<NSDictionary *> *a = [NSMutableArray arrayWithObjects:@{ @"code": @"vi", @"name": @"Tiếng Việt" },
                                                                           @{ @"code": @"en", @"name": @"English" }, nil];
    for (NSDictionary *e in AACLangCustom()) {
        if ([e[@"code"] isKindOfClass:NSString.class] && [e[@"name"] isKindOfClass:NSString.class]) [a addObject:e];
    }
    self.langs = a;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.title = AACL(@"Ngôn ngữ");
    [self reloadLangs];
    [self.tableView reloadData];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 2; }

- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s {
    return s == 0 ? (NSInteger)self.langs.count : 1;
}

- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s {
    return s == 1 ? AACL(@"Bản dịch được tạo tự động bằng Google Translate và lưu trên thiết bị. Một số mục cần mở lại ứng dụng.") : nil;
}

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    if (ip.section == 1) {
        c.textLabel.text = AACL(@"Thêm bản dịch");
        c.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        return c;
    }
    if ((NSUInteger)ip.row < self.langs.count) {
        NSDictionary *l = self.langs[(NSUInteger)ip.row];
        c.textLabel.text = l[@"name"];
        c.accessoryType = [l[@"code"] isEqual:gLangCode] ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    }
    return c;
}

- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    if (ip.section == 1) {
        [self.navigationController pushViewController:[AACLangPickerVC new] animated:YES];
        return;
    }
    if ((NSUInteger)ip.row >= self.langs.count) return;
    AACLangSelect(self.langs[(NSUInteger)ip.row][@"code"]);
    self.title = AACL(@"Ngôn ngữ");
    [tv reloadData];
}

- (BOOL)tableView:(UITableView *)tv canEditRowAtIndexPath:(NSIndexPath *)ip {
    return ip.section == 0 && ip.row >= 2;
}

- (void)tableView:(UITableView *)tv commitEditingStyle:(UITableViewCellEditingStyle)style forRowAtIndexPath:(NSIndexPath *)ip {
    if (style != UITableViewCellEditingStyleDelete || ip.section != 0 || ip.row < 2 || (NSUInteger)ip.row >= self.langs.count) return;
    AACLangRemove(self.langs[(NSUInteger)ip.row][@"code"]);
    [self reloadLangs];
    self.title = AACL(@"Ngôn ngữ");
    [tv reloadData];
}

@end

@interface AACExtPickVC : AACBaseTableVC
@property (nonatomic, copy) NSArray<NSDictionary *> *imgs;
@end

@implementation AACExtPickVC

- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.title = AACL(@"Dylib cần dịch");
    NSMutableArray<NSDictionary *> *a = [AACExtImages() mutableCopy];
    NSArray<NSString *> *sel = gExtDylibs;
    NSUInteger ins = 0;
    for (NSString *n in sel) {
        BOOL has = NO;
        for (NSDictionary *e in a) {
            if ([e[@"name"] caseInsensitiveCompare:n] == NSOrderedSame) { has = YES; break; }
        }
        if (!has) { [a insertObject:@{ @"name": n, @"path": @"" } atIndex:ins]; ins++; }
    }
    self.imgs = a;
    [self.tableView reloadData];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 1; }

- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return 1 + (NSInteger)self.imgs.count; }

- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s {
    return AACL(@"Có thể chọn nhiều dylib. Chỉ chữ của dylib đã chọn được dịch; bài viết và tin nhắn giữ nguyên. Không tìm thấy chữ của dylib thì chọn “Tất cả chữ ngoại ngữ”.");
}

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    c.detailTextLabel.textColor = UIColor.secondaryLabelColor;
    if (ip.row == 0) {
        c.textLabel.text = AACL(@"Tất cả chữ ngoại ngữ");
        c.detailTextLabel.text = AACL(@"Dịch mọi chữ không phải Latin (Trung, Nhật, Hàn, Nga, Thái…)");
        c.accessoryType = gExtDylibs.count ? UITableViewCellAccessoryNone : UITableViewCellAccessoryCheckmark;
        return c;
    }
    NSUInteger idx = (NSUInteger)(ip.row - 1);
    if (idx < self.imgs.count) {
        NSDictionary *e = self.imgs[idx];
        NSString *path = e[@"path"];
        c.textLabel.text = e[@"name"];
        c.detailTextLabel.text = path.length ? path.stringByDeletingLastPathComponent.lastPathComponent : AACL(@"Chưa được nạp");
        c.accessoryType = AACExtIsSelected(e[@"name"]) ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    }
    return c;
}

- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    if (ip.row == 0) {
        AACExtSetDylibs(nil);
    } else {
        NSUInteger idx = (NSUInteger)(ip.row - 1);
        if (idx >= self.imgs.count) return;
        NSString *name = self.imgs[idx][@"name"];
        NSMutableArray<NSString *> *cur = [NSMutableArray array];
        NSString *hit = nil;
        for (NSString *n in gExtDylibs) {
            [cur addObject:n];
            if ([n caseInsensitiveCompare:name] == NSOrderedSame) hit = n;
        }
        if (hit) [cur removeObject:hit];
        else [cur addObject:name];
        AACExtSetDylibs(cur);
    }
    [tv reloadData];
}

@end

// ======================= Giao diện quản lý phông chữ =======================
static void AACFontDeleteFamily(AACFontFamily *fam) {
    if (!fam) return;
    NSString *dir = AACFontsDir();
    NSFileManager *fm = NSFileManager.defaultManager;
    NSString *cur = AACFontSelectedPS();
    NSMutableSet<NSString *> *mine = [NSMutableSet set];
    for (AACFontFace *f in fam.faces) [mine addObject:f.file];
    BOOL usedCur = NO;
    for (NSString *file in mine) {
        NSString *path = [dir stringByAppendingPathComponent:file];
        BOOL only = YES; // tệp TTC chứa nhiều họ phông khác thì giữ lại
        for (AACFontFace *f in AACFacesForPath(path)) {
            if (![f.family.lowercaseString isEqualToString:fam.name.lowercaseString]) only = NO;
            if (cur.length && [f.ps isEqualToString:cur]) usedCur = YES;
        }
        if (!only) continue;
        [fm removeItemAtPath:path error:nil];
        AACFacesInvalidate(path);
    }
    if (usedCur) {
        NSUserDefaults *ud = NSUserDefaults.standardUserDefaults;
        [ud removeObjectForKey:kFontFileKey];
        [ud removeObjectForKey:kFontPSKey];
        [ud setBool:NO forKey:kFontOnKey];
    }
}

@interface AACFontFamilyVC : AACBaseTableVC
@property (nonatomic, strong) AACFontFamily *family;
@end

@implementation AACFontFamilyVC

- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.family.name;
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 60;
    AACFontRegisterAll();
    // Chạm vào vùng đen (ngoài danh sách kiểu) = đặt lại: bỏ kiểu đang chọn, về phông gốc của Apple.
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(aacTapOutside:)];
    tap.cancelsTouchesInView = NO;
    [self.tableView addGestureRecognizer:tap];
}

- (void)aacTapOutside:(UITapGestureRecognizer *)g {
    if (g.state != UIGestureRecognizerStateEnded) return;
    UITableView *tv = self.tableView;
    CGPoint p = [g locationInView:tv];
    if ([tv indexPathForRowAtPoint:p]) return;
    if (AACFontFamilyActive(self.family.name)) return;
    // Chạm vùng trống = dùng tất cả kiểu của họ này (đậm, nhạt, nghiêng… tự khớp theo chữ gốc).
    AACFontSelectFamily(self.family);
    [tv reloadData];
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Đã chọn tất cả kiểu")
        message:AACL(@"Mỗi kiểu chữ sẽ dùng kiểu tương ứng trong họ này. Đóng hẳn và mở lại ứng dụng để áp dụng.") preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Đã hiểu") style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 2; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return s == 0 ? (NSInteger)self.family.faces.count : 1; }
- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s {
    if (s == 1) return nil;
    return AACL(@"Chạm một kiểu để dùng riêng kiểu đó. Chạm vùng trống để dùng tất cả kiểu. Áp dụng sau khi đóng hẳn và mở lại ứng dụng.");
}

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    if (ip.section == 1) {
        UITableViewCell *d = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
        d.textLabel.text = AACL(@"Xoá phông chữ");
        d.textLabel.textColor = UIColor.systemRedColor;
        return d;
    }
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    c.tag = 9001;
    AACFontFace *f = self.family.faces[(NSUInteger)ip.row];
    c.textLabel.text = f.style;
    UIFont *pf = AACPreviewFont(f.ps, 19);
    if (pf) c.textLabel.font = pf;
    c.detailTextLabel.text = f.ps;
    c.detailTextLabel.textColor = UIColor.secondaryLabelColor;
    BOOL on = [NSUserDefaults.standardUserDefaults boolForKey:kFontOnKey];
    BOOL all = AACFontFamilyActive(self.family.name);
    BOOL single = on && !AACFontFamilyActive(nil) && [AACFontSelectedPS() isEqualToString:f.ps];
    c.accessoryType = (all || single) ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    return c;
}

- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    if (ip.section == 1) {
        UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Xoá phông chữ")
            message:[NSString stringWithFormat:AACL(@"Xoá “%@” cùng mọi kiểu của nó?"), self.family.name] preferredStyle:UIAlertControllerStyleAlert];
        __weak typeof(self) ws = self;
        [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Huỷ") style:UIAlertActionStyleCancel handler:nil]];
        [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Xoá") style:UIAlertActionStyleDestructive handler:^(UIAlertAction *a) {
            AACFontDeleteFamily(ws.family);
            [ws.navigationController popViewControllerAnimated:YES];
        }]];
        [self presentViewController:ac animated:YES completion:nil];
        return;
    }
    if ((NSUInteger)ip.row >= self.family.faces.count) return;
    AACFontFace *f = self.family.faces[(NSUInteger)ip.row];
    AACFontSelect(f.file, f.ps);
    [tv reloadData];
    AACFontNotice(self);
}

@end

@interface AACFontManagerVC : AACBaseTableVC <UIDocumentPickerDelegate, UIFontPickerViewControllerDelegate>
@property (nonatomic, copy) NSArray<AACFontFamily *> *families;
@property (nonatomic, copy) NSArray<NSNumber *> *kinds; // 0 = đang dùng, 1 = từ tệp, 2 = thêm
@property (nonatomic) NSInteger pickMode;               // 0 = tệp, 1 = thư mục
@end

@implementation AACFontManagerVC

- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = AACL(@"Quản lý phông chữ");
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 64;
    AACFontRegisterAll();
    [self aacRebuild];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self aacRebuild];
    [self.tableView reloadData];
}

- (void)aacRebuild {
    self.families = AACFontFamilies();
    NSMutableArray<NSNumber *> *k = [NSMutableArray array];
    if (AACFontCurrentTitle().length) [k addObject:@0];
    if (self.families.count) [k addObject:@1];
    [k addObject:@2];
    self.kinds = k;
}

- (NSInteger)aacKind:(NSInteger)section {
    return (section >= 0 && (NSUInteger)section < self.kinds.count) ? self.kinds[(NSUInteger)section].integerValue : -1;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return (NSInteger)self.kinds.count; }

- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s {
    NSInteger k = [self aacKind:s];
    if (k == 1) return (NSInteger)self.families.count;
    if (k == 2) return 3;
    return 1;
}

- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s {
    NSInteger k = [self aacKind:s];
    if (k == 0) return AACL(@"Đang dùng").localizedUppercaseString;
    if (k == 1) return AACL(@"Từ tệp").localizedUppercaseString;
    return AACL(@"Thêm").localizedUppercaseString;
}

- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s {
    if ([self aacKind:s] != 2) return nil;
    return AACL(@"Thư mục: vào thư mục chứa font rồi bấm Mở. Hoặc dùng Thêm từ Tệp… → Chọn → Chọn tất cả → Mở.\nVuốt trái để xoá phông chữ đã thêm. Áp dụng sau khi mở lại ứng dụng.");
}

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    NSInteger k = [self aacKind:ip.section];
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    c.detailTextLabel.textColor = UIColor.secondaryLabelColor;
    if (k == 1) c.tag = 9001;
    if (k == 0) {
        c.textLabel.text = AACFontCurrentTitle();
        c.detailTextLabel.text = AACL(@"Chạm để dùng phông mặc định");
        c.accessoryType = UITableViewCellAccessoryCheckmark;
        return c;
    }
    if (k == 1) {
        AACFontFamily *fam = ((NSUInteger)ip.row < self.families.count) ? self.families[(NSUInteger)ip.row] : nil;
        if (!fam) return c;
        c.textLabel.text = fam.name;
        UIFont *pf = AACPreviewFont(AACFamilyRepFace(fam).ps, 20);
        if (pf) c.textLabel.font = pf;
        NSString *cur = [NSUserDefaults.standardUserDefaults boolForKey:kFontOnKey] ? AACFontSelectedPS() : nil;
        BOOL active = NO;
        for (AACFontFace *f in fam.faces) if (cur.length && [f.ps isEqualToString:cur]) { active = YES; break; }
        NSString *fmt = active ? AACL(@"Đang dùng · %lu kiểu") : AACL(@"Đã thêm từ Tệp · %lu kiểu");
        c.detailTextLabel.text = [NSString stringWithFormat:fmt, (unsigned long)fam.faces.count];
        c.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        return c;
    }
    UITableViewCell *a = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    NSArray *t = @[AACL(@"Chọn từ phông chữ đã cài…"), AACL(@"Thêm từ Tệp…"), AACL(@"Thêm từ Thư mục…")];
    a.textLabel.text = (NSUInteger)ip.row < t.count ? t[(NSUInteger)ip.row] : nil;
    return a;
}

- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    NSInteger k = [self aacKind:ip.section];
    if (k == 0) {
        [NSUserDefaults.standardUserDefaults setBool:NO forKey:kFontOnKey];
        [self aacRebuild];
        [tv reloadData];
        AACFontNotice(self);
    } else if (k == 1) {
        if ((NSUInteger)ip.row >= self.families.count) return;
        AACFontFamilyVC *vc = [AACFontFamilyVC new];
        vc.family = self.families[(NSUInteger)ip.row];
        [self.navigationController pushViewController:vc animated:YES];
    } else if (k == 2) {
        if (ip.row == 0) [self aacPickInstalled];
        else [self aacPickFiles:(ip.row == 2)];
    }
}

// ---- Chọn từ phông chữ đã cài
- (void)aacPickInstalled {
    UIFontPickerViewControllerConfiguration *cfg = [UIFontPickerViewControllerConfiguration new];
    cfg.includeFaces = YES;
    UIFontPickerViewController *p = [[UIFontPickerViewController alloc] initWithConfiguration:cfg];
    p.delegate = self;
    [self presentViewController:p animated:YES completion:nil];
}

- (void)fontPickerViewControllerDidPickFont:(UIFontPickerViewController *)vc {
    UIFontDescriptor *fd = vc.selectedFontDescriptor;
    [vc dismissViewControllerAnimated:YES completion:^{ [self aacApplyInstalled:fd]; }];
}

- (void)fontPickerViewControllerDidCancel:(UIFontPickerViewController *)vc {
    [vc dismissViewControllerAnimated:YES completion:nil];
}

- (void)aacApplyInstalled:(UIFontDescriptor *)fd {
    NSString *ps = fd.postscriptName;
    if (!ps.length) {
        id v = [fd objectForKey:UIFontDescriptorNameAttribute];
        if ([v isKindOfClass:NSString.class]) ps = v;
    }
    BOOL ok = ps.length && AACPreviewFont(ps, 12) != nil;
    if (!ok) {
        UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Không dùng được phông này")
            message:AACL(@"Phông chữ này chưa sẵn sàng trên thiết bị.") preferredStyle:UIAlertControllerStyleAlert];
        [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Đóng") style:UIAlertActionStyleCancel handler:nil]];
        [self presentViewController:ac animated:YES completion:nil];
        return;
    }
    AACFontSelect(nil, ps);
    [self aacRebuild];
    [self.tableView reloadData];
    AACFontNotice(self);
}

// ---- Thêm từ Tệp / Thư mục
- (void)aacPickFiles:(BOOL)folder {
    self.pickMode = folder ? 1 : 0;
    UIDocumentPickerViewController *p = nil;
    @try {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
        if (folder) {
            // Thư mục: bộ chọn "mở tại chỗ" kiểu mới với UTTypeFolder (cách Chroma dùng). Không dùng chế độ Nhập (iOS không sao chép được thư mục → crash).
            // Đi vào thư mục chứa font rồi bấm "Mở" (tệp bên trong hiện mờ là đúng).
            AACFixDocHostIdentity();
            Class utc = NSClassFromString(@"UTType");
            SEL tsel = NSSelectorFromString(@"typeWithIdentifier:");
            SEL isel = NSSelectorFromString(@"initForOpeningContentTypes:asCopy:");
            id ft = (utc && [utc respondsToSelector:tsel]) ? ((id (*)(Class, SEL, NSString *))objc_msgSend)(utc, tsel, @"public.folder") : nil;
            UIDocumentPickerViewController *raw = [UIDocumentPickerViewController alloc];
            if (ft && [raw respondsToSelector:isel]) p = ((id (*)(id, SEL, NSArray *, BOOL))objc_msgSend)(raw, isel, @[ft], NO);
            if (!p) p = [[UIDocumentPickerViewController alloc] initWithDocumentTypes:@[@"public.folder"] inMode:UIDocumentPickerModeOpen];
            p.allowsMultipleSelection = NO;
        } else {
            // Tệp lẻ: nhập nhiều tệp một lần (mọi định dạng phông chữ và ZIP).
            p = [[UIDocumentPickerViewController alloc] initWithDocumentTypes:@[@"public.font", @"public.data"] inMode:UIDocumentPickerModeImport];
            p.allowsMultipleSelection = YES;
        }
#pragma clang diagnostic pop
        p.delegate = self;
        [self presentViewController:p animated:YES completion:nil];
    } @catch (NSException *e) {
        UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Không mở được bộ chọn")
            message:e.reason ?: @"" preferredStyle:UIAlertControllerStyleAlert];
        [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Đóng") style:UIAlertActionStyleCancel handler:nil]];
        [self presentViewController:ac animated:YES completion:nil];
    }
}

- (void)aacBusy:(BOOL)on {
    UIView *host = self.navigationController.view ?: self.view;
    [[host viewWithTag:7390] removeFromSuperview];
    if (!on) return;
    UIView *ov = [[UIView alloc] initWithFrame:host.bounds];
    ov.tag = 7390;
    ov.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    ov.backgroundColor = [UIColor colorWithWhite:0 alpha:0.25];
    UIActivityIndicatorView *sp = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleLarge];
    sp.translatesAutoresizingMaskIntoConstraints = NO;
    [sp startAnimating];
    UILabel *lb = [UILabel new];
    lb.translatesAutoresizingMaskIntoConstraints = NO;
    lb.text = AACL(@"Đang nhập phông chữ…");
    lb.textColor = UIColor.labelColor;
    lb.font = AACRoundedFont(15, UIFontWeightBold);
    UIView *box = [UIView new];
    box.translatesAutoresizingMaskIntoConstraints = NO;
    box.backgroundColor = UIColor.secondarySystemGroupedBackgroundColor;
    box.layer.cornerRadius = 14;
    [box addSubview:sp];
    [box addSubview:lb];
    [ov addSubview:box];
    [NSLayoutConstraint activateConstraints:@[
        [box.centerXAnchor constraintEqualToAnchor:ov.centerXAnchor],
        [box.centerYAnchor constraintEqualToAnchor:ov.centerYAnchor],
        [sp.topAnchor constraintEqualToAnchor:box.topAnchor constant:20],
        [sp.centerXAnchor constraintEqualToAnchor:box.centerXAnchor],
        [lb.topAnchor constraintEqualToAnchor:sp.bottomAnchor constant:12],
        [lb.leadingAnchor constraintEqualToAnchor:box.leadingAnchor constant:24],
        [lb.trailingAnchor constraintEqualToAnchor:box.trailingAnchor constant:-24],
        [lb.bottomAnchor constraintEqualToAnchor:box.bottomAnchor constant:-18],
    ]];
    [host addSubview:ov];
}

- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls {
    if (!urls.count) return;
    // Mở quyền truy cập ngay trong lúc bộ chọn trả kết quả (trên luồng chính), giữ đến khi nhập xong.
    NSMutableArray<NSURL *> *scoped = [NSMutableArray array];
    for (NSURL *u in urls) if ([u startAccessingSecurityScopedResource]) [scoped addObject:u];
    NSString *folderName = urls.firstObject.lastPathComponent ?: @"";
    [self aacBusy:YES];
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        __block AACImpStat st = {0, 0, 0, 0};
        NSMutableSet *used = [NSMutableSet set];
        for (NSURL *u in urls) {
            @autoreleasepool {
                @try {
                    NSNumber *isDir = nil;
                    [u getResourceValue:&isDir forKey:NSURLIsDirectoryKey error:nil];
                    if (isDir.boolValue) {
                        AACImportFolder(u, used, &st, YES);
                        if (!st.seen) {
                            // Không liệt kê được: thử lại trong một lần điều phối đọc cả thư mục (không điều phối lồng bên trong).
                            NSFileCoordinator *co = [[NSFileCoordinator alloc] initWithFilePresenter:nil];
                            [co coordinateReadingItemAtURL:u options:NSFileCoordinatorReadingWithoutChanges error:nil byAccessor:^(NSURL *nu) {
                                AACImportFolder(nu, used, &st, NO);
                            }];
                        }
                    } else {
                        st.seen++;
                        __block NSData *d = [NSData dataWithContentsOfURL:u options:0 error:nil];
                        if (!d) {
                            NSFileCoordinator *co = [[NSFileCoordinator alloc] initWithFilePresenter:nil];
                            [co coordinateReadingItemAtURL:u options:0 error:nil byAccessor:^(NSURL *nu) {
                                d = [NSData dataWithContentsOfURL:nu options:0 error:nil];
                            }];
                        }
                        if (d) AACImportBytes(d, u.lastPathComponent, used, &st, 0); else st.bad++;
                        // Bản sao nhập vào thư mục tạm: xoá sau khi đã chép vào kho phông chữ.
                        if ([u.path hasPrefix:NSTemporaryDirectory()] || [u.path containsString:@"-Inbox"]) [NSFileManager.defaultManager removeItemAtURL:u error:nil];
                    }
                } @catch (__unused NSException *e) {
                    st.bad++;
                }
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            for (NSURL *u in scoped) [u stopAccessingSecurityScopedResource];
            [self aacBusy:NO];
            [self aacRebuild];
            [self.tableView reloadData];
            if (self.pickMode == 1 && !st.saved) {
                UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Không nhập được")
                    message:[NSString stringWithFormat:AACL(@"Thư mục “%@”: tìm thấy %lu tệp phông chữ, đọc được 0. Hãy dùng Thêm từ Tệp… → Chọn → Chọn tất cả → Mở."), folderName, (unsigned long)st.seen]
                    preferredStyle:UIAlertControllerStyleAlert];
                [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Đóng") style:UIAlertActionStyleCancel handler:nil]];
                [self presentViewController:ac animated:YES completion:nil];
                return;
            }
            [self aacShowResult:st];
        });
    });
}

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentAtURL:(NSURL *)url {
    if (url) [self documentPicker:controller didPickDocumentsAtURLs:@[url]];
}
#pragma clang diagnostic pop

- (void)documentPickerWasCancelled:(UIDocumentPickerViewController *)controller {}

- (void)aacShowResult:(AACImpStat)st {
    NSMutableArray<NSString *> *lines = [NSMutableArray array];
    if (st.saved) [lines addObject:[NSString stringWithFormat:AACL(@"Đã thêm %lu tệp phông chữ."), (unsigned long)st.saved]];
    else [lines addObject:AACL(@"Không tìm thấy phông chữ hợp lệ (TTF, OTF, TTC, OTC, WOFF, DFONT hoặc ZIP).")];
    if (!st.saved && self.pickMode == 1) [lines addObject:AACL(@"Không đọc được thư mục? Hãy dùng Thêm từ Tệp… để chọn nhiều tệp hoặc nén thành ZIP.")];
    if (st.bad) [lines addObject:[NSString stringWithFormat:AACL(@"%lu tệp không hợp lệ hoặc bị lỗi."), (unsigned long)st.bad]];
    if (st.woff2) [lines addObject:[NSString stringWithFormat:AACL(@"%lu tệp WOFF2 chưa được hỗ trợ — hãy đổi sang TTF, OTF hoặc WOFF."), (unsigned long)st.woff2]];
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:st.saved ? AACL(@"Đã nhập") : AACL(@"Không nhập được")
        message:[lines componentsJoinedByString:@"\n"] preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Đóng") style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

@end

// ==== Thước chỉnh dùng chung (kiểu thước chỉnh ảnh của iOS): vạch mảnh, vạch lớn mỗi 5 nấc, kim ở giữa.
// Dấu chấm "." đánh dấu giá trị mặc định: kéo qua sẽ rung, đến gần sẽ hút vào; chạm hai lần để về mặc định.
@interface AACRulerSlider : UIControl
@property (nonatomic, assign) CGFloat minValue, maxValue, step, value;
@property (nonatomic, assign) CGFloat defaultValue;                 // NAN = không có mốc
@property (nonatomic, copy) NSString *(^format)(CGFloat v);         // chữ hiển thị giá trị
@property (nonatomic, weak) UILabel *valueLabel;                    // nhãn số đi kèm (nếu có)
@end
@implementation AACRulerSlider {
    CGFloat _startX, _startV;
    NSInteger _lastTick;
    BOOL _atDef;
    UIImpactFeedbackGenerator *_snap;
    UISelectionFeedbackGenerator *_tick;
}
- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        self.backgroundColor = UIColor.clearColor;
        self.opaque = NO;
        self.contentMode = UIViewContentModeRedraw;
        _defaultValue = NAN;
        _step = 1;
        [self addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(aacPan:)]];
        UITapGestureRecognizer *dt = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(aacDouble:)];
        dt.numberOfTapsRequired = 2;
        [self addGestureRecognizer:dt];
    }
    return self;
}
- (CGSize)intrinsicContentSize { return CGSizeMake(UIViewNoIntrinsicMetric, 34); }
// Chỉ bắt kéo ngang; kéo dọc vẫn cuộn trang
- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)g {
    if (![g isKindOfClass:UIPanGestureRecognizer.class]) return [super gestureRecognizerShouldBegin:g];
    if (!self.enabled) return NO;
    CGPoint v = [(UIPanGestureRecognizer *)g velocityInView:self];
    return fabs(v.x) > fabs(v.y);
}
- (CGFloat)aacClamp:(CGFloat)v {
    CGFloat st = self.step > 0 ? self.step : 1;
    v = self.minValue + round((v - self.minValue) / st) * st;
    return MAX(self.minValue, MIN(self.maxValue, v));
}
- (BOOL)aacHasDef { return !isnan(self.defaultValue) && self.defaultValue >= self.minValue - 1e-9 && self.defaultValue <= self.maxValue + 1e-9; }
- (void)aacRefreshLabel {
    if (self.valueLabel) self.valueLabel.text = self.format ? self.format(_value) : [NSString stringWithFormat:@"%.1f", _value];
}
- (void)setValue:(CGFloat)v {
    _value = [self aacClamp:v];
    if ([self aacHasDef] && fabs(_value - self.defaultValue) < MAX(1e-6, self.step * 0.01)) _value = self.defaultValue;
    _atDef = [self aacHasDef] && _value == self.defaultValue;
    [self aacRefreshLabel];
    [self setNeedsDisplay];
}
- (void)setValueLabel:(UILabel *)l { _valueLabel = l; [self aacRefreshLabel]; }
- (void)setFormat:(NSString *(^)(CGFloat))f { _format = [f copy]; [self aacRefreshLabel]; }
- (void)setEnabled:(BOOL)e { [super setEnabled:e]; self.alpha = e ? 1 : 0.4; }
- (void)aacDouble:(UITapGestureRecognizer *)g {
    if (!self.enabled || ![self aacHasDef] || _value == self.defaultValue) return;
    self.value = self.defaultValue;
    if (!_snap) _snap = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
    [_snap impactOccurred];
    [self sendActionsForControlEvents:UIControlEventValueChanged];
}
- (void)aacPan:(UIPanGestureRecognizer *)g {
    CGFloat sp = 8, st = MAX(0.0001, self.step);
    if (g.state == UIGestureRecognizerStateBegan) {
        _startX = [g translationInView:self].x; _startV = self.value; _lastTick = lround(self.value / st);
        if (!_snap) _snap = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
        if (!_tick) _tick = [UISelectionFeedbackGenerator new];
        [_snap prepare]; [_tick prepare];
    }
    CGFloat dx = [g translationInView:self].x - _startX;
    CGFloat raw = _startV - dx / sp * st;   // 8 điểm mỗi nấc
    CGFloat old = _value;
    BOOL wasDef = _atDef;
    if ([self aacHasDef]) {
        // Hút vào mốc mặc định khi còn cách dưới ~9 điểm
        CGFloat distPt = fabs(raw - self.defaultValue) / st * sp;
        if (distPt <= 9) raw = self.defaultValue;
    }
    self.value = raw;
    if ([self aacHasDef]) {
        BOOL crossed = (old - self.defaultValue) * (_value - self.defaultValue) < 0;
        if ((_atDef && !wasDef) || crossed) [_snap impactOccurred];
    }
    NSInteger tick = lround(_value / st);
    if (tick != _lastTick) {
        _lastTick = tick;
        if (!_atDef) [_tick selectionChanged];
        [self sendActionsForControlEvents:UIControlEventValueChanged];
    } else if (_value != old) {
        [self sendActionsForControlEvents:UIControlEventValueChanged];
    }
}
- (void)drawRect:(CGRect)r {
    CGSize s = self.bounds.size;
    CGFloat sp = 8, cx = s.width / 2, st = MAX(0.0001, self.step);
    CGFloat pos = (self.value - self.minValue) / st;
    NSInteger n = lround((self.maxValue - self.minValue) / st);
    CGFloat top = 9, mid = top + (s.height - top) / 2;
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGFloat px = 1.0 / MAX(1, UIScreen.mainScreen.scale);
    for (NSInteger i = 0; i <= n; i++) {
        CGFloat x = cx + (i - pos) * sp;
        if (x < -2 || x > s.width + 2) continue;
        BOOL major = i % 5 == 0;
        CGFloat fade = 1 - MIN(1, fabs(x - cx) / (s.width / 2)) * 0.8;
        CGFloat h = major ? 17 : 11, w = MAX(px * 2, major ? 1.5 : 1);
        [[UIColor.labelColor colorWithAlphaComponent:(major ? 0.55 : 0.32) * fade] setFill];
        CGContextFillRect(ctx, CGRectMake(round(x * 2) / 2 - w / 2, mid - h / 2, w, h));
    }
    // Mốc mặc định: chấm nhỏ phía trên vạch
    if ([self aacHasDef]) {
        CGFloat dx = cx + ((self.defaultValue - self.minValue) / st - pos) * sp;
        if (dx > -4 && dx < s.width + 4) {
            CGFloat fade = 1 - MIN(1, fabs(dx - cx) / (s.width / 2)) * 0.6;
            [[UIColor.labelColor colorWithAlphaComponent:(_atDef ? 1 : 0.6) * fade] setFill];
            CGContextFillEllipseInRect(ctx, CGRectMake(dx - 3, 1, 6, 6));
        }
    }
    // Kim
    [UIColor.labelColor setFill];
    [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(cx - 1.5, top - 2, 3, s.height - top + 2) cornerRadius:1.5] fill];
}
@end

// Một dòng chỉnh: tên bên trái, số bên phải, thước bên dưới (cao 58)
@interface AACRulerRow : UIView
@property (nonatomic, strong) UILabel *titleLabel, *valueLabel;
@property (nonatomic, strong) AACRulerSlider *ruler;
@end
@implementation AACRulerRow
- (instancetype)initWithTitle:(NSString *)t min:(CGFloat)mn max:(CGFloat)mx step:(CGFloat)st def:(CGFloat)def value:(CGFloat)v
                       format:(NSString *(^)(CGFloat v))fmt {
    if ((self = [super initWithFrame:CGRectMake(0, 0, 300, 58)])) {
        _titleLabel = [UILabel new];
        _titleLabel.text = t;
        _titleLabel.font = AACRoundedFont(15, UIFontWeightBold);
        _titleLabel.textColor = UIColor.secondaryLabelColor;
        _valueLabel = [UILabel new];
        _valueLabel.font = AACRoundedFont(14, UIFontWeightSemibold);
        _valueLabel.textColor = UIColor.secondaryLabelColor;
        _valueLabel.textAlignment = NSTextAlignmentRight;
        _ruler = [[AACRulerSlider alloc] initWithFrame:CGRectMake(0, 22, 300, 34)];
        _ruler.minValue = mn; _ruler.maxValue = mx; _ruler.step = st; _ruler.defaultValue = def;
        _ruler.format = fmt;
        _ruler.valueLabel = _valueLabel;
        _ruler.value = v;
        [self addSubview:_titleLabel];
        [self addSubview:_valueLabel];
        [self addSubview:_ruler];
    }
    return self;
}
- (CGSize)intrinsicContentSize { return CGSizeMake(UIViewNoIntrinsicMetric, 58); }
- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat w = self.bounds.size.width;
    self.valueLabel.frame = CGRectMake(w - 90, 0, 90, 20);
    self.titleLabel.frame = CGRectMake(0, 0, w - 94, 20);
    self.ruler.frame = CGRectMake(0, 22, w, 34);
}
@end

// Gắn một dòng thước vào ô bảng (theo lề của ô)
static void AACRulerInCell(UITableViewCell *c, AACRulerRow *row) {
    row.translatesAutoresizingMaskIntoConstraints = NO;
    UIView *cv = c.contentView;
    [cv addSubview:row];
    UILayoutGuide *g = cv.layoutMarginsGuide;
    NSLayoutConstraint *h = [row.heightAnchor constraintEqualToConstant:58];
    h.priority = 999;
    [NSLayoutConstraint activateConstraints:@[
        [row.leadingAnchor constraintEqualToAnchor:g.leadingAnchor],
        [row.trailingAnchor constraintEqualToAnchor:g.trailingAnchor],
        [row.topAnchor constraintEqualToAnchor:cv.topAnchor constant:10],
        [row.bottomAnchor constraintEqualToAnchor:cv.bottomAnchor constant:-6],
        h,
    ]];
}

// ==== Hiển thị chạm (viết lại theo ý tưởng ShowMyTouches + Touch-Viz): vẽ điểm chạm lên cửa sổ, hiệu ứng Sao chổi / Biến hình /
// Theo vệt / Đường vuốt nhanh, ảnh tuỳ chọn, tự xoay theo hướng vuốt.
// Phần Theo vệt, Đường vuốt nhanh, nhịp Biến hình và Tự động xoay viết lại theo Touch-Viz
// (github.com/owngoal-dev/Touch-Viz — MIT License, Copyright (c) 2024-2026 OwnGoal Studio; dựa trên LNTouchVisualizer của @LeoNatan, MIT).
static BOOL gTouchOn, gTouchRec;
static CGFloat gTouchSize = 40, gTouchBorderW = 3, gTouchCorner = 20, gTouchDur = 0.30, gTouchAlpha = 1, gTouchLift = 1.5;
static BOOL gTouchMorph, gTouchComet, gTouchTrack, gTouchQuick, gTouchRotate;
static UIColor *gTouchFill, *gTouchBorder, *gTouchTrackFill, *gTouchTrackBorder, *gTouchQuickFill;
static UIImage *gTouchImage, *gTouchRippleImg;
static NSInteger gTouchMode;      // 0 chấm · 1 ảnh · 2 emoji · 3 văn bản
static NSString *gTouchStr;
static NSMapTable *gTouchViews;
static NSUInteger gTouchTrail, gTouchRipples;

static NSString *AACTouchImagePath(void) {
    return [[AACFontsDir() stringByDeletingLastPathComponent] stringByAppendingPathComponent:@"TouchImage.png"];
}

static UIColor *AACTouchColorGet(NSString *key, UIColor *def) {
    NSArray *a = [NSUserDefaults.standardUserDefaults arrayForKey:key];
    if (![a isKindOfClass:NSArray.class] || a.count != 4) return def;
    return [UIColor colorWithRed:[a[0] doubleValue] green:[a[1] doubleValue] blue:[a[2] doubleValue] alpha:[a[3] doubleValue]];
}

static void AACTouchColorSet(NSString *key, UIColor *c) {
    CGFloat r = 0, g = 0, b = 0, a = 1;
    if (![c getRed:&r green:&g blue:&b alpha:&a]) {
        CGFloat w = 0;
        if ([c getWhite:&w alpha:&a]) { r = g = b = w; }
    }
    [NSUserDefaults.standardUserDefaults setObject:@[@(r), @(g), @(b), @(a)] forKey:key];
}

static UIColor *AACTouchDefFill(void)   { return [UIColor colorWithRed:0.44 green:0.44 blue:0.46 alpha:0.9]; }
static UIColor *AACTouchDefBorder(void) { return [UIColor colorWithRed:0.38 green:0.38 blue:0.40 alpha:1]; }
static UIColor *AACTouchFade(UIColor *c, CGFloat k) {
    CGFloat a = CGColorGetAlpha(c.CGColor);
    return [c colorWithAlphaComponent:a * k];
}
// Màu mặc định của các hiệu ứng: suy ra từ màu cảm ứng (như "Dùng màu gợi ý")
static UIColor *AACTouchDefTrackFill(void)   { return AACTouchFade(AACTouchColorGet(kTouchFillKey, AACTouchDefFill()), 0.4); }
static UIColor *AACTouchDefTrackBorder(void) { return AACTouchFade(AACTouchColorGet(kTouchBorderKey, AACTouchDefBorder()), 0.4); }
static UIColor *AACTouchDefQuick(void)       { return AACTouchFade(AACTouchColorGet(kTouchFillKey, AACTouchDefFill()), 0.6); }

static CGFloat AACTouchNum(NSString *key, CGFloat def, CGFloat mn, CGFloat mx) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    CGFloat v = [d objectForKey:key] ? [d doubleForKey:key] : def;
    return (v >= mn - 1e-6 && v <= mx + 1e-6) ? v : def;
}

// Ảnh nội dung (ảnh / emoji / chữ) dùng cho vệt theo dấu
static UIImage *AACTouchContentImage(void) {
    if (gTouchMode == 1) return gTouchImage;
    if (gTouchMode < 2 || !gTouchStr.length) return nil;
    CGFloat s = gTouchSize;
    UILabel *lb = [UILabel new];
    lb.text = gTouchStr;
    if (gTouchMode == 2) lb.font = [UIFont systemFontOfSize:s * 0.82];
    else { lb.font = AACRoundedFont(MAX(12, s * 0.42), UIFontWeightHeavy); lb.textColor = [gTouchFill colorWithAlphaComponent:1]; }
    [lb sizeToFit];
    CGSize ls = CGSizeMake(MAX(1, ceil(lb.bounds.size.width)), MAX(1, ceil(lb.bounds.size.height)));
    UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:ls];
    return [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        [lb.text drawInRect:CGRectMake(0, 0, ls.width, ls.height) withAttributes:@{ NSFontAttributeName: lb.font, NSForegroundColorAttributeName: lb.textColor ?: UIColor.labelColor }];
    }];
}

// Hình điểm chạm như LNTouchImageFactory: ảnh (nếu có) bên dưới, nền + viền theo bán kính góc
static UIImage *AACTouchShapeImage(UIColor *fill, UIColor *stroke, UIImage *content) {
    CGFloat s = gTouchSize, r = s / 2, bw = gTouchBorderW;
    UIGraphicsImageRenderer *rr = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(s, s)];
    return [rr imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        if (content) {
            CGSize is = content.size;
            CGFloat k = MIN(s / MAX(1, is.width), s / MAX(1, is.height));
            CGSize d = CGSizeMake(is.width * k, is.height * k);
            [content drawInRect:CGRectMake((s - d.width) / 2, (s - d.height) / 2, d.width, d.height)];
        }
        UIBezierPath *p;
        CGFloat cr = MIN(gTouchCorner, r);
        if (cr >= r - 0.01) p = [UIBezierPath bezierPathWithArcCenter:CGPointMake(r, r) radius:MAX(0.5, r - bw / 2) startAngle:0 endAngle:2 * M_PI clockwise:YES];
        else {
            CGRect rc = CGRectMake(bw / 2, bw / 2, s - bw, s - bw);
            p = cr > 0.01 ? [UIBezierPath bezierPathWithRoundedRect:rc cornerRadius:cr] : [UIBezierPath bezierPathWithRect:rc];
        }
        p.lineWidth = bw;
        [fill setFill];
        [stroke setStroke];
        [p fill];
        if (bw > 0.01) [p stroke];
    }];
}

static void AACTouchReload(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    gTouchOn = [d boolForKey:kTouchOnKey];
    gTouchRec = [d boolForKey:kTouchRecKey];
    gTouchSize = AACTouchNum(kTouchSizeKey, 40, 20, 100);
    gTouchBorderW = AACTouchNum(kTouchBorderWKey, 3, 0, 10);
    gTouchCorner = AACTouchNum(kTouchCornerKey, 20, 0, 50);
    gTouchDur = AACTouchNum(kTouchDurKey, 0.30, 0.1, 3.0);
    gTouchAlpha = AACTouchNum(kTouchAlphaKey, 1.0, 0, 1);
    gTouchLift = AACTouchNum(kTouchLiftKey, 1.5, 1, 5);
    gTouchMorph = [d boolForKey:kTouchMorphKey];
    gTouchComet = [d boolForKey:kTouchCometKey];
    gTouchTrack = [d boolForKey:kTouchTrackKey];
    gTouchQuick = [d boolForKey:kTouchQuickKey];
    gTouchRotate = [d boolForKey:kTouchRotateKey];
    gTouchFill = AACTouchColorGet(kTouchFillKey, AACTouchDefFill());
    gTouchBorder = AACTouchColorGet(kTouchBorderKey, AACTouchDefBorder());
    gTouchTrackFill = AACTouchColorGet(kTouchTrackFillKey, AACTouchDefTrackFill());
    gTouchTrackBorder = AACTouchColorGet(kTouchTrackBorderKey, AACTouchDefTrackBorder());
    gTouchQuickFill = AACTouchColorGet(kTouchQuickFillKey, AACTouchDefQuick());
    gTouchImage = [d boolForKey:kTouchUseImgKey] ? [UIImage imageWithContentsOfFile:AACTouchImagePath()] : nil;
    gTouchMode = 0;
    gTouchStr = nil;
    if (gTouchImage) gTouchMode = 1;
    else if ([d boolForKey:kTouchUseEmojiKey]) { NSString *e = [d stringForKey:kTouchEmojiKey]; gTouchStr = e.length ? e : @"👆"; gTouchMode = 2; }
    else if ([d boolForKey:kTouchUseTextKey]) { NSString *t = [d stringForKey:kTouchTextKey]; if (t.length) { gTouchStr = t; gTouchMode = 3; } }
    gTouchRippleImg = (gTouchOn && gTouchTrack) ? AACTouchShapeImage(gTouchTrackFill, gTouchTrackBorder, AACTouchContentImage()) : nil;
}

@interface AACTouchDot : UIView
@property (nonatomic) CGPoint lastPt;
@property (nonatomic) CGPoint lastTrailPt;
@property (nonatomic) CFTimeInterval lastTime;
@property (nonatomic) CGFloat angle;
@end
@implementation AACTouchDot
- (UIView *)hitTest:(CGPoint)p withEvent:(UIEvent *)e { return nil; }
@end

static AACTouchDot *AACTouchMakeDot(void) {
    CGFloat s = gTouchSize;
    AACTouchDot *v = [[AACTouchDot alloc] initWithFrame:CGRectMake(0, 0, s, s)];
    v.userInteractionEnabled = NO;
    v.layer.zPosition = 100000;
    if (gTouchMode >= 2) {
        UILabel *lb = [UILabel new];
        lb.text = gTouchStr;
        lb.textAlignment = NSTextAlignmentCenter;
        if (gTouchMode == 2) {
            lb.font = [UIFont systemFontOfSize:s * 0.82];
        } else {
            lb.font = AACRoundedFont(MAX(12, s * 0.42), UIFontWeightHeavy);
            lb.textColor = [gTouchFill colorWithAlphaComponent:1];
            lb.shadowColor = [gTouchBorder colorWithAlphaComponent:0.55];
            lb.shadowOffset = CGSizeMake(0, 1);
        }
        [lb sizeToFit];
        CGSize ls = lb.bounds.size;
        v.bounds = CGRectMake(0, 0, MAX(s, ls.width + 8), MAX(s, ls.height));
        lb.frame = v.bounds;
        lb.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [v addSubview:lb];
    } else if (gTouchImage) {
        UIImageView *iv = [[UIImageView alloc] initWithFrame:v.bounds];
        iv.image = gTouchImage;
        iv.contentMode = UIViewContentModeScaleAspectFit;
        iv.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [v addSubview:iv];
    } else {
        v.backgroundColor = gTouchFill;
        v.layer.cornerRadius = MIN(gTouchCorner, s / 2);
        v.layer.borderWidth = gTouchBorderW;
        v.layer.borderColor = gTouchBorder.CGColor;
    }
    return v;
}

// Nhịp Biến hình kiểu Touch-Viz: khi giữ ngón tay, điểm chạm phập phồng mỗi 0,6 giây
static void AACTouchWobble(UIView *v) {
    CFTimeInterval period = 0.6;
    NSArray *kt = @[@0, @(0.1 / period), @(0.2 / period), @(0.3 / period), @(0.4 / period), @1];
    CAKeyframeAnimation *sx = [CAKeyframeAnimation animationWithKeyPath:@"transform.scale.x"];
    sx.values = @[@0, @0, @0.2, @(-0.1), @0, @0];
    sx.keyTimes = kt;
    CAKeyframeAnimation *sy = [CAKeyframeAnimation animationWithKeyPath:@"transform.scale.y"];
    sy.values = @[@0, @0.2, @(-0.1), @(-0.1), @0, @0];
    sy.keyTimes = kt;
    CAAnimationGroup *g = [CAAnimationGroup animation];
    g.animations = @[sx, sy];
    g.duration = period;
    g.repeatCount = HUGE_VALF;
    sx.additive = YES;
    sy.additive = YES;
    g.beginTime = CACurrentMediaTime() + period;
    g.removedOnCompletion = NO;
    [v.layer addAnimation:g forKey:@"aacWobble"];
}

static void AACTouchFadeOut(UIView *v) {
    [v.layer removeAnimationForKey:@"aacWobble"];
    CGAffineTransform base = v.transform;
    CGFloat lift = gTouchLift;
    [UIView animateWithDuration:gTouchDur delay:0 options:(UIViewAnimationOptionCurveEaseOut | UIViewAnimationOptionBeginFromCurrentState) animations:^{
        v.alpha = 0;
        v.transform = CGAffineTransformScale(base, lift, lift);
    } completion:^(BOOL f) { [v removeFromSuperview]; }];
}

// ---- Đường vuốt nhanh (Quick Path): vệt hình sao chổi, đầu tròn dưới ngón tay, thon dần về đuôi.
typedef struct { CGPoint p; CFTimeInterval t; } AACQPSample;
@interface AACQPTrail : NSObject {
@public
    AACQPSample *s;
    NSInteger n, cap;
    CFTimeInterval sampledAt, tailTime, updatedAt, liftTime, liftSpan, liftDur;
    BOOL lifted;
}
@property (nonatomic, strong) CAShapeLayer *shape;
@end
@implementation AACQPTrail
- (void)dealloc { free(s); }
- (void)add:(CGPoint)p time:(CFTimeInterval)t {
    if (n == cap) { cap = cap ? cap * 2 : 32; s = realloc(s, sizeof(AACQPSample) * (size_t)cap); }
    s[n].p = p; s[n].t = t; n++;
}
- (CFTimeInterval)span { return n ? s[n - 1].t - tailTime : 0; }
- (void)setSpan:(CFTimeInterval)v { if (n) tailTime = s[n - 1].t - v; }
- (void)dropFirst { if (n > 0) { memmove(s, s + 1, sizeof(AACQPSample) * (size_t)(n - 1)); n--; } }
@end

static const CFTimeInterval kQPSample = 1.0 / 60.0, kQPInitial = 3.0 / 60.0, kQPRetract = 0.5, kQPLag = 0.15, kQPSlowest = 1.0 / 3.0, kQPRef = 0.3;

static void AACQPPace(double *slowdown, double *scale) {
    static double paced = -1, sd = 1, sc = 1;
    double duration = MAX(gTouchDur, 0.1);
    if (duration != paced) {
        paced = duration;
        double settled = kQPRetract * (log(1 / kQPSlowest) + 1 + kQPLag / kQPSlowest);
        double wanted = settled + MAX(duration - kQPRef, 0), rest = 1 + kQPLag / kQPSlowest, x = 1;
        for (int i = 0; i < 12; i++) {
            double tm = x * kQPRetract * (log(x / kQPSlowest) + rest), slope = kQPRetract * (log(x / kQPSlowest) + rest + 1);
            x = MAX(x - (tm - wanted) / slope, 1);
        }
        sd = x; sc = MIN(duration / kQPRef, 1);
    }
    *slowdown = sd; *scale = sc;
}
static double AACQPEase(double pr) {
    double t = pr;
    for (int i = 0; i < 6; i++) {
        double u = 1 - t, x = 3 * u * u * t * 0.42 + 3 * u * t * t * 0.58 + t * t * t;
        double sl = 3 * u * u * 0.42 + 6 * u * t * 0.16 + 3 * t * t * 0.42;
        if (sl < 1e-6) break;
        t = MIN(MAX(t - (x - pr) / sl, 0), 1);
    }
    return 3 * (1 - t) * t * t + t * t * t;
}

static CGPathRef AACQPOutline(AACQPTrail *tr) {
    double sd, sc; AACQPPace(&sd, &sc);
    CGFloat width = gTouchSize / 4;   // nửa bề dày = bán kính × 0,5
    CFTimeInterval tail = tr->tailTime, span = [tr span];
    CGFloat wps = width / (CGFloat)(span + kQPSample * sc);
    NSInteger m = tr->n;
    CGPoint *c = malloc(sizeof(CGPoint) * (size_t)(m + 2));
    CGFloat *w = malloc(sizeof(CGFloat) * (size_t)(m + 2));
    NSInteger k = 0;
    for (NSInteger i = 0; i < m; i++) {
        AACQPSample a = tr->s[i];
        if (a.t <= tail) {
            if (i + 1 < m && tr->s[i + 1].t > tail) {   // điểm đuôi nằm giữa hai mẫu
                AACQPSample b = tr->s[i + 1];
                CGFloat f = (CGFloat)((tail - a.t) / MAX(1e-9, b.t - a.t));
                c[k] = CGPointMake(a.p.x + (b.p.x - a.p.x) * f, a.p.y + (b.p.y - a.p.y) * f); w[k] = 0; k++;
            }
            continue;
        }
        CGFloat wi = (CGFloat)MAX(a.t - tail, 0) * wps;
        if (k && fabs(c[k - 1].x - a.p.x) < 0.01 && fabs(c[k - 1].y - a.p.y) < 0.01) { w[k - 1] = MAX(w[k - 1], wi); continue; }
        c[k] = a.p; w[k] = wi; k++;
    }
    CGMutablePathRef path = CGPathCreateMutable();
    CGPoint L = CGPointZero, R = CGPointZero;
    for (NSInteger i = 0; i < k; i++) {
        CGPoint pv = c[MAX(i - 1, 0)], nx = c[MIN(i + 1, k - 1)];
        CGFloat len = hypot(nx.x - pv.x, nx.y - pv.y);
        CGFloat sx = len > 0 ? -(nx.y - pv.y) / len * w[i] : 0, sy = len > 0 ? (nx.x - pv.x) / len * w[i] : 0;
        CGPoint nl = CGPointMake(c[i].x + sx, c[i].y + sy), nr = CGPointMake(c[i].x - sx, c[i].y - sy);
        if (i > 0) {
            CGPoint tri[2][3] = {{L, nl, nr}, {L, nr, R}};
            for (int q = 0; q < 2; q++) {
                CGPoint A = tri[q][0], B = tri[q][1], C = tri[q][2];
                CGFloat area = (B.x - A.x) * (C.y - A.y) - (C.x - A.x) * (B.y - A.y);
                if (area == 0) continue;
                CGPathMoveToPoint(path, NULL, A.x, A.y);
                CGPoint P1 = area > 0 ? B : C, P2 = area > 0 ? C : B;
                CGPathAddLineToPoint(path, NULL, P1.x, P1.y);
                CGPathAddLineToPoint(path, NULL, P2.x, P2.y);
                CGPathCloseSubpath(path);
            }
        }
        L = nl; R = nr;
    }
    CGFloat hw = (CGFloat)span * wps;
    if (hw > 0 && m) {
        CGPoint h = tr->s[m - 1].p;
        CGPathAddEllipseInRect(path, NULL, CGRectMake(h.x - hw, h.y - hw, hw * 2, hw * 2));
    }
    free(c); free(w);
    return path;
}

static void AACQPUpdate(AACQPTrail *tr, CFTimeInterval now) {
    double sd, sc; AACQPPace(&sd, &sc);
    double rest = kQPLag * kQPRetract * sc, slow = (kQPLag + kQPSlowest) * kQPRetract * sc, tm = kQPRetract * sc * sd;
    double el = MAX(now - tr->updatedAt, 0), span = MAX([tr span], 0);
    tr->updatedAt = MAX(now, tr->updatedAt);
    if (span > slow) {
        double until = tm * log((span - rest) / (slow - rest));
        if (el < until) { span = rest + (span - rest) * exp(-el / tm); el = 0; }
        else { span = slow; el -= until; }
    }
    span = MAX(span - el * kQPSlowest / sd, 0);
    if (tr->lifted) {
        double pr = MIN(MAX((now - tr->liftTime) / MAX(1e-6, tr->liftDur), 0), 1);
        span = MIN(span, tr->liftSpan * (1 - AACQPEase(pr)));
    }
    [tr setSpan:span];
    while (tr->n > 3 && tr->s[2].t <= tr->tailTime) [tr dropFirst];
    CGPathRef p = span > 0 ? AACQPOutline(tr) : NULL;
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    tr.shape.path = p;
    [CATransaction commit];
    if (p) CGPathRelease(p);
}

@interface AACQPDriver : NSObject
@property (nonatomic, strong) NSMapTable *live;          // UITouch (khóa yếu theo địa chỉ) → AACQPTrail
@property (nonatomic, strong) NSMutableArray *fading;
@property (nonatomic, strong) CADisplayLink *link;
@end
@implementation AACQPDriver
+ (instancetype)shared {
    static AACQPDriver *d; static dispatch_once_t once;
    dispatch_once(&once, ^{ d = [AACQPDriver new]; d.live = [NSMapTable strongToStrongObjectsMapTable]; d.fading = [NSMutableArray array]; });
    return d;
}
- (void)start {
    if (!self.link) {
        self.link = [CADisplayLink displayLinkWithTarget:self selector:@selector(tick:)];
        [self.link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    }
    self.link.paused = NO;
}
- (void)tick:(CADisplayLink *)l {
    CFTimeInterval now = CACurrentMediaTime();
    BOOL moving = NO;
    for (AACQPTrail *t in self.live.objectEnumerator.allObjects) { AACQPUpdate(t, now); moving = moving || [t span] > 0; }
    for (AACQPTrail *t in [self.fading copy]) {
        AACQPUpdate(t, now);
        if (now >= t->liftTime + t->liftDur || [t span] <= 0) { [t.shape removeFromSuperlayer]; [self.fading removeObject:t]; }
    }
    if (!moving && !self.fading.count) l.paused = YES;
}
- (void)began:(NSValue *)k at:(CGPoint)p in:(UIWindow *)win {
    AACQPTrail *old = [self.live objectForKey:k];
    [old.shape removeFromSuperlayer];
    double sd, sc; AACQPPace(&sd, &sc);
    AACQPTrail *t = [AACQPTrail new];
    CFTimeInterval now = CACurrentMediaTime();
    [t add:p time:now];
    t->sampledAt = now; t->updatedAt = now; t->tailTime = now - kQPInitial * sc;
    t.shape = [CAShapeLayer layer];
    CGFloat a = CGColorGetAlpha(gTouchQuickFill.CGColor) * gTouchAlpha;
    t.shape.fillColor = [gTouchQuickFill colorWithAlphaComponent:1].CGColor;
    t.shape.opacity = (float)a;
    t.shape.zPosition = 99998;
    t.shape.actions = @{ @"path": NSNull.null, @"opacity": NSNull.null };
    [win.layer addSublayer:t.shape];
    [self.live setObject:t forKey:k];
    AACQPUpdate(t, now);
    [self start];
}
- (void)moved:(NSValue *)k through:(NSArray<NSValue *> *)pts {
    AACQPTrail *t = [self.live objectForKey:k];
    if (!t || !pts.count) return;
    CFTimeInterval step = kQPSample / pts.count;
    for (NSValue *v in pts) [t add:v.CGPointValue time:t->s[t->n - 1].t + step];
    t->sampledAt = CACurrentMediaTime();
    AACQPUpdate(t, CACurrentMediaTime());
    [self start];
}
- (void)ended:(NSValue *)k at:(CGPoint)p {
    AACQPTrail *t = [self.live objectForKey:k];
    if (!t) return;
    [self moved:k through:@[[NSValue valueWithCGPoint:p]]];
    [self.live removeObjectForKey:k];
    CFTimeInterval d = gTouchDur;
    CABasicAnimation *fade = [CABasicAnimation animationWithKeyPath:@"opacity"];
    fade.fromValue = @(t.shape.opacity);
    fade.toValue = @0;
    fade.duration = d;
    fade.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseIn];
    t.shape.opacity = 0;
    [t.shape addAnimation:fade forKey:@"fade"];
    t->lifted = YES; t->liftTime = CACurrentMediaTime(); t->liftSpan = [t span]; t->liftDur = d;
    [self.fading addObject:t];
    [self start];
}
- (void)clear {
    for (AACQPTrail *t in self.live.objectEnumerator.allObjects) [t.shape removeFromSuperlayer];
    for (AACQPTrail *t in self.fading) [t.shape removeFromSuperlayer];
    [self.live removeAllObjects];
    [self.fading removeAllObjects];
}
@end

static void AACTouchClearAll(void) {
    [[AACQPDriver shared] clear];
    if (!gTouchViews.count) return;
    for (UIView *v in gTouchViews.objectEnumerator.allObjects) AACTouchFadeOut(v);
    [gTouchViews removeAllObjects];
}

// Vệt sao chổi: các chấm nhỏ dần và mờ dần phía sau ngón tay.
static void AACTouchTrail(AACTouchDot *v, CGPoint p) {
    CGFloat s = gTouchSize;
    if (hypot(p.x - v.lastTrailPt.x, p.y - v.lastTrailPt.y) < MAX(4, s * 0.16) || gTouchTrail > 90) return;
    v.lastTrailPt = p;
    UIView *sup = v.superview;
    if (!sup) return;
    CGFloat ts = s * 0.62;
    UIView *dot = nil;
    if (gTouchMode >= 1) {
        // Ảnh / emoji / chữ: vệt là bản sao thu nhỏ của chính điểm chạm.
        dot = [v snapshotViewAfterScreenUpdates:NO];
        if (!dot) return;
        dot.transform = CGAffineTransformMakeScale(0.62, 0.62);
        dot.alpha = 0.7 * gTouchAlpha;
    } else {
        dot = [[UIView alloc] initWithFrame:CGRectMake(0, 0, ts, ts)];
        dot.layer.cornerRadius = MIN(gTouchCorner * 0.62, ts / 2);
        dot.backgroundColor = gTouchFill;
        dot.alpha = gTouchAlpha;
    }
    dot.userInteractionEnabled = NO;
    dot.center = p;
    dot.layer.zPosition = 99999;
    [sup insertSubview:dot belowSubview:v];
    gTouchTrail++;
    [UIView animateWithDuration:0.42 delay:0 options:UIViewAnimationOptionCurveEaseOut animations:^{
        dot.alpha = 0;
        dot.transform = CGAffineTransformMakeScale(0.15, 0.15);
    } completion:^(BOOL f) { [dot removeFromSuperview]; if (gTouchTrail) gTouchTrail--; }];
}

// Theo vệt (Tracking) kiểu Touch-Viz: mỗi lần ngón tay di chuyển để lại một bản sao màu theo vệt, thu nhỏ và mờ dần.
static void AACTouchRipple(AACTouchDot *v, CGPoint p) {
    if (!gTouchRippleImg || gTouchRipples > 160) return;
    UIView *sup = v.superview;
    if (!sup) return;
    UIImageView *rv = [[UIImageView alloc] initWithImage:gTouchRippleImg];
    rv.userInteractionEnabled = NO;
    rv.center = p;
    rv.alpha = gTouchAlpha;
    rv.layer.zPosition = 99999;
    if (gTouchRotate) rv.transform = CGAffineTransformMakeRotation(v.angle);
    objc_setAssociatedObject(rv.image, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [sup insertSubview:rv belowSubview:v];
    gTouchRipples++;
    CGFloat w = MAX(2, rv.bounds.size.width), k = 2.0 / w;
    CGAffineTransform t = CGAffineTransformScale(rv.transform, k, k);
    [UIView animateWithDuration:gTouchDur * 0.667 delay:0 options:UIViewAnimationOptionCurveEaseIn animations:^{
        rv.alpha = 0;
        rv.transform = t;
    } completion:^(BOOL f) { [rv removeFromSuperview]; if (gTouchRipples) gTouchRipples--; }];
}

// Co giãn: kéo dài theo hướng vuốt rồi bật lại.
static void AACTouchMorph(AACTouchDot *v, CGPoint p, CFTimeInterval now) {
    CGFloat dx = p.x - v.lastPt.x, dy = p.y - v.lastPt.y;
    CFTimeInterval dt = MAX(now - v.lastTime, 1.0 / 240.0);
    CGFloat speed = hypot(dx, dy) / dt;
    CGFloat st = MIN(speed / 1800.0, 0.9);
    if (st < 0.02) return;
    CGAffineTransform t = CGAffineTransformMakeRotation(atan2(dy, dx));
    t = CGAffineTransformScale(t, 1 + st, 1 / (1 + st * 0.6));
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    v.transform = t;
    [CATransaction commit];
    CGAffineTransform rest = gTouchRotate ? CGAffineTransformMakeRotation(v.angle) : CGAffineTransformIdentity;
    [UIView animateWithDuration:0.38 delay:0 usingSpringWithDamping:0.5 initialSpringVelocity:0.8 options:UIViewAnimationOptionAllowUserInteraction animations:^{
        v.transform = rest;
    } completion:nil];
}

static void AACTouchHandle(UIWindow *win, UIEvent *ev) {
    if (!gTouchOn || ev.type != UIEventTypeTouches) return;
    BOOL captured = NO;
    if (gTouchRec) {
        @try { captured = [[win.screen valueForKey:@"captured"] boolValue]; } @catch (__unused id x) {}
        if (!captured) { AACTouchClearAll(); return; }
    }
    if (!gTouchViews) gTouchViews = [NSMapTable strongToStrongObjectsMapTable];
    CFTimeInterval now = CACurrentMediaTime();
    AACQPDriver *qp = gTouchQuick ? [AACQPDriver shared] : nil;
    for (UITouch *t in ev.allTouches) {
        if (t.window != win) continue;
        NSValue *k = [NSValue valueWithNonretainedObject:t];
        AACTouchDot *v = [gTouchViews objectForKey:k];
        CGPoint p = [t locationInView:win];
        switch (t.phase) {
            case UITouchPhaseBegan: {
                if (v) { AACTouchFadeOut(v); [gTouchViews removeObjectForKey:k]; }
                if (gTouchViews.count > 12) AACTouchClearAll();
                v = AACTouchMakeDot();
                v.center = p;
                v.lastPt = p; v.lastTrailPt = p; v.lastTime = now; v.angle = 0;
                [win addSubview:v];
                [gTouchViews setObject:v forKey:k];
                v.alpha = 0;
                v.transform = CGAffineTransformMakeScale(0.6, 0.6);
                CGFloat a = gTouchAlpha;
                [UIView animateWithDuration:0.22 delay:0 usingSpringWithDamping:0.6 initialSpringVelocity:0.8 options:UIViewAnimationOptionAllowUserInteraction animations:^{
                    v.alpha = a;
                    v.transform = CGAffineTransformIdentity;
                } completion:nil];
                if (gTouchMorph) AACTouchWobble(v);
                [qp began:k at:p in:win];
                break;
            }
            case UITouchPhaseMoved: {
                if (!v) break;
                if (v.superview != win) [win addSubview:v];
                else [win bringSubviewToFront:v];
                BOOL far = hypot(p.x - v.lastPt.x, p.y - v.lastPt.y) > 1;
                if (gTouchRotate && far) v.angle = atan2(p.y - v.lastPt.y, p.x - v.lastPt.x) + M_PI_2;
                [CATransaction begin];
                [CATransaction setDisableActions:YES];
                v.center = p;
                if (gTouchRotate && !(gTouchMorph && gTouchMode == 0)) v.transform = CGAffineTransformMakeRotation(v.angle);
                [CATransaction commit];
                if (gTouchTrack && far) AACTouchRipple(v, v.lastPt);
                if (gTouchComet) AACTouchTrail(v, p);
                if (gTouchMorph && gTouchMode == 0) AACTouchMorph(v, p, now);
                if (qp) {
                    NSMutableArray *pts = [NSMutableArray array];
                    for (UITouch *ct in [ev coalescedTouchesForTouch:t] ?: @[])
                        if (ct.timestamp < t.timestamp) [pts addObject:[NSValue valueWithCGPoint:[ct locationInView:win]]];
                    [pts addObject:[NSValue valueWithCGPoint:p]];
                    [qp moved:k through:pts];
                }
                v.lastPt = p; v.lastTime = now;
                break;
            }
            case UITouchPhaseStationary: {
                if (qp) [qp moved:k through:@[[NSValue valueWithCGPoint:p]]];
                break;
            }
            case UITouchPhaseEnded:
            case UITouchPhaseCancelled: {
                [qp ended:k at:p];
                if (!v) break;
                AACTouchFadeOut(v);
                [gTouchViews removeObjectForKey:k];
                break;
            }
            default: break;
        }
    }
}

// Ô nhập luôn mở bàn phím emoji.
@interface AACEmojiField : UITextField
@end
@implementation AACEmojiField
- (UITextInputMode *)textInputMode {
    for (UITextInputMode *m in UITextInputMode.activeInputModes)
        if ([m.primaryLanguage isEqualToString:@"emoji"]) return m;
    return [super textInputMode];
}
@end

// Trang chọn emoji cho điểm chạm.
@interface AACEmojiVC : AACBaseTableVC <UITextFieldDelegate>
@end

@implementation AACEmojiVC

- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }

+ (NSArray<NSString *> *)aacEmojis {
    return @[@"👆", @"☝️", @"👉", @"👇", @"✋", @"🖐️", @"👋", @"👌", @"✌️", @"🤞", @"👍", @"👏",
             @"❤️", @"🧡", @"💛", @"💚", @"💙", @"💜", @"🖤", @"🤍", @"💖", @"✨", @"⭐️", @"🌟",
             @"💫", @"🔥", @"💥", @"💧", @"🌸", @"🌼", @"🍀", @"🌈", @"☀️", @"🌙", @"⚡️", @"❄️",
             @"🎯", @"🎵", @"🎶", @"🎮", @"🐱", @"🐶", @"🦋", @"🐾", @"😀", @"😎", @"🥰", @"👀"];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = AACL(@"Chọn emoji");
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 60;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 2; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return 1; }
- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s { return s == 0 ? AACL(@"Emoji khác") : AACL(@"Phổ biến"); }

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    c.tag = 9001;
    c.selectionStyle = UITableViewCellSelectionStyleNone;
    UIView *cv = c.contentView;
    NSString *cur = [NSUserDefaults.standardUserDefaults stringForKey:kTouchEmojiKey] ?: @"👆";
    if (ip.section == 0) {
        AACEmojiField *f = [AACEmojiField new];
        f.translatesAutoresizingMaskIntoConstraints = NO;
        f.placeholder = AACL(@"Chạm để nhập emoji bất kỳ");
        f.font = AACRoundedFont(17, UIFontWeightBold);
        f.returnKeyType = UIReturnKeyDone;
        f.delegate = self;
        UILabel *now = [UILabel new];
        now.translatesAutoresizingMaskIntoConstraints = NO;
        now.text = cur;
        now.font = [UIFont systemFontOfSize:30];
        [cv addSubview:f];
        [cv addSubview:now];
        UILayoutGuide *g = cv.layoutMarginsGuide;
        [NSLayoutConstraint activateConstraints:@[
            [f.leadingAnchor constraintEqualToAnchor:g.leadingAnchor],
            [f.topAnchor constraintEqualToAnchor:cv.topAnchor constant:10],
            [f.bottomAnchor constraintEqualToAnchor:cv.bottomAnchor constant:-10],
            [f.heightAnchor constraintEqualToConstant:36],
            [now.leadingAnchor constraintEqualToAnchor:f.trailingAnchor constant:8],
            [now.trailingAnchor constraintEqualToAnchor:g.trailingAnchor],
            [now.centerYAnchor constraintEqualToAnchor:f.centerYAnchor],
        ]];
        return c;
    }
    NSArray *em = [AACEmojiVC aacEmojis];
    UIStackView *col = [UIStackView new];
    col.axis = UILayoutConstraintAxisVertical;
    col.spacing = 6;
    col.distribution = UIStackViewDistributionFillEqually;
    col.translatesAutoresizingMaskIntoConstraints = NO;
    const NSUInteger per = 6;
    for (NSUInteger i = 0; i < em.count; i += per) {
        UIStackView *row = [UIStackView new];
        row.axis = UILayoutConstraintAxisHorizontal;
        row.distribution = UIStackViewDistributionFillEqually;
        row.spacing = 6;
        for (NSUInteger k = i; k < MIN(i + per, em.count); k++) {
            UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
            [b setTitle:em[k] forState:UIControlStateNormal];
            b.titleLabel.font = [UIFont systemFontOfSize:30];
            b.layer.cornerRadius = 12;
            b.backgroundColor = [em[k] isEqualToString:cur] ? [AACLavender() colorWithAlphaComponent:0.35] : AACChipColor();
            [b addTarget:self action:@selector(aacPick:) forControlEvents:UIControlEventTouchUpInside];
            [b.heightAnchor constraintEqualToConstant:50].active = YES;
            [row addArrangedSubview:b];
        }
        [col addArrangedSubview:row];
    }
    [cv addSubview:col];
    UILayoutGuide *g = cv.layoutMarginsGuide;
    [NSLayoutConstraint activateConstraints:@[
        [col.leadingAnchor constraintEqualToAnchor:g.leadingAnchor],
        [col.trailingAnchor constraintEqualToAnchor:g.trailingAnchor],
        [col.topAnchor constraintEqualToAnchor:cv.topAnchor constant:12],
        [col.bottomAnchor constraintEqualToAnchor:cv.bottomAnchor constant:-12],
    ]];
    return c;
}

- (void)aacSave:(NSString *)e {
    if (!e.length) return;
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d setObject:e forKey:kTouchEmojiKey];
    [d setBool:YES forKey:kTouchUseEmojiKey];
    [d setBool:NO forKey:kTouchUseImgKey];
    [d setBool:NO forKey:kTouchUseTextKey];
    AACTouchReload();
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)aacPick:(UIButton *)b { [self aacSave:[b titleForState:UIControlStateNormal]]; }

- (BOOL)textFieldShouldReturn:(UITextField *)tf {
    NSString *t = [tf.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (t.length) {
        // Lấy ký tự (cụm grapheme) đầu tiên — một emoji có thể gồm nhiều mã.
        NSRange r = [t rangeOfComposedCharacterSequenceAtIndex:0];
        [self aacSave:[t substringWithRange:r]];
    }
    [tf resignFirstResponder];
    return YES;
}

@end

// ==== Trang "Hiển thị chạm" — bố cục theo ShowMyTouches (không có phần "Mở cài đặt": Accent đã có cách mở riêng).
// Vòng màu cầu vồng có chấm màu hiện tại ở giữa (giống ô chọn màu của hệ thống).
static UIView *AACColorWell(UIColor *c) {
    UIView *v = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 30, 30)];
    v.userInteractionEnabled = NO;
    CAGradientLayer *g = [CAGradientLayer layer];
    g.frame = v.bounds;
    g.type = kCAGradientLayerConic;
    g.startPoint = CGPointMake(0.5, 0.5);
    g.endPoint = CGPointMake(0.5, 0);
    g.colors = @[(id)UIColor.systemRedColor.CGColor, (id)UIColor.systemOrangeColor.CGColor, (id)UIColor.systemYellowColor.CGColor,
                 (id)UIColor.systemGreenColor.CGColor, (id)UIColor.systemTealColor.CGColor, (id)UIColor.systemBlueColor.CGColor,
                 (id)UIColor.systemPurpleColor.CGColor, (id)UIColor.systemPinkColor.CGColor, (id)UIColor.systemRedColor.CGColor];
    CAShapeLayer *ring = [CAShapeLayer layer];
    ring.path = [UIBezierPath bezierPathWithOvalInRect:CGRectInset(v.bounds, 1.5, 1.5)].CGPath;
    ring.fillColor = UIColor.clearColor.CGColor;
    ring.strokeColor = UIColor.blackColor.CGColor;
    ring.lineWidth = 3;
    g.mask = ring;
    [v.layer addSublayer:g];
    UIView *dot = [[UIView alloc] initWithFrame:CGRectInset(v.bounds, 5, 5)];
    dot.backgroundColor = c;
    dot.layer.cornerRadius = 10;
    dot.userInteractionEnabled = NO;
    [v addSubview:dot];
    return v;
}

static UIImage *AACRowIconKeep(NSString *sym, UIColor *tint, BOOL keepTint) {
    if (!AACIconStyleIOS()) {   // Icon màu: Phosphor đặc, màu ngẫu nhiên theo tên (giữ màu riêng nếu có)
        NSString *ph = AACPhosphorFor(sym);
        UIImage *pi = ph ? AACPhosphorImage(ph, 26, 23, keepTint ? tint : AACIconRandomColor(sym)) : nil;
        if (pi) return pi;
    }
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:17 weight:UIImageSymbolWeightRegular];
    UIImage *img = [UIImage systemImageNamed:sym withConfiguration:cfg] ?: [UIImage systemImageNamed:@"circle" withConfiguration:cfg];
    img = [img imageWithTintColor:tint renderingMode:UIImageRenderingModeAlwaysOriginal];
    // Khung cố định 26pt để chữ các dòng thẳng hàng.
    UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(26, 26)];
    return [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        CGSize s = img.size;
        [img drawInRect:CGRectMake((26 - s.width) / 2, (26 - s.height) / 2, s.width, s.height)];
    }];
}
static UIImage *AACRowIcon(NSString *sym, UIColor *tint) {
    return AACRowIconKeep(sym, tint, tint == UIColor.systemRedColor);
}

// Biểu tượng giữ đúng màu đã chọn (màu nhấn không tô đè lên).
static UIImage *AACRowIconFixed(NSString *sym, UIColor *tint) {
    gTintBypass = YES;
    UIImage *im = AACRowIconKeep(sym, tint, YES);
    UIImage *o = [im imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    gTintBypass = NO;
    if (o) objc_setAssociatedObject(o, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return o ?: im;
}

@interface AACTouchVC : AACBaseTableVC <UIColorPickerViewControllerDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate>
@property (nonatomic) NSInteger aacColorTarget;   // 1 màu cảm ứng · 2 màu viền · 3/4 màu theo vệt · 5 màu đường vuốt
@end

@implementation AACTouchVC

- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = AACL(@"Hiển thị chạm");
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 56;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.tableView reloadData];
}

// Mã mục: 0 chung · 1 màu · 2 tinh chỉnh · 3 hiệu ứng · 4 theo vệt · 5 đường vuốt nhanh · 6 hình ảnh · 7 emoji & văn bản
//         8 tuỳ chọn hình ảnh · 9 khôi phục. Mục 4, 5, 8 chỉ hiện khi hiệu ứng tương ứng đang bật (giống Touch-Viz).
- (NSArray<NSNumber *> *)aacSecs {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    NSMutableArray *a = [@[@0, @1, @2, @3] mutableCopy];
    if ([d boolForKey:kTouchTrackKey]) [a addObject:@4];
    if ([d boolForKey:kTouchQuickKey]) [a addObject:@5];
    [a addObjectsFromArray:@[@6, @7]];
    if ([d boolForKey:kTouchUseImgKey] || [d boolForKey:kTouchUseEmojiKey] || [d boolForKey:kTouchUseTextKey]) [a addObject:@8];
    [a addObject:@9];
    return a;
}
- (NSInteger)aacSec:(NSInteger)s { NSArray *a = [self aacSecs]; return s < (NSInteger)a.count ? [a[s] integerValue] : 9; }
- (NSInteger)aacIndexOf:(NSInteger)sid { NSUInteger i = [[self aacSecs] indexOfObject:@(sid)]; return i == NSNotFound ? -1 : (NSInteger)i; }
- (BOOL)aacHasImage { return [NSFileManager.defaultManager fileExistsAtPath:AACTouchImagePath()]; }

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return (NSInteger)[self aacSecs].count; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s {
    switch ([self aacSec:s]) {
        case 0: case 1: case 5: case 8: return 2;
        case 2: return 6;
        case 3: return 4;
        case 4: return 3;
        case 6: return [self aacHasImage] ? 3 : 2;
        case 7: return 4;
        default: return 1;
    }
}

- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s {
    switch ([self aacSec:s]) {
        case 1: return AACL(@"Màu sắc");
        case 2: return AACL(@"Tinh chỉnh");
        case 3: return AACL(@"Hiệu ứng");
        case 4: return AACL(@"Hiệu ứng theo vệt");
        case 5: return AACL(@"Đường vuốt nhanh");
        case 6: return AACL(@"Hình ảnh");
        case 7: return AACL(@"Emoji & văn bản");
        case 8: return AACL(@"Tuỳ chọn hình ảnh");
        default: return nil;
    }
}

- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s {
    NSInteger id_ = [self aacSec:s];
    if (id_ == 2) return AACL(@"Dấu chấm trên thước là giá trị mặc định: kéo qua sẽ rung nhẹ, đến gần sẽ tự hút vào. Chạm hai lần vào thước để về mặc định.");
    if (id_ == 9) return AACL(@"Một số hiệu ứng viết lại theo Touch-Viz của OwnGoal Studio (giấy phép MIT), dựa trên LNTouchVisualizer của @LeoNatan (giấy phép MIT).");
    return nil;
}

- (UITableViewCell *)aacSwitchCell:(NSString *)title sub:(NSString *)sub icon:(NSString *)icon key:(NSString *)key {
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:(sub ? UITableViewCellStyleSubtitle : UITableViewCellStyleDefault) reuseIdentifier:nil];
    c.tag = sub ? 9002 : 0;
    c.selectionStyle = UITableViewCellSelectionStyleNone;
    c.imageView.image = AACRowIcon(icon, AACLavender());
    c.textLabel.text = title;
    c.detailTextLabel.text = sub;
    UISwitch *sw = [UISwitch new];
    sw.on = [NSUserDefaults.standardUserDefaults boolForKey:key];
    objc_setAssociatedObject(sw, kAACSlKey, key, OBJC_ASSOCIATION_COPY_NONATOMIC);
    [sw addTarget:self action:@selector(aacSwitched:) forControlEvents:UIControlEventValueChanged];
    c.accessoryView = sw;
    return c;
}

// Một ô thước chỉnh: giá trị lưu = giá trị hiển thị × mul
- (UITableViewCell *)aacRulerCell:(NSString *)title key:(NSString *)key min:(CGFloat)mn max:(CGFloat)mx step:(CGFloat)st def:(CGFloat)def
                              mul:(CGFloat)mul fmt:(NSString *)fmt {
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    c.tag = 9001;
    c.selectionStyle = UITableViewCellSelectionStyleNone;
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    CGFloat cur = [d objectForKey:key] ? [d doubleForKey:key] / mul : def;
    if (cur < mn - 1e-6 || cur > mx + 1e-6) cur = def;
    NSString *f = [fmt copy];
    AACRulerRow *row = [[AACRulerRow alloc] initWithTitle:title min:mn max:mx step:st def:def value:cur
                                                   format:^NSString *(CGFloat v) { return [NSString stringWithFormat:f, v]; }];
    objc_setAssociatedObject(row.ruler, kAACSlKey, key, OBJC_ASSOCIATION_COPY_NONATOMIC);
    objc_setAssociatedObject(row.ruler, kAACSlFmt, @(mul), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [row.ruler addTarget:self action:@selector(aacRuled:) forControlEvents:UIControlEventValueChanged];
    AACRulerInCell(c, row);
    return c;
}

- (UITableViewCell *)aacColorCell:(NSString *)title icon:(NSString *)icon color:(UIColor *)col {
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    c.imageView.image = AACRowIcon(icon, AACLavender());
    c.textLabel.text = title;
    c.accessoryView = AACColorWell(col);
    return c;
}

- (UITableViewCell *)aacActionCell:(NSString *)title icon:(NSString *)icon red:(BOOL)red {
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    UIColor *col = red ? UIColor.systemRedColor : AACLavender();
    c.imageView.image = AACRowIcon(icon, red ? UIColor.systemRedColor : AACLavender());
    c.textLabel.text = title;
    c.textLabel.textColor = col;
    return c;
}

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    NSInteger s = [self aacSec:ip.section], r = ip.row;
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    switch (s) {
        case 0:
            return r == 0 ? [self aacSwitchCell:AACL(@"Bật") sub:nil icon:@"power" key:kTouchOnKey]
                          : [self aacSwitchCell:AACL(@"Hiển thị chế độ ghi màn hình") sub:AACL(@"Hiển thị báo cảm ứng trong quá trình ghi màn hình") icon:@"record.circle" key:kTouchRecKey];
        case 1:
            return r == 0 ? [self aacColorCell:AACL(@"Màu cảm ứng") icon:@"hand.point.up.left" color:AACTouchColorGet(kTouchFillKey, AACTouchDefFill())]
                          : [self aacColorCell:AACL(@"Màu viền") icon:@"circle" color:AACTouchColorGet(kTouchBorderKey, AACTouchDefBorder())];
        case 2:
            switch (r) {
                case 0: return [self aacRulerCell:AACL(@"Độ mờ") key:kTouchAlphaKey min:0 max:100 step:1 def:100 mul:0.01 fmt:@"%.0f%%"];
                case 1: return [self aacRulerCell:AACL(@"Kích thước cảm ứng") key:kTouchSizeKey min:20 max:100 step:1 def:40 mul:1 fmt:@"%.0f pt"];
                case 2: return [self aacRulerCell:AACL(@"Độ rộng viền") key:kTouchBorderWKey min:0 max:10 step:0.1 def:3 mul:1 fmt:@"%.1f pt"];
                case 3: return [self aacRulerCell:AACL(@"Bán kính góc") key:kTouchCornerKey min:0 max:50 step:1 def:20 mul:1 fmt:@"%.0f pt"];
                case 4: return [self aacRulerCell:AACL(@"Thời gian hoạt ảnh") key:kTouchDurKey min:0.1 max:3 step:0.05 def:0.30 mul:1 fmt:@"%.2f s"];
                default: return [self aacRulerCell:AACL(@"Tỉ lệ khi nhấc tay") key:kTouchLiftKey min:1 max:5 step:0.1 def:1.5 mul:1 fmt:@"%.1f x"];
            }
        case 3:
            switch (r) {
                case 0: return [self aacSwitchCell:AACL(@"Theo vệt") sub:AACL(@"Để lại các bản sao thu nhỏ dần dọc đường ngón tay đi qua") icon:@"circle.hexagonpath" key:kTouchTrackKey];
                case 1: return [self aacSwitchCell:AACL(@"Đường vuốt nhanh") sub:AACL(@"Vẽ vệt liền hình sao chổi, thon dần sau ngón tay") icon:@"scribble.variable" key:kTouchQuickKey];
                case 2: return [self aacSwitchCell:AACL(@"Biến hình") sub:AACL(@"Điểm chạm co giãn theo ngón tay, nảy trở lại và phập phồng khi giữ") icon:@"drop" key:kTouchMorphKey];
                default: return [self aacSwitchCell:AACL(@"Sao chổi") sub:AACL(@"Để lại vệt mờ dần sau ngón tay như sao băng") icon:@"sparkles" key:kTouchCometKey];
            }
        case 4:
            if (r == 0) return [self aacColorCell:AACL(@"Màu tô") icon:@"paintpalette" color:AACTouchColorGet(kTouchTrackFillKey, AACTouchDefTrackFill())];
            if (r == 1) return [self aacColorCell:AACL(@"Màu viền") icon:@"circle" color:AACTouchColorGet(kTouchTrackBorderKey, AACTouchDefTrackBorder())];
            return [self aacActionCell:AACL(@"Dùng màu gợi ý") icon:@"doc.on.doc" red:NO];
        case 5:
            if (r == 0) return [self aacColorCell:AACL(@"Màu tô") icon:@"paintpalette" color:AACTouchColorGet(kTouchQuickFillKey, AACTouchDefQuick())];
            return [self aacActionCell:AACL(@"Dùng màu gợi ý") icon:@"doc.on.doc" red:NO];
        case 6: {
            if (r == 0) return [self aacSwitchCell:AACL(@"Dùng hình ảnh") sub:AACL(@"Hiển thị hình ảnh của bạn thay cho điểm chạm. Biến hình không áp dụng cho hình ảnh") icon:@"photo" key:kTouchUseImgKey];
            if (r == 2) return [self aacActionCell:AACL(@"Xoá hình ảnh") icon:@"trash" red:YES];
            UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
            c.imageView.image = AACRowIcon(@"photo.on.rectangle", AACLavender());
            UIImage *cur = [self aacHasImage] ? [UIImage imageWithContentsOfFile:AACTouchImagePath()] : nil;
            c.textLabel.text = cur ? AACL(@"Thay đổi hình ảnh") : AACL(@"Chọn hình ảnh");
            if (cur) {
                UIImageView *iv = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 30, 30)];
                iv.image = cur;
                iv.contentMode = UIViewContentModeScaleAspectFit;
                c.accessoryView = iv;
            } else {
                UIImageView *iv = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"plus.circle"]];
                iv.tintColor = UIColor.tertiaryLabelColor;
                c.accessoryView = iv;
            }
            return c;
        }
        case 7: {
            if (r == 0) return [self aacSwitchCell:AACL(@"Dùng emoji") sub:AACL(@"Hiển thị emoji thay cho điểm chạm") icon:@"face.smiling" key:kTouchUseEmojiKey];
            if (r == 2) return [self aacSwitchCell:AACL(@"Dùng văn bản") sub:AACL(@"Hiển thị chữ bạn nhập thay cho điểm chạm. Màu chữ theo Màu cảm ứng") icon:@"textformat" key:kTouchUseTextKey];
            UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
            if (r == 1) {
                c.imageView.image = AACRowIcon(@"square.grid.2x2", AACLavender());
                c.textLabel.text = AACL(@"Chọn emoji");
                NSString *e = [d stringForKey:kTouchEmojiKey];
                c.accessoryView = AACChevronAccessory(e.length ? e : @"👆");
            } else {
                c.imageView.image = AACRowIcon(@"character.cursor.ibeam", AACLavender());
                c.textLabel.text = AACL(@"Nhập văn bản");
                NSString *t = [d stringForKey:kTouchTextKey];
                c.accessoryView = AACChevronAccessory(t.length ? t : AACL(@"Chưa có"));
            }
            return c;
        }
        case 8:
            if (r == 0) return [self aacSwitchCell:AACL(@"Tự động xoay") sub:AACL(@"Tự xoay hình ảnh theo hướng ngón tay di chuyển") icon:@"arrow.triangle.2.circlepath" key:kTouchRotateKey];
            return [self aacActionCell:AACL(@"Dùng màu trong suốt") icon:@"circle.dashed" red:NO];
        default: {
            UITableViewCell *c = [self aacActionCell:AACL(@"Khôi phục cài đặt về mặc định") icon:@"trash" red:YES];
            return c;
        }
    }
}

- (void)aacPickColor:(NSInteger)target current:(UIColor *)cur {
    self.aacColorTarget = target;
    UIColorPickerViewController *p = [UIColorPickerViewController new];
    p.delegate = self;
    p.supportsAlpha = YES;
    p.selectedColor = cur;
    [self presentViewController:p animated:YES completion:nil];
}

- (void)aacDone {
    AACTouchReload();
    [[UINotificationFeedbackGenerator new] notificationOccurred:UINotificationFeedbackTypeSuccess];
    [self.tableView reloadData];
}

// Màu trung bình của ảnh (cho "Dùng màu gợi ý" của Đường vuốt nhanh khi đang dùng hình ảnh)
static UIColor *AACAverageColor(UIImage *img) {
    if (!img) return nil;
    uint8_t px[4] = {0};
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(px, 1, 1, 8, 4, cs, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
    CGColorSpaceRelease(cs);
    if (!ctx) return nil;
    CGContextSetInterpolationQuality(ctx, kCGInterpolationMedium);
    UIGraphicsPushContext(ctx);
    [img drawInRect:CGRectMake(0, 0, 1, 1)];
    UIGraphicsPopContext();
    CGContextRelease(ctx);
    if (px[3] == 0) return nil;
    CGFloat a = px[3] / 255.0;
    return [UIColor colorWithRed:px[0] / 255.0 / a green:px[1] / 255.0 / a blue:px[2] / 255.0 / a alpha:a];
}

- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    NSInteger s = [self aacSec:ip.section], r = ip.row;
    UIColor *fill = AACTouchColorGet(kTouchFillKey, AACTouchDefFill()), *border = AACTouchColorGet(kTouchBorderKey, AACTouchDefBorder());
    if (s == 1) {
        [self aacPickColor:(r == 0 ? 1 : 2) current:(r == 0 ? fill : border)];
    } else if (s == 4) {
        if (r == 0) [self aacPickColor:3 current:AACTouchColorGet(kTouchTrackFillKey, AACTouchDefTrackFill())];
        else if (r == 1) [self aacPickColor:4 current:AACTouchColorGet(kTouchTrackBorderKey, AACTouchDefTrackBorder())];
        else {
            AACTouchColorSet(kTouchTrackFillKey, AACTouchFade(fill, 0.4));
            AACTouchColorSet(kTouchTrackBorderKey, AACTouchFade(border, 0.4));
            [self aacDone];
        }
    } else if (s == 5) {
        if (r == 0) [self aacPickColor:5 current:AACTouchColorGet(kTouchQuickFillKey, AACTouchDefQuick())];
        else {
            UIImage *img = [NSUserDefaults.standardUserDefaults boolForKey:kTouchUseImgKey] && [self aacHasImage] ? [UIImage imageWithContentsOfFile:AACTouchImagePath()] : nil;
            UIColor *avg = img ? AACAverageColor(img) : nil;
            AACTouchColorSet(kTouchQuickFillKey, avg ?: fill);
            [self aacDone];
        }
    } else if (s == 6 && r == 1) {
        if (![UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypePhotoLibrary]) return;
        UIImagePickerController *p = [UIImagePickerController new];
        p.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
        p.delegate = self;
        [self presentViewController:p animated:YES completion:nil];
    } else if (s == 6 && r == 2) {
        [NSFileManager.defaultManager removeItemAtPath:AACTouchImagePath() error:nil];
        [NSUserDefaults.standardUserDefaults setBool:NO forKey:kTouchUseImgKey];
        [self aacDone];
    } else if (s == 7 && r == 1) {
        [self.navigationController pushViewController:[AACEmojiVC new] animated:YES];
    } else if (s == 7 && r == 3) {
        [self aacAskText];
    } else if (s == 8 && r == 1) {
        UIColor *clear = [UIColor colorWithRed:0 green:0 blue:0 alpha:0];
        for (NSString *k in @[kTouchFillKey, kTouchBorderKey, kTouchTrackFillKey, kTouchTrackBorderKey]) AACTouchColorSet(k, clear);
        [self aacDone];
    } else if (s == 9) {
        UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Khôi phục cài đặt về mặc định")
            message:AACL(@"Bạn có chắc muốn đặt lại tất cả cài đặt hiển thị chạm về mặc định?") preferredStyle:UIAlertControllerStyleAlert];
        __weak typeof(self) ws = self;
        [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Huỷ") style:UIAlertActionStyleCancel handler:nil]];
        [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Khôi phục") style:UIAlertActionStyleDestructive handler:^(UIAlertAction *a) {
            NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
            for (NSString *k in @[kTouchRecKey, kTouchMorphKey, kTouchCometKey, kTouchUseImgKey, kTouchDurKey, kTouchSizeKey,
                                  kTouchCornerKey, kTouchBorderWKey, kTouchFillKey, kTouchBorderKey,
                                  kTouchUseEmojiKey, kTouchEmojiKey, kTouchUseTextKey, kTouchTextKey,
                                  kTouchAlphaKey, kTouchLiftKey, kTouchTrackKey, kTouchTrackFillKey, kTouchTrackBorderKey,
                                  kTouchQuickKey, kTouchQuickFillKey, kTouchRotateKey]) [d removeObjectForKey:k];
            [NSFileManager.defaultManager removeItemAtPath:AACTouchImagePath() error:nil];
            AACTouchReload();
            [ws.tableView reloadData];
        }]];
        [self presentViewController:ac animated:YES completion:nil];
    }
}

- (void)aacReloadSoon {
    __weak typeof(self) ws = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [ws.tableView reloadData];
    });
}

// Ảnh / emoji / văn bản: chỉ một kiểu được bật cùng lúc.
- (void)aacExclusive:(NSString *)key {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    for (NSString *k in @[kTouchUseImgKey, kTouchUseEmojiKey, kTouchUseTextKey])
        if (![k isEqualToString:key]) [d setBool:NO forKey:k];
}

- (void)aacAskText {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Nhập văn bản")
        message:AACL(@"Chữ hiện tại vị trí chạm (tối đa 24 ký tự).") preferredStyle:UIAlertControllerStyleAlert];
    [ac addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.text = [NSUserDefaults.standardUserDefaults stringForKey:kTouchTextKey];
        tf.placeholder = AACL(@"Ví dụ: Chạm");
        tf.clearButtonMode = UITextFieldViewModeWhileEditing;
    }];
    __weak typeof(self) ws = self;
    __weak UIAlertController *wac = ac;
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Huỷ") style:UIAlertActionStyleCancel handler:^(UIAlertAction *a) { [ws.tableView reloadData]; }]];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Lưu") style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        NSString *t = [wac.textFields.firstObject.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
        NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
        if (t.length > 24) t = [t substringWithRange:[t rangeOfComposedCharacterSequencesForRange:NSMakeRange(0, 24)]];
        if (t.length) {
            [d setObject:t forKey:kTouchTextKey];
            [d setBool:YES forKey:kTouchUseTextKey];
            [d setBool:NO forKey:kTouchUseImgKey];
            [d setBool:NO forKey:kTouchUseEmojiKey];
        } else {
            [d removeObjectForKey:kTouchTextKey];
            [d setBool:NO forKey:kTouchUseTextKey];
        }
        AACTouchReload();
        [ws.tableView reloadData];
    }]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)aacSwitched:(UISwitch *)sw {
    NSString *key = objc_getAssociatedObject(sw, kAACSlKey);
    if (!key.length) return;
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d setBool:sw.isOn forKey:key];
    BOOL media = [key isEqualToString:kTouchUseImgKey] || [key isEqualToString:kTouchUseEmojiKey] || [key isEqualToString:kTouchUseTextKey];
    if (sw.isOn && media) [self aacExclusive:key];
    // Bật/tắt các mục làm hiện/ẩn phần tuỳ chọn đi kèm
    if (media || [key isEqualToString:kTouchTrackKey] || [key isEqualToString:kTouchQuickKey]) [self aacReloadSoon];
    if ([key isEqualToString:kTouchUseTextKey] && sw.isOn && ![d stringForKey:kTouchTextKey].length) {
        AACTouchReload();
        [self aacAskText];
        return;
    }
    AACTouchReload();
    if (([key isEqualToString:kTouchOnKey] || [key isEqualToString:kTouchQuickKey]) && !sw.isOn) AACTouchClearAll();
    // "Dùng hình ảnh" khi chưa có ảnh: mở thư viện ảnh luôn.
    if ([key isEqualToString:kTouchUseImgKey] && sw.isOn && ![self aacHasImage]) {
        NSInteger sec = [self aacIndexOf:6];
        if (sec >= 0) [self tableView:self.tableView didSelectRowAtIndexPath:[NSIndexPath indexPathForRow:1 inSection:sec]];
    }
}

- (void)aacRuled:(AACRulerSlider *)rl {
    NSString *key = objc_getAssociatedObject(rl, kAACSlKey);
    CGFloat mul = [objc_getAssociatedObject(rl, kAACSlFmt) doubleValue];
    if (!key.length || mul <= 0) return;
    [NSUserDefaults.standardUserDefaults setDouble:rl.value * mul forKey:key];
    AACTouchReload();
}

- (void)aacSaveColor:(UIColor *)c {
    if (!c || !self.aacColorTarget) return;
    NSArray *keys = @[kTouchFillKey, kTouchBorderKey, kTouchTrackFillKey, kTouchTrackBorderKey, kTouchQuickFillKey];
    NSInteger i = self.aacColorTarget - 1;
    if (i < 0 || i >= (NSInteger)keys.count) return;
    AACTouchColorSet(keys[i], c);
    AACTouchReload();
    [self.tableView reloadData];
}

- (void)colorPickerViewControllerDidSelectColor:(UIColorPickerViewController *)vc { [self aacSaveColor:vc.selectedColor]; }
- (void)colorPickerViewControllerDidFinish:(UIColorPickerViewController *)vc { [self aacSaveColor:vc.selectedColor]; }

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<UIImagePickerControllerInfoKey, id> *)info {
    UIImage *img = info[UIImagePickerControllerEditedImage] ?: info[UIImagePickerControllerOriginalImage];
    if (img) {
        CGFloat sc = MIN(1, 240 / MAX(img.size.width, img.size.height));
        CGSize sz = CGSizeMake(MAX(1, round(img.size.width * sc)), MAX(1, round(img.size.height * sc)));
        UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:sz];
        UIImage *small = [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) { [img drawInRect:CGRectMake(0, 0, sz.width, sz.height)]; }];
        NSData *png = UIImagePNGRepresentation(small);
        if (png && [png writeToFile:AACTouchImagePath() atomically:YES]) {
            [NSUserDefaults.standardUserDefaults setBool:YES forKey:kTouchUseImgKey];
            [self aacExclusive:kTouchUseImgKey];
            AACTouchReload();
        }
    }
    [picker dismissViewControllerAnimated:YES completion:nil];
    [self.tableView reloadData];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
    [self.tableView reloadData];
}

@end

// ==== Tác giả & Donate
static void AACOpenURL(NSString *s) {
    NSURL *u = [NSURL URLWithString:s];
    if (u) [UIApplication.sharedApplication openURL:u options:@{} completionHandler:nil];
}

static void AACCopyToast(UIViewController *vc, NSString *text) {
    UIPasteboard.generalPasteboard.string = text;
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Đã sao chép") message:text preferredStyle:UIAlertControllerStyleAlert];
    [vc presentViewController:ac animated:YES completion:^{
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.9 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [ac dismissViewControllerAnimated:YES completion:nil];
        });
    }];
}

// Thẻ đầu trang: ảnh tròn chữ cái + tên + mô tả.
static UIImage *AACAuthorAvatar(void) {
    static UIImage *img;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSString *b64 =
    @"/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBQYFBAYGBQYHBwYIChAKCgkJChQODwwQFxQYGBcUFhYaHSUfGhsjHBYWICwgIyYnKSopGR8tMC0oMCUoKSj/"
    @"2wBDAQcHBwoIChMKChMoGhYaKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCj/wAARCADwAPADASIAAhEBAxEB/8QA"
    @"HAAAAgIDAQEAAAAAAAAAAAAABAUDBgECBwAI/8QAPRAAAgECBQIEAwYEBQUAAwAAAQIDBBEABRIhMRNBBiJRYRRxgQcjMpGhsRVCwfBSYtHh8QgkM0NyFoKj"
    @"/8QAGAEBAQEBAQAAAAAAAAAAAAAAAAECAwT/xAAhEQEBAAIDAAIDAQEAAAAAAAAAAQIRAyExEkEiMmETUf/aAAwDAQACEQMRAD8A+anT1xC69zhnMmpdhvgN"
    @"189iMBYvCCtWwSUShjIW1ppNuOQfa3Pywxr4ZYtIUWXZhfY24Nh64rmV1v8ACTHVHzMHB0k8juPyvi/zVNG1IohZemV6iMwvt23/AKYxlGlVakEyIoBUsbHq"
    @"OFt74WVNAom8mplIup53w2ztwjkrpVW7dz/thLPmATRpawVrgWuVH+uMzZQultLBNpOSDufriakjWqWp0EkooIBFrWPGAXrE0yKAQG329ffG2WVwpqrVc6CN"
    @"LbfrjqyLpx5e+GNNwCMQzICerCdSNvtiSmPa5xQzgawIPfGKCI1OcUcC8yzxxj6sBjRL6dsO/s6pDXeP8jhC3HxSyH5Ldj+2Jb0sm6+t1XRTkdgthgGBb0TN"
    @"/mvg+c6aZvlbEKpahYDuMeaPZQNSu1/bFD8bJejlY9gcdAqRaHfnFC8eN08pmItqtxiwcEzF+jFUyE/hBxSh5d7C36nFl8UTmPL2A5kcD+uKmJC/O2O0ebkv"
    @"adiGHBxldmBAI7DEQv2xk6vXbGmD3L5VaXSXCFv5mNhhrDOOoqse9rg9sVFJ2jYFTxxhlTZhfQJFJPF8VLFq4BLtcm4upscaq+xO62wBBUwydMKzqO+/Jwak"
    @"oKsvkCkH5n0GCJdwhJO52A5xlJPvBruAt/rj1HK4SULJYkaWtvt/TGAtxtYfzWG+KCIH0GOQG7BrENw3tYYlTW4IOkAG9h+ZwErIWBZy2q+ymxU9r49HIytY"
    @"2udgR2HrjNi7HxSEoVBIcnUCp2Ha37Y2TW5AB0hiVvew29cBUgZ+qUZdKbkM1jYe+JKectIPPGpsWu7aRtv+eJo2pf4tgpJ9sCTkISSNhzix5QiJLJHbZhcX"
    @"9sV/xROhrTFEBdR5yO5wlUpqZ2ma7cDgemNqetnhI0StYdibjA/OMgYqC5K2eQlmc6jyfXA7SMwsxxr8sZtgNceGxvjOPYAmkqpadrxMbdx2OHuWSCpIMQu3"
    @"de4xWbd8TUtTLSzrLC2llOAuYBHO3tjof2C0gqPHjTMt/hqR3B9CxC/1OKLSVdPm2XJNGAtQraZF7jb9sda/6fKLp5rm9Qe0UafmxP8ATGc7rFvjm8o7bXnT"
    @"SP8ATEkY1Uw9xgXOpNGWzP7jBGXyCSjjJP8ALjhHqQ1KWjJOOSfadXrHTNEDudsdWzusjgoZGJtYE4+b/GeavmOYSf4QbDGsZ2v05n4sm1TwwjhVLH6/8YQ+"
    @"UgaL373wy8StbN5A240rb8sLA1jtYjHaPJl63ViBzvjdWuMRsrMA1rXxqpI2xWU5G21j8seRiNjziFHIPF8T6ja42OAnScp+C598HwV5WwY3sfnhWrEtdRY8"
    @"Y8FK77X9MEWimrxYWJBPvgxKlWICjb0B4xUIHZT5r8cA4JhqJF5BucUWsOrx2C2JuNQ74302CRjSG06TzvbvhFDWOmm722BABvg6CtjWzMSLbsx/pgg5Bdzu"
    @"vFgb2H5Y11ESXTe/l47Y1ikiYhb6l7YlC3Dea978C9sUJJZDTSs/BS+KhNI00ryObsxJOLDm9QI4St7u/GK4BjEarwxnGVUsbAYk6JBIPIxUR48BviQRNfbG"
    @"6U7tuBceuAhxjBBpz2ONvhza4wA2PW2wT8Oe9hb9cbLTknjkXwGcmrGocwjkJIQmzj1GPqH7CNLU+azIQVYxAEd9mx8sPFZiOdu2PoP/AKYa1jBndDKSXQwz"
    @"L8jqB/pjHJ+rrxfs7Z4jktlJA7tbE+WSf9kAOwxFmMRqKbp89x88eolMMIVubb44zx6ap/i2rnkppqeG7HcbY5VmmTTU1MaiZSAfXHbMxgHxc0hA3OKZ4/VD"
    @"kTsvINvljWPSvmzxSD/Fibcxr/XCoRs1ja2LR4hpy2idVuU8h+XbClYmkBLW9hjtPHiznYJadreYkYmSlRkJLm/b0waYPKEG+JRCCgBAuovvisl6Ut1DbW+e"
    @"N0i7Ku3vgrydQKQQLfrgyOmVEDE3vuB/TALwgH04t64z0rHzDc774YdK506Lb8jGjIQSmgWb+Y4oDKC+2+MW2Nhzg6ZY13jvYdud8QOGfhSb4AZbg2XnGysw"
    @"O/rucSSoFOxtiJgVNztqxARHVmNxuw9LcYZxZk43jGmyhSNVr++EaAs1uxG2JtNgd729MXYTVU7TyFnNz+2I0TUdsbwwPIdlv3sMN8rymWpkUMoSMnk4mgAk"
    @"J0npqSByecTRQXO1z3tiyR5AyhbMTf02NsGtk7qkY6aBNQ8xGlrepxLdLIqwpAHAPJ4tic0RSNW2Kng8X3w7+HCt1EiGuNgp1jnf0xk07MXCpso2GrZT3Pti"
    @"fI0USU0apGFYsSP5hYX9MRtTg7W0va49LYc1FNGkcaPKZHkYAoq7D6+t+2I56WaAGN00uOBbcAb4uzRS0BjZUIBa9rpviRKaRpZBIRGwF108Wwf0w2spGCt7"
    @"7Nc6LdsZeEDpGOxTTp0jnnbDaEqxrE9yfMoJXy3v7Y6z/wBMBeTxRneonStEo/8A6DHNpKaRXKlS6B7E/wCEcY7p/wBN+QNQ5Zmmbyq16yQQx3Frol7n6sf0"
    @"xnkv4unFN5Ov1NxACNgp3xBKSVsPxWuMGVCf9tITwR/XAcA1S+oGOM8eqlFRIZpGHF1sfnil+JomqMuqYRclBcjF+zSnENb5dgwvhDW5a9VWyxxW0VKc/pjU"
    @"WPnavg1xzRnggjCSjoZJWawJNr8fni+eOMqXJc4NKj67DzH0PphNTRpTsJkBUobgepP9MdY8vLCRqRr6m8otqW3NsayU7aUdUujHe/8AXD2rgaICbgk32F7/"
    @"APGFEwmgaeID7ki5tuT7Y05NI6QOqvqChTfUR+mCo6aHWVlvtaxH74nSnWanFOpKK5W7d/r+2JqzLqugg1Rw61lFzvdlH99sAmzGNogXhLFCbD1GJ6eHqQxi"
    @"e5JHl7YnRQ56MvluC2hsSxi0jiQCONRpW/JwC4RELrjW5A81u2I1UKgbYemGaoKZzI99A5HqMR1cSEByA6yMCr24HNsNhOELhb7d7fPHnRVLLuSCPMe3sMFs"
    @"luo0enY7hRzfHjEAqixbY3+d+MTa6BinNgzEnvfi+JjEDpWwF+MTMhdYgw8oG+/FsSrHcOxsXXcHtb2xQfQeFRGpMjosigl9YIHNgBfuTti4QZQtKtOzJHpV"
    @"DqYNsQV2KnsQbi2M0sVOYqerV2MjtZBrDLLp5IN99wQTYb+uGEcrtmnwgAeElm6bWKi/a573IOJsQUuWJHFTJIXRFRn6ikqSeVB97c4GkpBWVLxTXMJYydO5"
    @"Bft81F+3cYPKiKEzrIJm1WOkagt78DkbX5wY9NF0FamrqeQFAXiUHVGLXEbG1uObHAVeaihLpLGFqbNZ1jJQH/8AY++FDa1zEK6Ko6bFioOnVe4Uk4t9K3xN"
    @"Eixo/wAPImrp6QBGt7Htcn2wuzmnWE3QpOioEcMCrWB2vbvjNiyq+IVQOjO7nUSApsx37f6+2NYtVV1tY6ksLFSSPxG9x5u7W7YOinpkHxaQyVFKQU6SeQm5"
    @"uCD2H74jqFKrKsJVY2ACGM7vf+YD1H54ypTVJGZFZVKxFwjb+W/Fv82JZqJwJIrRmP8ACzBSCpHOx/fDNYkmiKsi/ERhZIo97PZd2udhb1POMzB5ahviHldw"
    @"ty49dO+/Nu2GzRK6kmRqcMDYAK2/Hqe+PqvwLQLlnhTKaRR/46WPVta7EaifzJx80pD1lVAG1zMI00AsCSLC9v3x9XZVCYqaGNt9CKp+gt/TGc7t24Z7Utfc"
    @"U4VeWYDAdIw+ImB5UYPkXq1SXvZAWOFOVMJcwrQOB3xmOiPxLKqQU0441aDiHKgGEBH/AK1O+I8711dBU0ka+dB1FPyxJk0yrlgKoWmI39Bir9OA/aI/V8Q1"
    @"hO5EhGFtCqzUqOVDMqlW1ED2HPzGHH2g0ctN4hqOsttbax8jhVkqRMJVZQWuBY8WOO2LhzQKsbGdzKweyW0rwQO9u+B4AkjzQtsStiSNyCbj5c4c1lPHEIXK"
    @"s073WBRsSB/Mw9L7YGEAch0KrTMSjs4/Exv+WNOBbAdBCG7hGKHVbzD3wXRz1TVk0RcGORdaKwOrTbcD3xrFlsb1KdEMIIhqUMCdRIO/viPOkeljjq6QFgQE"
    @"ZF/GpPfAa0WXCevkKOzKv3ks0gsw/wAoHtgWodpMzqaSDdVGrUTYg++D8tdljqkUAOyaWZj5r83scKaJIx8RJEGDG6O7G5PYkeuINp5I62llpZpEEinYrySO"
    @"2NqGIwJBHJ5oHPfex98ZGUrTqSNmlOpG/wAIHv74jkqo6PXAJRraxbSO3cfriK0qYmjqVMYVTqO/Yn0xioVah1eDyC1mb5c2xLTTB3EAN3hDENbZgfb1AOJV"
    @"UIulD92xFgo3N8BD8OvWBiUkqLsSOdrYjMeo65N72sBvq9QMGBXcXEnkPlYgEkAbbfPG0BAAMiiFW/8AECNR24OGxfTB8OYlMDlEQagQo1X3uSP83PpiaqcD"
    @"M3DhuszqxQtpSPuQo5J259BjIkepicGyxWMZaUhLve4sb7jtv+uIKKtZaWSSvRZEhYiORWsdZPJBF9NtidjfjFBNLPGKwR1HRilkVmGhNTEEbFm7b4zl0tVl"
    @"dJUDK5xHOytG7xxBnjU2HlJ2BB784hqap3ohN0zFFBuwgvqYluD6jjtxfBGWU1XXZ08lVRp0xeXQkutUU/ztwo37YAGNlqZUpYoJIjDCS+mXW8Kruzg+rWxt"
    @"IKWXLVeSHrgSoonUAsBubeure1zxiQT0OUJ8e9HHNWyBkESTdQ6RcXOk3A9r4X5hEkVJVRwwB3hplllhiYkatgoYd+fX3PGADr44oKZAriMveEFtwzE7jfvh"
    @"XM0RqpZxFGFQgq+rSqkfv639sWOgDywU1DJGpWnV5WAjEQuRuFJ/GQB++FeZp0A0cJNShCyMojv0w1yAL8n1PbHOxYD6UQjnVHKxSBRdtnsRcHc/pxgdkliR"
    @"2iMjyx2i6jtbWG3F79sSRtA1LUwz+eIKrK7C4JF7WI+uNYo5C6RSSgSaFkfUdWsnhifX2xFPfB9JJVeJ8lpVbRNJUo76B5RGCSyjvc6SL4+noBZfTHBvscpR"
    @"L4whlZLrDSyMu34TcC+3/wBH88d4LosDNfgXtjN9d+PqbaxuNE7j33xXPD76qmpPdm3w/qbRZXO42HT5xVvDsl5rp+Etv74On0bxlI6uclLkISR7WwHl7CMT"
    @"QruSgf8APG2c1IpKiNSfvKuZYFHsdz+mBlqNHjOrpTsoiTSMCeua/a9Qu0kdcqkgeRsc+yME1jhHRXK+UPw3qPY47J9qMd8smiI3YXX5jHDbshLxX1Dne1h3"
    @"P0GOmN6c+WLCs8YqJutb4pVDMHIPyAt2txjOa0tHEImCPJdT5Izbptf09/6YErWK5ejwC5KhS6b3sRbftfbB1LUpHFHLPEGYuTFc2F+xv87i/ucbeUplaoeh"
    @"jmhVYtIOwvfTxvfucZlHRPW8xUi7KNydrXv9bYaZvUtl8yUcwUpUAuKlQCLE30g87XHONHpqYU0JPUlik0kMOSd/0vgEuft8Nl3xEIjK6tLK38oJ2I739ScD"
    @"5XpqJogN0JsFvt64dTwq1QFKkrGRcW2bsb/pvhdIojWRZn6dQqExshtpt6D198RUGZSxU8kUbv8AEBG1Me8e/f2wBrWrqxNCsUekkuCLmx/vnBEUk80MhqFA"
    @"EjaLgWMny9+MTQU6UzOjRNEhULot5dQ7E4m1Cz0gpkMi6yyONRva1/5if6Y8jfEKzqAGS6Npub+4GDg6uj6tLuCupV4AHfAMUElFPK8a6lkZg1/wsPb3Hrio"
    @"9FJK7I8S30WFuLHvc8YK6SiNVkfUA99jcgnuBgmND0I/hQdDBtS7Ani98CiQQARWuyLf12wHQ6ynaCl6QeCeUOul1ZXUb7kseCO5AO/GF1NeSWLXKJ+pIZA6"
    @"qdjGSQF7AXNt739cMREks60dTJHphcMiqguxDXAN+bDnjA1cZalJY6VozNcLo1FVW9zrJ4C2HPF9sUTwQ16V0UrRSyRSiRqnSlljIG2ok7W+WN4YY6PLZaQK"
    @"zU80fUmYSatQ5A239hztjGStNnE84y9ZqjKqIKJKrSdMj97A8qLcn098BNUU5hkioiZHhVjMzPpANwbvbb8u22ANqUgy+ty2Opmi+4tIO2g8gG2xB4t7YgzO"
    @"GTXHJFEY3MlgV3Gh7XUL3574xVBaYU60seqOEs2llutiNQS3IFzybnBZgZYaf4iaSrZ1XUFOkKw3PudrcngdsBDVlHyim6yl65LodhriUsS1vXjtjNTSU1TU"
    @"SK0yQU3wZV7jny7G/J445x6FYXq4qvWsoV3CzM+pUNiwVLc9xccnbBM0uqMzm6Kkjq6AldrXN9trA7j274lgqNRSGpkUKCDAdaqV8gC/pc++3piGiAqY3mSM"
    @"l57tICTc6bb6v1298O5qJFD0rN1EmP307X6Y1AEW7k6bbX2wrKstUGjgOmGQRRMyhF2uRpv7AjbbGLNNSunfYXljKMzzEppgNqeHfvfU/tt5RtjqlVKOgwHd"
    @"gMJfA9MlF4LyuNAFBpxK1hbzP5j++JqKqSoqJI1bUVcX9sYevHH8U3iacweGKtj/AIbDCHwpURR09OSBdlB0/PD7xTClTk0sUjWTcn5DHKsr8UQr4oaCKwpF"
    @"GhSfUbXwbs/Fcc2p6us8ZUNZVSKtNCuuCJBsvuT3OGlVRI/jSKrV/wAUAJ+QxD4pzCCiokmVgD8P92fXbjFArfGkmXZvls0ysVaK0gPOk4eppZ/tOqKQ5VKr"
    @"kGS/k9b4+f65G6k6REIS1r/vjpHir4vOKsSQXeGTzRkd8UeohKZ1NA6hmDElb87bjG8emOTxBl9XN8GWJKwyGygj8IHe364LjZqv7ups/ntEwGk8nSXOMZfS"
    @"GekqqkkLDGvldxpva29j6AYAo8zWsp5/h7xiO56j30OpP4j3AtjW3kMc1rZKqglpZ1B1LphburXsGHthjRRRfCpDIWd1TUCRyAe3obm+E8rqqO4IZgpAUc24"
    @"/wBr4PoqwMwMqosqqDc8kC4A98XaDIlT4NYRp/iEw0BE3AVRdSb/AL4q1Qs004inf/uVY6gTtseLfTDGuqVinjq6ZXbMCQzKVF0Pf2G+NfFw+JKVWXROWqIG"
    @"BCnzCUeuJsIKWvjapcaldwdhfjcX+uGVVOaugngcMqSeYPcCyjj/AJ98IqDL447B1cyWvYH+bvf0xYcuVHmRZLgDY6hcn2w0pfluWtCypLMzBRZiOAMMJkBh"
    @"AfygNrXTy1tvoMR1ySU9UWjjaWnLfj/zehwdTTszSydF/iTa2wI35I+mKAtQ6rvMumBrL7fPEwimpJpTETZk5JA1qe2/bjEmdU0pghVFRG/EQzea3vjdITNE"
    @"aaZtMyodBJvv6X9MVFly+N8tzQrXaKl8wkBLh7lUF9SlTwCbcEk2vtgitqqXL1rJnRpXzGMRmEKFuiGwKdtI97YmzSULMz1Mep51aSZxEA0ShV0pGLnYnb63"
    @"OJJXo7UrVUUUk5kTpRB9V23BTSCRYcn5YCGN5EoaaKFRBUVCNrg61yw51MTYDY32wBNIa+jpYDCeosnVeOCTpqsY3U8X07Xt3+uGtMaaDMK6GZ3FRTokuvUO"
    @"kV3JuT5ub+UC52wDBUGXMunBFJS0c/kZmP3hVuzE7KT2UbjvbAEZfWx1NZVU/wAEJ45QDJIz6GjJ8rNv6X+eCsrpElM9JUyaumyrJVSKVDrclVNtyTsCR2GI"
    @"oGgpqo1VMQkSlqdgpBRStjYNxaxB+dwcaVaSGoijy68jl+u/UYAtpBsb39L2HsOcBHNVRiJqgPHpijjSItZFjFzvYGw3v/ZwW1VSPleWGWoSKpqy61EMqkKj"
    @"AG1r2JJUXAtxjTMYTR06Q0dQFeYFDoUNICW8oW4ta3rfcY0WBKQLSj4R6uDToDKXaxvqLHktYWvtu3oMQarHPUVkcFjpnHVnYuB0wt9AA3BNrcb7YgzCCmSm"
    @"mDyRtJTjrBnGrpC9tW21rHv6+2J4D1CXhaTVKTC2tvKGuAFA3sLE3bnnBlF0a6vrqVaEzVMqoI5dACxXcoAF/ma/rsoGJVjqdJUGLwflpA0s1JGQvNvIMU/w"
    @"/nAyvxStLWSDVVGxS9yt+59MW/xbWw5JlTznzpTRrDGv+JwLAfQc4+f4q2ep8QLUatVQz6rk7s18c3vxluLuv2lSTw+GZ3p2Nj5Tb0OOEtAaKjFWxOuZisfv"
    @"6nHdlk//ACfwNV04B+NiHRljYWZXAB3+mOQfafTpldZDQQtdaSlQm3Gs7nCdG9zTp2U0qZ/4VyyomN1VQzMfQcjHFfHVW03iOuYLpWOTpoo7KNhjrv2K1SZx"
    @"4Dp1YG0M8kRB+YP9ccz+0WGNfHtZ011xyS30W724wjO1t+zjNkqshnhaEGqphqTUQbLuP6HHPs01t4gaTiWSci/A8zf74aeCD/Bq2OWRzG0imOSC3G+xv6ds"
    @"Y8e0Ap6pZ4tg41WHa2KzL8sUFZIEqKqjmBETyWAHGrg2Pp774Amy6lpstak1Cnh0F5VJ+80XuEHoPXubYY0dS8lQlfI0TioVYRG1joC7kAcbnjCjOpaqbMau"
    @"N1CqJAtPIfKVB30kd+LYnjzaJKysSncSxuvw5B6eo3IttxhjHXdWn6klxLFcoCL9QW4I+fBwHmUbvYQBI03SYkC4IPb2N8MxAwqQ6qoRwSNtttrEdsXaaJ6K"
    @"eskhnasusrXJubBRfcbc4ZwyK9IZA7jzBprkg6bbWI42xDWxKxpjOwWQXATgFgTsMG0semnllcL0YiCxvc39MXYXpG2qVIo0EDLqUi5YA+vve+DqGIyrdzvD"
    @"uhA7X/1xpJWedmUyJyFCLtKb739bXxpLWOop/uSrBlGvXe3r9cbRu9fJ8TIyMwiYBxGF8ux5t74lkjWqkaWnd4pBYA2Avfue23tiR4xMoksdiLxgk2AHAPfG"
    @"wmFPPBC9kltqVSLErwR9cERyx9aWOulBkZPIWJJtb0t64L6cEkbGUstQbMAndfn2xK0MNLSXiLaWHkjP4g3v7YHglaeAtS2SUtdg4ubXsQPfFFop1ghqqyoa"
    @"saeanh8oPmOt9tgOfTb5Ynp6MZdTpXxCnkSlQyIKVwWcv5jqA/nF7EC/zwyzuV4qUSLBHRU1HAFdYAqK4W+tnwnrM5gkoqH4amlkkrIgsBhUxs4tuSCDpQe/"
    @"pgA66hhNBUS1BmlSCZBCeobK1w2okW4359eMN4Mupv423XlekaopzKpkACyOOSQLnjuTbA06yx5CaWqqBUS1AEb0tOAI0cmwBfv6e2JjNUz1sktR0nimjMDC"
    @"MbsFAst+30/PnARvWzz0pSmcVIgQJTjTcIVO8aL3JuTq9bYNqKDUkNWYOlFHIWEmolVksLI3qR6eva2FtVJBSVySxhKWFZwJTCCNABBbSRzY274G+IzCtqKi"
    @"ToTRZbLE9kNutO5/mG/lG1ySbnb1wDeYxyVlCGIeEh5Nb2DObW6tvQG9r++2wwtnGqpmdafRE8hMIaTQrWBKktySSN7DcADfBEkYpKeDqyxU8j0ohEaG7dTs"
    @"q39+/vxhTRVSLTiseR3hpzIJDc6FkBCFUP0NuSbdr4gYQyQGgolmkigiE7FpRTsEiANyVU7k379sXTwDSmq8QUQjOmGhVnlQruGt5d+9yb/TFPoaCaXN4AdY"
    @"0KqRxkanVFszG52JYAXNrAEjnHTPss6MsecVCPEXWoEDCLhdK3O/c3bf5Yl8awm8iH7bq/pmkoUOyqWPzPfHNMjpnI+JjERfqiINLsFBVtRB9fwge5xaPtcq"
    @"RNngFwToVtjewIvbCfLhO+SJBFo/AWRtFwr3B1Nfnna3p88Yxm69fLl8ePX/AF077LQ8NVm9HNI8rBYX6jcva63+drD3tig/bBlohzadkDWZdJB3+WLV9ldT"
    @"HFnrwF2Z54SXeRiXLHzafTbT2sN8D/bNDrrtaD7p4hZuxKm2FjHDd+tfsKroofD1ZTxgmVFExBO5JuL/AKYpn2pQNT+KJ5W/9mmVbehGPfYpmBpfFWbUUj26"
    @"tKenfbfUO/1OHn2vU8UlPlk0Au0amGQ3vsdx+xxG5FPoXmiUTVnTDHcIjFnVCOPc7friTxDmFTVwRRyxFSvmBK2uLenuP2wvoakJJqUXnIVWvxcdz9MHwwCq"
    @"jEdS56mvVqZtwpPA9vTFcccvjdVX4ZZQQis2iMmRQPXjb3wzq0XMZaOQr95FGZLarEsdj+3OPUlNFPBIEVg0QdpHby9QDjT8t9/bElNG8G8jLq6YZpOUCvY3"
    @"9u362xms5WW9A444nrXSX72UhSioNvp2/PBDBmjWR5NUWm4VdrEXBNvywbTUcb9N4nKs7XAJ2UHYgfPAU0lPPRzC7BNRMcce5kt2BHAIxYyCrII5giWBYiwZ"
    @"TezFuPntz6Y3jqGpzUM8ZKsiqqE8Eevr3xLRhkUySxrEieZNRuyR9wf9cT0rq8MpkW19lsdyBc7fp88aiFEsNZNWRSsUSFFusac3N7XPbGZIAyqGDBrlm32J"
    @"7H5YidZoaiqzGoqDTQSSaY4W3JXjj1tfBsN5akTNYRhAVufw+oO21zjbJplYad0kF7KvmPP5DAOaTO1fEaZGYwnWSwBAX0ufbEqPU6Q2XmOGxu3UBO/YgYme"
    @"PVE6Iw0lbyBV2P8AftijXOZmkhikodIjvq8549AP1xNQQNTJG6EGRhqL86WHI/LG006mNInVFC+TYc/2MR1UslNIoSN7Mt1YbAb8jAXGrrKaF2jkMRokQQxm"
    @"3U1G4CroH4hfv7Y1elzFMsC1StSkakgjU6pHLNsTvsLC9u3JsMBvSPXy1tOJOgI9C9UDQkEFg/l9z+E23/XGYpq/PczM6s9PRxuKZpnS8pUPfQo4UNdb3ubA"
    @"XwHqwLQwTQ08MtR1ZdTlfLJNcaTpO/4bjzcC+2+MUlFC+aLTwyS01XT0zwvEWDqpNvNvyxAIBtt2xnKMrp5IM6kmqZHq6yYJEryFnMO48t+4Nie3ywxoKaok"
    @"aorlmoFNPCsckUsvTLKx06yxtdzp2AHFsAsq0abNKJKklKaNyOiGJ0n+V2A7A7784molkp2dWeyECngvcySyAEgljtZiNyBYW9sEQ0cZmqX0O6NJpUkWacKf"
    @"Nc+x9vbAlpI50SARRQrIfiCi3JU8i5Nz3NgR2HGAhNBMweOolUys5lqGQlvMWXSAx30Da1iLkHgYmyRYFzSk+MqKinpo3n6Maxh2lYKSSy7AXY2vsBbviWqq"
    @"FizCKonZloapSGpwNXRsf/GSPxNsp22F7dsCNWiLMWfVrEoUzKxPluCF8x3CkX7c/QYIlNI7R08k8peSnuzTSDUyqTbcXGo3t+ftixfZlmdFSZo9OlS3QzFO"
    @"kEjWyxuiC5O234iCfU74qmQTrlVbXV+YQS1dOYHCo0ug3U3U2O++xubbCwxLrWHw/lUtNE0VdIjsY4wblmbgMfoCTia2sursT9puX1FDm0bTg2Maom9zpUWu"
    @"T6nCnJp3lyu0shKQLdUtsoVxf89VsdJ8YUhzzwVR5hUtG1XBADKUNwJAAHH5/vjj9FXNRy6JJClK5+8B4/vjGJ1Xrz/Pj6XfwbPHS+NqFpQFYSLpI/CVN1Fu"
    @"x/H+RHOLv9pcCVuRVybGppbVMYHOn+YfLnHHstd0rJ6iKa7tEkUYUWC2G7X5uTc/PHVKWvbxHlM4+6WugpnidVF2lRha/wCfP++Lk58W564U0k2X5zT11M2m"
    @"1yd7Agb2OL1mFcM4yiSqis6TlX34W3YfM4qmd0xRBE4sYzuB6jDLJ6qiklkoMsZzBoBs5uQe+MPTqy7KqZFMjEq5OsOd/KLcW9+foME0ydOmEEsqtM8xViSP"
    @"MvA3O4Ht8sA+IqJ1V2gdgfxAA2v7Y38E05zCCpkO4DhFv8t8WduWfF3s3zaMLQuzoZagSLpibgcgj5etsaZjK61KQQ6QjMIkLDy3KjV+W1sTZ5kFalAzwqXV"
    @"RcA72/sXGF3Q67QRySuxQFkI9QBsPztiaccsbPW9LVPPVWkl6dPEVKsuzGx3HHrfA1avw+b5jR06kDqE6id1B817Dj8Vv1xNJoknowVWO72EGm9rGx377m98"
    @"T1UyvJUhUtKCQW1A6+1yfTbb6Y0wClZYMufoQ9WVltIWa6+Y21X9BgeWSKlWg6tVHU1FVH1ilOLiI3sA3ZTybYgzTrVq01LSy/dgdSrcbFip8ov6cnbDCkVQ"
    @"miM2Vxchdtx2xrSbQTRtOw0xguSFjWwNiTc7njB9IaeneeOSxZiLEblSPXta/GNIAkZeRkIVbMVJvvtz7YkkpIpJFnlZw0gsugjzD1P5WxYhfLVy01aIRCQG"
    @"BYX303PIwTT60612AbnUTsfQfrieqphFTxzQDW0akML9hiEIlTMnTkVaexYu/LHsPb0xoYgijOYKlQhA1XC8EXA4OM5nO0FdFAx0oQQFvtbkEY3lfVVRLExY"
    @"ll877eUHjfgb4izXRNUxVUZYyoCFJNunbck+pOwtgi0VVPKM7pqkNPVVkWpuhRroUaxZWIPBPqdlubXIx6IzZbSwfGz/AAFJLFJIIIS0rbsdVrb3YhRc3vv6"
    @"3w8p6acTjVJClPLKbGM3Zwqbsx2sL3+fbCvxNBHUVNL8PNvQzqZumdekkHSLd9xf25PbEU2yWuq6evlnjWpjcQCKlgDiI3LBW6ltwoHNt77C3OAxUwTRCYoy"
    @"/GVJMrBSXcrsALkndlUC54ON6+nly2lijkqZaSvWAvDTwASSorEFbg3LMWvyd9zxit5BUNmlZlnWkanqOo0vSLAAlbqGc77Wvxbf2xA7nq2mNQsLCmlkdmZi"
    @"usQXA4ta5sN9uf1XUhEYTUsixdQMJXkJJYA3Nu5sL+g5PbC/PJpst8QaCZX6jMZmRdKlWBALX7WtxuTg3NHvMKWF9DSIyiWbcRqRcLpG23cn135xUeqsw+Ko"
    @"/hKZmaKqZDFIF8zMdzoHbgXJ4xJnVSZs+Wohqtbst3VXBaQqw8pv2AscKOktNDQL8Sy06XRupzGpuCt+2/13vjGSyPRVqyPCUFGkjNEo3mjZgoJvyzXFrngY"
    @"oCzR3loJaXLJ3PxE15GZiTI3DtfuALbduBh3UVUU0S0ClTCgUxMQekpUjUz/AEbi9jhcIaairIwF1FVboH8JjCtqJU8gXbc/PGrbPNHIkaFF1RFlGiw2JJ9N"
    @"xa/rgLbFndXlGaz5M8q1lJWK80raSWQ2sthxc2v7/QYrGZUJFdHTl0nSRjZkUrcDdufQYlyqo6VS1Y7hKcKpklPJCjcLfncC+NPiJal5ZEZUrnv0UPmYK121"
    @"MxPe1vT8sZuMrphyXHqG2T+GswkRJ6WhnSn0kBnW4Y6uT6WG1sO6SLPPDmZ5PUPllaIFmb4ydiDG0LXBACjYAbi+9xhX4d8XTeGZS9HUNNFVuWjjlc6GIUXQ"
    @"H1NzzxjufhHx3leeU5hlQU9SGEbwzgKdRHCnhvp+WGluc1/XHftE8PGGvlrKdWekmUyBxxf0GOZ5ZCaLOGqINYnYWVVFw2+9/T1x9Y+Jcgo80pJIZNQRgReM"
    @"6WGOVV32RSVEDvllc6y76FqVuD6EMu4+oxyssezHOZYufV0i1EbSsyolt9+MFeCHo6DMOg0imN5R5lXynb+98bVXgjO/D1RNJm2XtJAzAiWI9VNhve24+owz"
    @"pcupKmEdCECU7roFiDhDO2+Ow5Vl9NVwAhFdWXtxioeMPAMcfWrMtQLIy+aP+q+hw++yNDT+HnhYswSpkXWWurHbUU9E1XAHt74utdCZ4Hta2+MeGWsp2+Xq"
    @"qndCizIqdJiABtYeh974Frm6NVDUPEArkAi/4ewJ/Tb2OOpeN/D3xFJKyXSpQ60IHJHb645nXTJMBGhRzIjI5O3TcC9iPkSRjpLt488dIY0FLXmF2u0ly7Ai"
    @"/mG2k4hp9cDSRJYxM5sR+It/zfEUpeHJlYSCSSw+He+7L2X3POIXmaOlCxmQKNJBU+a/83++NysaNg7J8WSFlUOY7Ktr7XuPlgSunk+Eg6pQ1CCw0r+IX49u"
    @"9sb09RC8mi7GEnYg78W/P+mBqiVo543iClQoRiRsQDvc+tsXaDvi5oaETJTNJrXSA3lUseLjnbCyhY0cP30iPY2IXYKSdgf1waKy9G8S2AA1qG7kHax5sLjC"
    @"aoZumrruDKBIhF978g/198alQ3nW1O4iJaVl2AFjY84W19WmXTRRMFkZ1upDXPvhpWMkVIwRLSdNeGvrN7n5YXjoPPG7IpsLkna+3F+1sBfSUjqZxI/lmhOm"
    @"LgHTsp/+Sefng/M0qmkhnLKtQZHi0RjQAnl3I9N+PlvgSIvDR5g9XFImbSxqKJyNEQCHU5J/lXi3c2xstfWtlc8tZJNUCGhZ5amYAMzli0gUnfY3O3FwL4il"
    @"9O00VDUmkWWfPBMzySltAkbbzTOx8q2JsBsOe2BFPRr4v4SrUmVxkw3EWppvJuwvYlNRJ1Hm17YImV8unpM0qESU/CmpNPfUBHyWYcaj5Rb5cm+NKyRHzqnz"
    @"Kq66CrLPpVCdDW8sdh6evcn5DEoFrBHTwpOglmb7lIotyyoo0gM3e259iTiOtligpqiBZIllQLq1EadO/qexDH5/TGaF5zDJHLE1RWU7vHLDq1DzadlI21AL"
    @"uOL3AwNV0cFDl7U9PVRxRsQks0sWorIXPmueSAbAAck4yDGhhzHOqEpH0shYtLI0q6Osex09gSNRJwz8O0U2a1c8UEcANPGzxK0gBkKr5jYn0Nyx9NsIMzln"
    @"iy2kAMprPiSqRXDSz3G+vsnc/wB2xHlRdM1kq5KiVQGY08attJJou1h33Pft88blA0iz0ta0MqxTVTUhMjhi4QE6kBPYfIdxj1Wk0+dpDkl0o1h01DizLESd"
    @"9JOx7nBOfxLNUpNRtKlP0hNWNKCGJbY37n5+2NqeOaKSOI2FLKto40sWN9gxA7bC+KIc90/wdKCOWRgH6rC+oylm2PrvcX+eDCE+IvKlpoOirWAvrRCtz3Kk"
    @"sR9MDRTpl1XLXUgNXV0pjOhx5SjELqt2IJYgew2xc8i8GdfMmzbOmFLQgMoUGzz7jgdluDY8nEt01jjcrqE/hXJswzySCmy6iNTqldnnYaIqeMNtv2uRwN/n"
    @"jq/hjwvk2QCf+ITivzDSssrMLQ9QX3VPb1OEea+PKPLqaPKchprBYtSBBZFW3Jtz249cUYZxWSS19TmMszSGPWsUR4j9d+N+374zd1vH44Xvt1fLPGtHDnD0"
    @"mZVDCknNkn1bQN6H/KfXt8sdLGho06ZXTYAEcWx8sZkyRNl9PHqLmqUyo41amIO1+1gSPzx0H7Mcw8RJ8STOZMlhWyxzr5g5FwqNfYDuN7cWGM3HWPbp/rM8"
    @"uo6+9GGUk2YN2PpiqZ74Cy7MtUkOqjnN7PEBa/rbj3xjKvtFymbM1y+sdqSqdiqdTdGIF7Bhx9bYvMbpIAQQQcc9Ru7x9UegyOfIctp6aCRJI4UC3IsWPc/M"
    @"4bU2cUvQfW5BBtpIIPywxzwxxwNI2ygfnig1ErVMz86Qw2OM2aLyWzVS53XrVllSJFF7AsLnHPPE+RTTK0lNHHI17ghQDe3f1xfRCS449L9z/pjVqfUL2BAJ"
    @"2PIwl053t89wRT0lTUGpb7xLBYguyEn37YDfqG6gOJopLXb/ANl7XP0HP1x3vNckoatQlRTKwO9wLEe+OdZ54Vo49a5fVvFIGYqJBqBvswJ54x0mW2LjpVYJ"
    @"RJTS6UVdMoBZubm9xbEVLK0lKFIVBE1iv+Jr/psOMTVOWz0IihKF4g4OtW2Pff32wpjYoJlBLGYsbkWsfQj0ONMWCopdMxmaVFhSUxtdbHzDYH64zlNRG6Xe"
    @"EOuq7xt2N9iPUXFvlgTMyJoKdktpTZwdgTxYf5trf840WQranOlZtJJI237fXG5UPiqpG89RJ5mBewOwB4H0thPDVmSAtaMBgW0ncg6v29sS/GLUUO6Ib8XQ"
    @"Ejbf6Y1mWOesS5SNHF9r8dhYf3vhtHTaaearzmraWRbRMIY6ZVtHIShaxc3PlA1MBxYYBzhmeelZpTIX2jjdNSBFcNq097tpAB2ufbGKCaekomqKmlMNLTRz"
    @"StJUPY2didKj57k+4G+N5A1IZszrlXWUBlEW7ICdk1NewUdgPxXAxQRWZrr8SO8qqqV1TFS0qzbtOir55COLA6u3LY3zAqrVaxHqMYZQy8ySMNgFtuQDa5xn"
    @"PqaGPK6arrmeGoUKIZbFbAm3nHYm+w/PBWb1iUtDI1QAs4eMLTxC0k8z7rFq7Lwxtv8AlgKsat8ly6nI1SV1U0YVRyW0nVe3zHzwD0pp5ErawpDBRzljAXDS"
    @"M43LW4Fri3O5GGWbSLR1lCJpnrq2So6FS8Y/lEaiQITwL7FvfnBApfgJtdfMjVEyKEFgPhipZhp9dgCTziaCzNj/AA4R1VayRySyJI9PHcsWJAXXc8WAFvc3"
    @"tjFfF8PnMFXOoXWhUKdlhB1G7e/qcYTK6rMKiup8riFXVU6CvlqJGANwA1gW5N9K29LnBGYLJPIpr2E7ySgzRIhbykXLm/YEjY4gEqpp48lBmVnppW6KBB55"
    @"SbEfK1+MaB3pa6n+BAkFO0v3knlDgeQkf5b7/XB9LSpTeHqqWpciRahpAlidIY6fL/ma1sYy+ikmzSGlq5khRlkjGvciKykg276gP0GNCOhHTqnjpyJJKlbh"
    @"1FjfTdlY9rG/rxjbNM7q5KOpOZV9TUNONMeprBdtIC/n/dsZmy6N2Szr8RHHrV6ZiEtfjtZtrfniStEGdVCmCQx0sDdNJSl1jdWsL/4iTwBttgobK1mhz6ll"
    @"kRjLNFGjRkixXliGOyqNufpiWnR6qpqXcfC040FKRB5ndHDAb/12sb4cUslRUUNZVUsDaKc3eBkBe42Sw5IuWJHAt8sIo1qJoERXNPWTzgtK51DVYi59DuVt"
    @"7n0wRYMmoRm+YR0gdIOjUmoVrM/Sfbaw8x4/MjHV/D8VHl2TS5akjmHrTtHO6iPrNe7EL8yR9MclyDMpMszXMZqZGEdU6PIRLoYqAdWlrEjdQLj1xaPtHzF5"
    @"J8pjDrSQIjKgL8cbse523P1xnObmnfh1L8qq1TlCZnmuZTSTNFBRqZzIu5JJ0qAPzw/+yn7TJos3g8P5qxME79OmnlYDQ29lJPY8D0JxWRUxw+FKaWtdIKur"
    @"LuwJ2fQT5Qe9lAPvc4rVTla5hPDPG6RroaQEn0Pe24OOUxvj0ZcmNm7X1L4jneSNI9rcn59sVtVs267E3Nx/f9+uMeGa2fMvDdDJXuJZ1QKzjfqW4b6jBTqT"
    @"IbXBvucYvrh9soCzE+o+Rx5ogi2QXPB3/Ffv8sbr5mJsDbnf9sTlfKSwuxP5fLGRWvEFQ0FI5YgHsSd/9scH8Q+Imkr3WN7ICwFze9++OyfaGdGU1BGx0Wtz"
    @"fb/n+9sfMiNNWZk9gWOq2wv3x244xlV0pa+Z/LcWYcP3xrX05amZ44tVuV1W9tjjOX+H85MayLQyMnO3NsOxTSQxrFV08sJ0/wDsQj5b43dMTatOkPRi6qkq"
    @"UDGMi12HNhgCql006MqMSl9237jY/nixZ3l4lgToMQCdrc+v+uEc9MZLwKsjIoWRyg8yHi59rWwiUFTmSVVLnRAwvcfy2/pg/MkZqCB4QerHqLaTwBbcd++F"
    @"dSJHmmSnVbdWy2PYj98FMJJYJAWbqq+gMdl44+m+No67T6a3K5UqaVZg8SMGDDTdmBjQE31DuTxfscD+H5lopBmOYssxIkmlZf8AxxAlrHf8TXAG3cjvxJSZ"
    @"gYq6qnzF3amyqoVIolISSfWo0FVvsoVmIHNrE2N8SUVXQwxqZKZFqWzGNaaEtdRGn4V0je9yGJPpvucBBn71Wa5rTxyhoaGJjPJGyEs2gBhqvwSbeXk7nYY0"
    @"oJknllzroCab716eMnTFGqKNUqk/zsWVQTwOMT+Kc1118lBS2mrZZDpjLWXWb6pZG/lXY/MCwwryKhnq8poo5qlkoqpzOagxAllRxfSvYEke5B274BnUU8WX"
    @"RUKzzM0tJGXleMb9Rjqa7HhQWNsBopSgpajOAs1Sxd1EZ2VH2Vmb/wCe3v649SRnNocwra9jPHJIscMKsCCNfmke3ewta/LDG4qf4jUPPPGI6aWQLBTLt5Fa"
    @"2q54IA5O9jt2wA2VAtlBeaFlkSUtGiGzVCkgAFidgCbfrjGcyHLspqI5I4jK6qzqW1LHwQoJ2IG5N+Th9mFQlFWx0bBI55S1PFFCm4GkKo/y7kt64VUMdCUo"
    @"VNN8SidWnHV8wlNgY2t/iBuL++AyYi/wkALsZSrzs/mZQLaG32F+eL3Iwtm6D+IaWGjmldoy6ELYWCi7s31tb1wXS0lfJJAjTolTHIokb8TJKXva/DFVAtfg"
    @"j2GPZbS03UnqYJehBFTOOmpJeQtcsSfmTvgMKaapZqykWT4Ry6SFiFY2W7gH3DbHtgqj+GyaCmhhOmCmcSz06qC5ZkLIBfgAG9zzsO+NMuSJMkyuSOlekqJG"
    @"b7speSVDxpB4Um1zzYWxpJElAKqqnvVVdaUpXReBYBbgHf8A4PpgPNmM0mYVMuWiQz5jG0zTA79LlrDtckLb540nniy2eXM4nZUSaEILXCa0067cXDodjwD7"
    @"4Jib4iolp4WVhHCp6qcI19KqLeu4A+uBKFoa+hqaF1pyKymSTXKTdJg+rqD2AGm3Ym+Cg87WWleERKgLPqSNTpLqXDaB7c/n7Ya+OKw5ylQdPRXX90rndFsD"
    @"cn5bbd9sQPPBmWUxG03xlNUPBKABqVy2m1+wFidvXEUtSj5lFSwIC1SHRFQ3aOwuW+lifrh/TfWlf8cTz5hNR0ECdJKOFXQi5LAWtYepv+4wzlgNNCY4NXUW"
    @"JQukXJLbk37Cwv8ATGM1jjrmq5VLQpT6tIQ3BN2K6f8A6btiLKurLDG9ZJaSMRyTWvpUj/S2/tfEpvfron2YZ48tbJl1SdKMv3QAtpI7fl/pjosq2Ja125F+"
    @"wxxmnnmoqqplMVpIJkPUUHzBhcaT6Dn646/ktcma5TT1cJ8kqXJvwe4/PHDOfbpjW8Q+8JDBvTfje2CWXQlgBb54hRNL3uCNx6cYIYhRbbTvzjDTn32lav4V"
    @"IgOnzXuOQT/f+vY44b9l9NFP4hPXAIjctZvbHfPHiF6R7LrFt78G2/6f3cY+fPDc38N8XzWuoMlxc83OO3HetM5PpOkRFjGgDex0geuCZqZGjtKgN/LuLjAe"
    @"Uz9SOImxkG5P++HhhFrAfi/PHF0qpZj4Xoqm56QiuCfILYo2Z/Z7W0tfJPQ1BeEoQ0V7Egixt2x2V47EADj1Pp64h6YQXIVvnvizKxm4yvmKuyKbKp54pqaa"
    @"OPqaU1DzKpICm45NjvgPOKj4SsrkgKqVYF2YeUn0W/fc4+ma3LKevUCWFHQnULre3vjnXij7OKc9aXLgFldWPnJI1eo9Djtjyy+uVws8a+IEoofDoNdFU1lV"
    @"DIs8BhIjiTcA9Rhu17Wufew2GMV8AlloYB1KeKz1VRLGwQIbAEAjgWAt8yTxiDNJBnWdw5FD5YSuuZm8kaqu4RiBsD3t2+d8Mc3oqjIp6oS/D1slSnWSSnYM"
    @"k8t7d/waVFiDuLbcjHRkooaeOoq81lqaGKSZojMJWBZpZWAsgLdxsD6ceuGk5epZ6anrzNVWRZbbpSUy2DEersxtta5IA2BxFT3yzIJC4eSWRg9OqttrYi8e"
    @"+55/H77DbC/LalMr0mhN3rKW7xi7Eux8ig+gNgO98AzpEpaLMj8CkcUdFTropIzcMxJ3a/JAG/vgGm0UtZQzNTVNRPHVPOwk31sRf9OR6WPfG+YUWsNFRmzJ"
    @"TxV1fVg6mUG4ESngG+5tx3wTSifMnp84ZXSkCyPUkXBUrsqoAf8ACB9STycBLCKqToZvUSRmuWQSKiKLF7EaT3CqNye5BubDGKWFKKLK0pxpJjV7FtbBiNTu"
    @"xPCDf54Hy6aX+IvT5lSRU3wpcC9wqRkXOocM54OPRRSUrQnqq9RmBEYEouIlZfMbcbbjnYYDDlWWA0xCSVTSJDcX0SsbksTzex39sR5pXlMpqYaMBaueKVli"
    @"A1KI1JRiSuyi6kn9OcDeI2FZldXl1BpNRSzKwmbYoqgIpJHN7mwH+LjbDmjp46JJZ6wgQrQGJLrd17i/bne3zwCeaaOjOU/xGq15nVUC0qSqbxwqp3Yjux4s"
    @"OwGGE0Qpa4JXEaqNxMzk3MiEm5v76jcfQYFlpKaWmpKabR8QsiPqAuY4zGWF7bC/JHbYYmSqinmqGqHcQya1CabsjrdowduSp1d+fbABt1IMrfTFYdVZGp4Q"
    @"AXa1wfkmqxPz74PelipoWpnMXVSIRsxFgvlvv6kg8DEYMxy97yhaWclYiLeSIAMxLdgdx643eB80oamub/t4qSFJyyfiLsRoXfjyjf2IwHnjg1UlZTFXqJUa"
    @"mmi4KtYHVp7MTsb98bU9ZTUkmbhY9UaFUDSRgMkMgGokjf0/PGmXPRGRY5lSOWsXSXG7ENyw9TcbYE+LmzSGpqZRFE89Q6PELG6r5VsfX8Juew9MBs6GChpK"
    @"9Y4JYJHlRoluGuraVvfYnvcbWOFGQyyjOauCoAIkDSSpyAo4A7Etc7e+HdasdFEs05mqihUvTqLayy2GkfNifmcVzP8AL58szCglqbRPLPY9Nr2hIKgtbvqB"
    @"H098L3BbcwzBKfw/R5hKWaAF1YSADWCvkIHvdbH2wy+xXPlah/htRKxkkLSxBvncr7c7fLFVRJZ8sjpKhC1OrguXH4VvY/IDbBWXyClzVKibRSGFiFeLY6dR"
    @"sT6nf8rDGLNzTUd1YbqLXuTuBvjYEAm/7YU+Hc2TMIZYmZPi6eyyqp1XBF1b8jhufMQQN/YY89mnSKp4uheWkkCFtZW229z2H9/T0x83Z1GabxEs1rDVbYe+"
    @"Pp/xHF1qdkUADT6cD+/7GPnjxjRMsjSC2z8EWIxvC6S9ux+DKoz5dTSG5uvbvti8QgNEh1ebf9ccv+zOsWXKYBpsfT0/vbHToH1RqVFrbj3xjL9m542kXSvI"
    @"uTbYjnA8i2N+534wXNZyQWF7W/PnELDTYb3OwJ9MQQBkAsuy30gHGWhEwJ8oCjsO+I5QXkay2U8WOwxJTELex49ucTav/9k=";
        NSData *d = [[NSData alloc] initWithBase64EncodedString:b64 options:NSDataBase64DecodingIgnoreUnknownCharacters];
        img = d ? [UIImage imageWithData:d] : nil;
    });
    return img;
}

static UITableViewCell *AACProfileCell(NSString *initials, NSString *name, NSString *sub, NSArray<UIColor *> *grad) {
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    c.tag = 9001;
    c.selectionStyle = UITableViewCellSelectionStyleNone;
    UIView *av = [UIView new];
    av.translatesAutoresizingMaskIntoConstraints = NO;
    av.layer.cornerRadius = 40;
    av.clipsToBounds = YES;
    CAGradientLayer *g = [CAGradientLayer layer];
    g.frame = CGRectMake(0, 0, 80, 80);
    g.colors = @[(id)grad[0].CGColor, (id)grad[1].CGColor];
    g.startPoint = CGPointMake(0, 0);
    g.endPoint = CGPointMake(1, 1);
    [av.layer addSublayer:g];
    UIImage *photo = AACAuthorAvatar();
    if (photo) {
        UIImageView *pv = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 80, 80)];
        pv.image = photo;
        pv.contentMode = UIViewContentModeScaleAspectFill;
        [av addSubview:pv];
        av.layer.borderWidth = 2;
        av.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.9].CGColor;
    }
    UILabel *ini = [UILabel new];
    ini.hidden = photo != nil;
    ini.translatesAutoresizingMaskIntoConstraints = NO;
    ini.text = initials;
    ini.font = AACRoundedFont(30, UIFontWeightHeavy);
    ini.textColor = UIColor.whiteColor;
    [av addSubview:ini];
    UILabel *nm = [UILabel new];
    nm.translatesAutoresizingMaskIntoConstraints = NO;
    nm.text = name;
    nm.font = AACRoundedFont(22, UIFontWeightBold);
    nm.textAlignment = NSTextAlignmentCenter;
    UILabel *sb = [UILabel new];
    sb.translatesAutoresizingMaskIntoConstraints = NO;
    sb.text = sub;
    sb.font = AACDescFont(13);
    sb.textColor = UIColor.secondaryLabelColor;
    sb.textAlignment = NSTextAlignmentCenter;
    sb.numberOfLines = 0;
    UIView *cv = c.contentView;
    [cv addSubview:av];
    [cv addSubview:nm];
    [cv addSubview:sb];
    [NSLayoutConstraint activateConstraints:@[
        [av.topAnchor constraintEqualToAnchor:cv.topAnchor constant:20],
        [av.centerXAnchor constraintEqualToAnchor:cv.centerXAnchor],
        [av.widthAnchor constraintEqualToConstant:80],
        [av.heightAnchor constraintEqualToConstant:80],
        [ini.centerXAnchor constraintEqualToAnchor:av.centerXAnchor],
        [ini.centerYAnchor constraintEqualToAnchor:av.centerYAnchor],
        [nm.topAnchor constraintEqualToAnchor:av.bottomAnchor constant:12],
        [nm.leadingAnchor constraintEqualToAnchor:cv.layoutMarginsGuide.leadingAnchor],
        [nm.trailingAnchor constraintEqualToAnchor:cv.layoutMarginsGuide.trailingAnchor],
        [sb.topAnchor constraintEqualToAnchor:nm.bottomAnchor constant:4],
        [sb.leadingAnchor constraintEqualToAnchor:cv.layoutMarginsGuide.leadingAnchor],
        [sb.trailingAnchor constraintEqualToAnchor:cv.layoutMarginsGuide.trailingAnchor],
        [sb.bottomAnchor constraintEqualToAnchor:cv.bottomAnchor constant:-20],
    ]];
    return c;
}

static UITableViewCell *AACLinkCell(NSString *sym, UIColor *col, NSString *title, NSString *sub, NSString *trailSym) {
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    c.tag = 9002;
    c.imageView.image = AACIconSquare(sym, col);
    c.textLabel.text = title;
    c.detailTextLabel.text = sub;
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:14 weight:UIImageSymbolWeightBold];
    UIImageView *iv = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:trailSym withConfiguration:cfg]];
    iv.tintColor = UIColor.tertiaryLabelColor;
    c.accessoryView = iv;
    return c;
}

@interface AACAuthorVC : AACBaseTableVC
@end

@implementation AACAuthorVC
- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = AACL(@"Tác giả");
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 60;
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 2; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return s == 0 ? 1 : 5; }
- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s { return s == 1 ? AACL(@"Mạng xã hội") : nil; }
- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s { return s == 1 ? AACL(@"Góp ý, báo lỗi hay cần hỗ trợ? Nhắn mình qua bất kỳ kênh nào ở trên.") : nil; }

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    if (ip.section == 0)
        return AACProfileCell(@"TB", @"Trần Bình", AACL(@"Tác giả Accent · Nhà phát triển tinh chỉnh iOS"),
                              @[[UIColor colorWithRed:0.95 green:0.33 blue:0.52 alpha:1], [UIColor colorWithRed:0.56 green:0.42 blue:0.98 alpha:1]]);
    switch (ip.row) {
        case 0: return AACLinkCell(@"person.2.fill", [UIColor colorWithRed:0.09 green:0.47 blue:0.95 alpha:1], @"Facebook", @"Trần Bình", @"arrow.up.right");
        case 1: return AACLinkCell(@"paperplane.fill", [UIColor colorWithRed:0.16 green:0.66 blue:0.92 alpha:1], @"Telegram", @"Trần Bình · @tranbinh02", @"arrow.up.right");
        case 2: return AACLinkCell(@"at", [UIColor colorWithWhite:0.10 alpha:1], @"X", @"Trần Bình · @tranbinhh02", @"arrow.up.right");
        case 3: return AACLinkCell(@"camera.fill", [UIColor colorWithRed:0.86 green:0.20 blue:0.55 alpha:1], @"Instagram", @"Trần Bình · @page.n0t.found404", @"arrow.up.right");
        default: return AACLinkCell(@"phone.fill", [UIColor colorWithRed:0.20 green:0.78 blue:0.35 alpha:1], AACL(@"Điện thoại · Zalo"), @"Trần Bình · 0865.250.222", @"ellipsis");
    }
}

- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    if (ip.section != 1) return;
    if (ip.row == 0) { AACOpenURL(@"https://www.facebook.com/baoobinh02/"); return; }
    if (ip.row == 1) { AACOpenURL(@"https://t.me/tranbinh02"); return; }
    if (ip.row == 2) { AACOpenURL(@"https://x.com/tranbinhh02?s=11"); return; }
    if (ip.row == 3) { AACOpenURL(@"https://www.instagram.com/page.n0t.found404"); return; }
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Trần Bình" message:@"0865.250.222" preferredStyle:UIAlertControllerStyleActionSheet];
    __weak typeof(self) ws = self;
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Gọi điện") style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) { AACOpenURL(@"tel:0865250222"); }]];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Nhắn Zalo") style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) { AACOpenURL(@"https://zalo.me/0865250222"); }]];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Sao chép số") style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) { if (ws) AACCopyToast(ws, @"0865250222"); }]];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Huỷ") style:UIAlertActionStyleCancel handler:nil]];
    UITableViewCell *cell = [tv cellForRowAtIndexPath:ip];
    ac.popoverPresentationController.sourceView = cell ?: self.view;
    ac.popoverPresentationController.sourceRect = (cell ?: self.view).bounds;
    [self presentViewController:ac animated:YES completion:nil];
}
@end



static void ShowPanel(int attempt);
// ==== Cách mở Accent: nhận cử chỉ ngay từ sự kiện chạm thô của cửa sổ (trước mọi gesture recognizer),
// rồi huỷ cử chỉ của tweak khác trên cùng các ngón tay => Accent luôn mở trước, không bị đè.
static BOOL gTrigTap2 = YES, gTrigHold3, gTrigTap3, gTrigSwDown, gTrigSwUp;
static BOOL gTrigHold2, gTrigSw2Down, gTrigSw2Up, gTrigSw2Left, gTrigSw2Right, gTrigRot2, gTrigSw3Left, gTrigSw3Right;

// Danh sách cử chỉ (đã bỏ Lắc): tiêu đề · khoá · biểu tượng · màu · số ngón
static NSArray<NSArray *> *AACTriggerRows(void) {
    return @[
        @[AACL(@"Nhấn 2 lần bằng 2 ngón"), kTrigTap2Key, @"hand.tap", [UIColor colorWithRed:1.00 green:0.58 blue:0.00 alpha:1], @2],
        @[AACL(@"Giữ bằng hai ngón tay"), kTrigHold2Key, @"hand.point.up.left", [UIColor colorWithRed:0.96 green:0.40 blue:0.20 alpha:1], @2],
        @[AACL(@"Vuốt xuống bằng 2 ngón"), kTrigSw2DownKey, @"chevron.down.circle", [UIColor colorWithRed:0.20 green:0.56 blue:0.98 alpha:1], @2],
        @[AACL(@"Vuốt lên bằng 2 ngón"), kTrigSw2UpKey, @"chevron.up.circle", [UIColor colorWithRed:0.10 green:0.72 blue:0.66 alpha:1], @2],
        @[AACL(@"Vuốt sang trái bằng 2 ngón"), kTrigSw2LeftKey, @"chevron.left.circle", [UIColor colorWithRed:0.55 green:0.42 blue:0.98 alpha:1], @2],
        @[AACL(@"Vuốt sang phải bằng 2 ngón"), kTrigSw2RightKey, @"chevron.right.circle", [UIColor colorWithRed:0.90 green:0.36 blue:0.70 alpha:1], @2],
        @[AACL(@"Xoay bằng 2 ngón"), kTrigRot2Key, @"arrow.clockwise.circle", [UIColor colorWithRed:0.20 green:0.74 blue:0.35 alpha:1], @2],
        @[AACL(@"Nhấn 2 lần bằng 3 ngón"), kTrigTap3Key, @"hand.wave", [UIColor colorWithRed:0.62 green:0.36 blue:0.96 alpha:1], @3],
        @[AACL(@"Giữ bằng ba ngón tay"), kTrigHold3Key, @"hand.raised", [UIColor colorWithRed:1.00 green:0.22 blue:0.45 alpha:1], @3],
        @[AACL(@"Vuốt xuống bằng 3 ngón"), kTrigSwDownKey, @"arrow.down.circle", [UIColor colorWithRed:0.00 green:0.48 blue:1.00 alpha:1], @3],
        @[AACL(@"Vuốt lên bằng 3 ngón"), kTrigSwUpKey, @"arrow.up.circle", [UIColor colorWithRed:0.07 green:0.70 blue:0.76 alpha:1], @3],
        @[AACL(@"Vuốt sang trái bằng 3 ngón"), kTrigSw3LeftKey, @"arrow.left.circle", [UIColor colorWithRed:0.98 green:0.70 blue:0.16 alpha:1], @3],
        @[AACL(@"Vuốt sang phải bằng 3 ngón"), kTrigSw3RightKey, @"arrow.right.circle", [UIColor colorWithRed:0.93 green:0.30 blue:0.40 alpha:1], @3],
    ];
}

static void AACTriggerReload(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    gTrigTap2   = [d boolForKey:kTrigTap2Key];
    gTrigHold3  = [d boolForKey:kTrigHold3Key];
    gTrigTap3   = [d boolForKey:kTrigTap3Key];
    gTrigSwDown = [d boolForKey:kTrigSwDownKey];
    gTrigSwUp   = [d boolForKey:kTrigSwUpKey];
    gTrigHold2    = [d boolForKey:kTrigHold2Key];
    gTrigSw2Down  = [d boolForKey:kTrigSw2DownKey];
    gTrigSw2Up    = [d boolForKey:kTrigSw2UpKey];
    gTrigSw2Left  = [d boolForKey:kTrigSw2LeftKey];
    gTrigSw2Right = [d boolForKey:kTrigSw2RightKey];
    gTrigRot2     = [d boolForKey:kTrigRot2Key];
    gTrigSw3Left  = [d boolForKey:kTrigSw3LeftKey];
    gTrigSw3Right = [d boolForKey:kTrigSw3RightKey];
    if (!(gTrigTap2 || gTrigHold3 || gTrigTap3 || gTrigSwDown || gTrigSwUp || gTrigHold2 || gTrigSw2Down || gTrigSw2Up ||
          gTrigSw2Left || gTrigSw2Right || gTrigRot2 || gTrigSw3Left || gTrigSw3Right)) {
        // Trước đây chỉ bật "Lắc" (đã bỏ): bật lại nhấn 2 lần bằng 2 ngón để vẫn mở được Accent
        gTrigTap2 = YES;
        [d setBool:YES forKey:kTrigTap2Key];
    }
}

static NSUInteger gTGSeq, gTGMax, gTGActive, gTGRefN, gTGTapCount, gTGTapFingers;
static CFTimeInterval gTGStart, gTGLastTapEnd;
static CGPoint gTGRef, gTGLast;
static BOOL gTGMoved, gTGFired, gTGAngOK;
static CGFloat gTGAng0, gTGAngLast, gTGRot;
static NSArray<UITouch *> *gTGTouches;

static void AACTriggerFire(NSArray<UITouch *> *touches) {
    if (gPanelShown || gPanelPending) return;
    gTGFired = YES;
    for (UITouch *t in touches) {
        for (UIGestureRecognizer *g in [t.gestureRecognizers copy]) {
            if (objc_getAssociatedObject(g, kOurGR) || !g.enabled) continue;
            g.enabled = NO;
            g.enabled = YES;
        }
    }
    [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium] impactOccurred];
    gPanelPending = YES;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.12 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ ShowPanel(0); });
}

static void AACTriggerHandle(UIWindow *win, UIEvent *ev) {
    if (ev.type != UIEventTypeTouches) return;
    if (!(gTrigTap2 || gTrigHold3 || gTrigTap3 || gTrigSwDown || gTrigSwUp || gTrigHold2 || gTrigSw2Down || gTrigSw2Up ||
          gTrigSw2Left || gTrigSw2Right || gTrigRot2 || gTrigSw3Left || gTrigSw3Right)) return;
    NSSet<UITouch *> *all = [ev touchesForWindow:win];
    if (!all.count) return;
    if (gPanelShown) { gTGActive = 0; gTGTouches = nil; return; }
    NSUInteger active = 0, began = 0;
    BOOL cancelled = NO;
    CGFloat sx = 0, sy = 0;
    CGPoint pts[2] = {CGPointZero, CGPointZero};
    for (UITouch *t in all) {
        UITouchPhase ph = t.phase;
        if (ph == UITouchPhaseBegan) began++;
        if (ph == UITouchPhaseCancelled) cancelled = YES;
        if (ph != UITouchPhaseEnded && ph != UITouchPhaseCancelled) {
            CGPoint p = [t locationInView:nil];
            if (active < 2) pts[active] = p;
            active++;
            sx += p.x; sy += p.y;
        }
    }
    CFTimeInterval now = CACurrentMediaTime();
    if (began && gTGActive == 0) {          // chuỗi chạm mới
        gTGSeq++;
        gTGStart = now;
        gTGMax = 0;
        gTGRefN = 0;
        gTGMoved = NO;
        gTGFired = NO;
        gTGAngOK = NO;
        gTGRot = 0;
    }
    if (cancelled) gTGMoved = YES;
    gTGTouches = all.allObjects;
    CGPoint c = active ? CGPointMake(sx / active, sy / active) : gTGLast;
    // Góc giữa hai ngón: cộng dồn để nhận cử chỉ xoay
    CGFloat ang = active == 2 ? atan2(pts[1].y - pts[0].y, pts[1].x - pts[0].x) : 0;
    if (active > gTGMax) {
        gTGMax = active;
        gTGRef = c; gTGLast = c; gTGRefN = active;
        gTGAngOK = active == 2; gTGAng0 = gTGAngLast = ang; gTGRot = 0;
        if ((active == 3 && gTrigHold3) || (active == 2 && gTrigHold2)) {
            NSUInteger seq = gTGSeq, want = active;
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.55 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                if (gTGSeq == seq && gTGActive == want && gTGMax == want && !gTGMoved && !gTGFired && fabs(gTGRot) < 0.25 &&
                    ((want == 3 && gTrigHold3) || (want == 2 && gTrigHold2))) AACTriggerFire(gTGTouches);
            });
        }
    } else if (active && active == gTGRefN) {
        gTGLast = c;
        if (hypot(c.x - gTGRef.x, c.y - gTGRef.y) > 14) gTGMoved = YES;
        if (active == 2 && gTGAngOK && gTGMax == 2) {
            CGFloat d = ang - gTGAngLast;
            while (d > M_PI) d -= 2 * M_PI;
            while (d < -M_PI) d += 2 * M_PI;
            gTGRot += d;
            gTGAngLast = ang;
            if (fabs(gTGRot) > 0.25) gTGMoved = YES;
            if (gTrigRot2 && !gTGFired && fabs(gTGRot) > 1.0) { AACTriggerFire(gTGTouches); return; }   // xoay ~60°
        }
    } else if (active != gTGRefN) {
        gTGAngOK = NO;
    }
    gTGActive = active;
    if (active) return;
    // Mọi ngón đã nhấc lên: xét chạm / vuốt
    CFTimeInterval dur = now - gTGStart;
    NSArray *touches = gTGTouches;
    gTGTouches = nil;
    if (gTGFired) return;
    if (!gTGMoved && dur < 0.35 && (gTGMax == 2 || gTGMax == 3)) {
        if (gTGMax == gTGTapFingers && now - gTGLastTapEnd < 0.45) gTGTapCount++;
        else { gTGTapCount = 1; gTGTapFingers = gTGMax; }
        gTGLastTapEnd = now;
        if (gTGTapCount >= 2) {
            gTGTapCount = 0;
            if ((gTGMax == 2 && gTrigTap2) || (gTGMax == 3 && gTrigTap3)) AACTriggerFire(touches);
        }
        return;
    }
    gTGTapCount = 0;
    if (gTGMoved && (gTGMax == 2 || gTGMax == 3) && dur < 0.9 && fabs(gTGRot) < 0.6) {
        CGFloat dx = gTGLast.x - gTGRef.x, dy = gTGLast.y - gTGRef.y;
        BOOL three = gTGMax == 3;
        if (fabs(dy) > 70 && fabs(dy) > fabs(dx) * 1.5) {
            BOOL down = dy > 0;
            if (three ? (down ? gTrigSwDown : gTrigSwUp) : (down ? gTrigSw2Down : gTrigSw2Up)) AACTriggerFire(touches);
        } else if (fabs(dx) > 70 && fabs(dx) > fabs(dy) * 1.5) {
            BOOL right = dx > 0;
            if (three ? (right ? gTrigSw3Right : gTrigSw3Left) : (right ? gTrigSw2Right : gTrigSw2Left)) AACTriggerFire(touches);
        }
    }
}

// ==== Trang "Cách mở Accent"
@interface AACTriggerVC : AACBaseTableVC
@end

@implementation AACTriggerVC
- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }
+ (NSArray<NSArray *> *)aacRows { return AACTriggerRows(); }
// Mục 0: hai ngón · mục 1: ba ngón
+ (NSArray<NSArray *> *)aacRowsFor:(NSInteger)s {
    NSMutableArray *a = [NSMutableArray array];
    for (NSArray *r in AACTriggerRows()) if ([r[4] integerValue] == (s == 0 ? 2 : 3)) [a addObject:r];
    return a;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = AACL(@"Cách mở Accent");
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 52;
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 2; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return (NSInteger)[AACTriggerVC aacRowsFor:s].count; }
- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s { return s == 0 ? AACL(@"Hai ngón tay") : AACL(@"Ba ngón tay"); }
- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s {
    if (s == 0) return AACL(@"Vuốt bằng 2 ngón có thể trùng với cuộn hoặc phóng to trong một số ứng dụng; chỉ bật nếu cần.");
    return AACL(@"Accent luôn được ưu tiên mở trước: khi cử chỉ khớp, cử chỉ của tweak khác trên cùng các ngón tay sẽ bị huỷ để không hiện đè lên Accent. Cần bật ít nhất một cách.");
}
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    NSArray *r = [AACTriggerVC aacRowsFor:ip.section][(NSUInteger)ip.row];
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    c.selectionStyle = UITableViewCellSelectionStyleNone;
    c.imageView.image = AACRowIconFixed(r[2], r[3]);
    c.textLabel.text = r[0];
    UISwitch *sw = [UISwitch new];
    sw.on = [NSUserDefaults.standardUserDefaults boolForKey:r[1]];
    objc_setAssociatedObject(sw, kAACSlKey, r[1], OBJC_ASSOCIATION_COPY_NONATOMIC);
    [sw addTarget:self action:@selector(aacSwitched:) forControlEvents:UIControlEventValueChanged];
    c.accessoryView = sw;
    return c;
}
- (void)aacSwitched:(UISwitch *)sw {
    NSArray *rows = [AACTriggerVC aacRows];
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    if (!sw.isOn) {
        NSUInteger on = 0;
        for (NSArray *r in rows) if ([d boolForKey:r[1]]) on++;
        if (on <= 1) {
            [sw setOn:YES animated:YES];
            UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Cách mở Accent")
                message:AACL(@"Cần bật ít nhất một cách để mở được Accent.") preferredStyle:UIAlertControllerStyleAlert];
            [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Đã hiểu") style:UIAlertActionStyleDefault handler:nil]];
            [self presentViewController:ac animated:YES completion:nil];
            return;
        }
    }
    NSString *key = objc_getAssociatedObject(sw, kAACSlKey);
    if (key.length) [d setBool:sw.isOn forKey:key];
    AACTriggerReload();
}
@end

// Mã VietQR động theo số tiền (chuẩn EMVCo / NAPAS, Vietcombank 970436).
static NSString *AACTLV(NSString *tag, NSString *v) { return [NSString stringWithFormat:@"%@%02lu%@", tag, (unsigned long)v.length, v]; }
static uint16_t AACCRC16(NSString *s) {
    const char *p = s.UTF8String;
    uint16_t c = 0xFFFF;
    for (; p && *p; p++) {
        c ^= (uint16_t)((uint8_t)*p) << 8;
        for (int i = 0; i < 8; i++) c = (c & 0x8000) ? (uint16_t)((c << 1) ^ 0x1021) : (uint16_t)(c << 1);
    }
    return c;
}
static NSString *AACVietQRPayload(NSUInteger amount, NSString *memo) {
    NSString *mai = [NSString stringWithFormat:@"%@%@%@", AACTLV(@"00", @"A000000727"),
                     AACTLV(@"01", [AACTLV(@"00", @"970436") stringByAppendingString:AACTLV(@"01", @"1052254908")]), AACTLV(@"02", @"QRIBFTTA")];
    NSMutableString *p = [NSMutableString string];
    [p appendString:AACTLV(@"00", @"01")];
    [p appendString:AACTLV(@"01", amount ? @"12" : @"11")];
    [p appendString:AACTLV(@"38", mai)];
    [p appendString:AACTLV(@"53", @"704")];
    if (amount) [p appendString:AACTLV(@"54", [NSString stringWithFormat:@"%lu", (unsigned long)amount])];
    [p appendString:AACTLV(@"58", @"VN")];
    if (memo.length) [p appendString:AACTLV(@"62", AACTLV(@"08", memo))];
    [p appendString:@"6304"];
    [p appendFormat:@"%04X", AACCRC16(p)];
    return p;
}

static UIImage *AACQRImage(NSString *payload, CGFloat side) {
    Class F = NSClassFromString(@"CIFilter"), C = NSClassFromString(@"CIContext");
    if (!F || !C) return nil;
    id f = ((id (*)(Class, SEL, NSString *))objc_msgSend)(F, NSSelectorFromString(@"filterWithName:"), @"CIQRCodeGenerator");
    if (!f) return nil;
    @try {
        [f setValue:[payload dataUsingEncoding:NSUTF8StringEncoding] forKey:@"inputMessage"];
        [f setValue:@"H" forKey:@"inputCorrectionLevel"];   // mức H: vẫn quét được khi có biểu tượng trái tim ở giữa
        id img = [f valueForKey:@"outputImage"];
        if (!img) return nil;
        SEL ex = NSSelectorFromString(@"extent");
        CGRect e = ((CGRect (*)(id, SEL))objc_msgSend)(img, ex);
        if (e.size.width <= 0) return nil;
        CGFloat sc = MAX(1, floor(side / e.size.width));
        id big = ((id (*)(id, SEL, CGAffineTransform))objc_msgSend)(img, NSSelectorFromString(@"imageByApplyingTransform:"), CGAffineTransformMakeScale(sc, sc));
        id ctx = ((id (*)(Class, SEL, id))objc_msgSend)(C, NSSelectorFromString(@"contextWithOptions:"), nil);
        CGRect be = ((CGRect (*)(id, SEL))objc_msgSend)(big, ex);
        CGImageRef cg = ((CGImageRef (*)(id, SEL, id, CGRect))objc_msgSend)(ctx, NSSelectorFromString(@"createCGImage:fromRect:"), big, be);
        if (!cg) return nil;
        UIImage *u = [UIImage imageWithCGImage:cg];
        CGImageRelease(cg);
        return u;
    } @catch (__unused id x) {
        return nil;
    }
}


// Một gói ủng hộ: biểu tượng · tên · số tiền · nút chọn. Nhấn vào thì thu nhỏ nhẹ (zoom out) rồi bật lại.
@interface AACDonateOption : UIControl
@property (nonatomic, strong) UIImageView *icon, *radio;
@property (nonatomic, strong) UILabel *name, *amount;
@property (nonatomic) BOOL picked;
@end

@implementation AACDonateOption
- (instancetype)initWithIcon:(UIImage *)img name:(NSString *)n amount:(NSString *)a {
    if (!(self = [super initWithFrame:CGRectZero])) return nil;
    self.layer.cornerRadius = 14;
    self.layer.borderWidth = 1;
    _icon = [[UIImageView alloc] initWithImage:[img imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate]];
    _icon.contentMode = UIViewContentModeScaleAspectFit;
    _name = [UILabel new];
    _name.text = n;
    _name.font = AACRoundedFont(15, UIFontWeightBold);
    _amount = [UILabel new];
    _amount.text = a;
    _amount.font = AACRoundedFont(14, UIFontWeightSemibold);
    _amount.textColor = UIColor.secondaryLabelColor;
    _radio = [UIImageView new];
    _radio.contentMode = UIViewContentModeCenter;
    for (UIView *v in @[_icon, _name, _amount, _radio]) { v.translatesAutoresizingMaskIntoConstraints = NO; v.userInteractionEnabled = NO; [self addSubview:v]; }
    [_name setContentCompressionResistancePriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
    [_amount setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [NSLayoutConstraint activateConstraints:@[
        [self.heightAnchor constraintEqualToConstant:52],
        [_icon.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:14],
        [_icon.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [_icon.widthAnchor constraintEqualToConstant:24],
        [_icon.heightAnchor constraintEqualToConstant:24],
        [_name.leadingAnchor constraintEqualToAnchor:_icon.trailingAnchor constant:10],
        [_name.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [_amount.leadingAnchor constraintGreaterThanOrEqualToAnchor:_name.trailingAnchor constant:8],
        [_amount.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [_radio.leadingAnchor constraintEqualToAnchor:_amount.trailingAnchor constant:10],
        [_radio.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-14],
        [_radio.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [_radio.widthAnchor constraintEqualToConstant:22],
    ]];
    [self aacApply];
    return self;
}
- (void)aacApply {
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:19 weight:UIImageSymbolWeightRegular];
    UIColor *lav = AACLavender();
    if (self.picked) {
        self.radio.image = [[UIImage systemImageNamed:@"checkmark.circle.fill" withConfiguration:cfg] imageWithTintColor:lav renderingMode:UIImageRenderingModeAlwaysOriginal];
        self.layer.borderColor = lav.CGColor;
        self.layer.borderWidth = 1.5;
        self.backgroundColor = [lav colorWithAlphaComponent:0.12];
        self.icon.tintColor = lav;
    } else {
        self.radio.image = [[UIImage systemImageNamed:@"circle" withConfiguration:cfg] imageWithTintColor:UIColor.tertiaryLabelColor renderingMode:UIImageRenderingModeAlwaysOriginal];
        self.layer.borderColor = [UIColor.separatorColor resolvedColorWithTraitCollection:self.traitCollection].CGColor;
        self.layer.borderWidth = 1;
        self.backgroundColor = AACCardColor();
        self.icon.tintColor = UIColor.secondaryLabelColor;
    }
}
- (void)setPicked:(BOOL)p { _picked = p; [self aacApply]; }
- (void)traitCollectionDidChange:(UITraitCollection *)prev { [super traitCollectionDidChange:prev]; [self aacApply]; }
- (void)setHighlighted:(BOOL)h {
    [super setHighlighted:h];
    [UIView animateWithDuration:0.32 delay:0 usingSpringWithDamping:0.62 initialSpringVelocity:0.6
                        options:(UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState)
                     animations:^{ self.transform = h ? CGAffineTransformMakeScale(0.96, 0.96) : CGAffineTransformIdentity; } completion:nil];
}
@end

@interface AACDonateVC : AACBaseTableVC
@property (nonatomic) NSInteger pick;
@property (nonatomic, strong) UIView *qrCard;
@property (nonatomic, strong) UIImageView *qrView;
@property (nonatomic, strong) NSArray<AACDonateOption *> *opts;
@end

@implementation AACDonateVC
- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }

+ (NSArray<NSDictionary *> *)aacPlans {
    return @[
        @{ @"n": AACL(@"Tặng gói mỳ tôm"), @"a": @10000, @"m": @"Tang ban goi my tom", @"i": @[@"takeoutbag.and.cup.and.straw.fill", @"bag.fill"] },
        @{ @"n": AACL(@"Tặng ly cà phê"),  @"a": @50000, @"m": @"Tang ban ly ca phe", @"i": @[@"cup.and.saucer.fill", @"mug.fill"] },
        @{ @"n": AACL(@"Tặng bát phở"),    @"a": @100000, @"m": @"Tang ban bat pho", @"i": @[@"frying.pan.fill", @"flame.fill"] },
        @{ @"n": AACL(@"Tặng bữa buffet"), @"a": @500000, @"m": @"Tang ban bua buffet", @"i": @[@"fork.knife", @"star.fill"] },
    ];
}

static NSString *AACVND(NSUInteger v) {
    NSNumberFormatter *f = [NSNumberFormatter new];
    f.numberStyle = NSNumberFormatterDecimalStyle;
    f.groupingSeparator = @".";
    f.usesGroupingSeparator = YES;
    return [[f stringFromNumber:@(v)] stringByAppendingString:@"đ"];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Donate";
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 60;
    if (self.pick < 0 || self.pick > 3) self.pick = 0;
    NSMutableArray *a = [NSMutableArray array];
    NSArray *plans = [AACDonateVC aacPlans];
    for (NSUInteger i = 0; i < plans.count; i++) {
        NSDictionary *p = plans[i];
        AACDonateOption *o = [[AACDonateOption alloc] initWithIcon:AACFoodGlyph((NSInteger)i, 22) name:p[@"n"] amount:AACVND([p[@"a"] unsignedIntegerValue])];
        o.tag = (NSInteger)i;
        o.picked = ((NSInteger)i == self.pick);
        [o addTarget:self action:@selector(aacPicked:) forControlEvents:UIControlEventTouchUpInside];
        [a addObject:o];
    }
    self.opts = a;
}

- (NSString *)aacMemo { return [AACDonateVC aacPlans][(NSUInteger)self.pick][@"m"]; }
- (UIImage *)aacQR {
    NSDictionary *p = [AACDonateVC aacPlans][(NSUInteger)self.pick];
    return AACQRImage(AACVietQRPayload([p[@"a"] unsignedIntegerValue], p[@"m"]), 600);
}

- (void)aacPicked:(AACDonateOption *)o {
    if (o.tag == self.pick) return;
    self.pick = o.tag;
    [UIView animateWithDuration:0.25 animations:^{ for (AACDonateOption *x in self.opts) x.picked = (x.tag == self.pick); }];
    [[UISelectionFeedbackGenerator new] selectionChanged];
    // QR thu nhỏ (zoom out) rồi bật lại với mã mới.
    UIView *card = self.qrCard;
    UIImage *next = [self aacQR];
    [UIView animateWithDuration:0.16 delay:0 options:UIViewAnimationOptionCurveEaseIn animations:^{
        card.transform = CGAffineTransformMakeScale(0.82, 0.82);
        card.alpha = 0.35;
    } completion:^(BOOL f) {
        self.qrView.image = next;
        [UIView animateWithDuration:0.5 delay:0 usingSpringWithDamping:0.62 initialSpringVelocity:0.8 options:0 animations:^{
            card.transform = CGAffineTransformIdentity;
            card.alpha = 1;
        } completion:nil];
    }];
    [self.tableView reloadRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:3 inSection:2]] withRowAnimation:UITableViewRowAnimationFade];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 3; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return s == 2 ? 4 : 1; }
- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s {
    return s == 2 ? AACL(@"Accent luôn miễn phí. Mỗi món quà nhỏ là động lực để mình làm thêm tính năng mới. Cảm ơn bạn rất nhiều ♡") : nil;
}

- (UITableViewCell *)aacInfoRow:(NSString *)k value:(NSString *)v copy:(BOOL)cp {
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    c.tag = 9001;
    c.selectionStyle = cp ? UITableViewCellSelectionStyleDefault : UITableViewCellSelectionStyleNone;
    UILabel *kl = [UILabel new], *vl = [UILabel new];
    kl.text = k;
    kl.font = AACDescFont(14);
    kl.textColor = UIColor.secondaryLabelColor;
    vl.text = v;
    vl.font = AACRoundedFont(15, UIFontWeightBold);
    vl.adjustsFontSizeToFitWidth = YES;
    vl.minimumScaleFactor = 0.7;
    UIView *cv = c.contentView;
    for (UIView *x in @[kl, vl]) { x.translatesAutoresizingMaskIntoConstraints = NO; [cv addSubview:x]; }
    UILayoutGuide *g = cv.layoutMarginsGuide;
    NSMutableArray *cs = [@[
        [kl.leadingAnchor constraintEqualToAnchor:g.leadingAnchor],
        [kl.widthAnchor constraintEqualToConstant:112],
        [kl.topAnchor constraintEqualToAnchor:cv.topAnchor constant:15],
        [kl.bottomAnchor constraintEqualToAnchor:cv.bottomAnchor constant:-15],
        [vl.leadingAnchor constraintEqualToAnchor:kl.trailingAnchor constant:8],
        [vl.centerYAnchor constraintEqualToAnchor:kl.centerYAnchor],
    ] mutableCopy];
    if (cp) {
        UIImageView *iv = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"doc.on.doc" withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:14 weight:UIImageSymbolWeightRegular]]];
        iv.tintColor = UIColor.tertiaryLabelColor;
        iv.translatesAutoresizingMaskIntoConstraints = NO;
        [cv addSubview:iv];
        [cs addObjectsFromArray:@[
            [iv.trailingAnchor constraintEqualToAnchor:g.trailingAnchor],
            [iv.centerYAnchor constraintEqualToAnchor:kl.centerYAnchor],
            [vl.trailingAnchor constraintLessThanOrEqualToAnchor:iv.leadingAnchor constant:-8],
        ]];
    } else {
        [cs addObject:[vl.trailingAnchor constraintLessThanOrEqualToAnchor:g.trailingAnchor]];
    }
    [NSLayoutConstraint activateConstraints:cs];
    return c;
}

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    if (ip.section == 0) {
        UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
        c.tag = 9001;
        c.selectionStyle = UITableViewCellSelectionStyleNone;
        if (!self.qrCard) {
            UIView *card = [UIView new];
            card.backgroundColor = UIColor.whiteColor;
            card.layer.cornerRadius = 22;
            UIImageView *qr = [UIImageView new];
            qr.translatesAutoresizingMaskIntoConstraints = NO;
            qr.image = [self aacQR];
            qr.layer.magnificationFilter = kCAFilterNearest;
            qr.contentMode = UIViewContentModeScaleAspectFit;
            [card addSubview:qr];
            // Biểu tượng trái tim ở giữa mã
            UIView *logo = [UIView new];
            logo.translatesAutoresizingMaskIntoConstraints = NO;
            logo.backgroundColor = UIColor.whiteColor;
            logo.layer.cornerRadius = 9;
            UIImageView *hv = [[UIImageView alloc] initWithImage:[[UIImage systemImageNamed:@"heart.fill" withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:20 weight:UIImageSymbolWeightBold]]
                                                                  imageWithTintColor:[UIColor colorWithRed:0.89 green:0.12 blue:0.22 alpha:1] renderingMode:UIImageRenderingModeAlwaysOriginal]];
            hv.translatesAutoresizingMaskIntoConstraints = NO;
            [logo addSubview:hv];
            [card addSubview:logo];
            [NSLayoutConstraint activateConstraints:@[
                [qr.topAnchor constraintEqualToAnchor:card.topAnchor constant:16],
                [qr.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16],
                [qr.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16],
                [qr.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-16],
                [logo.centerXAnchor constraintEqualToAnchor:qr.centerXAnchor],
                [logo.centerYAnchor constraintEqualToAnchor:qr.centerYAnchor],
                [logo.widthAnchor constraintEqualToConstant:38],
                [logo.heightAnchor constraintEqualToConstant:38],
                [hv.centerXAnchor constraintEqualToAnchor:logo.centerXAnchor],
                [hv.centerYAnchor constraintEqualToAnchor:logo.centerYAnchor],
            ]];
            self.qrCard = card;
            self.qrView = qr;
        }
        UIView *card = self.qrCard;
        [card removeFromSuperview];
        card.translatesAutoresizingMaskIntoConstraints = NO;
        [c.contentView addSubview:card];
        [NSLayoutConstraint activateConstraints:@[
            [card.topAnchor constraintEqualToAnchor:c.contentView.topAnchor constant:18],
            [card.bottomAnchor constraintEqualToAnchor:c.contentView.bottomAnchor constant:-18],
            [card.centerXAnchor constraintEqualToAnchor:c.contentView.centerXAnchor],
            [card.widthAnchor constraintEqualToConstant:232],
            [card.heightAnchor constraintEqualToConstant:232],
        ]];
        return c;
    }
    if (ip.section == 1) {
        UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
        c.tag = 9001;
        c.selectionStyle = UITableViewCellSelectionStyleNone;
        UIStackView *st = [[UIStackView alloc] initWithArrangedSubviews:self.opts];
        st.axis = UILayoutConstraintAxisVertical;
        st.spacing = 10;
        st.translatesAutoresizingMaskIntoConstraints = NO;
        [c.contentView addSubview:st];
        [NSLayoutConstraint activateConstraints:@[
            [st.topAnchor constraintEqualToAnchor:c.contentView.topAnchor constant:14],
            [st.bottomAnchor constraintEqualToAnchor:c.contentView.bottomAnchor constant:-14],
            [st.leadingAnchor constraintEqualToAnchor:c.contentView.leadingAnchor constant:14],
            [st.trailingAnchor constraintEqualToAnchor:c.contentView.trailingAnchor constant:-14],
        ]];
        return c;
    }
    switch (ip.row) {
        case 0: return [self aacInfoRow:AACL(@"Ngân hàng") value:@"Vietcombank" copy:NO];
        case 1: return [self aacInfoRow:AACL(@"Số tài khoản") value:@"1052254908" copy:YES];
        case 2: return [self aacInfoRow:AACL(@"Chủ tài khoản") value:@"TRAN THANH BINH" copy:NO];
        default: return [self aacInfoRow:AACL(@"Nội dung") value:[self aacMemo] copy:YES];
    }
}

- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    if (ip.section != 2) return;
    if (ip.row == 1) AACCopyToast(self, @"1052254908");
    else if (ip.row == 3) AACCopyToast(self, [self aacMemo]);
}
@end

static void ClearCrash(void);
// ==== Mục "Khác": nhật ký gỡ lỗi của cả ứng dụng (crash do bất kỳ dylib nào, MetricKit, bị hệ thống đóng khi chạy nền)
static NSString *AACDebugDir(void) {
    NSString *d = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject ?: NSTemporaryDirectory();
    return d;
}
static NSString *AACMXPath(void) { return [AACDebugDir() stringByAppendingPathComponent:@"aac_metrickit.txt"]; }
static NSString *AACMXText(void) { return [NSString stringWithContentsOfFile:AACMXPath() encoding:NSUTF8StringEncoding error:nil]; }
static NSString *AACKillText(void) { return [NSUserDefaults.standardUserDefaults stringForKey:kLastKillKey]; }
static BOOL AACHasDebug(void) { return PeekCrash().length || AACMXText().length || AACKillText().length; }

static NSString *AACDebugHeader(void) {
    NSBundle *b = NSBundle.mainBundle;
    UIDevice *dv = UIDevice.currentDevice;
    return [NSString stringWithFormat:@"%@ %@ (%@) · %@ · iOS %@ · %@\n",
            [b objectForInfoDictionaryKey:@"CFBundleName"] ?: @"?", [b objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"?",
            b.bundleIdentifier ?: @"?", dv.model, dv.systemVersion, AACSignedIDMismatch() ? @"ký lại khác bundle ID" : @"chữ ký khớp"];
}

@interface AACTextVC : UIViewController
@property (nonatomic, copy) NSString *text;
@end
@implementation AACTextVC
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = AACBgColor();
    UITextView *tv = [[UITextView alloc] initWithFrame:self.view.bounds];
    tv.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    tv.editable = NO;
    tv.backgroundColor = UIColor.clearColor;
    UIFont *mono;
    {
        AAC_FONT_INNER_SCOPE;   // nội dung nhật ký giữ phông hệ thống, không theo phông của Accent/ứng dụng
        mono = [UIFont monospacedSystemFontOfSize:11 weight:UIFontWeightRegular];
    }
    tv.font = mono;
    tv.textContainerInset = UIEdgeInsetsMake(16, 12, 30, 12);
    tv.text = self.text;
    [self.view addSubview:tv];
    self.navigationItem.rightBarButtonItem = AACGlassItem(AACCircleButton(@"square.and.arrow.up", self, @selector(aacShare)));
}
- (void)aacShare {
    UIActivityViewController *a = [[UIActivityViewController alloc] initWithActivityItems:@[self.text ?: @""] applicationActivities:nil];
    a.popoverPresentationController.sourceView = self.view;
    a.popoverPresentationController.sourceRect = CGRectMake(self.view.bounds.size.width - 40, 0, 1, 1);
    [self presentViewController:a animated:YES completion:nil];
}
@end

static UIFont *AACSysFont(CGFloat size, UIFontWeight w);
@interface AACDebugVC : AACBaseTableVC
@property (nonatomic, copy) NSArray<NSArray<NSString *> *> *items;   // [tiêu đề, nội dung]
@end

// Khác: giao diện Accent (kiểu chữ, kiểu icon) + nhật ký gỡ lỗi (chỉ hiện khi có dữ liệu)
@implementation AACDebugVC
- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }
- (void)aacLoad {
    NSMutableArray *a = [NSMutableArray array];
    NSString *c = PeekCrash(), *m = AACMXText(), *k = AACKillText();
    if (c.length) [a addObject:@[AACL(@"Crash lần trước"), c]];
    if (k.length) [a addObject:@[AACL(@"Bị hệ thống đóng khi chạy nền"), k]];
    if (m.length) [a addObject:@[AACL(@"Chẩn đoán của iOS (MetricKit)"), m]];
    self.items = a;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = AACL(@"Khác");
    [self aacLoad];
}
- (NSString *)aacAll {
    NSMutableString *s = [NSMutableString stringWithString:AACDebugHeader()];
    for (NSArray *it in self.items) [s appendFormat:@"\n===== %@ =====\n%@\n", it[0], it[1]];
    return s;
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return self.items.count ? 3 : 1; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return s == 0 ? 2 : (s == 1 ? (NSInteger)self.items.count : 3); }
- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s { return s == 0 ? AACL(@"Giao diện Accent") : (s == 1 ? AACL(@"Nhật ký gỡ lỗi") : nil); }
- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s {
    return s == 2 ? AACL(@"Ghi lại lỗi của cả ứng dụng, không riêng Accent: crash do bất kỳ tweak/dylib nào, lần bị iOS đóng khi chạy nền và chẩn đoán MetricKit. Gửi nhật ký cho tác giả để được hỗ trợ.") : nil;
}
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    if (ip.section == 0) {
        c.textLabel.text = ip.row == 0 ? AACL(@"Kiểu chữ của Accent") : AACL(@"Kiểu icon");
        NSString *v = ip.row == 0 ? AACPanelFontLabel(AACPanelFontMode()) : (AACIconStyleIOS() ? AACL(@"Icon iOS") : AACL(@"Icon màu"));
        c.accessoryView = AACChevronAccessory(v);
        return c;
    }
    if (ip.section == 1) {
        // chỉ tiêu đề nhỏ; chạm để xem đầy đủ
        c.tag = 9001;
        c.textLabel.text = self.items[(NSUInteger)ip.row][0];
        c.textLabel.font = AACSysFont(15, UIFontWeightSemibold);
        c.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        return c;
    }
    NSArray *titles = @[AACL(@"Sao chép tất cả"), AACL(@"Chia sẻ nhật ký…"), AACL(@"Xoá nhật ký")];
    c.textLabel.text = titles[(NSUInteger)ip.row];
    c.textLabel.textColor = ip.row == 2 ? UIColor.systemRedColor : self.view.tintColor;
    return c;
}
- (void)tableView:(UITableView *)tv willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)ip {
    [super tableView:tv willDisplayCell:cell forRowAtIndexPath:ip];
    if (ip.section == 1) cell.textLabel.font = AACSysFont(15, UIFontWeightSemibold);
}
- (void)aacReloadAll {
    if (self.navigationController) AACStyleNavBar(self.navigationController);
    for (UIViewController *vc in self.navigationController.viewControllers)
        if ([vc isKindOfClass:UITableViewController.class]) [((UITableViewController *)vc).tableView reloadData];
}
- (void)aacPick:(NSInteger)which cell:(UITableViewCell *)cell {
    NSString *title = which == 0 ? AACL(@"Kiểu chữ của Accent") : AACL(@"Kiểu icon");
    NSArray *names = which == 0 ? AACPanelFontChoices()
                                : @[AACL(@"Icon màu — không nền, mỗi mục một màu"), AACL(@"Icon iOS — ô vuông màu như Cài đặt")];
    NSInteger cur = which == 0 ? AACPanelFontMode() : (AACIconStyleIOS() ? 1 : 0);
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:title
        message:(which == 0 ? AACL(@"Google Sans Flex và Plus Jakarta Sans (Google Fonts, giấy phép OFL) được tải về một lần khi chọn; cần mạng. Trong lúc tải, Accent dùng kiểu Đậm.") : nil)
        preferredStyle:UIAlertControllerStyleActionSheet];
    __weak typeof(self) ws = self;
    for (NSInteger i = 0; i < (NSInteger)names.count; i++) {
        NSString *t = names[(NSUInteger)i];
        if (cur == i) t = [@"✓ " stringByAppendingString:t];
        [ac addAction:[UIAlertAction actionWithTitle:t style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
            if (which == 0) {
                [NSUserDefaults.standardUserDefaults setInteger:i forKey:kPanelFontKey];
                gPanelFontMode = (int)i;
            } else {
                AACSetIconStyleIOS(i == 1);
            }
            [ws aacReloadAll];
            if (which == 0 && i >= 2) AACRoundedFont(17, UIFontWeightBold);   // bắt đầu tải phông nếu chưa có
        }]];
    }
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Huỷ") style:UIAlertActionStyleCancel handler:nil]];
    ac.popoverPresentationController.sourceView = cell ?: self.view;
    ac.popoverPresentationController.sourceRect = (cell ?: self.view).bounds;
    [self presentViewController:ac animated:YES completion:nil];
}
- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    if (ip.section == 0) { [self aacPick:ip.row cell:[tv cellForRowAtIndexPath:ip]]; return; }
    if (ip.section == 1) {
        AACTextVC *v = [AACTextVC new];
        v.title = self.items[(NSUInteger)ip.row][0];
        v.text = [AACDebugHeader() stringByAppendingString:self.items[(NSUInteger)ip.row][1]];
        [self.navigationController pushViewController:v animated:YES];
        return;
    }
    if (ip.row == 0) { AACCopyToast(self, [self aacAll]); return; }
    if (ip.row == 1) {
        UIActivityViewController *a = [[UIActivityViewController alloc] initWithActivityItems:@[[self aacAll]] applicationActivities:nil];
        UITableViewCell *cell = [tv cellForRowAtIndexPath:ip];
        a.popoverPresentationController.sourceView = cell ?: self.view;
        a.popoverPresentationController.sourceRect = (cell ?: self.view).bounds;
        [self presentViewController:a animated:YES completion:nil];
        return;
    }
    ClearCrash();
    [NSFileManager.defaultManager removeItemAtPath:AACMXPath() error:nil];
    [NSUserDefaults.standardUserDefaults removeObjectForKey:kLastKillKey];
    [self aacLoad];
    [tv reloadData];
}
@end

// ==== Ghi công: các tinh chỉnh và tài nguyên mã nguồn mở mà Accent dựa theo
@interface AACCreditVC : AACBaseTableVC
@end

@implementation AACCreditVC
- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }
// tên · nhà phát triển · dùng cho · biểu tượng · liên kết
+ (NSArray<NSArray<NSString *> *> *)aacRowsFor:(NSInteger)s {
    if (s == 0) return @[
        @[@"ColorfulWallpaperX", @"owngoal-dev", AACL(@"Màu nền"), @"drop", @"https://github.com/owngoal-dev/ColorfulWallpaperX"],
        @[@"ShowMyTouches", @"dayanch96", AACL(@"Hiển thị chạm"), @"hand.tap", @"https://github.com/dayanch96/ShowMyTouches"],
        @[@"Touch-Viz", @"82Flex", AACL(@"Hiển thị chạm"), @"hand.point.up.left", @"https://github.com/owngoal-dev/Touch-Viz"],
    ];
    return @[
        @[@"ColorfulX", @"Lakr233", AACL(@"Màu nền"), @"paintpalette", @"https://github.com/Lakr233/ColorfulX"],
        @[@"LNTouchVisualizer", @"LeoNatan", AACL(@"Hiển thị chạm"), @"chevron.left.forwardslash.chevron.right", @"https://github.com/LeoNatan/LNTouchVisualizer"],
        @[@"Phosphor Icons", @"Phosphor Icons · MIT", AACL(@"Kiểu icon"), @"star", @"https://phosphoricons.com"],
        @[@"Google Sans Flex", @"Google · OFL", AACL(@"Kiểu chữ của Accent"), @"textformat", @"https://fonts.google.com/specimen/Google+Sans+Flex"],
        @[@"Plus Jakarta Sans", @"Tokotype · OFL", AACL(@"Kiểu chữ của Accent"), @"textformat", @"https://fonts.google.com/specimen/Plus+Jakarta+Sans"],
    ];
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = AACL(@"Ghi công");
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 60;
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 2; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return (NSInteger)[AACCreditVC aacRowsFor:s].count; }
- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s { return s == 0 ? AACL(@"Nhà phát triển tinh chỉnh") : AACL(@"Thư viện & tài nguyên"); }
- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s {
    return s == 1 ? AACL(@"Cảm ơn các nhà phát triển đã chia sẻ mã nguồn mở. Accent viết lại các tính năng này theo ý tưởng và mã nguồn của họ. Chạm để mở trang dự án.") : nil;
}
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    NSArray<NSString *> *r = [AACCreditVC aacRowsFor:ip.section][(NSUInteger)ip.row];
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    c.tag = 9002;
    c.imageView.image = AACRowIcon(r[3], AACLavender());
    c.textLabel.text = r[0];
    c.detailTextLabel.text = [NSString stringWithFormat:AACL(@"bởi %@ · %@"), r[1], r[2]];
    UIImageView *go = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"arrow.up.right"]];
    go.tintColor = UIColor.tertiaryLabelColor;
    c.accessoryView = go;
    return c;
}
- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    AACOpenURL([AACCreditVC aacRowsFor:ip.section][(NSUInteger)ip.row][4]);
}
@end

// ==== Lời cảm ơn: popup ngẫu nhiên một món (mỳ tôm, cà phê, phở, buffet) — bấm "Mời mình…" mở trang Donate đã chọn sẵn món đó.
// Giao diện theo popup "Ủng hộ" của Chroma: thẻ kính tối nằm sát đáy màn hình, chữ SF hệ thống.
static UIFont *AACSysFont(CGFloat size, UIFontWeight w) {
    AAC_FONT_INNER_SCOPE;   // không bị phông tuỳ chỉnh / cỡ chữ của ứng dụng thay đổi
    return [UIFont systemFontOfSize:size weight:w];
}

@interface AACThanksVC : UIViewController
@property (nonatomic) NSInteger item;
@property (nonatomic, copy) void (^onDonate)(NSInteger item);
@property (nonatomic, strong) UIView *card, *dim, *iconWrap;
@end

@implementation AACThanksVC

+ (NSString *)aacPhrase:(NSInteger)i {
    switch (i) {
        case 0: return AACL(@"một gói mỳ tôm");
        case 2: return AACL(@"một bát phở");
        case 3: return AACL(@"một bữa buffet");
        default: return AACL(@"một ly cà phê");
    }
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.clearColor;
    UIColor *salmon = [UIColor colorWithRed:0.88 green:0.43 blue:0.41 alpha:1];
    UIColor *white = UIColor.whiteColor;

    UIView *dim = [[UIView alloc] initWithFrame:self.view.bounds];
    dim.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    dim.backgroundColor = [UIColor colorWithWhite:0 alpha:0.3];
    dim.alpha = 0;
    [dim addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(aacLater)]];
    [self.view addSubview:dim];
    self.dim = dim;

    // Thẻ kính tối, bo góc theo góc màn hình, viền sáng mảnh
    UIView *card = [UIView new];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.layer.cornerRadius = 44;
    card.layer.cornerCurve = kCACornerCurveContinuous;
    card.layer.borderWidth = 1;
    card.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.10].CGColor;
    card.clipsToBounds = YES;
    UIVisualEffectView *bg = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterialDark]];
    bg.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:bg];
    UIView *shade = [UIView new];
    shade.translatesAutoresizingMaskIntoConstraints = NO;
    shade.backgroundColor = [UIColor colorWithWhite:0.10 alpha:0.55];
    [bg.contentView addSubview:shade];
    // Ánh hồng toả ra từ biểu tượng
    CAGradientLayer *glow = [CAGradientLayer layer];
    glow.type = kCAGradientLayerRadial;
    glow.colors = @[(id)[salmon colorWithAlphaComponent:0.50].CGColor, (id)[salmon colorWithAlphaComponent:0.16].CGColor, (id)[salmon colorWithAlphaComponent:0].CGColor];
    glow.locations = @[@0, @0.45, @1];
    glow.startPoint = CGPointMake(0.5, 0.5);
    glow.endPoint = CGPointMake(1, 1);
    glow.frame = CGRectMake(0, 0, 440, 440);
    [bg.contentView.layer addSublayer:glow];

    // Biểu tượng tròn 76pt + huy hiệu trái tim
    UIView *wrap = [UIView new];
    wrap.translatesAutoresizingMaskIntoConstraints = NO;
    UIView *circle = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 76, 76)];
    circle.layer.cornerRadius = 38;
    circle.clipsToBounds = YES;
    CAGradientLayer *cg = [CAGradientLayer layer];
    cg.frame = circle.bounds;
    cg.colors = @[(id)[UIColor colorWithRed:0.94 green:0.56 blue:0.49 alpha:1].CGColor, (id)[UIColor colorWithRed:0.84 green:0.33 blue:0.33 alpha:1].CGColor];
    cg.startPoint = CGPointMake(0.25, 0.0);
    cg.endPoint = CGPointMake(0.75, 1.0);
    [circle.layer addSublayer:cg];
    // Biểu tượng món luôn màu trắng (vẽ sẵn màu, không bị màu nhấn tô lại)
    UIImageView *gl = [[UIImageView alloc] initWithImage:[AACFoodGlyph(self.item, 40) imageWithTintColor:white renderingMode:UIImageRenderingModeAlwaysOriginal]];
    gl.frame = CGRectMake(18, 18, 40, 40);
    gl.contentMode = UIViewContentModeScaleAspectFit;
    [circle addSubview:gl];
    [wrap addSubview:circle];
    UIView *badge = [[UIView alloc] initWithFrame:CGRectMake(53, 52, 26, 26)];
    badge.backgroundColor = white;
    badge.layer.cornerRadius = 13;
    UIImageView *hv = [[UIImageView alloc] initWithImage:[[UIImage systemImageNamed:@"heart.fill" withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:12 weight:UIImageSymbolWeightBold]]
                                                          imageWithTintColor:[UIColor colorWithRed:0.90 green:0.30 blue:0.30 alpha:1] renderingMode:UIImageRenderingModeAlwaysOriginal]];
    hv.frame = badge.bounds;
    hv.contentMode = UIViewContentModeCenter;
    [badge addSubview:hv];
    [wrap addSubview:badge];
    wrap.layer.shadowColor = salmon.CGColor;
    wrap.layer.shadowOpacity = 0.5;
    wrap.layer.shadowRadius = 20;
    wrap.layer.shadowOffset = CGSizeZero;
    self.iconWrap = wrap;

    UILabel *title = [UILabel new];
    title.text = AACL(@"Bạn thích Accent chứ?");
    title.font = AACSysFont(28, UIFontWeightBold);
    title.textColor = white;
    title.textAlignment = NSTextAlignmentCenter;
    title.numberOfLines = 0;
    title.adjustsFontSizeToFitWidth = YES;
    title.minimumScaleFactor = 0.75;
    UILabel *body = [UILabel new];
    body.text = [NSString stringWithFormat:AACL(@"Mình làm Accent trong thời gian rảnh. Nếu nó giúp trải nghiệm của bạn tốt hơn, %@ sẽ giúp mình tiếp tục."), [AACThanksVC aacPhrase:self.item]];
    body.font = AACSysFont(17, UIFontWeightRegular);
    body.textColor = [UIColor colorWithWhite:1 alpha:0.62];
    body.textAlignment = NSTextAlignmentCenter;
    body.numberOfLines = 0;

    // Nút viên thuốc màu hồng cam, viền sáng trên, ánh toả
    UIButton *go = [UIButton buttonWithType:UIButtonTypeCustom];
    go.backgroundColor = salmon;
    go.layer.cornerRadius = 24;
    go.layer.cornerCurve = kCACornerCurveContinuous;
    go.layer.borderWidth = 1;
    go.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.30].CGColor;
    go.layer.shadowColor = salmon.CGColor;
    go.layer.shadowOpacity = 0.55;
    go.layer.shadowRadius = 14;
    go.layer.shadowOffset = CGSizeZero;
    [go setImage:[AACFoodGlyph(self.item, 24) imageWithTintColor:white renderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
    [go setTitle:[NSString stringWithFormat:AACL(@"Mời mình %@"), [AACThanksVC aacPhrase:self.item]] forState:UIControlStateNormal];
    [go setTitleColor:white forState:UIControlStateNormal];
    go.titleLabel.font = AACSysFont(20, UIFontWeightSemibold);
    go.titleLabel.adjustsFontSizeToFitWidth = YES;
    go.titleLabel.minimumScaleFactor = 0.7;
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    go.titleEdgeInsets = UIEdgeInsetsMake(0, 12, 0, -12);
    go.imageEdgeInsets = UIEdgeInsetsMake(0, -6, 0, 6);
    go.adjustsImageWhenHighlighted = NO;
#pragma clang diagnostic pop
    [go addTarget:self action:@selector(aacGo) forControlEvents:UIControlEventTouchUpInside];
    [go addTarget:self action:@selector(aacPress:) forControlEvents:UIControlEventTouchDown | UIControlEventTouchDragEnter];
    [go addTarget:self action:@selector(aacRelease:) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside | UIControlEventTouchCancel | UIControlEventTouchDragExit];

    UIButton *later = [UIButton buttonWithType:UIButtonTypeCustom];
    [later setTitle:AACL(@"Để sau") forState:UIControlStateNormal];
    [later setTitleColor:[UIColor colorWithWhite:1 alpha:0.55] forState:UIControlStateNormal];
    [later setTitleColor:[UIColor colorWithWhite:1 alpha:0.3] forState:UIControlStateHighlighted];
    later.titleLabel.font = AACSysFont(18, UIFontWeightSemibold);
    [later addTarget:self action:@selector(aacLater) forControlEvents:UIControlEventTouchUpInside];

    for (UIView *v in @[wrap, title, body, go, later]) { v.translatesAutoresizingMaskIntoConstraints = NO; [card addSubview:v]; }
    [self.view addSubview:card];
    self.card = card;
    NSLayoutConstraint *maxW = [card.widthAnchor constraintLessThanOrEqualToConstant:460];
    NSLayoutConstraint *fillW = [card.widthAnchor constraintEqualToAnchor:self.view.widthAnchor constant:-20];
    fillW.priority = UILayoutPriorityDefaultHigh;
    [NSLayoutConstraint activateConstraints:@[
        [card.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.view.leadingAnchor constant:10],
        [card.trailingAnchor constraintLessThanOrEqualToAnchor:self.view.trailingAnchor constant:-10],
        [card.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [card.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor constant:-10],
        maxW, fillW,
        [bg.topAnchor constraintEqualToAnchor:card.topAnchor],
        [bg.bottomAnchor constraintEqualToAnchor:card.bottomAnchor],
        [bg.leadingAnchor constraintEqualToAnchor:card.leadingAnchor],
        [bg.trailingAnchor constraintEqualToAnchor:card.trailingAnchor],
        [shade.topAnchor constraintEqualToAnchor:bg.contentView.topAnchor],
        [shade.bottomAnchor constraintEqualToAnchor:bg.contentView.bottomAnchor],
        [shade.leadingAnchor constraintEqualToAnchor:bg.contentView.leadingAnchor],
        [shade.trailingAnchor constraintEqualToAnchor:bg.contentView.trailingAnchor],
        [wrap.topAnchor constraintEqualToAnchor:card.topAnchor constant:32],
        [wrap.centerXAnchor constraintEqualToAnchor:card.centerXAnchor],
        [wrap.widthAnchor constraintEqualToConstant:80],
        [wrap.heightAnchor constraintEqualToConstant:80],
        [title.topAnchor constraintEqualToAnchor:wrap.bottomAnchor constant:18],
        [title.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:22],
        [title.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-22],
        [body.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:8],
        [body.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:26],
        [body.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-26],
        [go.topAnchor constraintEqualToAnchor:body.bottomAnchor constant:26],
        [go.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:23],
        [go.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-23],
        [go.heightAnchor constraintEqualToConstant:48],
        [later.topAnchor constraintEqualToAnchor:go.bottomAnchor constant:8],
        [later.centerXAnchor constraintEqualToAnchor:card.centerXAnchor],
        [later.heightAnchor constraintEqualToConstant:44],
        [later.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-22],
    ]];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    // Ánh hồng: tâm ở giữa biểu tượng, phủ nửa trên thẻ
    UIVisualEffectView *bg = nil;
    for (UIView *v in self.card.subviews) if ([v isKindOfClass:UIVisualEffectView.class]) { bg = (UIVisualEffectView *)v; break; }
    for (CALayer *l in bg.contentView.layer.sublayers) {
        if (![l isKindOfClass:CAGradientLayer.class]) continue;
        CGFloat w = self.card.bounds.size.width;
        CGFloat cy = CGRectGetMidY(self.iconWrap.frame);
        CGFloat r = MAX(w * 0.75, 260);
        l.anchorPoint = CGPointMake(0.5, 0.5);
        l.bounds = CGRectMake(0, 0, r * 2, r * 2);
        l.position = CGPointMake(w / 2, cy);
    }
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [self.view layoutIfNeeded];
    CGFloat h = self.card.bounds.size.height + 40;
    self.card.transform = CGAffineTransformMakeTranslation(0, h);
    self.card.alpha = 1;
    [UIView animateWithDuration:0.25 animations:^{ self.dim.alpha = 1; }];
    [UIView animateWithDuration:0.55 delay:0 usingSpringWithDamping:0.82 initialSpringVelocity:0.4 options:0 animations:^{
        self.card.transform = CGAffineTransformIdentity;
    } completion:nil];
    self.iconWrap.transform = CGAffineTransformMakeScale(0.5, 0.5);
    [UIView animateWithDuration:0.7 delay:0.15 usingSpringWithDamping:0.5 initialSpringVelocity:0.9 options:0 animations:^{
        self.iconWrap.transform = CGAffineTransformIdentity;
    } completion:nil];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.card.alpha = 0;
}

- (void)aacPress:(UIButton *)b { [UIView animateWithDuration:0.18 animations:^{ b.transform = CGAffineTransformMakeScale(0.96, 0.96); }]; }
- (void)aacRelease:(UIButton *)b {
    [UIView animateWithDuration:0.4 delay:0 usingSpringWithDamping:0.6 initialSpringVelocity:0.8 options:UIViewAnimationOptionAllowUserInteraction animations:^{ b.transform = CGAffineTransformIdentity; } completion:nil];
}

- (void)aacClose:(void (^)(void))done {
    CGFloat h = self.card.bounds.size.height + 40;
    [UIView animateWithDuration:0.28 delay:0 options:UIViewAnimationOptionCurveEaseIn animations:^{
        self.dim.alpha = 0;
        self.card.transform = CGAffineTransformMakeTranslation(0, h);
    } completion:^(BOOL f) {
        [self dismissViewControllerAnimated:NO completion:done];
    }];
}

- (void)aacLater { [self aacClose:nil]; }

- (void)aacGo {
    NSInteger it = self.item;
    void (^cb)(NSInteger) = self.onDonate;
    [self aacClose:^{ if (cb) cb(it); }];
}
@end

// ---- Pet pixel: ngựa nhìn nghiêng (thiết kế riêng của Accent), 11 dáng × 100 skin × 16 vật phẩm, lưới 32×36.
#define AACPET_W 32
#define AACPET_H 36
#define AACPET_SPECIES 11
#define AACPET_PALS 100
#define AACPET_ACCS 16
#define AACPET_FACES 15
static const uint32_t kAACPetBasePal[12][6] = {   // thân · bóng · sáng · mõm · bờm · bờm tối
    {0xB7774A, 0x8A5232, 0xD39A6A, 0xE8C6A0, 0x4A2E22, 0x2E1C16},  // nâu
    {0xF4F1EC, 0xCFC8BE, 0xFFFFFF, 0xFFE3E0, 0xC9B8E8, 0x9C88C8},  // trắng
    {0x4A4552, 0x2E2A36, 0x6C6678, 0x8A8494, 0x22202A, 0x141218},  // đen
    {0xF2C46A, 0xD09A3E, 0xFFDC96, 0xFFF0CC, 0xFFF4DC, 0xE8D2A8},  // vàng kem
    {0xA9AFBA, 0x7E8592, 0xC9CED6, 0xE2E5EA, 0x5A606C, 0x3E434E},  // xám
    {0xFFB2CC, 0xE07CA2, 0xFFD2E0, 0xFFE8EF, 0xFF5E9A, 0xD03A74},  // hồng
    {0xB9A2EC, 0x8A70CC, 0xD8C8FF, 0xF0E8FF, 0x6A4FC8, 0x4A34A0},  // tím
    {0x8EC2F2, 0x5E92D2, 0xBADCFF, 0xE6F2FF, 0x3C6CC8, 0x284CA0},  // xanh dương
    {0x9EE2C0, 0x66B894, 0xC6F4DC, 0xEEFCF4, 0x3EA27A, 0x267A5A},  // bạc hà
    {0xF7A456, 0xD07632, 0xFFC68C, 0xFFE6C8, 0xC2461E, 0x8E2E14},  // cam
    {0xF48A80, 0xCC5E58, 0xFFB4AC, 0xFFE0DA, 0x8E2E3E, 0x641E2A},  // san hô
    {0x8E4A2C, 0x66321C, 0xAE6A44, 0xD9A882, 0xE8D8C0, 0xBCA88E},  // hạt dẻ
};
// Skin 12…99: 22 màu × 4 hoa văn (đốm · vớ trắng · bờm cầu vồng · lang)
static const uint32_t kAACPetHue[22][2] = {   // thân · bờm
    {0xE8584E, 0x7A1E26}, {0xF59A4A, 0x8E3A12}, {0xF7D154, 0xB8741C}, {0xC9E15A, 0x5E8A1E}, {0x7CCB6A, 0x2E6E34},
    {0x8FE0C0, 0x2E8A6A}, {0x5CC8C8, 0x1E6E78}, {0x8CCBF2, 0x2E6EB0}, {0x5E8EE8, 0x22357A}, {0x6A6AD8, 0x2A2470},
    {0xA784E6, 0x4E2A8E}, {0xD88CE0, 0x7A2E8A}, {0xFF9EC4, 0xC2306E}, {0xFFB8A0, 0xC8563E}, {0xA86E48, 0x3E241A},
    {0xF2E2C0, 0xA88A5A}, {0xB4B8C0, 0x4E525E}, {0x5A5664, 0x1E1C24}, {0xFAF6F0, 0xB9A8D8}, {0xE0C08A, 0x7A5A30},
    {0x8A9A5A, 0x3E4A22}, {0x9A4A6E, 0x4A1A32},
};
static uint32_t AACMix(uint32_t a, uint32_t b, double t) {
    int r = (int)(((a >> 16) & 255) * (1 - t) + ((b >> 16) & 255) * t), g = (int)(((a >> 8) & 255) * (1 - t) + ((b >> 8) & 255) * t), bl = (int)((a & 255) * (1 - t) + (b & 255) * t);
    return ((uint32_t)r << 16) | ((uint32_t)g << 8) | (uint32_t)bl;
}
// pattern: 0 trơn · 1 đốm · 2 vớ trắng · 3 bờm cầu vồng · 4 lang
static int AACPetPalette(int pal, uint32_t o[6]) {
    pal = ((pal % AACPET_PALS) + AACPET_PALS) % AACPET_PALS;
    if (pal < 12) { for (int i = 0; i < 6; i++) o[i] = kAACPetBasePal[pal][i]; return 0; }
    int idx = pal - 12, hue = idx % 22, pat = 1 + idx / 22;
    uint32_t b = kAACPetHue[hue][0], m = kAACPetHue[hue][1];
    o[0] = b; o[1] = AACMix(b, 0x1E1A24, 0.24); o[2] = AACMix(b, 0xFFFFFF, 0.32); o[3] = AACMix(b, 0xFFFFFF, 0.62);
    o[4] = m; o[5] = AACMix(m, 0x101018, 0.35);
    return pat;
}
#define AACPET_K    0x1E1A24u
#define AACPET_EYE  0x14121Au
#define AACPET_WH   0xFFFFFFu
#define AACPET_BL   0xFF8AB0u
#define AACPET_HOOF 0x3A3440u

typedef struct { uint32_t px[AACPET_H][AACPET_W]; } AACPetBuf;

static inline int AACPetIn(int x, int y, double cx, double cy, double rx, double ry) {
    double a = (x + 0.5 - cx) / rx, b = (y + 0.5 - cy) / ry;
    return a * a + b * b <= 1.0;
}

static uint32_t AACPetAccColor(char ch) {
    switch (ch) {
        case 'y': return 0xFFCF3F; case 'Y': return 0xD9A21E;
        case 'r': return 0xF0465A; case 'R': return 0xB82C3E;
        case 'b': return 0x4F9BFF; case 'B': return 0x2F6BD6;
        case 'g': return 0x6CCB5F; case 'G': return 0x3E9A44;
        case 'p': return 0xFF6FAE; case 'P': return 0xD9468A;
        case 'u': return 0x8C5BD6; case 'U': return 0x5E3AA8;
        case 'w': return 0xFFFFFF; case 'k': return AACPET_K;
        case 'o': return 0xFF9A3C;
        case 'n': return 0xA86A34; case 'N': return 0x6A3E1C;
        case 'c': return 0x7FD6FF; case 'C': return 0x3A9AD6;
        default: return 0;
    }
}
static const char *const kAACPetAcc[AACPET_ACCS][8] = {
    { 0 },
    { "y..y..y", "yy.y.yy", "yyyyyyy", "yrybyry", "YYYYYYY", 0 },                       // vương miện
    { "PP...PP", "PpP.PpP", "PppPppP", "PpP.PpP", "PP...PP", 0 },                       // nơ
    { "...w...", "..bbb..", "..byb..", ".bbbbb.", ".yybyy.", "bbbbbbb", "yyyyyyy", 0 }, // mũ tiệc
    { "..p..", ".pyp.", "..p..", "..G..", 0 },                                          // hoa
    { ".gg.GG.", "gggGGGG", ".gg.GG.", "...G...", "...G...", 0 },                       // mầm cây
    { "..yyyyy..", ".y.....y.", "..yyyyy..", 0 },                                       // hào quang
    { 0 },                                                                              // kính râm (vẽ riêng)
    { "....UU...", "...UUU...", "...UUUU..", "..UUUUU..", "..uuyuu..", "UUUUUUUUU", 0 }, // mũ phù thuỷ
    { "..w..", ".www.", ".rrr.", "rrrrr", "RwRwR", 0 },                                     // mũ len
    { "rrrrrr", "RrRrRr", "..rr..", "..Rr..", "..rr..", 0 },                                 // khăn quàng
    { 0 },                                                                                   // kính tròn (vẽ riêng)
    { "..kkkkk..", ".k.....k.", "k.......k", "k......bb", ".......bb", 0 },                  // tai nghe
    { "...nnn...", "..nnnnn..", "..NNNNN..", "nnnnnnnnn", ".nnnnnnn.", 0 },                  // mũ cao bồi
    { "rrrrrr", "..yy..", ".yYYy.", 0 },                                                     // chuông cổ
    { "p.y.p.y", "gpgygpg", 0 },                                                             // vòng hoa
};

static void AACPetStamp(AACPetBuf *o, int acc, int ax, int ay) {
    const char *const *rows = kAACPetAcc[acc];
    int n = 0, w = 0;
    while (n < 8 && rows[n]) { int l = (int)strlen(rows[n]); if (l > w) w = l; n++; }
    if (!n) return;
    int x0 = ax - w / 2, y0 = ay - n + 1;
    for (int r = 0; r < n; r++) {
        for (int i = 0; rows[r][i]; i++) {
            uint32_t c = AACPetAccColor(rows[r][i]);
            int x = x0 + i, y = y0 + r;
            if (c && x >= 0 && x < AACPET_W && y >= 0 && y < AACPET_H) o->px[y][x] = 0xFF000000u | c;
        }
    }
}

// Lớp tô: 0 trống · 1 thân · 2 bóng · 3 sáng · 4 mõm · 5 bờm · 6 bờm tối · 7 móng · 8 tai trong · 9 sừng · 10 sừng tối · 11 cánh · 12 cánh tối · 13 sọc
enum { HP_NONE, HP_B, HP_S, HP_H, HP_C, HP_M, HP_MD, HP_F, HP_EAR, HP_HORN, HP_HORND, HP_WING, HP_WINGD, HP_STRIPE, HP_WHITE };

static unsigned char gHorse[AACPET_H][AACPET_W];
static inline void HSet(int x, int y, unsigned char v) { if (x >= 0 && x < AACPET_W && y >= 0 && y < AACPET_H) gHorse[y][x] = v; }
static void HEll(double cx, double cy, double rx, double ry, unsigned char v) {
    for (int y = 0; y < AACPET_H; y++) for (int x = 0; x < AACPET_W; x++) if (AACPetIn(x, y, cx, cy, rx, ry)) gHorse[y][x] = v;
}
static void HRect(int x0, int y0, int x1, int y1, unsigned char v) { for (int y = y0; y <= y1; y++) for (int x = x0; x <= x1; x++) HSet(x, y, v); }
static void HBlob(double x0, double y0, double x1, double y1, double r0, double r1, int n, unsigned char v) {
    for (int i = 0; i <= n; i++) { double t = (double)i / n; HEll(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, r0 + (r1 - r0) * t, r0 + (r1 - r0) * t, v); }
}

// face: 0 bình thường · 1 chớp mắt · 2 vui · 3 ngạc nhiên · 4 giận · 5 thương · 6 chóng mặt
// breath: bit0 thở (đầu hạ 1 ô) · bit1 bước chân (đi dạo)
static void AACPetRender(int sp, int pal, int acc, int breath, int face, AACPetBuf *o) {
    memset(gHorse, 0, sizeof gHorse);
    memset(o, 0, sizeof *o);
    sp = ((sp % AACPET_SPECIES) + AACPET_SPECIES) % AACPET_SPECIES;
    pal = ((pal % AACPET_PALS) + AACPET_PALS) % AACPET_PALS;
    acc = ((acc % AACPET_ACCS) + AACPET_ACCS) % AACPET_ACCS;
    int foal = (sp == 4), donkey = (sp == 5), zebra = (sp == 3);
    int horn = (sp == 1 || sp == 6), wings = (sp == 2 || sp == 6);
    int spotted = (sp == 7), draft = (sp == 8), star = (sp == 9), fire = (sp == 10);
    uint32_t P6[6];
    int pat = AACPetPalette(pal, P6);
    int hb = breath & 1, step = (breath >> 1) & 1;
    int dy = hb;                      // đầu, cổ, bờm hạ 1 ô khi thở
    int ground = 34;
    int legH = foal ? 4 : 5;
    double bodyCY = ground - legH - 4.5 + (hb ? 0.3 : 0);
    double bodyRX = foal ? 7.6 : (draft ? 9.3 : 8.6), bodyRY = (foal ? 5.0 : (draft ? 6.1 : 5.6)) - (hb ? 0.3 : 0);
    double bodyCX = foal ? 20.0 : 20.8;
    // chân: gần (thân) + xa (bóng), bước chân lệch 1 ô
    int lt = (int)(bodyCY + 2), lb = ground - 1;
    int fxN = (int)(bodyCX - bodyRX + 2), fxF = fxN + 3, bxN = (int)(bodyCX + bodyRX - 5), bxF = bxN - 3;
    int sN = step ? 1 : 0, sF = step ? -1 : 0;
    HRect(fxF + sF, lt, fxF + 1 + sF, lb, HP_S); HRect(fxF + sF, lb - 1, fxF + 1 + sF, lb, HP_F);
    HRect(bxF - sF, lt, bxF + 1 - sF, lb, HP_S); HRect(bxF - sF, lb - 1, bxF + 1 - sF, lb, HP_F);
    // đuôi
    if (donkey) { HBlob(bodyCX + bodyRX - 1, bodyCY - 2, bodyCX + bodyRX + 2, bodyCY + 5, 0.9, 0.9, 6, HP_B); HEll(bodyCX + bodyRX + 2.2, bodyCY + 6, 1.8, 2.2, HP_MD); }
    else {
        HBlob(bodyCX + bodyRX - 1.5, bodyCY - 3, bodyCX + bodyRX + 3.2, bodyCY + 2, 2.2, 2.4, 6, HP_M);
        HBlob(bodyCX + bodyRX + 3.2, bodyCY + 2, bodyCX + bodyRX + 2.0, bodyCY + 7, 2.4, 1.6, 6, HP_M);
        HBlob(bodyCX + bodyRX + 3.6, bodyCY + 1, bodyCX + bodyRX + 2.6, bodyCY + 6, 1.0, 0.8, 4, HP_MD);
    }
    // thân
    HEll(bodyCX, bodyCY, bodyRX, bodyRY, HP_B);
    HRect(fxN + sN, lt, fxN + 1 + sN, lb, HP_B); HRect(fxN + sN, lb - 1, fxN + 1 + sN, lb, HP_F);
    HRect(bxN - sN, lt, bxN + 1 - sN, lb, HP_B); HRect(bxN - sN, lb - 1, bxN + 1 - sN, lb, HP_F);
    if (pat == 2 && !draft) {   // skin vớ trắng: cổ chân trắng
        HRect(fxN + sN, lb - 3, fxN + 1 + sN, lb - 2, HP_WHITE); HRect(bxN - sN, lb - 3, bxN + 1 - sN, lb - 2, HP_WHITE);
    }
    if (draft) {   // ngựa kéo: lông trắng phủ cổ chân
        HRect(fxN + sN - 1, lb - 3, fxN + 2 + sN, lb - 1, HP_WHITE); HRect(bxN - sN - 1, lb - 3, bxN + 2 - sN, lb - 1, HP_WHITE);
        HRect(fxN + sN, lb, fxN + 1 + sN, lb, HP_F); HRect(bxN - sN, lb, bxN + 1 - sN, lb, HP_F);
    }
    // cổ
    double hx = foal ? 9.4 : 9.2, hy = (foal ? 13.6 : 12.8) + dy;
    HBlob(hx + 3.5, hy + 1.5, bodyCX - bodyRX + 4.5, bodyCY - 0.5, 3.6, 4.0, 8, HP_B);
    // đầu + mõm
    double hrx = foal ? 7.8 : 7.6, hry = foal ? 7.2 : 6.8;
    HEll(hx, hy, hrx, hry, HP_B);
    HEll(hx - 4.2, hy + 3.0, foal ? 4.0 : 4.2, foal ? 3.2 : 3.2, HP_C);
    if (draft || pat == 2) { for (int y = (int)(hy - hry + 2); y <= (int)(hy + 1); y++) { HSet((int)hx - 3, y, HP_WHITE); HSet((int)hx - 2, y, HP_WHITE); } }   // vệt trắng trên mặt
    // tai
    int earX = (int)(hx + 3), earTop = (int)(hy - hry - (donkey ? 6 : 3));
    for (int y = earTop; y <= (int)(hy - hry + 2); y++) {
        int h = y - earTop, w = donkey ? 1 + (h > 1) : (h + 1) / 2;
        for (int x = earX - w; x <= earX + w; x++) HSet(x, y, (h >= 2 && x == earX && y < (int)(hy - hry + 1)) ? HP_EAR : HP_B);
    }
    if (donkey) {   // tai thứ hai phía sau
        for (int y = earTop + 1; y <= (int)(hy - hry + 2); y++) for (int x = earX + 3; x <= earX + 4; x++) if (gHorse[y][x] == HP_NONE) HSet(x, y, HP_S);
    }
    // bờm: dọc gáy từ đỉnh đầu xuống vai + chỏm trước trán
    if (donkey) { HBlob(hx + 4, hy - hry + 1.5, bodyCX - bodyRX + 6, bodyCY - bodyRY + 0.5, 1.2, 1.2, 10, HP_MD); }
    else if (foal) { HBlob(hx + 3.5, hy - hry + 1.2, hx + 7.5, hy + 2, 1.8, 1.8, 6, HP_M); HEll(hx + 1.8, hy - hry + 1, 2.0, 1.5, HP_M); }
    else {
        HBlob(hx + 3.2, hy - hry + 1.0, bodyCX - bodyRX + 6.5, bodyCY - bodyRY + 1, 2.4, 2.6, 10, HP_M);
        HBlob(hx + 5.2, hy - hry + 3.0, bodyCX - bodyRX + 7.5, bodyCY - bodyRY + 2, 1.0, 1.2, 8, HP_MD);
        HEll(hx + 1.6, hy - hry + 1.2, 2.4, 1.7, HP_M);
    }
    // cánh
    if (wings) {
        int wx = (int)(bodyCX - 3), wy = (int)(bodyCY - bodyRY - 4) - dy;
        static const char *const W[7] = { "....wwww", "..wwwwww", ".wwWwwWw", "wwWwwWww", "wWwwWww.", "wwwww...", ".www...." };
        for (int r = 0; r < 7; r++) for (int i = 0; W[r][i]; i++) {
            if (W[r][i] == 'w') HSet(wx + i, wy + r, HP_WING);
            else if (W[r][i] == 'W') HSet(wx + i, wy + r, HP_WINGD);
        }
    }
    // sừng
    if (horn) {
        int x0 = (int)(hx - 1), y0 = (int)(hy - hry);
        for (int i = 0; i < 5; i++) { HSet(x0 - i / 2, y0 - i, (i % 2) ? HP_HORND : HP_HORN); HSet(x0 + 1 - i / 2, y0 - i, i < 3 ? HP_HORN : HP_NONE); }
    }
    uint32_t B = P6[0], S = P6[1], H = P6[2], C = P6[3], M = P6[4], MD = P6[5];
    if (zebra) { B = 0xF6F4F2; S = 0xCFCAD2; H = 0xFFFFFF; C = 0x5A5560; M = 0x2A2630; MD = 0x141218; }
    if (donkey) { C = 0xF2EEE8; }
    if (star) { M = 0x2B2F6E; MD = 0x1A1C48; }
    if (fire) { MD = 0xC0281A; }
    uint32_t img[AACPET_H][AACPET_W];
    memset(img, 0, sizeof img);
    for (int y = 0; y < AACPET_H; y++) for (int x = 0; x < AACPET_W; x++) {
        unsigned char v = gHorse[y][x];
        if (!v) continue;
        uint32_t col = 0;
        switch (v) {
            case HP_B: {
                int dn = (y + 1 >= AACPET_H) || gHorse[y + 1][x] == HP_NONE;
                int up = (y < 1) || gHorse[y - 1][x] == HP_NONE;
                col = B;
                if (dn && y > bodyCY - 1) col = S;
                else if (up) col = H;
                if (zebra && ((x + y / 2) % 4 == 0) && !(x < hx + 1 && y > hy)) col = 0x2A2630;
                if ((spotted || pat == 1) && x > hx + 2 && (((x / 2) * 7 + (y / 2) * 11) % 5 == 0)) col = MD;
                if (pat == 4 && x > hx + 3 && y > hy - 1 && (((x / 4) * 3 + (y / 3) * 5) % 4 == 0)) col = 0xFFFFFF;   // lang trắng
                break;
            }
            case HP_S: col = S; break;
            case HP_H: col = H; break;
            case HP_C: col = C; break;
            case HP_M:
                col = M;
                if (star && ((x * 5 + y * 3 + hb * 2) % 9 == 0)) col = 0xFFE27A;   // bờm đầy sao lấp lánh
                if (fire) { int f = (x + y + hb) % 3; col = f == 0 ? 0xFFD23C : (f == 1 ? 0xFF8A1E : 0xF0461E); }   // bờm lửa bập bùng
                if (pat == 3 && !fire && !star) { static const uint32_t rb[6] = {0xF0465A, 0xFF9A3C, 0xFFD23C, 0x6CCB5F, 0x4F9BFF, 0x8C5BD6}; col = rb[((x + y) / 2) % 6]; }   // bờm cầu vồng
                break;
            case HP_WHITE: col = 0xFFFFFF; break;
            case HP_MD: col = MD; break;
            case HP_F: col = AACPET_HOOF; break;
            case HP_EAR: col = zebra ? 0x2A2630 : AACPET_BL; break;
            case HP_HORN: col = 0xFFE27A; break;
            case HP_HORND: col = 0xF0B23C; break;
            case HP_WING: col = 0xFFFFFF; break;
            case HP_WINGD: col = 0xD6DCEA; break;
            default: col = B;
        }
        img[y][x] = col;
    }
    #define PX(X, Y, COL) do { int _x = (X), _y = (Y); if (_x >= 0 && _x < AACPET_W && _y >= 0 && _y < AACPET_H) img[_y][_x] = (COL); } while (0)
    int ex = (int)(hx - 2), ey = (int)(hy - 0.5);
    // lỗ mũi + miệng
    int nx = (int)(hx - hrx + 1.5), ny = (int)(hy + 2);
    PX(nx, ny, zebra ? 0x141218 : S);
    int mx = (int)(hx - hrx + 2), my = (int)(hy + 4);
    if (acc == 7) {
        for (int yy = ey - 1; yy <= ey + 1; yy++) for (int xx = ex - 2; xx <= ex + 2; xx++) PX(xx, yy, AACPET_EYE);
        PX(ex - 2, ey - 1, 0x6A6A88);
        for (int xx = ex + 3; xx <= ex + 5; xx++) PX(xx, ey - 1, AACPET_EYE);
    } else switch (face) {
        case 1: PX(ex - 1, ey + 1, AACPET_EYE); PX(ex, ey + 1, AACPET_EYE); PX(ex + 1, ey + 1, AACPET_EYE); break;
        case 2: PX(ex - 1, ey + 1, AACPET_EYE); PX(ex, ey, AACPET_EYE); PX(ex + 1, ey, AACPET_EYE); PX(ex + 2, ey + 1, AACPET_EYE); break;
        case 3:
            for (int yy = ey - 2; yy <= ey + 1; yy++) for (int xx = ex - 1; xx <= ex + 1; xx++) PX(xx, yy, AACPET_EYE);
            PX(ex - 1, ey - 2, AACPET_WH); PX(ex, ey - 2, AACPET_WH); break;
        case 4:
            PX(ex, ey, AACPET_EYE); PX(ex + 1, ey, AACPET_EYE); PX(ex, ey + 1, AACPET_EYE); PX(ex + 1, ey + 1, AACPET_EYE);
            PX(ex - 1, ey - 2, AACPET_EYE); PX(ex, ey - 2, AACPET_EYE); PX(ex + 1, ey - 1, AACPET_EYE); PX(ex + 2, ey - 1, AACPET_EYE); break;
        case 5:
            PX(ex - 1, ey - 1, 0xF0466E); PX(ex + 1, ey - 1, 0xF0466E);
            PX(ex - 1, ey, 0xF0466E); PX(ex, ey, 0xF0466E); PX(ex + 1, ey, 0xF0466E); PX(ex, ey + 1, 0xF0466E); break;
        case 6:
            PX(ex - 1, ey - 1, AACPET_EYE); PX(ex + 1, ey - 1, AACPET_EYE); PX(ex, ey, AACPET_EYE);
            PX(ex - 1, ey + 1, AACPET_EYE); PX(ex + 1, ey + 1, AACPET_EYE); break;
        case 7:   // buồn ngủ: mí sụp nửa mắt
            PX(ex - 1, ey - 1, AACPET_EYE); PX(ex, ey - 1, AACPET_EYE); PX(ex + 1, ey - 1, AACPET_EYE); PX(ex + 2, ey - 1, AACPET_EYE);
            PX(ex, ey, AACPET_EYE); PX(ex + 1, ey, AACPET_EYE); PX(ex, ey + 1, AACPET_EYE); PX(ex + 1, ey + 1, AACPET_EYE); break;
        case 8:   // ngáp: mắt nhắm cong xuống
            PX(ex - 1, ey, AACPET_EYE); PX(ex, ey + 1, AACPET_EYE); PX(ex + 1, ey + 1, AACPET_EYE); PX(ex + 2, ey, AACPET_EYE); break;
        case 9:   // buồn: mắt nhỏ, lông mày xệ, giọt nước mắt
            PX(ex, ey, AACPET_EYE); PX(ex + 1, ey, AACPET_EYE); PX(ex, ey + 1, AACPET_EYE); PX(ex + 1, ey + 1, AACPET_EYE);
            PX(ex - 1, ey - 1, AACPET_EYE); PX(ex, ey - 2, AACPET_EYE); PX(ex + 1, ey - 2, AACPET_EYE);
            PX(ex, ey + 2, 0x6EC6FF); PX(ex, ey + 3, 0x6EC6FF); PX(ex - 1, ey + 3, 0x6EC6FF); break;
        case 10:  // hào hứng: mắt to long lanh
            for (int yy = ey - 2; yy <= ey + 1; yy++) for (int xx = ex - 1; xx <= ex + 1; xx++) PX(xx, yy, AACPET_EYE);
            PX(ex - 1, ey - 2, AACPET_WH); PX(ex, ey - 2, AACPET_WH); PX(ex + 1, ey + 1, AACPET_WH); break;
        case 11:  // suy nghĩ: mắt liếc lên
            PX(ex, ey - 2, AACPET_EYE); PX(ex + 1, ey - 2, AACPET_EYE); PX(ex, ey - 1, AACPET_EYE); PX(ex + 1, ey - 1, AACPET_EYE);
            PX(ex, ey, AACPET_WH); break;
        case 12:  // cười lớn: mắt cong, nước mắt vui
            PX(ex - 1, ey + 1, AACPET_EYE); PX(ex, ey, AACPET_EYE); PX(ex + 1, ey, AACPET_EYE); PX(ex + 2, ey + 1, AACPET_EYE);
            PX(ex + 3, ey + 1, 0x6EC6FF); PX(ex + 3, ey + 2, 0x6EC6FF); break;
        case 13:  // ngại ngùng: mắt nhắm cong xuống, má đỏ
            PX(ex - 1, ey, AACPET_EYE); PX(ex, ey + 1, AACPET_EYE); PX(ex + 1, ey + 1, AACPET_EYE); PX(ex + 2, ey, AACPET_EYE); break;
        case 14:  // sợ: mắt tròn, con ngươi nhỏ, lông mày nhướn
            for (int yy = ey - 1; yy <= ey + 1; yy++) for (int xx = ex - 1; xx <= ex + 1; xx++) PX(xx, yy, AACPET_EYE);
            PX(ex, ey, AACPET_WH); PX(ex - 1, ey - 3, AACPET_EYE); PX(ex, ey - 3, AACPET_EYE); PX(ex + 1, ey - 3, AACPET_EYE); break;
        default:
            for (int yy = ey - 1; yy <= ey + 1; yy++) { PX(ex, yy, AACPET_EYE); PX(ex + 1, yy, AACPET_EYE); }
            PX(ex, ey - 1, AACPET_WH);
    }
    if (face != 4 && face != 9 && face != 14 && !zebra) { PX(ex + 1, ey + 3, AACPET_BL); PX(ex + 2, ey + 3, AACPET_BL); if (face == 5 || face == 10 || face == 12) PX(ex + 3, ey + 3, AACPET_BL); }
    if (face == 13) { PX(ex, ey + 3, 0xFF5C8A); PX(ex + 1, ey + 3, 0xFF5C8A); PX(ex + 2, ey + 3, 0xFF5C8A); PX(ex + 3, ey + 3, 0xFF5C8A); PX(ex + 1, ey + 2, 0xFF8AB0); PX(ex + 2, ey + 2, 0xFF8AB0); }
    if (face == 12) { for (int xx = mx; xx <= mx + 4; xx++) PX(xx, my, AACPET_EYE); PX(mx + 1, my + 1, AACPET_EYE); PX(mx + 2, my + 1, 0xD8466A); PX(mx + 3, my + 1, 0xD8466A); PX(mx + 4, my + 1, AACPET_EYE); PX(mx + 2, my + 2, AACPET_EYE); PX(mx + 3, my + 2, AACPET_EYE); }
    else if (face == 13) { PX(mx + 2, my + 1, AACPET_EYE); PX(mx + 3, my + 1, AACPET_EYE); }
    else if (face == 14) { PX(mx, my + 1, AACPET_EYE); PX(mx + 1, my, AACPET_EYE); PX(mx + 2, my + 1, AACPET_EYE); PX(mx + 3, my, AACPET_EYE); PX(mx + 4, my + 1, AACPET_EYE); }
    else if (face == 8) { for (int yy = my - 1; yy <= my + 1; yy++) for (int xx = mx + 1; xx <= mx + 3; xx++) PX(xx, yy, AACPET_EYE); PX(mx + 2, my + 1, 0xD8466A); PX(mx + 2, my, 0x5A1A2A); }
    else if (face == 9) { PX(mx + 1, my + 1, AACPET_EYE); PX(mx + 2, my, AACPET_EYE); PX(mx + 3, my, AACPET_EYE); PX(mx + 4, my + 1, AACPET_EYE); }
    else if (face == 10) { for (int xx = mx; xx <= mx + 4; xx++) PX(xx, my, AACPET_EYE); PX(mx + 1, my + 1, AACPET_EYE); PX(mx + 2, my + 1, 0xD8466A); PX(mx + 3, my + 1, AACPET_EYE); }
    else if (face == 11 || face == 7) { PX(mx + 2, my + 1, AACPET_EYE); PX(mx + 3, my + 1, AACPET_EYE); }
    else if (face == 2 || face == 5) { PX(mx, my, AACPET_EYE); PX(mx + 1, my + 1, AACPET_EYE); PX(mx + 2, my + 1, AACPET_EYE); PX(mx + 3, my, AACPET_EYE); PX(mx + 1, my, 0xD8466A); PX(mx + 2, my, 0xD8466A); }
    else if (face == 3) { PX(mx + 1, my, AACPET_EYE); PX(mx + 2, my, AACPET_EYE); PX(mx + 1, my + 1, AACPET_EYE); PX(mx + 2, my + 1, AACPET_EYE); }
    else if (face == 4) { PX(mx, my + 1, AACPET_EYE); PX(mx + 1, my + 1, AACPET_EYE); PX(mx + 2, my + 1, AACPET_EYE); PX(mx + 3, my + 1, AACPET_EYE); }
    else if (face == 6) { PX(mx, my + 1, AACPET_EYE); PX(mx + 1, my, AACPET_EYE); PX(mx + 2, my + 1, AACPET_EYE); PX(mx + 3, my, AACPET_EYE); }
    else { PX(mx + 1, my + 1, AACPET_EYE); PX(mx + 2, my + 1, AACPET_EYE); PX(mx + 3, my, AACPET_EYE); }
    #undef PX
    for (int y = 0; y < AACPET_H; y++) for (int x = 0; x < AACPET_W; x++) if (img[y][x]) o->px[y][x] = 0xFF000000u | img[y][x];
    if (acc == 11) {   // kính tròn: vòng quanh mắt + gọng ra phía tai
        static const int ring[12][2] = {{-2, -2}, {-1, -3}, {0, -3}, {1, -3}, {2, -2}, {3, -1}, {3, 0}, {2, 1}, {1, 2}, {0, 2}, {-1, 2}, {-2, 1}};
        for (int i = 0; i < 12; i++) { int X = ex + ring[i][0], Y = ey + ring[i][1]; if (X >= 0 && X < AACPET_W && Y >= 0 && Y < AACPET_H) o->px[Y][X] = 0xFF000000u | 0x3A3440; }
        for (int X = ex + 4; X <= ex + 7; X++) if (X < AACPET_W && ey - 1 >= 0) o->px[ey - 1][X] = 0xFF000000u | 0x3A3440;
        if (ey - 2 >= 0) o->px[ey - 2][ex - 1] = 0xFF000000u | 0xFFFFFF;
    } else if (acc >= 1 && acc != 7) {
        int ax = (int)hx + 1, ay = (int)(hy - hry) + 1;
        if (acc == 2) { ax = earX + 2; ay = (int)(hy - hry) + 1; }
        else if (acc == 4) { ax = earX + 2; ay = (int)(hy - hry) + 2; }
        else if (acc == 6) { ay = earTop - 1; }
        else if (acc == 5) { ax = (int)hx - 1; }
        else if (acc == 10 || acc == 14) { ax = (int)hx + 6; ay = (int)(hy + hry * 0.5) + (acc == 10 ? 4 : 2); }   // ở cổ
        else if (acc == 12) { ax = (int)hx + 2; ay = (int)(hy - hry) + 4; }
        else if (acc == 15) { ax = (int)hx + 1; ay = (int)(hy - hry) + 1; }
        AACPetStamp(o, acc, ax, ay);
    }
    // viền dày một ô: mọi ô trống kề ô có màu
    static uint32_t cp[AACPET_H][AACPET_W];
    memcpy(cp, o->px, sizeof cp);
    for (int y = 0; y < AACPET_H; y++) for (int x = 0; x < AACPET_W; x++) {
        if (cp[y][x]) continue;
        static const int d[8][2] = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}, {1, 1}, {-1, 1}, {1, -1}, {-1, -1}};
        for (int k = 0; k < 4; k++) {
            int X = x + d[k][0], Y = y + d[k][1];
            if (X >= 0 && X < AACPET_W && Y >= 0 && Y < AACPET_H && cp[Y][X] && (cp[Y][X] & 0xFFFFFFu) != AACPET_K) { o->px[y][x] = 0xFF000000u | AACPET_K; break; }
        }
    }
    // tách các mảng trong: viền giữa chân gần/xa, cánh với thân
    for (int y = 1; y < AACPET_H; y++) for (int x = 1; x < AACPET_W; x++) {
        unsigned char v = gHorse[y][x], l = gHorse[y][x - 1];
        if ((v == HP_B && l == HP_S && y > bodyCY + 2) || (v == HP_S && l == HP_B && y > bodyCY + 2)) o->px[y][x - (v == HP_B ? 0 : 0)] = 0xFF000000u | AACPET_K;
    }
}

// Trứng 16×20: stage 0 nguyên · 1 nứt nhẹ · 2 nứt lớn
#define AACEGG_W 16
#define AACEGG_H 20
static void AACEggRender(int stage, int spots, uint32_t out[AACEGG_H][AACEGG_W]) {
    uint32_t img[AACEGG_H][AACEGG_W];
    memset(img, 0, sizeof img);
    double cx = 8, cy = 11.2;
    for (int y = 0; y < AACEGG_H; y++) for (int x = 0; x < AACEGG_W; x++) {
        double ry = (y + 0.5 < cy) ? 9.6 : 7.2, rx = (y + 0.5 < cy) ? 6.2 - (cy - y - 0.5) * 0.05 : 6.6;
        if (!AACPetIn(x, y, cx, cy, rx, ry)) continue;
        int edgeR = !AACPetIn(x + 2, y, cx, cy, rx, ry), edgeD = !AACPetIn(x, y + 2, cx, cy, rx, ry);
        int edgeL = !AACPetIn(x - 1, y, cx, cy, rx, ry), edgeU = !AACPetIn(x, y - 1, cx, cy, rx, ry);
        uint32_t c = 0xF7F0DC;
        if (edgeR || edgeD) c = 0xDCCFAE;
        else if ((edgeL || edgeU) && y < cy) c = 0xFFFFFF;
        img[y][x] = c;
    }
    static const int sp[5][2] = {{5, 6}, {10, 9}, {6, 13}, {11, 15}, {9, 4}};
    for (int i = 0; i < 5; i++) if ((spots >> i) & 1) {
        int x = sp[i][0], y = sp[i][1];
        if (img[y][x] && img[y][x] != 0xDCCFAE) img[y][x] = 0xD8C8A0;
        if (img[y][x + 1] && img[y][x + 1] != 0xDCCFAE && (i % 2)) img[y][x + 1] = 0xD8C8A0;
    }
    if (stage >= 1) {
        static const int cr[9][2] = {{2, 11}, {3, 10}, {4, 11}, {5, 10}, {6, 11}, {7, 10}, {8, 11}, {9, 10}, {10, 11}};
        int n = stage >= 2 ? 9 : 5;
        for (int i = 0; i < n; i++) if (img[cr[i][1]][cr[i][0]]) img[cr[i][1]][cr[i][0]] = AACPET_K;
        if (stage >= 2) {
            static const int cr2[6][2] = {{11, 10}, {12, 11}, {13, 10}, {7, 9}, {7, 8}, {4, 12}};
            for (int i = 0; i < 6; i++) if (img[cr2[i][1]][cr2[i][0]]) img[cr2[i][1]][cr2[i][0]] = AACPET_K;
        }
    }
    for (int y = 0; y < AACEGG_H; y++) for (int x = 0; x < AACEGG_W; x++) {
        uint32_t c = img[y][x];
        if (!c) {
            static const int d[4][2] = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};
            for (int k = 0; k < 4; k++) {
                int X = x + d[k][0], Y = y + d[k][1];
                if (X >= 0 && X < AACEGG_W && Y >= 0 && Y < AACEGG_H && img[Y][X] && img[Y][X] != AACPET_K) { c = AACPET_K; break; }
            }
        }
        out[y][x] = c ? (0xFF000000u | c) : 0;
    }
}

// ==== Pet tương tác ở chân trang + trò chơi ấp trứng
// 100 bé (mỗi bé: dáng + skin + vật phẩm + bạn đồng hành), 100 skin, 16 vật phẩm, 7 bạn đồng hành (chim, bướm, ong, bọ rùa).
static NSString *const kPetKey      = @"AccentColorAll_Pet";        // "dáng,skin,vật phẩm,bạn đồng hành" của bé đang ở chân trang
static NSString *const kPetIdKey    = @"AccentColorAll_PetId";      // số thứ tự bé (0…99)
static NSString *const kPetCustomKey = @"AccentColorAll_PetCustom"; // tuỳ chỉnh riêng từng bé: { "id": "skin,vật phẩm,bạn" }
static NSString *const kEggUsedKey  = @"AccentColorAll_EggUsed";    // bitmask 10 quả trứng đã mở
static NSString *const kAACPetChanged = @"AACPetChangedNotification";
static UIImage *AACGlyph(NSString *name, CGFloat pt, UIImageSymbolWeight w, UIColor *c);
#define AACPET_COUNT 100
#define AACPET_COMPS 7

typedef struct { int sp, pal, acc, comp; } AACPetSpec;

static NSString *AACPetNick(int i) {
    static NSArray<NSString *> *n;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ n = @[@"Bông", @"Mây", @"Kẹo", @"Bơ", @"Sữa", @"Mochi", @"Bánh Bao", @"Đậu", @"Mít", @"Na", @"Cốm", @"Xôi", @"Chè", @"Bắp", @"Khoai", @"Gạo", @"Mè", @"Tiêu", @"Gừng", @"Quế", @"Hạt Dẻ", @"Hồng Trà", @"Trà Sữa", @"Cà Phê", @"Ca Cao", @"Socola", @"Vani", @"Dâu", @"Việt Quất", @"Chanh", @"Cam", @"Quýt", @"Bưởi", @"Xoài", @"Ổi", @"Mận", @"Đào", @"Lê", @"Táo", @"Nho", @"Dừa", @"Sầu Riêng", @"Chôm Chôm", @"Vải", @"Nhãn", @"Thạch", @"Flan", @"Su Kem", @"Bánh Quy", @"Kem", @"Mật Ong", @"Caramel", @"Bánh Gạo", @"Bỏng Ngô", @"Kẹo Bông", @"Mứt", @"Bí Đỏ", @"Su Su", @"Cà Rốt", @"Củ Cải", @"Nấm", @"Rau Má", @"Bạc Hà", @"Oải Hương", @"Cúc", @"Sen", @"Lan", @"Mai", @"Hoa Đào", @"Hướng Dương", @"Tulip", @"Bồ Công Anh", @"Sương", @"Nắng", @"Gió", @"Mưa", @"Sao", @"Trăng", @"Tuyết", @"Băng", @"Cầu Vồng", @"Bình Minh", @"Hoàng Hôn", @"Ngân Hà", @"Sao Băng", @"Mặt Trời", @"Biển", @"Sóng", @"San Hô", @"Ngọc Trai", @"Hổ Phách", @"Thạch Anh", @"Pha Lê", @"Kim Cương", @"Ruby", @"Topaz", @"Bạch Kim", @"Đồng", @"Lửa Nhỏ", @"Tia Chớp"]; });
    return n[(NSUInteger)(((i % AACPET_COUNT) + AACPET_COUNT) % AACPET_COUNT)];
}

// Bé thứ i trong 100 bé: mỗi bé một dáng + skin riêng (37 nguyên tố cùng 100 → không trùng skin), vật phẩm, bạn đồng hành.
static AACPetSpec AACPetCatalog(int i) {
    i = ((i % AACPET_COUNT) + AACPET_COUNT) % AACPET_COUNT;
    AACPetSpec s = { 0, 5, 2, 0 };   // bé số 0: ngựa hồng thắt nơ
    if (i == 0) return s;
    s.sp = i % AACPET_SPECIES;
    s.pal = (i * 37 + 11) % AACPET_PALS;
    s.acc = (i * 5 + i / 11) % AACPET_ACCS;
    if (i % 7 == 3) s.acc = 0;
    s.comp = (i % 3 == 1) ? 1 + (i / 3) % (AACPET_COMPS - 1) : 0;
    return s;
}

static AACPetSpec AACPetParse(NSString *v, AACPetSpec def) {
    NSArray *p = [v isKindOfClass:NSString.class] ? [v componentsSeparatedByString:@","] : nil;
    if (p.count < 3) return def;
    AACPetSpec s = def;
    s.sp = MAX(0, (int)[p[0] integerValue]) % AACPET_SPECIES;
    s.pal = MAX(0, (int)[p[1] integerValue]) % AACPET_PALS;
    s.acc = MAX(0, (int)[p[2] integerValue]) % AACPET_ACCS;
    s.comp = p.count > 3 ? MAX(0, (int)[p[3] integerValue]) % AACPET_COMPS : 0;
    return s;
}

static NSString *AACPetKey(AACPetSpec s) { return [NSString stringWithFormat:@"%d,%d,%d,%d", s.sp, s.pal, s.acc, s.comp]; }

static int AACPetCurrentId(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    if (![d objectForKey:kPetIdKey]) return 0;
    return (int)(((([d integerForKey:kPetIdKey]) % AACPET_COUNT) + AACPET_COUNT) % AACPET_COUNT);
}

// Bé i kèm tuỳ chỉnh của người dùng (skin, vật phẩm, bạn đồng hành)
static AACPetSpec AACPetSpecFor(int i) {
    AACPetSpec s = AACPetCatalog(i);
    NSDictionary *c = [NSUserDefaults.standardUserDefaults dictionaryForKey:kPetCustomKey];
    NSString *v = c[[NSString stringWithFormat:@"%d", i]];
    if ([v isKindOfClass:NSString.class]) s = AACPetParse([NSString stringWithFormat:@"%d,%@", s.sp, v], s);
    return s;
}

static AACPetSpec AACPetCurrent(void) {
    return AACPetParse([NSUserDefaults.standardUserDefaults stringForKey:kPetKey], AACPetSpecFor(AACPetCurrentId()));
}

static void AACPetSave(AACPetSpec s) {
    [NSUserDefaults.standardUserDefaults setObject:AACPetKey(s) forKey:kPetKey];
    [NSNotificationCenter.defaultCenter postNotificationName:kAACPetChanged object:nil];
}

static void AACPetSelect(int i) {
    [NSUserDefaults.standardUserDefaults setInteger:i forKey:kPetIdKey];
    AACPetSave(AACPetSpecFor(i));
}

static void AACPetSaveCustom(int i, AACPetSpec s) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    NSMutableDictionary *c = [[d dictionaryForKey:kPetCustomKey] mutableCopy] ?: [NSMutableDictionary dictionary];
    c[[NSString stringWithFormat:@"%d", i]] = [NSString stringWithFormat:@"%d,%d,%d", s.pal, s.acc, s.comp];
    [d setObject:c forKey:kPetCustomKey];
    if (AACPetCurrentId() == i) AACPetSave(AACPetSpecFor(i));
}

// ---- Bộ sưu tập + lứa trứng mỗi ngày: 10 quả, gồm bé cũ (đã có) và bé mới, vị trí xáo trộn.
static NSString *const kEggDayKey    = @"AccentColorAll_EggDay";     // ngày của lứa trứng (yyyyMMdd)
static NSString *const kEggIdsKey    = @"AccentColorAll_EggIds";     // 10 bé trong 10 quả hôm nay
static NSString *const kPetOwnedKey  = @"AccentColorAll_PetOwnedIds"; // các bé đã mở (mới nhất trước)
static NSString *const kPetDailyKey  = @"AccentColorAll_PetDaily";   // mỗi ngày tự đổi một bé ở chân trang
static NSString *const kPetDailyDay  = @"AccentColorAll_PetDailyDay";

static NSInteger AACToday(void) {
    NSDateComponents *c = [NSCalendar.currentCalendar components:NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay fromDate:[NSDate date]];
    return c.year * 10000 + c.month * 100 + c.day;
}

static NSArray<NSNumber *> *AACPetOwned(void) {
    NSArray *a = [NSUserDefaults.standardUserDefaults arrayForKey:kPetOwnedKey];
    NSMutableArray<NSNumber *> *o = [NSMutableArray array];
    for (id k in a) if ([k isKindOfClass:NSNumber.class] && [k intValue] >= 0 && [k intValue] < AACPET_COUNT && ![o containsObject:k]) [o addObject:k];
    NSNumber *cur = @(AACPetCurrentId());
    if (![o containsObject:cur]) [o addObject:cur];   // bé đang dùng luôn có trong bộ sưu tập
    return o;
}

static BOOL AACPetAddOwned(int i) {
    NSMutableArray *o = [AACPetOwned() mutableCopy];
    BOOL isNew = ![o containsObject:@(i)];
    [o removeObject:@(i)];
    [o insertObject:@(i) atIndex:0];
    [NSUserDefaults.standardUserDefaults setObject:o forKey:kPetOwnedKey];
    return isNew;
}

// 10 bé của hôm nay: 3–4 bé đã có (nếu có) + bé mới chưa gặp, xáo vị trí.
static NSArray<NSNumber *> *AACEggDailyIds(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    NSInteger today = AACToday();
    NSArray *saved = [d arrayForKey:kEggIdsKey];
    if ([d integerForKey:kEggDayKey] == today && saved.count == 10 && [saved.firstObject isKindOfClass:NSNumber.class]) return saved;
    NSArray<NSNumber *> *owned = AACPetOwned();
    NSMutableArray<NSNumber *> *pick = [NSMutableArray array], *pool = [owned mutableCopy];
    NSUInteger nOld = MIN(pool.count, (NSUInteger)(3 + arc4random_uniform(2)));
    for (NSUInteger i = 0; i < nOld; i++) {
        NSUInteger j = arc4random_uniform((uint32_t)pool.count);
        [pick addObject:pool[j]];
        [pool removeObjectAtIndex:j];
    }
    NSMutableArray<NSNumber *> *fresh = [NSMutableArray array];
    for (int i = 0; i < AACPET_COUNT; i++) if (![owned containsObject:@(i)]) [fresh addObject:@(i)];
    while (pick.count < 10 && fresh.count) {
        NSUInteger j = arc4random_uniform((uint32_t)fresh.count);
        [pick addObject:fresh[j]];
        [fresh removeObjectAtIndex:j];
    }
    while (pick.count < 10) {   // đã đủ 100 bé: gặp lại ngẫu nhiên
        NSNumber *n = @(arc4random_uniform(AACPET_COUNT));
        if (![pick containsObject:n]) [pick addObject:n];
    }
    for (NSUInteger i = pick.count - 1; i > 0; i--) [pick exchangeObjectAtIndex:i withObjectAtIndex:arc4random_uniform((uint32_t)(i + 1))];
    [d setObject:pick forKey:kEggIdsKey];
    [d setInteger:today forKey:kEggDayKey];
    [d setInteger:0 forKey:kEggUsedKey];
    return pick;
}

// Bật “mỗi ngày một bé”: sang ngày mới thì chân trang đổi sang một bé ngẫu nhiên trong bộ sưu tập.
static void AACPetDailyRotate(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    if (![d boolForKey:kPetDailyKey]) return;
    NSInteger today = AACToday();
    if ([d integerForKey:kPetDailyDay] == today) return;
    [d setInteger:today forKey:kPetDailyDay];
    NSArray<NSNumber *> *o = AACPetOwned();
    if (o.count < 2) return;
    int cur = AACPetCurrentId(), k = cur;
    for (int i = 0; i < 8 && k == cur; i++) k = o[arc4random_uniform((uint32_t)o.count)].intValue;
    [d setInteger:k forKey:kPetIdKey];
    [d setObject:AACPetKey(AACPetSpecFor(k)) forKey:kPetKey];
}

static NSString *AACPetSpeciesName(int sp) {
    switch (sp) {
        case 1: return AACL(@"Kỳ lân");
        case 2: return AACL(@"Ngựa bay");
        case 3: return AACL(@"Ngựa vằn");
        case 4: return AACL(@"Ngựa con");
        case 5: return AACL(@"Lừa");
        case 6: return AACL(@"Kỳ lân bay");
        case 7: return AACL(@"Ngựa đốm");
        case 8: return AACL(@"Ngựa kéo");
        case 9: return AACL(@"Ngựa sao");
        case 10: return AACL(@"Ngựa lửa");
        default: return AACL(@"Ngựa");
    }
}

static NSString *AACPetColorName(int pal) {
    pal = ((pal % AACPET_PALS) + AACPET_PALS) % AACPET_PALS;
    if (pal < 12) {
        NSArray *n = @[AACL(@"Nâu"), AACL(@"Trắng"), AACL(@"Đen"), AACL(@"Vàng kem"), AACL(@"Xám"), AACL(@"Hồng"),
                       AACL(@"Tím"), AACL(@"Xanh dương"), AACL(@"Bạc hà"), AACL(@"Cam"), AACL(@"San hô"), AACL(@"Hạt dẻ")];
        return n[(NSUInteger)pal];
    }
    NSArray *h = @[AACL(@"Đỏ"), AACL(@"Cam"), AACL(@"Vàng"), AACL(@"Chanh"), AACL(@"Lá"), AACL(@"Bạc hà"), AACL(@"Ngọc"), AACL(@"Xanh trời"),
                   AACL(@"Xanh dương"), AACL(@"Chàm"), AACL(@"Tím"), AACL(@"Hồng tím"), AACL(@"Hồng"), AACL(@"Đào"), AACL(@"Nâu"), AACL(@"Kem"),
                   AACL(@"Xám tro"), AACL(@"Than"), AACL(@"Trắng sữa"), AACL(@"Cát"), AACL(@"Rêu"), AACL(@"Mận")];
    NSArray *pt = @[AACL(@"đốm"), AACL(@"vớ trắng"), AACL(@"bờm cầu vồng"), AACL(@"lang")];
    int idx = pal - 12;
    return [NSString stringWithFormat:@"%@ %@", h[(NSUInteger)(idx % 22)], pt[(NSUInteger)(idx / 22)]];
}

static NSString *AACPetAccName(int acc) {
    switch (acc) {
        case 1: return AACL(@"Đội vương miện");
        case 2: return AACL(@"Thắt nơ");
        case 3: return AACL(@"Đội mũ tiệc");
        case 4: return AACL(@"Cài hoa");
        case 5: return AACL(@"Mọc mầm");
        case 6: return AACL(@"Có hào quang");
        case 7: return AACL(@"Đeo kính râm");
        case 8: return AACL(@"Đội mũ phù thuỷ");
        case 9: return AACL(@"Đội mũ len");
        case 10: return AACL(@"Quàng khăn");
        case 11: return AACL(@"Đeo kính tròn");
        case 12: return AACL(@"Đeo tai nghe");
        case 13: return AACL(@"Đội mũ cao bồi");
        case 14: return AACL(@"Đeo chuông");
        case 15: return AACL(@"Đội vòng hoa");
        default: return nil;
    }
}

static NSString *AACPetCompName(int c) {
    switch (c) {
        case 1: return AACL(@"Chim sẻ");
        case 2: return AACL(@"Chim xanh");
        case 3: return AACL(@"Bướm cam");
        case 4: return AACL(@"Bướm xanh");
        case 5: return AACL(@"Ong nhỏ");
        case 6: return AACL(@"Bọ rùa");
        default: return nil;
    }
}

static NSString *AACPetName(AACPetSpec s) {
    if (s.sp == 3) return AACPetSpeciesName(s.sp);
    return [NSString stringWithFormat:@"%@ %@", AACPetSpeciesName(s.sp), AACPetColorName(s.pal).lowercaseString];
}

static NSString *AACPetTitle(int i) { return [NSString stringWithFormat:@"%@ · %@", AACPetNick(i), AACPetSpeciesName(AACPetCatalog(i).sp)]; }

static UIColor *AACHexColor(uint32_t v, CGFloat a) {
    return [UIColor colorWithRed:((v >> 16) & 255) / 255.0 green:((v >> 8) & 255) / 255.0 blue:(v & 255) / 255.0 alpha:a];
}

static UIImage *AACPixelImage(const uint32_t *px, int w, int h) {
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(NULL, (size_t)w, (size_t)h, 8, (size_t)w * 4, cs,
                                             (CGBitmapInfo)kCGImageAlphaPremultipliedFirst | kCGBitmapByteOrder32Little);
    CGColorSpaceRelease(cs);
    if (!ctx) return nil;
    uint32_t *dst = (uint32_t *)CGBitmapContextGetData(ctx);
    size_t bpr = CGBitmapContextGetBytesPerRow(ctx) / 4;
    for (int y = 0; y < h; y++) memcpy(dst + (size_t)y * bpr, px + (size_t)y * (size_t)w, (size_t)w * 4);
    CGImageRef cg = CGBitmapContextCreateImage(ctx);
    CGContextRelease(ctx);
    if (!cg) return nil;
    UIImage *im = [[UIImage imageWithCGImage:cg scale:1 orientation:UIImageOrientationUp] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    CGImageRelease(cg);
    objc_setAssociatedObject(im, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(im, kKbImg, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return im;
}

static UIImage *AACPetImage(AACPetSpec s, int breath, int face) {
    static NSCache *cache;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ cache = [NSCache new]; cache.countLimit = 120; });
    NSString *key = [NSString stringWithFormat:@"%d.%d.%d.%d.%d", s.sp, s.pal, s.acc, breath, face];
    UIImage *im = [cache objectForKey:key];
    if (im) return im;
    static AACPetBuf buf;
    AACPetRender(s.sp, s.pal, s.acc, breath, face, &buf);
    im = AACPixelImage(&buf.px[0][0], AACPET_W, AACPET_H);
    if (im) [cache setObject:im forKey:key];
    return im;
}

static UIImage *AACEggImage(int stage, int spots) {
    static uint32_t px[AACEGG_H][AACEGG_W];
    AACEggRender(stage, spots, px);
    return AACPixelImage(&px[0][0], AACEGG_W, AACEGG_H);
}

// ---- Sprite pixel nhỏ: biểu tượng cảm xúc + bạn đồng hành (chim, bướm, ong, bọ rùa), có viền tối như pet
static uint32_t AACSpriteColor(char ch, int v) {
    switch (ch) {
        case 'z': case 'q': return 0x7C8294;
        case 'h': return 0xFF4F8B;
        case 'w': return 0xFFFFFF;
        case 'b': return v == 2 ? 0x4F9BFF : (v == 1 ? 0xB07A4A : 0x6EC6FF);   // thân chim sẻ / chim xanh / giọt nước
        case 'W': return v == 2 ? 0xBFE0FF : 0xE8D2B0;                        // cánh chim
        case 'o': return 0xFFA43C;
        case 'e': return 0x14121A;
        case 'l': return 0xE89A3C;
        case 'r': return 0xF04646;
        case 'n': return 0x8C6CE0;
        case 'y': return 0xFFC93C;
        case 'c': return 0xC4CAD6;
        case 'p': return v == 4 ? 0x9EE4FF : 0xFFC85A;                        // cánh bướm
        case 'P': return v == 4 ? 0x3A8AD6 : 0xF0782A;
        case 'k': return 0x2A2632;
        default: return 0;
    }
}

static UIImage *AACSpriteMake(const char *const *rows, BOOL outline, int variant) {
    int h = 0, w = 0;
    while (h < 10 && rows[h]) { int l = (int)strlen(rows[h]); if (l > w) w = l; h++; }
    if (!h || w > 12) return nil;
    int W = w + 2, H = h + 2;
    uint32_t px[14 * 12], cp[14 * 12];
    memset(px, 0, sizeof px);
    for (int y = 0; y < h; y++) for (int x = 0; rows[y][x]; x++) {
        uint32_t c = AACSpriteColor(rows[y][x], variant);
        if (c) px[(y + 1) * W + x + 1] = 0xFF000000u | c;
    }
    if (outline) {
        memcpy(cp, px, sizeof cp);
        for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) {
            if (cp[y * W + x]) continue;
            if ((x > 0 && cp[y * W + x - 1]) || (x < W - 1 && cp[y * W + x + 1]) || (y > 0 && cp[(y - 1) * W + x]) || (y < H - 1 && cp[(y + 1) * W + x]))
                px[y * W + x] = 0xFF000000u | AACPET_K;
        }
    }
    return AACPixelImage(px, W, H);
}

typedef NS_ENUM(NSInteger, AACEmote) { AACEmoteZ, AACEmoteZBig, AACEmoteHeart, AACEmoteDrop, AACEmoteBang, AACEmoteAsk, AACEmoteNote, AACEmoteSpark, AACEmoteAnger, AACEmoteBulb, AACEmoteCloud, AACEmoteStar, AACEmoteCount };
static UIImage *AACEmoteImage(AACEmote kind) {
    static UIImage *cache[AACEmoteCount];
    if (kind < 0 || kind >= AACEmoteCount) return nil;
    if (cache[kind]) return cache[kind];
    static const char *const art[AACEmoteCount][10] = {
        { "zzzz", "...z", "..z.", ".z..", "zzzz", 0 },
        { "zzzzz", "....z", "...z.", "..z..", ".z...", "zzzzz", 0 },
        { ".hh.hh.", "hwhhhhh", "hhhhhhh", ".hhhhh.", "..hhh..", "...h...", 0 },
        { ".b.", ".b.", "bbb", "bwb", "bbb", ".b.", 0 },
        { "rr", "rr", "rr", "rr", "..", "rr", 0 },
        { ".qqq.", "q...q", "....q", "..qq.", "..q..", ".....", "..q..", 0 },
        { "..nnn", "..n.n", "..n.n", "..n..", "nnn..", "nnn..", 0 },
        { "..y..", "..y..", "yywyy", "..y..", "..y..", 0 },
        { "rr.rr", "r...r", ".....", "r...r", "rr.rr", 0 },
        { ".yyy.", "ywyyy", "yyyyy", ".yyy.", ".zzz.", ".zzz.", 0 },                       // bóng đèn: có ý tưởng
        { ".cc....", "cccc.cc", "ccccccc", ".......", ".b..b..", "...b..b", 0 },             // mây mưa: buồn
        { "...y...", "..yyy..", "yyyyyyy", ".yyyyy.", ".yy.yy.", 0 },                         // ngôi sao: chóng mặt
    };
    static const BOOL outline[AACEmoteCount] = { NO, NO, YES, YES, YES, NO, NO, NO, NO, YES, YES, YES };
    cache[kind] = AACSpriteMake(art[kind], outline[kind], 0);
    return cache[kind];
}

// Bạn đồng hành: 1 chim sẻ · 2 chim xanh · 3 bướm cam · 4 bướm xanh · 5 ong · 6 bọ rùa
// frame: chim 0 đậu · 1 vỗ cánh · 2 bay · bướm 0 xoè · 1 khép · ong 0/1 vỗ cánh · bọ rùa 0/1 bước
static UIImage *AACCompImage(int comp, int frame) {
    static NSCache *cache;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ cache = [NSCache new]; });
    NSString *key = [NSString stringWithFormat:@"%d.%d", comp, frame];
    UIImage *im = [cache objectForKey:key];
    if (im) return im;
    static const char *const bird[3][6] = {
        { ".bb....", "obeb...", ".bbWbbb", "..bWbb.", "...l.l.", 0 },
        { "...WW..", ".bbWW..", "obebbbb", "..bbbb.", "...l.l.", 0 },
        { "....WW.", ".bb.WW.", "obebbbb", "..bbbb.", 0 },
    };
    static const char *const fly[2][6] = {
        { "PP...PP", "PpP.PpP", ".PPkPP.", "PpPkPpP", ".P.k.P.", 0 },
        { "..P.P..", "..PkP..", "..PkP..", "...k...", 0 },
    };
    static const char *const bee[2][6] = {
        { ".w.w..", "ww.ww.", ".kyky.", "ekykyk", ".kyky.", 0 },
        { "......", ".wwww.", ".kyky.", "ekykyk", ".kyky.", 0 },
    };
    static const char *const bug[2][5] = {
        { "...rr.", "kkrkrr", "ekrrkr", ".k.k.k", 0 },
        { "...rr.", "kkrkrr", "ekrrkr", "k.k.k.", 0 },
    };
    const char *const *rows = NULL;
    if (comp == 1 || comp == 2) rows = bird[MAX(0, MIN(2, frame))];
    else if (comp == 3 || comp == 4) rows = fly[frame & 1];
    else if (comp == 5) rows = bee[frame & 1];
    else if (comp == 6) rows = bug[frame & 1];
    if (!rows) return nil;
    im = AACSpriteMake(rows, YES, comp);
    if (im) [cache setObject:im forKey:key];
    return im;
}

static void AACPixelate(UIImageView *iv) {
    iv.layer.magnificationFilter = kCAFilterNearest;
    iv.layer.minificationFilter = kCAFilterNearest;
    iv.contentMode = UIViewContentModeScaleAspectFit;
    objc_setAssociatedObject(iv, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

// Ảnh pet với kích thước điểm = 32×36 ô × cell (ô pixel khớp điểm ảnh màn hình, không nhoè, không méo)
static UIImage *AACPetThumb(AACPetSpec s, CGFloat cell, int face) {
    UIImage *im = AACPetImage(s, 0, face);
    if (!im.CGImage || cell <= 0) return im;
    UIImage *o = [[UIImage imageWithCGImage:im.CGImage scale:1.0 / cell orientation:UIImageOrientationUp] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    objc_setAssociatedObject(o, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(o, kKbImg, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return o;
}

static CGFloat AACScreenScale(UIView *v) {
    CGFloat sc = v.traitCollection.displayScale;
    return sc > 0 ? sc : UIScreen.mainScreen.scale;
}

// Làm tròn kích thước ô pixel theo điểm ảnh thật của màn hình (ô nào cũng bằng nhau → hình không bị móp).
static CGFloat AACSnapCell(CGFloat want, CGFloat sc) {
    return MAX(1.0, floor(want * sc + 0.01)) / sc;
}

@interface AACPetView : UIView <UIGestureRecognizerDelegate>
@property (nonatomic, assign) AACPetSpec spec;
@property (nonatomic, assign) BOOL followCurrent;   // tự đổi theo pet đang dùng
@property (nonatomic, assign) BOOL wanders;         // thỉnh thoảng bước tại chỗ (vẫn đứng giữa)
@property (nonatomic, assign) CGFloat cell;         // cỡ một ô pixel (điểm); 0 = theo khung
@property (nonatomic, strong) UIView *rig;          // khung chứa bóng + thân: quay mặt trái/phải
@property (nonatomic, strong) UIImageView *body;
@property (nonatomic, strong) UIView *shadowV;
- (void)celebrate;
@end

// Pet ngựa: thở, chớp mắt, ngân nga, suy nghĩ, ngó nghiêng, ngáp, nhảy, bước tại chỗ;
// lâu không chạm thì lim dim → ngáp → ngủ (Z bay lên), chạm thì giật mình tỉnh.
// Chạm: vui · 2 lần: mắt tim · 3 lần: hào hứng nhảy múa · dồn dập: giận · chạm khi đang giận: buồn, rơi nước mắt
// Giữ: nhấc lên kéo đi (nhấc cao thì toát mồ hôi), thả ra rơi xuống; lắc qua lại thì chóng mặt.
// Mọi chuyển động chỉ dịch chuyển/lật ngang và đổi khung hình: không co giãn, không xoay → hình pixel luôn sắc nét.
#define AACPET_DROWSY 120
#define AACPET_YAWN   150
#define AACPET_SLEEP  165
@implementation AACPetView {
    NSTimer *_timer;
    int _tick, _face, _faceLeft, _breath, _blinkIn, _actIn, _zIn, _taps, _idle, _dir, _step, _crouch;
    CGFloat _walkX;
    UIImageView *_compV;                 // bạn đồng hành
    int _compKind, _compT, _compLand, _compBug, _compBugDir, _compFlap;
    BOOL _held, _walking, _busy, _scrollWas, _sweat;
    CGPoint _grab;
    CGFloat _lastDX, _swing;
    int _flips;
    CFAbsoluteTime _lastTap;
}

- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        _dir = 1;
        _rig = [UIView new];
        _rig.userInteractionEnabled = NO;
        [self addSubview:_rig];
        _shadowV = [UIView new];
        _shadowV.backgroundColor = [UIColor colorWithWhite:0 alpha:0.10];
        objc_setAssociatedObject(_shadowV, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [_rig addSubview:_shadowV];
        _body = [UIImageView new];
        AACPixelate(_body);
        _body.contentMode = UIViewContentModeScaleToFill;
        [_rig addSubview:_body];
        _spec = AACPetCurrent();
        _blinkIn = 6 + (int)arc4random_uniform(8);
        _actIn = 50 + (int)arc4random_uniform(50);
        UITapGestureRecognizer *t = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(aacTap:)];
        UILongPressGestureRecognizer *lp = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(aacHold:)];
        lp.minimumPressDuration = 0.3;
        lp.allowableMovement = 10000;
        lp.delegate = self;
        [self addGestureRecognizer:t];
        [self addGestureRecognizer:lp];
        self.isAccessibilityElement = YES;
        self.accessibilityTraits = UIAccessibilityTraitButton;
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(aacPetChanged) name:kAACPetChanged object:nil];
        [self aacRender];
        [self aacSetupComp];
    }
    return self;
}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
    [_timer invalidate];
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)g shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)o { return NO; }

- (void)setSpec:(AACPetSpec)spec { _spec = spec; [self aacRender]; [self aacSetupComp]; }

// ---- Bạn đồng hành: chim đậu trên lưng, bọ rùa bò trên lưng (đi theo thân); bướm, ong bay quanh đầu.
- (BOOL)aacCompPerches { return _compKind == 1 || _compKind == 2 || _compKind == 6; }

- (void)aacSetupComp {
    if (_compV && _compKind == _spec.comp) return;
    [_compV removeFromSuperview];
    _compV = nil;
    _compKind = _spec.comp;
    if (_compKind <= 0) return;
    _compV = [UIImageView new];
    AACPixelate(_compV);
    _compV.contentMode = UIViewContentModeScaleToFill;
    _compV.userInteractionEnabled = NO;
    _compV.image = AACCompImage(_compKind, 0);
    _compT = (int)arc4random_uniform(100);
    _compBug = 0;
    _compBugDir = 1;
    if ([self aacCompPerches]) [self.body addSubview:_compV];
    else [self.rig addSubview:_compV];
    [self setNeedsLayout];
}

- (void)aacLayoutComp {
    if (!_compV) return;
    CGFloat k = [self aacScale];
    CGSize is = _compV.image.size;
    CGAffineTransform t = _compV.transform;
    _compV.transform = CGAffineTransformIdentity;
    _compV.bounds = CGRectMake(0, 0, is.width * k, is.height * k);
    if (_compKind == 1 || _compKind == 2) _compV.frame = CGRectMake(19 * k, 13 * k, is.width * k, is.height * k);        // đậu trên lưng
    else if (_compKind == 6) _compV.frame = CGRectMake((18 + _compBug) * k, 16 * k, is.width * k, is.height * k);      // bò trên lưng
    else [self aacMoveFlyer:NO];
    _compV.transform = t;
}

// Bướm/ong: bay vòng quanh trên đầu, thỉnh thoảng bướm đậu lên đầu nghỉ
- (void)aacMoveFlyer:(BOOL)anim {
    if (!_compV || [self aacCompPerches]) return;
    CGFloat k = [self aacScale];
    CGRect b = self.body.frame;
    CGPoint head = CGPointMake(CGRectGetMinX(b) + 10 * k, CGRectGetMinY(b) + 4 * k);
    double t = _compT * 0.1;
    CGPoint c;
    if (_compLand > 0) c = CGPointMake(head.x + 2 * k, head.y + 1 * k);
    else if (_compKind == 5) c = CGPointMake(head.x + 4 * k + 9 * k * sin(t * 2.2), head.y - 5 * k + 4 * k * sin(t * 4.4));
    else c = CGPointMake(head.x + 5 * k + 11 * k * sin(t * 0.9), head.y - 6 * k + 4 * k * sin(t * 1.8));
    CGFloat sc = AACScreenScale(self);
    c = CGPointMake(round(c.x * sc) / sc, round(c.y * sc) / sc);
    if (anim) [UIView animateWithDuration:0.1 delay:0 options:UIViewAnimationOptionCurveLinear | UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState animations:^{ self->_compV.center = c; } completion:nil];
    else _compV.center = c;
}

- (void)aacCompStep {
    if (!_compV) return;
    _compT++;
    CGFloat k = [self aacScale];
    if (_compKind == 1 || _compKind == 2) {
        BOOL away = _held || _busy;   // bé bị nhấc/nhảy: chim bay vụt lên rồi đậu lại
        if (away) {
            _compV.image = AACCompImage(_compKind, 1 + (_compT & 1));
            [UIView animateWithDuration:0.1 delay:0 options:UIViewAnimationOptionBeginFromCurrentState animations:^{ self->_compV.transform = CGAffineTransformMakeTranslation(2 * k, -10 * k); } completion:nil];
            return;
        }
        if (!CGAffineTransformIsIdentity(_compV.transform)) {
            _compV.image = AACCompImage(_compKind, 1);
            [UIView animateWithDuration:0.25 delay:0 options:UIViewAnimationOptionBeginFromCurrentState animations:^{ self->_compV.transform = CGAffineTransformIdentity; } completion:nil];
            return;
        }
        if (_compFlap > 0) { _compFlap--; _compV.image = AACCompImage(_compKind, _compFlap & 1); return; }
        _compV.image = AACCompImage(_compKind, 0);
        if (_compT % 50 == 0 && arc4random_uniform(2)) {
            _compFlap = 4;   // vỗ cánh + nhảy nhẹ
            [UIView animateWithDuration:0.12 animations:^{ self->_compV.transform = CGAffineTransformMakeTranslation(0, -k); } completion:^(BOOL f) {
                [UIView animateWithDuration:0.12 animations:^{ self->_compV.transform = CGAffineTransformIdentity; }];
            }];
        }
        if (_compT % 90 == 0 && _idle < 140) [self aacCompNote];
        return;
    }
    if (_compKind == 6) {   // bọ rùa bò qua lại trên lưng
        if (_compT % 4 == 0) {
            _compBug += _compBugDir;
            if (_compBug > 6 || _compBug < 0) { _compBugDir = -_compBugDir; _compBug += 2 * _compBugDir; }
            _compV.image = AACCompImage(6, _compBug & 1);
            _compV.transform = CGAffineTransformMakeScale(_compBugDir > 0 ? -1 : 1, 1);
            [self aacLayoutComp];
        }
        return;
    }
    // bướm / ong
    if (_compKind != 5 && _compLand <= 0 && _compT % 160 == 0 && !_held) _compLand = 45;
    if (_compLand > 0) { _compLand--; _compV.image = AACCompImage(_compKind, (_compT / 6) & 1); }
    else _compV.image = AACCompImage(_compKind, _compKind == 5 ? (_compT & 1) : ((_compT / 2) & 1));
    [self aacMoveFlyer:YES];
}

// Chim hót: nốt nhạc nhỏ bay lên từ chỗ chim
- (void)aacCompNote {
    UIImage *im = AACEmoteImage(AACEmoteNote);
    if (!im || !_compV) return;
    CGFloat k = AACSnapCell(MAX(1.2, [self aacScale] * 0.6), AACScreenScale(self));
    UIImageView *e = [[UIImageView alloc] initWithImage:im];
    AACPixelate(e);
    e.contentMode = UIViewContentModeScaleToFill;
    e.bounds = CGRectMake(0, 0, im.size.width * k, im.size.height * k);
    CGRect r = [self convertRect:_compV.bounds fromView:_compV];
    e.center = CGPointMake(CGRectGetMidX(r), CGRectGetMinY(r) - 4);
    e.alpha = 0;
    [self addSubview:e];
    [UIView animateWithDuration:0.2 animations:^{ e.alpha = 1; }];
    [UIView animateWithDuration:1.1 delay:0 options:UIViewAnimationOptionCurveEaseOut animations:^{ e.center = CGPointMake(e.center.x + 6, e.center.y - 18); } completion:nil];
    [UIView animateWithDuration:0.3 delay:0.8 options:0 animations:^{ e.alpha = 0; } completion:^(BOOL f) { [e removeFromSuperview]; }];
}
- (void)setCell:(CGFloat)cell { _cell = cell; [self setNeedsLayout]; }

- (void)aacPetChanged {
    if (!self.followCurrent) return;
    _spec = AACPetCurrent();
    [self aacRender];
    [self aacSetupComp];
    [self celebrate];
}

- (BOOL)pointInside:(CGPoint)p withEvent:(UIEvent *)e {
    CGRect r = [self convertRect:self.body.frame fromView:self.rig];
    return CGRectContainsPoint(CGRectInset(r, -14, -14), p) || [super pointInside:p withEvent:e];
}

- (CGFloat)aacScale {
    CGSize s = self.bounds.size;
    CGFloat want = self.cell > 0 ? self.cell : MIN(s.width / AACPET_W, (s.height - 4) / AACPET_H);
    return AACSnapCell(want, AACScreenScale(self));
}

- (CGFloat)aacSnap:(CGFloat)v { CGFloat sc = AACScreenScale(self); return round(v * sc) / sc; }

- (void)layoutSubviews {
    [super layoutSubviews];
    CGSize s = self.bounds.size;
    CGAffineTransform rt = self.rig.transform;
    self.rig.transform = CGAffineTransformIdentity;
    self.rig.frame = self.bounds;
    self.rig.transform = rt;
    CGFloat k = [self aacScale];
    CGFloat w = AACPET_W * k, h = AACPET_H * k;
    CGAffineTransform bt = self.body.transform;
    self.body.transform = CGAffineTransformIdentity;
    // căn giữa, mép trái/trên trùng điểm ảnh màn hình
    self.body.frame = CGRectMake([self aacSnap:(s.width - w) / 2], [self aacSnap:s.height - 3 - h + k], w, h);
    self.body.transform = bt;
    self.shadowV.bounds = CGRectMake(0, 0, w * 0.6, MAX(4, k * 2.4));
    self.shadowV.center = CGPointMake(s.width / 2 + k * 2, s.height - 3 - k * 0.2);
    self.shadowV.layer.cornerRadius = self.shadowV.bounds.size.height / 2;
    [self aacLayoutComp];
}

- (void)traitCollectionDidChange:(UITraitCollection *)p {
    [super traitCollectionDidChange:p];
    [self setNeedsLayout];
}

- (void)aacRender {
    int face;
    if (_faceLeft > 0) face = _face;
    else if (_held) face = 3;
    else if (_idle > AACPET_SLEEP) face = 1;
    else if (_idle > AACPET_DROWSY) face = (_blinkIn <= 0 || (_tick / 6) % 5 == 0) ? 1 : 7;
    else face = _blinkIn <= 0 ? 1 : 0;
    int fr = _held ? 0 : ((_crouch > 0 ? 1 : _breath) | (_step << 1));
    self.body.image = AACPetImage(_spec, fr, face);
    self.accessibilityLabel = AACPetName(_spec);
}

- (void)didMoveToWindow {
    [super didMoveToWindow];
    [_timer invalidate];
    _timer = nil;
    if (!self.window) return;
    [self setNeedsLayout];
    __weak AACPetView *ws = self;
    _timer = [NSTimer timerWithTimeInterval:0.1 repeats:YES block:^(NSTimer *t) { [ws aacStep]; }];
    [NSRunLoop.mainRunLoop addTimer:_timer forMode:NSRunLoopCommonModes];
}

- (void)aacApplyRig {
    self.rig.transform = CGAffineTransformScale(CGAffineTransformMakeTranslation([self aacSnap:_walkX], 0), _dir, 1);
}

- (void)aacStep {
    _tick++;
    if (!_held && !_busy) _idle++;
    BOOL dirty = NO;
    int period = _idle > AACPET_SLEEP ? 11 : (_idle > AACPET_DROWSY ? 8 : 5);   // buồn ngủ: thở chậm dần
    if (_tick % period == 0) { _breath = !_breath; dirty = YES; }
    if (_crouch > 0 && --_crouch == 0) dirty = YES;
    if (_faceLeft > 0 && --_faceLeft == 0) dirty = YES;
    if (--_blinkIn == 0) dirty = YES;
    if (_blinkIn < -1) { _blinkIn = 25 + (int)arc4random_uniform(35); dirty = YES; }
    if (_idle > AACPET_DROWSY && _idle <= AACPET_SLEEP && _tick % 6 == 0) dirty = YES;
    if (!_held && !_busy) {
        if (_idle == AACPET_DROWSY) [self aacNod];
        if (_idle == AACPET_YAWN) [self aacYawn];
        if (_idle > AACPET_SLEEP) {
            if (--_zIn <= 0) {   // Z nhỏ rồi Z lớn bay lên khi ngủ
                _zIn = 16;
                [self aacEmote:((_tick / 16) % 2) ? AACEmoteZBig : AACEmoteZ dx:8 rise:30 life:1.6];
            }
            if (_tick % 40 == 0) [self aacNod];
        } else if (_idle < AACPET_DROWSY - 10 && !_walking && --_actIn <= 0) {
            _actIn = 70 + (int)arc4random_uniform(90);
            [self aacRandomAct];
        }
    }
    if (dirty) [self aacRender];
    [self aacCompStep];
}

- (void)aacSetFace:(int)f ticks:(int)n {
    _face = f;
    _faceLeft = n;
    [self aacRender];
}

- (void)aacCrouch:(int)ticks {
    _crouch = ticks;
    [self aacRender];
}

// Biểu tượng pixel bay lên trên đầu bé (ô pixel cũng khớp điểm ảnh)
- (void)aacEmote:(AACEmote)kind dx:(CGFloat)dx rise:(CGFloat)rise life:(double)life {
    UIImage *im = AACEmoteImage(kind);
    if (!im) return;
    CGFloat k = AACSnapCell(MAX(1.5, [self aacScale] * 0.85), AACScreenScale(self));
    UIImageView *e = [[UIImageView alloc] initWithImage:im];
    AACPixelate(e);
    e.contentMode = UIViewContentModeScaleToFill;
    e.bounds = CGRectMake(0, 0, im.size.width * k, im.size.height * k);
    CGRect b = [self convertRect:self.body.frame fromView:self.rig];
    // ngựa quay mặt sang trái khi _dir = 1: biểu tượng hiện phía trên đầu
    e.center = CGPointMake(CGRectGetMidX(b) - b.size.width * 0.18 * _dir - dx * _dir, CGRectGetMinY(b) + b.size.height * 0.08);
    e.alpha = 0;
    [self addSubview:e];
    [UIView animateWithDuration:0.18 animations:^{ e.alpha = 1; }];
    [UIView animateWithDuration:life delay:0.05 options:UIViewAnimationOptionCurveEaseOut animations:^{
        e.center = CGPointMake(e.center.x + dx * 0.4, e.center.y - rise);
    } completion:nil];
    [UIView animateWithDuration:0.35 delay:MAX(0.2, life - 0.3) options:0 animations:^{ e.alpha = 0; } completion:^(BOOL f) { [e removeFromSuperview]; }];
}

- (void)aacEmote:(AACEmote)kind { [self aacEmote:kind dx:(CGFloat)arc4random_uniform(12) - 6 rise:24 life:1.2]; }

// ---- Chuyển động thân (chỉ dịch chuyển)

- (void)aacShadowAir:(CGFloat)t {   // t: 0 dưới đất → 1 trên cao
    self.shadowV.transform = CGAffineTransformMakeScale(1 - 0.4 * t, 1 - 0.4 * t);
    self.shadowV.alpha = 1 - 0.5 * t;
}

- (void)aacHop:(CGFloat)hgt {
    UIView *b = self.body;
    hgt = [self aacSnap:hgt];
    [UIView animateWithDuration:0.16 delay:0 options:UIViewAnimationOptionCurveEaseOut | UIViewAnimationOptionAllowUserInteraction animations:^{
        b.transform = CGAffineTransformMakeTranslation(0, -hgt);
        [self aacShadowAir:0.7];
    } completion:^(BOOL f) {
        [UIView animateWithDuration:0.18 delay:0 options:UIViewAnimationOptionCurveEaseIn | UIViewAnimationOptionAllowUserInteraction animations:^{
            b.transform = CGAffineTransformIdentity;
            [self aacShadowAir:0];
        } completion:^(BOOL g) { if (g) [self aacCrouch:1]; }];
    }];
}

// Nhảy cao: cúi người lấy đà → bật lên → rơi → tiếp đất cúi người → đứng lại
- (void)aacJump:(CGFloat)hgt then:(void (^)(void))done {
    UIView *b = self.body;
    _busy = YES;
    hgt = [self aacSnap:hgt];
    [self aacCrouch:2];
    [UIView animateWithDuration:0.22 delay:0.16 options:UIViewAnimationOptionCurveEaseOut | UIViewAnimationOptionAllowUserInteraction animations:^{
        b.transform = CGAffineTransformMakeTranslation(0, -hgt);
        [self aacShadowAir:1];
    } completion:^(BOOL f) {
        [UIView animateWithDuration:0.2 delay:0.02 options:UIViewAnimationOptionCurveEaseIn | UIViewAnimationOptionAllowUserInteraction animations:^{
            b.transform = CGAffineTransformIdentity;
            [self aacShadowAir:0];
        } completion:^(BOOL g) {
            [self aacCrouch:2];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                self->_busy = NO;
                if (done) done();
            });
        }];
    }];
}

// Gật gù khi buồn ngủ: cúi đầu một lúc
- (void)aacNod { [self aacCrouch:7]; }

// Ngáp: nhắm mắt, há miệng, nhô người lên một ô
- (void)aacYawn {
    [self aacSetFace:8 ticks:14];
    UIView *b = self.body;
    CGFloat k = [self aacScale];
    [UIView animateWithDuration:0.35 delay:0 options:UIViewAnimationOptionAllowUserInteraction animations:^{
        b.transform = CGAffineTransformMakeTranslation(0, -k);
    } completion:^(BOOL f) {
        [UIView animateWithDuration:0.35 delay:0.7 options:UIViewAnimationOptionAllowUserInteraction animations:^{
            b.transform = CGAffineTransformIdentity;
        } completion:nil];
    }];
}

// Rung người (giật mình, giận, khóc)
- (void)aacShake:(CGFloat)amp times:(int)n {
    CAKeyframeAnimation *a = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.x"];
    NSMutableArray *v = [NSMutableArray arrayWithObject:@0];
    for (int i = 0; i < n; i++) { CGFloat d = [self aacSnap:amp * (1.0 - (CGFloat)i / n)]; [v addObject:@(i % 2 ? d : -d)]; }
    [v addObject:@0];
    a.values = v;
    a.calculationMode = kCAAnimationDiscrete;
    a.duration = 0.06 * (n + 1);
    [self.body.layer addAnimation:a forKey:@"shake"];
}

- (void)aacFace:(int)dir {
    _dir = dir;
    [self aacApplyRig];
}

- (void)aacLookAround {
    [self aacFace:-_dir];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (self->_held || self->_walking) return;
        if (arc4random_uniform(2)) [self aacFace:-self->_dir];
    });
}

// Bước tại chỗ: vài bước nhỏ qua lại rồi về đúng giữa
- (void)aacTrot {
    _walking = YES;
    CGFloat k = [self aacScale];
    CGFloat d = (arc4random_uniform(2) ? 1 : -1) * k * 3;
    [self aacWalkSeq:@[@(d), @(d * 2), @(d * 2), @(d), @0] at:0];
}

- (void)aacWalkSeq:(NSArray<NSNumber *> *)xs at:(NSUInteger)i {
    if (_held || i >= xs.count) { _walking = NO; _step = 0; _walkX = 0; [self aacApplyRig]; [self aacRender]; return; }
    CGFloat t = xs[i].doubleValue;
    if (fabs(t - _walkX) > 0.1) _dir = t < _walkX ? 1 : -1;   // ngựa vẽ quay mặt sang trái
    _step = !_step;
    [self aacRender];
    _walkX = t;
    [UIView animateWithDuration:0.22 delay:0 options:UIViewAnimationOptionCurveLinear | UIViewAnimationOptionAllowUserInteraction animations:^{
        [self aacApplyRig];
    } completion:^(BOOL f) { [self aacWalkSeq:xs at:i + 1]; }];
}

// Hào hứng: nhảy liên tục, quay qua quay lại, lấp lánh
- (void)aacDance:(int)n {
    if (n <= 0 || _held) { _busy = NO; return; }
    [self aacSetFace:10 ticks:12];
    [self aacFace:-_dir];
    [self aacEmote:AACEmoteSpark dx:(CGFloat)arc4random_uniform(30) - 15 rise:20 life:0.8];
    [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight] impactOccurred];
    [self aacJump:14 then:^{ [self aacDance:n - 1]; }];
}

// Hành động ngẫu nhiên khi rảnh
- (void)aacRandomAct {
    uint32_t r = arc4random_uniform(100);
    if (r < 18 && self.wanders) { [self aacTrot]; return; }
    if (r < 36) {   // ngân nga
        [self aacSetFace:2 ticks:20];
        [self aacEmote:AACEmoteNote dx:6 rise:26 life:1.4];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.6 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [self aacEmote:AACEmoteNote dx:-4 rise:22 life:1.2]; });
        return;
    }
    if (r < 46) {   // suy nghĩ → nảy ra ý tưởng
        [self aacSetFace:11 ticks:16];
        [self aacEmote:AACEmoteAsk dx:4 rise:18 life:1.4];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.6 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            if (self->_held) return;
            [self aacSetFace:10 ticks:10];
            [self aacEmote:AACEmoteBulb dx:0 rise:10 life:1.2];
            [self aacHop:6];
        });
        return;
    }
    if (r < 56) { [self aacLookAround]; return; }
    if (r < 66) {   // nhảy vui
        [self aacSetFace:10 ticks:10];
        [self aacJump:16 then:nil];
        return;
    }
    if (r < 74) { [self aacYawn]; return; }
    if (r < 80) {   // lắc đầu nguầy nguậy
        for (int i = 0; i < 4; i++) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.14 * i * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [self aacFace:-self->_dir]; });
        [self aacSetFace:2 ticks:8];
        return;
    }
    if (r < 86) {   // ngồi nghỉ, mãn nguyện
        [self aacCrouch:30];
        [self aacSetFace:13 ticks:30];
        return;
    }
    if (r < 92) {   // hắt xì
        [self aacSetFace:8 ticks:7];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.7 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            if (self->_held) return;
            [self aacSetFace:3 ticks:6];
            [self aacShake:3 times:3];
            [self aacEmote:AACEmoteBang dx:-6 rise:12 life:0.7];
        });
        return;
    }
    if (r < 96 && _compKind >= 3 && _compKind <= 5) {   // ngắm bướm/ong
        [self aacSetFace:10 ticks:16];
        [self aacEmote:AACEmoteHeart dx:4 rise:18 life:1.0];
        return;
    }
    [self aacEmote:AACEmoteHeart dx:4 rise:22 life:1.2];
    [self aacSetFace:13 ticks:12];
}

// ---- Tương tác

- (void)aacTap:(UITapGestureRecognizer *)g {
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    _taps = (now - _lastTap < 0.5) ? _taps + 1 : 1;
    _lastTap = now;
    BOOL wasSleeping = _idle > AACPET_SLEEP, wasDrowsy = _idle > AACPET_DROWSY;
    _idle = 0;
    _crouch = 0;
    if (wasSleeping) {
        // đang ngủ: giật mình bật dậy, toát mồ hôi
        _taps = 0;
        [self aacSetFace:3 ticks:12];
        [self aacEmote:AACEmoteBang dx:0 rise:16 life:0.9];
        [self aacJump:12 then:^{ [self aacEmote:AACEmoteDrop dx:-10 rise:-8 life:1.0]; }];
        [[UIImpactFeedbackGenerator new] impactOccurred];
        return;
    }
    if (wasDrowsy) {
        [self aacSetFace:3 ticks:8];
        [self aacShake:3 times:4];
        [self aacEmote:AACEmoteBang dx:0 rise:14 life:0.8];
        return;
    }
    if (_faceLeft > 0 && (_face == 4 || _face == 9)) {
        // chạm khi đang giận: bé buồn, rơi nước mắt
        _taps = 0;
        [self aacSetFace:9 ticks:26];
        [self aacShake:2 times:6];
        [self aacEmote:AACEmoteCloud dx:0 rise:3 life:2.2];
        [self aacEmote:AACEmoteDrop dx:-12 rise:-10 life:1.2];
        [[UINotificationFeedbackGenerator new] notificationOccurred:UINotificationFeedbackTypeError];
        return;
    }
    if (_taps >= 6) {
        _taps = 0;
        [self aacSetFace:4 ticks:22];
        [[UINotificationFeedbackGenerator new] notificationOccurred:UINotificationFeedbackTypeWarning];
        [self aacShake:5 times:6];
        [self aacEmote:AACEmoteAnger dx:6 rise:10 life:1.2];
        return;
    }
    if (_busy) return;
    if (_taps == 4) {   // cười lớn
        [self aacSetFace:12 ticks:20];
        [self aacHop:8];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [self aacHop:8]; });
        [self aacEmote:AACEmoteNote dx:-6 rise:22 life:1.0];
        [self aacEmote:AACEmoteNote dx:8 rise:26 life:1.2];
        return;
    }
    if (_taps == 3) {
        _busy = YES;
        [self aacDance:3];
        return;
    }
    if (_taps == 2) {
        [self aacSetFace:5 ticks:18];
        [self aacHop:14];
        [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium] impactOccurred];
        [self aacEmote:AACEmoteHeart dx:-10 rise:26 life:1.3];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.15 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [self aacEmote:AACEmoteHeart dx:8 rise:30 life:1.3]; });
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [self aacEmote:AACEmoteHeart dx:0 rise:34 life:1.3]; });
        return;
    }
    if (_faceLeft > 0 && _face == 5) { [self aacSetFace:5 ticks:12]; [self aacHop:10]; return; }
    [self aacSetFace:2 ticks:12];
    [self aacHop:12];
    [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight] impactOccurred];
    [self aacEmote:AACEmoteHeart];
}

- (void)aacLockScroll:(BOOL)lock {
    UIView *v = self.superview;
    while (v && ![v isKindOfClass:UIScrollView.class]) v = v.superview;
    if (![v isKindOfClass:UIScrollView.class]) return;
    UIScrollView *sv = (UIScrollView *)v;
    if (lock) { _scrollWas = sv.scrollEnabled; sv.scrollEnabled = NO; }
    else sv.scrollEnabled = _scrollWas;
}

- (void)aacHold:(UILongPressGestureRecognizer *)g {
    CGPoint p = [g locationInView:self];
    UIView *b = self.body;
    if (g.state == UIGestureRecognizerStateBegan) {
        [self aacLockScroll:YES];
        BOOL wasSleeping = _idle > AACPET_SLEEP;
        _held = YES;
        _idle = 0;
        _faceLeft = 0;
        _crouch = 0;
        _grab = p;
        _lastDX = 0;
        _swing = 0;
        _flips = 0;
        _sweat = NO;
        [b.layer removeAllAnimations];
        [[UIImpactFeedbackGenerator new] impactOccurred];
        [self aacEmote:AACEmoteBang dx:0 rise:16 life:0.9];
        if (wasSleeping) [self aacSetFace:3 ticks:10];
        [self aacRender];
        CGFloat up = [self aacSnap:14];
        [UIView animateWithDuration:0.18 delay:0 options:UIViewAnimationOptionCurveEaseOut | UIViewAnimationOptionAllowUserInteraction animations:^{
            b.transform = CGAffineTransformMakeTranslation(0, -up);
            [self aacShadowAir:0.8];
        } completion:nil];
        return;
    }
    if (g.state == UIGestureRecognizerStateChanged) {
        CGFloat dx = (p.x - _grab.x) * _dir, dy = MIN(0, p.y - _grab.y);
        dx = MAX(-90, MIN(90, dx));
        dy = MAX(-90, dy);
        CGFloat v = dx - _lastDX;
        if ((v > 3 && _swing < -3) || (v < -3 && _swing > 3)) _flips++;
        if (fabs(v) > 3) _swing = v;
        _lastDX = dx;
        if (dy < -45 && !_sweat) { _sweat = YES; [self aacSetFace:14 ticks:400]; [self aacEmote:AACEmoteDrop dx:-10 rise:-8 life:1.0]; }
        b.transform = CGAffineTransformMakeTranslation([self aacSnap:dx], [self aacSnap:dy - 14]);
        self.shadowV.transform = CGAffineTransformTranslate(CGAffineTransformMakeScale(0.6, 0.6), dx / 0.6, 0);
        return;
    }
    if (g.state == UIGestureRecognizerStateEnded || g.state == UIGestureRecognizerStateCancelled || g.state == UIGestureRecognizerStateFailed) {
        _held = NO;
        if (_sweat) _faceLeft = 0;
        [self aacLockScroll:NO];
        BOOL dizzy = _flips >= 4;
        // rơi xuống, cúi người khi chạm đất rồi nảy nhẹ
        CGFloat k = [self aacScale];
        [UIView animateWithDuration:0.24 delay:0 options:UIViewAnimationOptionCurveEaseIn | UIViewAnimationOptionAllowUserInteraction animations:^{
            b.transform = CGAffineTransformIdentity;
            [self aacShadowAir:0];
            self.shadowV.transform = CGAffineTransformIdentity;
        } completion:^(BOOL f) {
            [self aacCrouch:2];
            [UIView animateWithDuration:0.12 delay:0.12 options:UIViewAnimationOptionCurveEaseOut | UIViewAnimationOptionAllowUserInteraction animations:^{
                b.transform = CGAffineTransformMakeTranslation(0, -k * 2);
            } completion:^(BOOL g2) {
                [UIView animateWithDuration:0.12 delay:0 options:UIViewAnimationOptionCurveEaseIn | UIViewAnimationOptionAllowUserInteraction animations:^{
                    b.transform = CGAffineTransformIdentity;
                } completion:nil];
            }];
        }];
        [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleSoft] impactOccurred];
        if (dizzy) {
            [self aacSetFace:6 ticks:24];
            [self aacOrbitStars];
            // lảo đảo: lắc ngang từng ô
            CAKeyframeAnimation *a = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.x"];
            a.values = @[@0, @(k * 2), @(-k * 2), @(k), @(-k), @0];
            a.calculationMode = kCAAnimationDiscrete;
            a.duration = 1.1;
            a.beginTime = CACurrentMediaTime() + 0.55;
            [b.layer addAnimation:a forKey:@"dizzy"];
        } else {
            [self aacSetFace:2 ticks:8];
        }
    }
}

// Pháo giấy pixel: bung ra rồi rơi xuống
- (void)aacConfetti {
    static const uint32_t cols[6] = {0xF0465A, 0xFFC93C, 0x6CCB5F, 0x4F9BFF, 0x8C5BD6, 0xFF6FAE};
    CGFloat k = AACSnapCell(MAX(1.5, [self aacScale]), AACScreenScale(self));
    CGRect b = [self convertRect:self.body.frame fromView:self.rig];
    CGPoint o = CGPointMake(CGRectGetMidX(b), CGRectGetMinY(b) + b.size.height * 0.2);
    for (int i = 0; i < 18; i++) {
        UIView *p = [[UIView alloc] initWithFrame:CGRectMake(0, 0, k * 1.5, k * 1.5)];
        p.backgroundColor = AACHexColor(cols[i % 6], 1);
        p.center = o;
        p.userInteractionEnabled = NO;
        objc_setAssociatedObject(p, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [self addSubview:p];
        CGFloat dx = ((CGFloat)arc4random_uniform(140) - 70), up = 20 + arc4random_uniform(30), fall = 30 + arc4random_uniform(40);
        [UIView animateWithDuration:0.35 delay:0.02 * (i % 4) options:UIViewAnimationOptionCurveEaseOut animations:^{
            p.center = CGPointMake(o.x + dx * 0.6, o.y - up);
        } completion:^(BOOL f) {
            [UIView animateWithDuration:0.9 delay:0 options:UIViewAnimationOptionCurveEaseIn animations:^{
                p.center = CGPointMake(o.x + dx, o.y + fall);
                p.alpha = 0;
            } completion:^(BOOL g) { [p removeFromSuperview]; }];
        }];
    }
}

// Ba ngôi sao quay quanh đầu (chóng mặt)
- (void)aacOrbitStars {
    UIImage *im = AACEmoteImage(AACEmoteStar);
    if (!im) return;
    CGFloat k = AACSnapCell(MAX(1.0, [self aacScale] * 0.6), AACScreenScale(self));
    CGRect b = [self convertRect:self.body.frame fromView:self.rig];
    CGPoint c = CGPointMake(CGRectGetMidX(b) - b.size.width * 0.2 * _dir, CGRectGetMinY(b) + b.size.height * 0.08);
    CGFloat rx = b.size.width * 0.22, ry = rx * 0.35;
    for (int i = 0; i < 3; i++) {
        UIImageView *e = [[UIImageView alloc] initWithImage:im];
        AACPixelate(e);
        e.contentMode = UIViewContentModeScaleToFill;
        e.bounds = CGRectMake(0, 0, im.size.width * k, im.size.height * k);
        e.center = c;
        [self addSubview:e];
        CAKeyframeAnimation *a = [CAKeyframeAnimation animationWithKeyPath:@"position"];
        NSMutableArray *v = [NSMutableArray array];
        for (int s2 = 0; s2 <= 24; s2++) {
            double ang = (M_PI * 2 * s2) / 24 + i * M_PI * 2 / 3;
            [v addObject:[NSValue valueWithCGPoint:CGPointMake(c.x + rx * cos(ang), c.y + ry * sin(ang))]];
        }
        a.values = v;
        a.duration = 0.8;
        a.repeatCount = 2.5;
        [e.layer addAnimation:a forKey:@"orbit"];
        [UIView animateWithDuration:0.3 delay:1.8 options:0 animations:^{ e.alpha = 0; } completion:^(BOOL f) { [e removeFromSuperview]; }];
    }
}

- (void)celebrate {
    _idle = 0;
    [self aacConfetti];
    [self aacSetFace:10 ticks:16];
    [self aacJump:20 then:nil];
    [self aacEmote:AACEmoteSpark dx:-8 rise:22 life:1.0];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [self aacEmote:AACEmoteHeart dx:8 rise:26 life:1.2]; });
}
@end

// Hình bóng xám của bé chưa mở
static UIImage *AACPetSilhouette(int i, CGFloat cell) {
    static NSCache *cache;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ cache = [NSCache new]; });
    NSString *key = [NSString stringWithFormat:@"%d", i];
    UIImage *base = [cache objectForKey:key];
    if (!base) {
        static AACPetBuf buf;
        AACPetSpec s = AACPetCatalog(i);
        AACPetRender(s.sp, s.pal, 0, 0, 0, &buf);
        for (int y = 0; y < AACPET_H; y++) for (int x = 0; x < AACPET_W; x++) {
            uint32_t v = buf.px[y][x];
            if (v) buf.px[y][x] = 0xFF000000u | (((v & 0xFFFFFFu) == AACPET_K) ? 0xA9A4B6u : 0xD6D2DEu);
        }
        base = AACPixelImage(&buf.px[0][0], AACPET_W, AACPET_H);
        if (base) [cache setObject:base forKey:key];
    }
    if (!base.CGImage) return base;
    UIImage *o = [[UIImage imageWithCGImage:base.CGImage scale:1.0 / cell orientation:UIImageOrientationUp] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    objc_setAssociatedObject(o, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(o, kKbImg, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return o;
}

static UIImage *AACCompThumb(int comp, CGFloat cell) {
    UIImage *im = AACCompImage(comp, 0);
    if (!im.CGImage) return nil;
    UIImage *o = [[UIImage imageWithCGImage:im.CGImage scale:1.0 / cell orientation:UIImageOrientationUp] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    objc_setAssociatedObject(o, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return o;
}

// Ô lưới: ảnh pixel + tên nhỏ
static UIButton *AACPetTile(UIImage *img, NSString *title, BOOL selected, NSInteger tag, id target, SEL action) {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    b.tag = tag;
    b.layer.cornerRadius = 14;
    b.layer.cornerCurve = kCACornerCurveContinuous;
    b.layer.borderWidth = selected ? 2 : 0;
    b.layer.borderColor = AACLavender().CGColor;
    b.backgroundColor = selected ? [AACLavender() colorWithAlphaComponent:0.12] : UIColor.clearColor;
    UIImageView *iv = [[UIImageView alloc] initWithImage:img];
    AACPixelate(iv);
    iv.contentMode = UIViewContentModeCenter;
    iv.userInteractionEnabled = NO;
    iv.tag = 31;
    [b addSubview:iv];
    if (title.length) {
        UILabel *l = [UILabel new];
        l.text = title;
        l.font = AACRoundedFont(11, UIFontWeightSemibold);
        l.textColor = UIColor.secondaryLabelColor;
        l.textAlignment = NSTextAlignmentCenter;
        l.adjustsFontSizeToFitWidth = YES;
        l.minimumScaleFactor = 0.7;
        l.tag = 32;
        [b addSubview:l];
    }
    [b addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
    return b;
}

static void AACLayoutTiles(UIView *row, NSArray<UIButton *> *tiles, int perRow) {
    CGFloat W = row.bounds.size.width, H = row.bounds.size.height, pad = 8;
    CGFloat w = (W - pad * (perRow + 1)) / perRow;
    for (NSUInteger i = 0; i < tiles.count; i++) {
        UIButton *b = tiles[i];
        b.frame = CGRectMake(pad + i * (w + pad), 4, w, H - 8);
        UIView *iv = [b viewWithTag:31], *l = [b viewWithTag:32];
        CGFloat lh = l ? 16 : 0;
        iv.frame = CGRectMake(0, 2, w, H - 12 - lh);
        l.frame = CGRectMake(2, H - 10 - lh, w - 4, lh);
    }
}

@interface AACTileCell : UITableViewCell
@property (nonatomic, strong) NSArray<UIButton *> *tiles;
@property (nonatomic, assign) int perRow;
@end
@implementation AACTileCell
- (void)layoutSubviews { [super layoutSubviews]; AACLayoutTiles(self.contentView, self.tiles, self.perRow); }
@end

// ---- Chọn skin / vật phẩm / bạn đồng hành cho một bé
@interface AACPetPickVC : AACBaseTableVC
@property (nonatomic, assign) int petId, mode;   // mode 0 skin · 1 vật phẩm · 2 bạn đồng hành
@end

@implementation AACPetPickVC
- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.mode == 0 ? AACL(@"Skin") : (self.mode == 1 ? AACL(@"Vật phẩm") : AACL(@"Bạn đồng hành"));
    self.tableView.rowHeight = self.mode == 0 ? 76 : 64;
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 1; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s {
    return self.mode == 0 ? (AACPET_PALS + 4) / 5 : (self.mode == 1 ? AACPET_ACCS : AACPET_COMPS);
}
- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s {
    return self.mode == 0 ? [NSString stringWithFormat:AACL(@"%d skin"), AACPET_PALS] : nil;
}
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    AACPetSpec cur = AACPetSpecFor(self.petId);
    CGFloat sc = AACScreenScale(tv);
    if (self.mode == 0) {
        AACTileCell *c = [[AACTileCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
        c.tag = 9002;
        c.selectionStyle = UITableViewCellSelectionStyleNone;
        c.perRow = 5;
        NSMutableArray *t = [NSMutableArray array];
        for (int k = 0; k < 5; k++) {
            int pal = (int)ip.row * 5 + k;
            if (pal >= AACPET_PALS) break;
            AACPetSpec s = cur;
            s.pal = pal;
            s.acc = 0;
            s.comp = 0;
            UIButton *b = AACPetTile(AACPetThumb(s, AACSnapCell(1.6, sc), 0), nil, pal == cur.pal, pal, self, @selector(aacPickSkin:));
            b.accessibilityLabel = AACPetColorName(pal);
            [c.contentView addSubview:b];
            [t addObject:b];
        }
        c.tiles = t;
        return c;
    }
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    c.tag = 9002;
    int v = (int)ip.row;
    if (self.mode == 1) {
        AACPetSpec s = cur;
        s.acc = v;
        s.comp = 0;
        c.imageView.image = AACPetThumb(s, AACSnapCell(1.4, sc), 0);
        c.textLabel.text = AACPetAccName(v) ?: AACL(@"Không có");
        c.accessoryType = cur.acc == v ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    } else {
        c.imageView.image = v ? AACCompThumb(v, AACSnapCell(4, sc)) : nil;
        c.textLabel.text = AACPetCompName(v) ?: AACL(@"Không có");
        c.accessoryType = cur.comp == v ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    }
    c.imageView.layer.magnificationFilter = kCAFilterNearest;
    return c;
}
- (void)aacPickSkin:(UIButton *)b {
    AACPetSpec s = AACPetSpecFor(self.petId);
    s.pal = (int)b.tag;
    AACPetSaveCustom(self.petId, s);
    [[UISelectionFeedbackGenerator new] selectionChanged];
    [self.tableView reloadData];
}
- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    if (self.mode == 0) return;
    AACPetSpec s = AACPetSpecFor(self.petId);
    if (self.mode == 1) s.acc = (int)ip.row; else s.comp = (int)ip.row;
    AACPetSaveCustom(self.petId, s);
    [[UISelectionFeedbackGenerator new] selectionChanged];
    [tv reloadData];
}
@end

// ---- Trang một bé: xem trước (chơi được), đổi skin / vật phẩm / bạn đồng hành, đặt ở chân trang
@interface AACPetEditVC : AACBaseTableVC
@property (nonatomic, assign) int petId;
@property (nonatomic, strong) AACPetView *preview;
@end

@implementation AACPetEditVC
- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = AACPetNick(self.petId);
    UIView *h = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 320, 210)];
    self.preview = [[AACPetView alloc] initWithFrame:CGRectMake(0, 0, 160, 190)];
    self.preview.cell = 4.5;
    self.preview.followCurrent = NO;
    self.preview.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin;
    self.preview.center = CGPointMake(160, 105);
    [h addSubview:self.preview];
    self.tableView.tableHeaderView = h;
}
- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.preview.spec = AACPetSpecFor(self.petId);
    [self.tableView reloadData];
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 2; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return s == 0 ? 3 : 2; }
- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s { return s == 0 ? AACPetTitle(self.petId) : nil; }
- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s {
    return s == 1 ? AACL(@"Chạm vào bé để chơi: chạm 1–4 lần, chạm dồn dập, giữ để nhấc lên, lắc qua lại.") : nil;
}
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
    c.tag = 9002;
    AACPetSpec s = AACPetSpecFor(self.petId);
    if (ip.section == 0) {
        c.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        if (ip.row == 0) { c.textLabel.text = AACL(@"Skin"); c.detailTextLabel.text = AACPetColorName(s.pal); }
        else if (ip.row == 1) { c.textLabel.text = AACL(@"Vật phẩm"); c.detailTextLabel.text = AACPetAccName(s.acc) ?: AACL(@"Không có"); }
        else { c.textLabel.text = AACL(@"Bạn đồng hành"); c.detailTextLabel.text = AACPetCompName(s.comp) ?: AACL(@"Không có"); }
        return c;
    }
    BOOL isCur = AACPetCurrentId() == self.petId;
    if (ip.row == 0) {
        c.textLabel.text = isCur ? AACL(@"Đang ở chân trang") : AACL(@"Đặt ở chân trang");
        c.textLabel.textColor = isCur ? UIColor.secondaryLabelColor : AACLavender();
        c.accessoryType = isCur ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    } else {
        c.textLabel.text = AACL(@"Khôi phục mặc định");
        c.textLabel.textColor = UIColor.systemRedColor;
    }
    return c;
}
- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    if (ip.section == 0) {
        AACPetPickVC *v = [AACPetPickVC new];
        v.petId = self.petId;
        v.mode = (int)ip.row;
        [self.navigationController pushViewController:v animated:YES];
        return;
    }
    if (ip.row == 0) {
        AACPetSelect(self.petId);
        [self.preview celebrate];
    } else {
        NSMutableDictionary *c = [[NSUserDefaults.standardUserDefaults dictionaryForKey:kPetCustomKey] mutableCopy];
        [c removeObjectForKey:[NSString stringWithFormat:@"%d", self.petId]];
        [NSUserDefaults.standardUserDefaults setObject:c ?: @{} forKey:kPetCustomKey];
        if (AACPetCurrentId() == self.petId) AACPetSave(AACPetSpecFor(self.petId));
        self.preview.spec = AACPetSpecFor(self.petId);
    }
    [[UISelectionFeedbackGenerator new] selectionChanged];
    [tv reloadData];
}
@end

// ---- Bộ sưu tập: 100 bé (bé chưa mở hiện bóng xám), chạm bé đã mở để xem, đổi skin, đặt ở chân trang
@interface AACPetCollectionVC : AACBaseTableVC
@end

@implementation AACPetCollectionVC
- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = AACL(@"Bộ sưu tập");
}
- (void)viewWillAppear:(BOOL)animated { [super viewWillAppear:animated]; [self.tableView reloadData]; }
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 2; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return s == 0 ? 1 : (AACPET_COUNT + 3) / 4; }
- (CGFloat)tableView:(UITableView *)tv heightForRowAtIndexPath:(NSIndexPath *)ip { return ip.section == 0 ? UITableViewAutomaticDimension : 96; }
- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s {
    return s == 1 ? [NSString stringWithFormat:AACL(@"Đã mở %lu/%d bé"), (unsigned long)AACPetOwned().count, AACPET_COUNT] : nil;
}
- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s {
    return s == 1 ? AACL(@"Chạm bé đã mở để xem, đổi skin, vật phẩm, bạn đồng hành hoặc đặt ở chân trang. Mỗi ngày có 10 quả trứng mới trong mục Trò chơi.") : nil;
}
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    if (ip.section == 0) {
        UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
        c.tag = 9002;
        c.textLabel.text = AACL(@"Mỗi ngày một bé");
        c.detailTextLabel.text = AACL(@"Sang ngày mới, chân trang tự đổi sang một bé ngẫu nhiên trong bộ sưu tập.");
        c.detailTextLabel.numberOfLines = 0;
        c.selectionStyle = UITableViewCellSelectionStyleNone;
        UISwitch *sw = [UISwitch new];
        sw.on = [NSUserDefaults.standardUserDefaults boolForKey:kPetDailyKey];
        [sw addTarget:self action:@selector(aacDaily:) forControlEvents:UIControlEventValueChanged];
        c.accessoryView = sw;
        return c;
    }
    AACTileCell *c = [[AACTileCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    c.tag = 9002;
    c.selectionStyle = UITableViewCellSelectionStyleNone;
    c.perRow = 4;
    NSArray<NSNumber *> *owned = AACPetOwned();
    int cur = AACPetCurrentId();
    CGFloat cell = AACSnapCell(1.4, AACScreenScale(tv));
    NSMutableArray *t = [NSMutableArray array];
    for (int k = 0; k < 4; k++) {
        int i = (int)ip.row * 4 + k;
        if (i >= AACPET_COUNT) break;
        BOOL have = [owned containsObject:@(i)];
        UIImage *im = have ? AACPetThumb(AACPetSpecFor(i), cell, 0) : AACPetSilhouette(i, cell);
        UIButton *b = AACPetTile(im, have ? AACPetNick(i) : [NSString stringWithFormat:@"#%d", i + 1], i == cur, i, self, @selector(aacTile:));
        b.accessibilityLabel = have ? AACPetTitle(i) : AACL(@"Chưa mở");
        [c.contentView addSubview:b];
        [t addObject:b];
    }
    c.tiles = t;
    return c;
}
- (void)aacTile:(UIButton *)b {
    int i = (int)b.tag;
    if (![AACPetOwned() containsObject:@(i)]) {
        CAKeyframeAnimation *a = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.x"];
        a.values = @[@0, @-4, @4, @-3, @3, @0];
        a.calculationMode = kCAAnimationDiscrete;
        a.duration = 0.3;
        [b.layer addAnimation:a forKey:@"no"];
        [[UINotificationFeedbackGenerator new] notificationOccurred:UINotificationFeedbackTypeWarning];
        return;
    }
    AACPetEditVC *v = [AACPetEditVC new];
    v.petId = i;
    [self.navigationController pushViewController:v animated:YES];
}
- (void)aacDaily:(UISwitch *)sw {
    [NSUserDefaults.standardUserDefaults setBool:sw.isOn forKey:kPetDailyKey];
    [NSUserDefaults.standardUserDefaults setInteger:AACToday() forKey:kPetDailyDay];
}
@end

// ---- Trò chơi: mỗi ngày 10 quả trứng (bé cũ + bé mới, vị trí xáo trộn), chọn một quả, chạm để giúp bé chui ra.
@interface AACEggGameVC : AACBaseTableVC
@end

@implementation AACEggGameVC {
    UIView *_stage;
    UILabel *_pill, *_titleL, *_subL, *_hintL, *_nameL;
    NSMutableArray<UIButton *> *_eggs;
    NSMutableArray<UIImageView *> *_eggImgs;
    UIImageView *_big;
    UIView *_bigShadow;
    UIView *_dots[3];
    UIView *_glow;
    AACPetView *_pet;
    UIButton *_again;
    NSArray<NSNumber *> *_ids;
    int _state, _chosen, _taps, _spots[10], _slot[10];
}

- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 0; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return 0; }

- (NSUInteger)aacUsed { return (NSUInteger)[NSUserDefaults.standardUserDefaults integerForKey:kEggUsedKey] & 0x3FF; }
- (int)aacLeft { int n = 0; NSUInteger u = [self aacUsed]; for (int i = 0; i < 10; i++) if (!((u >> i) & 1)) n++; return n; }
- (CGFloat)aacCell:(CGFloat)want { return AACSnapCell(want, AACScreenScale(self.view)); }

- (UILabel *)aacLabel:(UIFont *)f color:(UIColor *)c {
    UILabel *l = [UILabel new];
    l.font = f;
    l.textColor = c;
    l.textAlignment = NSTextAlignmentCenter;
    l.numberOfLines = 0;
    [_stage addSubview:l];
    return l;
}

- (UIView *)aacShadow {
    UIView *v = [UIView new];
    v.backgroundColor = [UIColor colorWithWhite:0 alpha:0.08];
    v.userInteractionEnabled = NO;
    objc_setAssociatedObject(v, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return v;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = AACL(@"Trò chơi");
    self.tableView.scrollEnabled = NO;
    self.navigationItem.rightBarButtonItem = AACGlassItem(AACCircleButton(@"square.grid.2x2.fill", self, @selector(aacOpenCollection)));
    _stage = [UIView new];
    self.tableView.backgroundView = _stage;
    _ids = AACEggDailyIds();
    NSInteger day = AACToday();
    for (int i = 0; i < 10; i++) _spots[i] = 1 + (int)((day * 7 + i * 13) % 31);
    [self aacShuffleSlots];
    _pill = [self aacLabel:AACRoundedFont(13, UIFontWeightBold) color:UIColor.labelColor];
    _pill.backgroundColor = AACChipColor();
    _pill.layer.cornerRadius = 15;
    _pill.layer.masksToBounds = YES;
    _titleL = [self aacLabel:AACRoundedFont(28, UIFontWeightHeavy) color:UIColor.labelColor];
    _subL = [self aacLabel:AACDescFont(15) color:UIColor.secondaryLabelColor];
    _hintL = [self aacLabel:AACDescFont(13) color:UIColor.secondaryLabelColor];
    _nameL = [self aacLabel:AACRoundedFont(20, UIFontWeightBold) color:UIColor.labelColor];
    _glow = [UIView new];
    _glow.userInteractionEnabled = NO;
    _glow.alpha = 0;
    objc_setAssociatedObject(_glow, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [_stage addSubview:_glow];
    _eggs = [NSMutableArray array];
    _eggImgs = [NSMutableArray array];
    for (int i = 0; i < 10; i++) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.tag = i;
        UIView *sh = [self aacShadow];
        sh.tag = 77;
        [b addSubview:sh];
        UIImageView *iv = [UIImageView new];
        AACPixelate(iv);
        iv.contentMode = UIViewContentModeScaleToFill;
        iv.userInteractionEnabled = NO;
        [b addSubview:iv];
        [b addTarget:self action:@selector(aacPick:) forControlEvents:UIControlEventTouchUpInside];
        [_stage addSubview:b];
        [_eggs addObject:b];
        [_eggImgs addObject:iv];
    }
    _bigShadow = [self aacShadow];
    _bigShadow.hidden = YES;
    [_stage addSubview:_bigShadow];
    _big = [UIImageView new];
    AACPixelate(_big);
    _big.contentMode = UIViewContentModeScaleToFill;
    _big.userInteractionEnabled = YES;
    _big.hidden = YES;
    [_big addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(aacCrack)]];
    [_stage addSubview:_big];
    for (int i = 0; i < 3; i++) {
        _dots[i] = [UIView new];
        _dots[i].layer.cornerRadius = 2;
        [_stage addSubview:_dots[i]];
    }
    _pet = [AACPetView new];
    _pet.cell = 5;
    _pet.hidden = YES;
    [_stage addSubview:_pet];
    _again = [UIButton buttonWithType:UIButtonTypeSystem];
    _again.titleLabel.font = AACRoundedFont(17, UIFontWeightBold);
    _again.backgroundColor = UIColor.labelColor;
    [_again setTitleColor:UIColor.systemBackgroundColor forState:UIControlStateNormal];
    _again.layer.cornerRadius = 25;
    _again.layer.cornerCurve = kCACornerCurveContinuous;
    [_again addTarget:self action:@selector(aacAgain) forControlEvents:UIControlEventTouchUpInside];
    [_stage addSubview:_again];
    [self aacShowChoose:NO];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    // qua ngày mới khi đang mở: nạp lứa trứng mới
    if (_state == 0 && [NSUserDefaults.standardUserDefaults integerForKey:kEggDayKey] != AACToday()) {
        _ids = AACEggDailyIds();
        [self aacShuffleSlots];
        [self aacShowChoose:NO];
    }
}

// Mỗi lần mở: xáo vị trí 10 quả trứng
- (void)aacShuffleSlots {
    for (int i = 0; i < 10; i++) _slot[i] = i;
    for (int i = 9; i > 0; i--) { int j = (int)arc4random_uniform((uint32_t)(i + 1)); int t = _slot[i]; _slot[i] = _slot[j]; _slot[j] = t; }
}

- (void)aacOpenCollection { [self.navigationController pushViewController:[AACPetCollectionVC new] animated:YES]; }

// Trứng 16×20 ô, mỗi ô 3 điểm (khớp điểm ảnh) như ổ trứng 3 – 4 – 3
- (CGRect)aacEggFrame:(int)i in:(CGSize)s {
    static const int row[10] = {0, 0, 0, 1, 1, 1, 1, 2, 2, 2}, col[10] = {0, 1, 2, 0, 1, 2, 3, 0, 1, 2};
    CGFloat k = [self aacCell:3];
    CGFloat ew = AACEGG_W * k, eh = AACEGG_H * k;
    CGFloat dx = MIN(95.0, (s.width - ew - 32) / 3), dy = eh + 50;
    CGFloat midY = MAX(self.tableView.adjustedContentInset.top + 230 + dy, s.height * 0.57);
    int n = row[i] == 1 ? 4 : 3;
    CGFloat cx = s.width / 2 + (col[i] - (n - 1) / 2.0) * dx;
    CGFloat cy = midY + (row[i] - 1) * dy;
    CGFloat sc = AACScreenScale(self.view);
    return CGRectMake(round((cx - ew / 2) * sc) / sc, round((cy - eh / 2) * sc) / sc, ew, eh + 12);
}

- (void)aacLayoutEgg:(UIButton *)b frame:(CGRect)f {
    b.frame = f;
    UIImageView *iv = _eggImgs[(NSUInteger)b.tag];
    CGFloat eh = f.size.height - 12;
    iv.frame = CGRectMake(0, 0, f.size.width, eh);
    UIView *sh = [b viewWithTag:77];
    sh.frame = CGRectMake(f.size.width * 0.12, eh - 2, f.size.width * 0.76, 9);
    sh.layer.cornerRadius = 4.5;
}

- (CGRect)aacBigFrame:(CGSize)s {
    CGFloat k = [self aacCell:8];
    CGFloat bw = AACEGG_W * k, bh = AACEGG_H * k, cy = s.height * 0.52;
    CGFloat sc = AACScreenScale(self.view);
    return CGRectMake(round((s.width - bw) / 2 * sc) / sc, round((cy - bh / 2) * sc) / sc, bw, bh);
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGSize s = _stage.bounds.size;
    if (s.width < 10) return;
    CGFloat top = self.tableView.adjustedContentInset.top;
    CGSize ps = [_pill sizeThatFits:CGSizeMake(220, 30)];
    _pill.frame = CGRectMake(20, top + 6, ps.width + 28, 30);
    _titleL.frame = CGRectMake(24, top + 52, s.width - 48, 76);
    _subL.frame = CGRectMake(36, CGRectGetMaxY(_titleL.frame) + 2, s.width - 72, 44);
    if (_state == 0) for (int i = 0; i < 10; i++) [self aacLayoutEgg:_eggs[(NSUInteger)i] frame:[self aacEggFrame:_slot[i] in:s]];
    CGRect bf = [self aacBigFrame:s];
    if (_state == 1 && CGAffineTransformIsIdentity(_big.transform)) _big.frame = bf;
    _bigShadow.frame = CGRectMake(CGRectGetMidX(bf) - bf.size.width * 0.38, CGRectGetMaxY(bf) - 6, bf.size.width * 0.76, 16);
    _bigShadow.layer.cornerRadius = 8;
    for (int i = 0; i < 3; i++) _dots[i].frame = CGRectMake(s.width / 2 - 26 + i * 18, CGRectGetMaxY(bf) + 30, 14, 8);
    _hintL.frame = CGRectMake(32, CGRectGetMaxY(bf) + 48, s.width - 64, 40);
    CGFloat gs = MIN(s.width * 0.78, 320.0), cy = CGRectGetMidY(bf);
    _glow.frame = CGRectMake((s.width - gs) / 2, cy - gs / 2, gs, gs);
    _glow.layer.cornerRadius = gs / 2;
    _pet.frame = CGRectMake((s.width - 200) / 2, cy - 110, 200, 200);
    _nameL.frame = CGRectMake(24, cy + gs / 2 + 2, s.width - 48, 56);
    _again.frame = CGRectMake(32, s.height - self.tableView.adjustedContentInset.bottom - 76, s.width - 64, 50);
}

- (void)aacSetPill {
    _pill.text = [NSString stringWithFormat:AACL(@"Còn %d/10 quả"), [self aacLeft]];
    [self.view setNeedsLayout];
}

- (void)aacSetDots:(int)n {
    for (int i = 0; i < 3; i++) _dots[i].backgroundColor = i < n ? UIColor.labelColor : [UIColor.labelColor colorWithAlphaComponent:0.18];
}

- (void)aacShowChoose:(BOOL)anim {
    _state = 0;
    _taps = 0;
    NSUInteger used = [self aacUsed];
    int left = [self aacLeft];
    _titleL.text = left ? AACL(@"Chọn một quả trứng") : AACL(@"Hết trứng hôm nay");
    _subL.text = left ? AACL(@"Mỗi quả là một bé ngựa, có bé mới và bé đã gặp. Ngày mai sẽ có lứa trứng khác.")
                      : AACL(@"Ngày mai sẽ có 10 quả trứng mới. Xem các bé đã mở trong Bộ sưu tập.");
    [self aacSetPill];
    _big.hidden = YES;
    _bigShadow.hidden = YES;
    _big.transform = CGAffineTransformIdentity;
    [_big.layer removeAllAnimations];
    _pet.hidden = YES;
    _nameL.alpha = 0;
    _hintL.alpha = 0;
    for (int i = 0; i < 3; i++) _dots[i].alpha = 0;
    _again.hidden = left > 0;
    [_again setTitle:AACL(@"Bộ sưu tập") forState:UIControlStateNormal];
    [UIView animateWithDuration:anim ? 0.3 : 0 animations:^{ self->_glow.alpha = 0; }];
    CGSize s = _stage.bounds.size;
    for (int i = 0; i < 10; i++) {
        UIButton *b = _eggs[(NSUInteger)i];
        UIImageView *iv = _eggImgs[(NSUInteger)i];
        BOOL u = (used >> i) & 1;
        iv.image = AACEggImage(u ? 2 : 0, _spots[i]);
        b.enabled = !u;
        b.hidden = NO;
        if (s.width > 10) [self aacLayoutEgg:b frame:[self aacEggFrame:_slot[i] in:s]];
        CGFloat a = u ? 0.22 : 1;
        if (anim) {
            b.alpha = 0;
            b.transform = CGAffineTransformMakeTranslation(0, 24);
            [UIView animateWithDuration:0.45 delay:0.03 * i usingSpringWithDamping:0.7 initialSpringVelocity:0.5 options:UIViewAnimationOptionAllowUserInteraction animations:^{
                b.alpha = a;
                b.transform = CGAffineTransformIdentity;
            } completion:nil];
        } else {
            b.alpha = a;
            b.transform = CGAffineTransformIdentity;
        }
        [iv.layer removeAnimationForKey:@"wiggle"];
        if (!u) [self aacWiggle:iv.layer delay:(double)arc4random_uniform(30) / 10.0 strong:NO];
    }
}

// Lắc lư bằng cách dịch ngang từng nấc (không xoay → trứng pixel không bị méo)
- (void)aacWiggle:(CALayer *)l delay:(double)d strong:(BOOL)strong {
    CGFloat sc = AACScreenScale(self.view);
    CGFloat k = strong ? round(4 * sc) / sc : round(2 * sc) / sc;
    CAKeyframeAnimation *a = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.x"];
    a.values = @[@0, @(-k), @(k), @(-k), @(k), @0, @0];
    a.keyTimes = @[@0, @0.06, @0.12, @0.18, @0.24, @0.3, @1];
    a.calculationMode = kCAAnimationDiscrete;
    a.duration = strong ? 1.4 : 3.2;
    a.repeatCount = HUGE_VALF;
    a.beginTime = CACurrentMediaTime() + d;
    [l addAnimation:a forKey:@"wiggle"];
}

- (void)aacPick:(UIButton *)b {
    if (_state != 0) return;
    _state = 1;
    _chosen = (int)b.tag;
    _taps = 0;
    [[UISelectionFeedbackGenerator new] selectionChanged];
    for (UIButton *e in _eggs) {
        [_eggImgs[(NSUInteger)e.tag].layer removeAnimationForKey:@"wiggle"];
        [UIView animateWithDuration:0.25 animations:^{
            e.alpha = 0;
            e.transform = CGAffineTransformMakeTranslation(0, e == b ? 0 : 20);
        } completion:^(BOOL f) { e.hidden = YES; }];
    }
    CGSize s = _stage.bounds.size;
    CGRect bf = [self aacBigFrame:s];
    _big.image = AACEggImage(0, _spots[_chosen]);
    _big.frame = bf;
    _big.hidden = NO;
    _big.alpha = 0;
    _big.transform = CGAffineTransformMakeTranslation(0, 30);
    _bigShadow.hidden = NO;
    _bigShadow.alpha = 0;
    [UIView animateWithDuration:0.45 delay:0.1 usingSpringWithDamping:0.75 initialSpringVelocity:0.4 options:0 animations:^{
        self->_big.alpha = 1;
        self->_big.transform = CGAffineTransformIdentity;
        self->_bigShadow.alpha = 1;
    } completion:^(BOOL f) { [self aacWiggle:self->_big.layer delay:0.2 strong:YES]; }];
    [UIView transitionWithView:_titleL duration:0.25 options:UIViewAnimationOptionTransitionCrossDissolve animations:^{
        self->_titleL.text = AACL(@"Nó đang động đậy…");
        self->_subL.text = nil;
    } completion:nil];
    _hintL.text = AACL(@"Chạm vào trứng để giúp bé chui ra");
    [self aacSetDots:0];
    [UIView animateWithDuration:0.3 delay:0.3 options:0 animations:^{
        self->_hintL.alpha = 1;
        for (int i = 0; i < 3; i++) self->_dots[i].alpha = 1;
    } completion:nil];
}

- (void)aacCrack {
    if (_state != 1) return;
    _taps++;
    [self aacSetDots:_taps];
    [[[UIImpactFeedbackGenerator alloc] initWithStyle:_taps >= 3 ? UIImpactFeedbackStyleHeavy : UIImpactFeedbackStyleMedium] impactOccurred];
    CGFloat sc = AACScreenScale(self.view), k = round(6 * sc) / sc;
    CAKeyframeAnimation *sh = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.x"];
    sh.values = @[@0, @(-k), @(k), @(-k), @(k), @0];
    sh.calculationMode = kCAAnimationDiscrete;
    sh.duration = 0.3;
    [_big.layer addAnimation:sh forKey:@"shake"];
    if (_taps < 3) {
        _big.image = AACEggImage(_taps, _spots[_chosen]);
        if (_taps == 2) _hintL.text = AACL(@"Sắp nở rồi!");
        return;
    }
    [self aacHatch];
}

- (void)aacBurst:(CGPoint)c color:(UIColor *)col count:(int)n dist:(CGFloat)d size:(CGFloat)sz {
    for (int i = 0; i < n; i++) {
        UIView *p = [[UIView alloc] initWithFrame:CGRectMake(0, 0, sz, sz)];
        p.backgroundColor = col;
        p.center = c;
        p.userInteractionEnabled = NO;
        objc_setAssociatedObject(p, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [_stage addSubview:p];
        double ang = (M_PI * 2 * i) / n + (double)arc4random_uniform(100) / 200.0;
        CGFloat r = d * (0.6 + (CGFloat)arc4random_uniform(40) / 100.0);
        [UIView animateWithDuration:0.7 delay:0 options:UIViewAnimationOptionCurveEaseOut animations:^{
            p.center = CGPointMake(c.x + cos(ang) * r, c.y + sin(ang) * r);
            p.alpha = 0;
        } completion:^(BOOL f) { [p removeFromSuperview]; }];
    }
}

- (void)aacHatch {
    _state = 2;
    int pid = _chosen < (int)_ids.count ? _ids[(NSUInteger)_chosen].intValue : 0;
    AACPetSpec ns = AACPetSpecFor(pid);
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d setInteger:(NSInteger)([self aacUsed] | (1u << _chosen)) forKey:kEggUsedKey];
    BOOL isNew = AACPetAddOwned(pid);
    [_big.layer removeAllAnimations];
    CGPoint c = _big.center;
    CGFloat sc = AACScreenScale(self.view);
    CGFloat px = round(8 * sc) / sc;
    [self aacBurst:c color:AACHexColor(0xF7F0DC, 1) count:14 dist:120 size:px * 1.5];
    [self aacBurst:c color:AACHexColor(0xDCCFAE, 1) count:8 dist:90 size:px];
    [UIView animateWithDuration:0.22 animations:^{
        self->_big.alpha = 0;
        self->_bigShadow.alpha = 0;
        self->_hintL.alpha = 0;
        for (int i = 0; i < 3; i++) self->_dots[i].alpha = 0;
    } completion:^(BOOL f) { self->_big.hidden = YES; self->_bigShadow.hidden = YES; }];
    [[UINotificationFeedbackGenerator new] notificationOccurred:UINotificationFeedbackTypeSuccess];
    uint32_t gp[6];
    AACPetPalette(ns.pal, gp);
    _glow.backgroundColor = AACHexColor(gp[0], 0.30);
    _glow.transform = CGAffineTransformMakeScale(0.2, 0.2);
    _pet.followCurrent = NO;
    _pet.spec = ns;
    _pet.hidden = NO;
    _pet.alpha = 0;
    _pet.transform = CGAffineTransformMakeTranslation(0, 24);
    [UIView animateWithDuration:0.6 delay:0.1 usingSpringWithDamping:0.6 initialSpringVelocity:0.6 options:UIViewAnimationOptionAllowUserInteraction animations:^{
        self->_glow.alpha = 1;
        self->_glow.transform = CGAffineTransformIdentity;
        self->_pet.alpha = 1;
        self->_pet.transform = CGAffineTransformIdentity;
    } completion:^(BOOL f) { [self->_pet celebrate]; }];
    [self aacBurst:c color:[UIColor colorWithRed:1 green:0.8 blue:0.25 alpha:1] count:10 dist:160 size:px * 0.75];
    AACPetSelect(pid);
    [UIView transitionWithView:_titleL duration:0.3 options:UIViewAnimationOptionTransitionCrossDissolve animations:^{
        self->_titleL.text = isNew ? AACL(@"Bé mới!") : AACL(@"Gặp lại bạn cũ!");
        self->_subL.text = isNew ? AACL(@"Đã thêm vào Bộ sưu tập và đặt ở chân trang. Chạm, giữ hoặc chạm liên tục để chơi với bé.")
                                 : AACL(@"Bé đã có trong Bộ sưu tập, giờ đang ở chân trang.");
    } completion:nil];
    _nameL.text = [NSString stringWithFormat:@"%@\n%@", AACPetTitle(pid), [NSString stringWithFormat:AACL(@"Bé số %d/%d · đã mở %lu"), pid + 1, AACPET_COUNT, (unsigned long)AACPetOwned().count]];
    [UIView animateWithDuration:0.35 delay:0.45 options:0 animations:^{ self->_nameL.alpha = 1; } completion:nil];
    [self aacSetPill];
    [_again setTitle:([self aacLeft] ? AACL(@"Chọn quả khác") : AACL(@"Bộ sưu tập")) forState:UIControlStateNormal];
    _again.hidden = NO;
    _again.alpha = 0;
    [UIView animateWithDuration:0.3 delay:0.6 options:UIViewAnimationOptionAllowUserInteraction animations:^{ self->_again.alpha = 1; } completion:nil];
}

- (void)aacAgain {
    if ([self aacLeft] == 0) { [self aacOpenCollection]; if (_state == 2) [self aacShowChoose:NO]; return; }
    [[UISelectionFeedbackGenerator new] selectionChanged];
    [UIView animateWithDuration:0.2 animations:^{ self->_pet.alpha = 0; self->_nameL.alpha = 0; } completion:^(BOOL f) {
        [self aacShuffleSlots];
        [self aacShowChoose:YES];
    }];
}
@end


// ==== Màu nền ứng dụng: lưới màu chuyển động (ý tưởng ColorfulWallpaperX / thư viện ColorfulX của Lakr233:
// vài điểm màu trôi chậm, mỗi điểm ảnh pha màu theo khoảng cách tới các điểm). Vẽ ở độ phân giải thấp rồi phóng mượt,
// đặt dưới cùng mỗi cửa sổ của ứng dụng; các nền trắng/đen lớn của ứng dụng được làm trong suốt để lộ màu nền.
static NSString *const kBgOnKey       = @"AccentColorAll_BgOn";
static NSString *const kBgColorsKey   = @"AccentColorAll_BgColors";
static NSString *const kBgAnimKey     = @"AccentColorAll_BgAnim";
static NSString *const kBgSpeedKey    = @"AccentColorAll_BgSpeed";
static NSString *const kBgStrengthKey = @"AccentColorAll_BgStrength";
static NSString *const kBgCellsKey    = @"AccentColorAll_BgCells";
static NSString *const kBgPresetKey   = @"AccentColorAll_BgPreset";
static NSString *const kBgGrainKey    = @"AccentColorAll_BgGrain";
static NSString *const kBgGrainSizeKey = @"AccentColorAll_BgGrainSize";
static NSString *const kBgGrainAmtKey = @"AccentColorAll_BgGrainAmt";
static NSString *const kAACBgChanged  = @"AACBgChangedNotification";
static BOOL gBgOn, gBgCells, gBgAnim = YES, gBgLoaded, gBgGrain;
static CGFloat gBgSpeed = 0.3, gBgStrength = 0.6, gBgGrainSize = 2.0, gBgGrainAmt = 0.25;
static NSArray<UIColor *> *gBgColors;
static const void *kBgOrig = &kBgOrig;        // nền gốc của view đã làm trong suốt
static const void *kBgMesh = &kBgMesh;        // lưới màu gắn vào cửa sổ
static NSHashTable *gBgCleared;
#define AACBG_MAXC 8

typedef struct { const char *name; uint32_t c[5]; int n; } AACBgPreset;
static const AACBgPreset kAACBgPresets[] = {
    {"Bình minh",   {0xF2A3A0, 0xF7C2B8, 0xF4EBB4}, 3},
    {"Hoàng hôn",   {0xE8A0AE, 0xE496C8, 0xE6B4D6}, 3},
    {"Hoa anh đào", {0xF0BFD0, 0xE2A0AE, 0xEEB0C8}, 3},
    {"Oải hương",   {0xC9A2EC, 0xB6A0EC, 0xB4ACEE}, 3},
    {"Bạc hà",      {0xB4F5D6, 0xB2EEC0, 0xB6F6F0}, 3},
    {"Đào",         {0xFFD3B6, 0xFFB8A8, 0xFFE6CC}, 3},
    {"Kẹo bông",    {0xFFC6E6, 0xC6D8FF, 0xE8CCFF}, 3},
    {"Biển",        {0xA8DDF5, 0x9CC8F2, 0xB8F0EC}, 3},
    {"Bầu trời",    {0xC6E2FF, 0xD8D4FF, 0xF2F6FF}, 3},
    {"Cực quang",   {0xA8F0D4, 0xA8C8F8, 0xD4B8F8}, 3},
    {"Kem dâu",     {0xFFD0DA, 0xFFF0E6, 0xFFB8C8}, 3},
    {"Trà sữa",     {0xE8D2BC, 0xF2E4D4, 0xD8BCA4}, 3},
    {"Matcha",      {0xCDE6B0, 0xE8F2CC, 0xB6D89C}, 3},
    {"Việt quất",   {0xB8C4F4, 0xD0C0F0, 0xA8B8EC}, 3},
    {"San hô",      {0xFFB8A0, 0xFFD0B4, 0xFFA8A8}, 3},
    {"Chanh leo",   {0xF8EE9C, 0xFFD89C, 0xE8F4A8}, 3},
    {"Mây",         {0xE6E8F2, 0xD8DCEC, 0xF4F4FA}, 3},
    {"Hoa nhài",    {0xFFF6DC, 0xF0F4E0, 0xFFFCEC}, 3},
    {"Mộng mơ",     {0xE4C8F8, 0xF8C8E4, 0xC8D8F8}, 3},
    {"Cầu vồng",    {0xFFC4C4, 0xFFE8B0, 0xC8F0C0, 0xB8D8FF, 0xE0C8FF}, 5},
};
#define AACBG_PRESETS ((int)(sizeof(kAACBgPresets) / sizeof(kAACBgPresets[0])))
// Trung tính (mã 100…) · Rực rỡ (mã 200…)
static const AACBgPreset kAACBgNeutral[] = {
    {"Than chì", {0xD3D7DE, 0xC4C9D2, 0xECEEF2}, 3}, {"Tro", {0xE6E2DE, 0xD6D0CA, 0xF3F1EE}, 3},
    {"Hồng tro", {0xEADCE0, 0xDDCCD3, 0xF5EDEF}, 3}, {"Be", {0xECE4D8, 0xDFD4C3, 0xF6F2EA}, 3},
    {"Sương", {0xE3E8EE, 0xF1F3F6, 0xD5DCE4}, 3}, {"Đá", {0xD6D6D1, 0xE6E6E2, 0xC9C9C4}, 3},
    {"Ngọc trai", {0xF2EEF3, 0xE5DFE8, 0xFAF8FA}, 3}, {"Cát", {0xEADFCC, 0xF3EBDD, 0xDDCFB6}, 3},
    {"Khói", {0xD1D1D9, 0xE1E1E7, 0xC1C1CB}, 3}, {"Sữa", {0xF7F3ED, 0xEEE8DF, 0xFBFAF7}, 3},
};
static const AACBgPreset kAACBgVivid[] = {
    {"Hoàng hôn rực", {0xFF7A59, 0xFF4F8B, 0xFFC14D}, 3}, {"Đại dương", {0x2F80ED, 0x56CCF2, 0x6FCF97}, 3},
    {"Neon", {0xB620E0, 0x3A86FF, 0x00F5D4}, 3}, {"Lửa", {0xFF4E50, 0xF9D423, 0xFC913A}, 3},
    {"Rừng", {0x11998E, 0x38EF7D, 0x0F9B8E}, 3}, {"Kẹo ngọt", {0xFF6FD8, 0x7B5CFF, 0xFFB86C}, 3},
    {"Ngân hà", {0x3A1C71, 0xD76D77, 0xFFAF7B}, 3}, {"Chanh bạc hà", {0xA8FF78, 0x78FFD6, 0x4FACFE}, 3},
    {"Đào chín", {0xFFB199, 0xFF0844, 0xFF8E53}, 3}, {"Tím mộng", {0x8E2DE2, 0x4A00E0, 0xDA22FF}, 3},
};
#define AACBG_NEUTRAL ((int)(sizeof(kAACBgNeutral) / sizeof(kAACBgNeutral[0])))
#define AACBG_VIVID ((int)(sizeof(kAACBgVivid) / sizeof(kAACBgVivid[0])))

static const AACBgPreset *AACBgPresetFor(int code) {
    if (code >= 200 && code - 200 < AACBG_VIVID) return &kAACBgVivid[code - 200];
    if (code >= 100 && code - 100 < AACBG_NEUTRAL) return &kAACBgNeutral[code - 100];
    if (code >= 0 && code < AACBG_PRESETS) return &kAACBgPresets[code];
    return NULL;
}

static NSString *AACHexString(UIColor *c) {
    CGFloat r = 0, g = 0, b = 0, a = 0;
    [c getRed:&r green:&g blue:&b alpha:&a];
    return [NSString stringWithFormat:@"%02X%02X%02X", (int)lround(MAX(0, MIN(1, r)) * 255), (int)lround(MAX(0, MIN(1, g)) * 255), (int)lround(MAX(0, MIN(1, b)) * 255)];
}

static NSArray<UIColor *> *AACBgPresetColors(int i) {
    NSMutableArray *a = [NSMutableArray array];
    const AACBgPreset *p = AACBgPresetFor(i);
    if (!p) return a;
    for (int k = 0; k < p->n; k++) [a addObject:AACHexColor(p->c[k], 1)];
    return a;
}

static void AACBgLoad(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    gBgLoaded = YES;
    gBgOn = [d boolForKey:kBgOnKey];
    gBgCells = [d boolForKey:kBgCellsKey];
    gBgAnim = [d objectForKey:kBgAnimKey] ? [d boolForKey:kBgAnimKey] : YES;
    gBgSpeed = [d objectForKey:kBgSpeedKey] ? [d doubleForKey:kBgSpeedKey] : 0.3;
    gBgStrength = [d objectForKey:kBgStrengthKey] ? [d doubleForKey:kBgStrengthKey] : 0.6;
    gBgGrain = [d boolForKey:kBgGrainKey];
    gBgGrainSize = [d objectForKey:kBgGrainSizeKey] ? [d doubleForKey:kBgGrainSizeKey] : 2.0;
    gBgGrainAmt = [d objectForKey:kBgGrainAmtKey] ? [d doubleForKey:kBgGrainAmtKey] : 0.25;
    NSMutableArray *cs = [NSMutableArray array];
    for (id h in [d arrayForKey:kBgColorsKey]) {
        if (![h isKindOfClass:NSString.class]) continue;
        unsigned v = 0;
        [[NSScanner scannerWithString:h] scanHexInt:&v];
        [cs addObject:AACHexColor(v, 1)];
        if (cs.count >= AACBG_MAXC) break;
    }
    gBgColors = cs.count >= 2 ? cs : AACBgPresetColors(2);
}

static void AACBgSave(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    NSMutableArray *h = [NSMutableArray array];
    for (UIColor *c in gBgColors) [h addObject:AACHexString(c)];
    [d setObject:h forKey:kBgColorsKey];
    [d setBool:gBgOn forKey:kBgOnKey];
    [d setBool:gBgCells forKey:kBgCellsKey];
    [d setBool:gBgAnim forKey:kBgAnimKey];
    [d setDouble:gBgSpeed forKey:kBgSpeedKey];
    [d setDouble:gBgStrength forKey:kBgStrengthKey];
    [d setBool:gBgGrain forKey:kBgGrainKey];
    [d setDouble:gBgGrainSize forKey:kBgGrainSizeKey];
    [d setDouble:gBgGrainAmt forKey:kBgGrainAmtKey];
}

// ---- Lưới màu (vẽ CPU 40×~86 ô, Core Animation phóng mượt; ~30 khung/giây, tự dừng khi ẩn)
@interface AACMeshView : UIView
@property (nonatomic, assign) NSInteger forceStyle;   // 0 theo hệ thống · 1 sáng · 2 tối
@property (nonatomic, assign) BOOL followSettings;    // tự đổi theo cài đặt Màu nền
@property (nonatomic, copy) NSArray<UIColor *> *colors;
@property (nonatomic, assign) BOOL animated;
@property (nonatomic, assign) CGFloat speed, strength;
@property (nonatomic, assign) BOOL grain;                 // nền hạt
@property (nonatomic, assign) CGFloat grainSize, grainAmount;
@end

@implementation AACMeshView {
    NSTimer *_timer;
    double _px[AACBG_MAXC], _py[AACBG_MAXC], _vx[AACBG_MAXC], _vy[AACBG_MAXC];
    float _lc[AACBG_MAXC][3];
    int _n;
    CFAbsoluteTime _last;
    uint8_t *_buf;
    int _bw, _bh;
    CALayer *_grainL;
    CGSize _grainFor;
    CGFloat _grainSizeFor;
}

- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        self.userInteractionEnabled = NO;
        self.layer.contentsGravity = kCAGravityResize;
        self.layer.magnificationFilter = kCAFilterLinear;
        objc_setAssociatedObject(self, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        for (int i = 0; i < AACBG_MAXC; i++) {
            _px[i] = (arc4random_uniform(1000) / 1000.0);
            _py[i] = (arc4random_uniform(1000) / 1000.0);
            double a = arc4random_uniform(6283) / 1000.0;
            _vx[i] = cos(a) * 0.12;
            _vy[i] = sin(a) * 0.12;
        }
        _speed = 0.3;
        _strength = 0.6;
        _animated = YES;
        _grainSize = 2.0;
        _grainAmount = 0.25;
        _grainL = [CALayer layer];
        _grainL.magnificationFilter = kCAFilterNearest;
        _grainL.contentsGravity = kCAGravityResize;
        _grainL.hidden = YES;
        [self.layer addSublayer:_grainL];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(aacSettings) name:kAACBgChanged object:nil];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(aacUpdateTimer) name:UIApplicationDidBecomeActiveNotification object:nil];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(aacUpdateTimer) name:UIApplicationWillResignActiveNotification object:nil];
    }
    return self;
}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
    [_timer invalidate];
    free(_buf);
}

- (void)setFollowSettings:(BOOL)f { _followSettings = f; if (f) [self aacSettings]; }

- (void)aacSettings {
    if (!self.followSettings) { [self aacRender]; return; }
    if (!gBgLoaded) AACBgLoad();
    _colors = [gBgColors copy];
    _animated = gBgAnim;
    _speed = gBgSpeed;
    _strength = gBgStrength;
    _grain = gBgGrain;
    _grainSize = gBgGrainSize;
    _grainAmount = gBgGrainAmt;
    [self aacGrain];
    [self aacPrep];
    [self aacUpdateTimer];
    [self aacRender];
}

- (void)setColors:(NSArray<UIColor *> *)c { _colors = [c copy]; [self aacPrep]; [self aacRender]; }
- (void)setStrength:(CGFloat)s { _strength = s; [self aacPrep]; [self aacRender]; }
- (void)setAnimated:(BOOL)a { _animated = a; [self aacUpdateTimer]; }
- (void)setForceStyle:(NSInteger)f { _forceStyle = f; [self aacPrep]; [self aacRender]; }

static inline float AACLin(float c) { return c <= 0.04045f ? c / 12.92f : powf((c + 0.055f) / 1.055f, 2.4f); }
static inline uint8_t AACSrgb(float c) {
    c = c <= 0.0031308f ? c * 12.92f : 1.055f * powf(c, 1 / 2.4f) - 0.055f;
    int v = (int)lroundf(c * 255.f);
    return (uint8_t)(v < 0 ? 0 : (v > 255 ? 255 : v));
}

- (BOOL)aacDark {
    if (self.forceStyle) return self.forceStyle == 2;
    return self.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark;
}

// Pha màu theo “Độ đậm”: nền sáng pha trắng, nền tối pha đen (chữ của ứng dụng vẫn dễ đọc)
- (void)aacPrep {
    NSArray *cs = self.colors.count >= 2 ? self.colors : (gBgColors.count >= 2 ? gBgColors : AACBgPresetColors(2));
    _n = (int)MIN((NSUInteger)AACBG_MAXC, cs.count);
    BOOL dark = [self aacDark];
    CGFloat st = MAX(0, MIN(1, self.strength));
    for (int i = 0; i < _n; i++) {
        CGFloat r = 1, g = 1, b = 1, a = 1;
        UIColor *c = cs[(NSUInteger)i];
        if (dark) {   // nền tối: cùng sắc độ nhưng đậm và sâu hơn (không bị xám đục)
            CGFloat hh = 0, ss = 0, vv = 0;
            [c getHue:&hh saturation:&ss brightness:&vv alpha:&a];
            c = [UIColor colorWithHue:hh saturation:MIN(1, ss * 1.9 + 0.12) brightness:0.2 + 0.32 * st alpha:1];
            [c getRed:&r green:&g blue:&b alpha:&a];
        } else {
            [c getRed:&r green:&g blue:&b alpha:&a];
            CGFloat t = 0.3 + 0.7 * st;
            r = 1 + (r - 1) * t; g = 1 + (g - 1) * t; b = 1 + (b - 1) * t;
        }
        _lc[i][0] = AACLin((float)r);
        _lc[i][1] = AACLin((float)g);
        _lc[i][2] = AACLin((float)b);
    }
}

- (void)didMoveToWindow {
    [super didMoveToWindow];
    if (self.window) { [self aacPrep]; [self aacRender]; }
    [self aacUpdateTimer];
}

- (void)traitCollectionDidChange:(UITraitCollection *)p {
    [super traitCollectionDidChange:p];
    [self aacPrep];
    [self aacRender];
}

- (void)setGrain:(BOOL)g { _grain = g; [self aacGrain]; }
- (void)setGrainSize:(CGFloat)g { _grainSize = g; [self aacGrain]; }
- (void)setGrainAmount:(CGFloat)g { _grainAmount = g; [self aacGrain]; }

// Nền hạt: nhiễu sáng/tối ngẫu nhiên, mỗi hạt = “Kích thước hạt” điểm ảnh, độ rõ = “Độ đậm hạt”
- (void)aacGrain {
    CGSize s = self.bounds.size;
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    _grainL.frame = self.bounds;
    _grainL.hidden = !self.grain || self.grainAmount <= 0.001;
    _grainL.opacity = (float)MIN(1, self.grainAmount * 1.6);
    [CATransaction commit];
    if (_grainL.hidden || s.width < 1 || s.height < 1) return;
    if (_grainL.contents && CGSizeEqualToSize(_grainFor, s) && fabs(_grainSizeFor - self.grainSize) < 0.01) return;
    _grainFor = s;
    _grainSizeFor = self.grainSize;
    CGFloat sc = self.traitCollection.displayScale > 0 ? self.traitCollection.displayScale : UIScreen.mainScreen.scale;
    CGFloat px = MAX(1.0, self.grainSize);
    int gw = (int)MIN(1200, ceil(s.width * sc / px)), gh = (int)MIN(2600, ceil(s.height * sc / px));
    uint32_t *buf = malloc((size_t)gw * gh * 4);
    if (!buf) return;
    uint32_t seed = 0x9E3779B9u;
    for (int i = 0; i < gw * gh; i++) {
        seed ^= seed << 13; seed ^= seed >> 17; seed ^= seed << 5;
        uint32_t a = (seed >> 8) & 0x7F;                       // độ trong của hạt
        uint32_t v = (seed & 1) ? a : 0;                        // hạt sáng (trắng) hoặc tối (đen), đã nhân alpha
        buf[i] = (a << 24) | (v << 16) | (v << 8) | v;
    }
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(buf, (size_t)gw, (size_t)gh, 8, (size_t)gw * 4, cs, (CGBitmapInfo)kCGImageAlphaPremultipliedFirst | kCGBitmapByteOrder32Little);
    CGColorSpaceRelease(cs);
    if (ctx) {
        CGImageRef img = CGBitmapContextCreateImage(ctx);
        CGContextRelease(ctx);
        [CATransaction begin];
        [CATransaction setDisableActions:YES];
        _grainL.contents = (__bridge id)img;
        [CATransaction commit];
        CGImageRelease(img);
    }
    free(buf);
}

- (void)layoutSubviews {
    [super layoutSubviews];
    [self aacRender];
    [self aacGrain];
}

- (void)aacUpdateTimer {
    BOOL run = self.window && self.animated && !self.hidden && UIApplication.sharedApplication.applicationState != UIApplicationStateBackground;
    if (run && !_timer) {
        __weak AACMeshView *ws = self;
        _last = CFAbsoluteTimeGetCurrent();
        _timer = [NSTimer timerWithTimeInterval:1.0 / 30 repeats:YES block:^(NSTimer *t) { [ws aacTick]; }];
        [NSRunLoop.mainRunLoop addTimer:_timer forMode:NSRunLoopCommonModes];
    } else if (!run && _timer) {
        [_timer invalidate];
        _timer = nil;
    }
}

- (void)aacTick {
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    double dt = MIN(0.1, now - _last) * (0.15 + 1.6 * self.speed);
    _last = now;
    for (int i = 0; i < _n; i++) {
        _px[i] += _vx[i] * dt;
        _py[i] += _vy[i] * dt;
        if (_px[i] < -0.15 || _px[i] > 1.15) { _vx[i] = -_vx[i]; _px[i] = MAX(-0.15, MIN(1.15, _px[i])); }
        if (_py[i] < -0.15 || _py[i] > 1.15) { _vy[i] = -_vy[i]; _py[i] = MAX(-0.15, MIN(1.15, _py[i])); }
    }
    [self aacRender];
}

- (void)aacRender {
    CGSize s = self.bounds.size;
    if (s.width < 1 || s.height < 1 || _n < 1) return;
    int bw = 40, bh = (int)MAX(24, MIN(120, lround(40 * s.height / s.width)));
    if (bw != _bw || bh != _bh || !_buf) { free(_buf); _buf = malloc((size_t)bw * bh * 4); _bw = bw; _bh = bh; }
    if (!_buf) return;
    double asp = s.height / s.width;
    for (int y = 0; y < bh; y++) {
        double fy = (y + 0.5) / bh;
        for (int x = 0; x < bw; x++) {
            double fx = (x + 0.5) / bw;
            float sr = 0, sg = 0, sb = 0, sw = 0;
            for (int i = 0; i < _n; i++) {
                double dx = fx - _px[i], dy = (fy - _py[i]) * asp;
                float w = (float)(1.0 / pow(dx * dx + dy * dy + 0.012, 1.55));
                sr += w * _lc[i][0]; sg += w * _lc[i][1]; sb += w * _lc[i][2]; sw += w;
            }
            uint8_t *p = _buf + (y * bw + x) * 4;
            p[0] = AACSrgb(sb / sw); p[1] = AACSrgb(sg / sw); p[2] = AACSrgb(sr / sw); p[3] = 255;   // BGRA
        }
    }
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(_buf, (size_t)bw, (size_t)bh, 8, (size_t)bw * 4, cs, (CGBitmapInfo)kCGImageAlphaNoneSkipFirst | kCGBitmapByteOrder32Little);
    CGColorSpaceRelease(cs);
    if (!ctx) return;
    CGImageRef img = CGBitmapContextCreateImage(ctx);
    CGContextRelease(ctx);
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    self.layer.contents = (__bridge id)img;
    [CATransaction commit];
    CGImageRelease(img);
}
@end

// ---- Áp lên ứng dụng
static BOOL AACBgSkipWindow(UIWindow *w) {
    if (!w || [w isKindOfClass:AACPanelWindow.class]) return YES;
    NSString *cn = NSStringFromClass(w.class);
    return [cn hasPrefix:@"AAC"] || [cn containsString:@"Keyboard"] || [cn containsString:@"TextEffects"] ||
           [cn containsString:@"Shim"] || [cn containsString:@"StatusBar"] || [cn containsString:@"Remote"];
}

static BOOL AACBgRGB(UIColor *c, UITraitCollection *tc, CGFloat *r, CGFloat *g, CGFloat *b, CGFloat *a) {
    if (!c) return NO;
    UIColor *rc = tc ? [c resolvedColorWithTraitCollection:tc] : c;
    if ([rc getRed:r green:g blue:b alpha:a]) return YES;
    CGFloat w = 0;
    if (![rc getWhite:&w alpha:a]) return NO;
    *r = *g = *b = w;
    return YES;
}

// Màu “nền trang”: đục, gần như không màu, rất sáng hoặc rất tối (trắng, đen, xám hệ thống…)
static BOOL AACBgPageColor(UIColor *c, UITraitCollection *tc) {
    CGFloat r = 0, g = 0, b = 0, a = 0;
    if (!AACBgRGB(c, tc, &r, &g, &b, &a) || a < 0.9) return NO;
    CGFloat mx = MAX(r, MAX(g, b)), mn = MIN(r, MIN(g, b));
    if (mx - mn > 0.08) return NO;
    return mx >= 0.86 || mx <= 0.17;
}

// Màu gần trùng màu nền trang phía trên (view “lót nền”: thanh đầu trang, ô nút, vùng đệm…)
static BOOL AACBgSameAs(UIColor *c, UIColor *ref, UITraitCollection *tc) {
    CGFloat r = 0, g = 0, b = 0, a = 0, R = 0, G = 0, B = 0, A = 0;
    if (!ref || !AACBgRGB(c, tc, &r, &g, &b, &a) || !AACBgRGB(ref, tc, &R, &G, &B, &A) || a < 0.9) return NO;
    return fabs(r - R) < 0.045 && fabs(g - G) < 0.045 && fabs(b - B) < 0.045;
}

static void AACBgClearView(UIView *v) {
    if (objc_getAssociatedObject(v, kBgOrig)) return;
    UIColor *orig = v.backgroundColor;
    v.backgroundColor = UIColor.clearColor;
    objc_setAssociatedObject(v, kBgOrig, orig ?: (id)NSNull.null, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (!gBgCleared) gBgCleared = [NSHashTable weakObjectsHashTable];
    [gBgCleared addObject:v];
}

static UIColor *AACBgOrigOf(UIView *v) {
    id o = objc_getAssociatedObject(v, kBgOrig);
    return [o isKindOfClass:UIColor.class] ? o : nil;
}

static void AACBgSweep(UIView *v, CGSize win, int depth, int *budget, UIColor *ref);

// Thanh điều hướng nền đặc trắng/đen: chuyển sang kính mờ mỏng để thấy màu nền phía sau
static const void *kBgNavDone = &kBgNavDone;
static void AACBgNavBar(UINavigationBar *bar) {
    if (objc_getAssociatedObject(bar, kBgNavDone)) return;
    objc_setAssociatedObject(bar, kBgNavDone, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (@available(iOS 13.0, *)) {
        UINavigationBarAppearance *(^fix)(UINavigationBarAppearance *) = ^UINavigationBarAppearance *(UINavigationBarAppearance *ap) {
            if (!ap || !AACBgPageColor(ap.backgroundColor, bar.traitCollection)) return nil;
            UINavigationBarAppearance *n = [ap copy];
            n.backgroundColor = UIColor.clearColor;
            n.backgroundEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial];
            return n;
        };
        UINavigationBarAppearance *a1 = fix(bar.standardAppearance), *a2 = fix(bar.scrollEdgeAppearance), *a3 = fix(bar.compactAppearance);
        if (a1) bar.standardAppearance = a1;
        if (a2) bar.scrollEdgeAppearance = a2;
        if (a3) bar.compactAppearance = a3;
    }
    if (AACBgPageColor(bar.barTintColor, bar.traitCollection)) bar.barTintColor = nil;
    if (AACBgPageColor(bar.backgroundColor, bar.traitCollection)) AACBgClearView(bar);
}

// Ô danh sách: nền kính mờ nhẹ để vẫn đọc rõ chữ mà thấy màu nền phía sau; phần lót nền bên trong ô trong suốt
static void AACBgCell(UIView *cell) {
    if (!gBgOn || !gBgCells) return;
    BOOL dark = cell.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark;
    UIColor *glass = dark ? [UIColor colorWithWhite:0 alpha:0.28] : [UIColor colorWithWhite:1 alpha:0.42];
    UIColor *ref = nil;
    if (@available(iOS 14.0, *)) {
        if ([cell isKindOfClass:UITableViewCell.class] || [cell isKindOfClass:UICollectionViewListCell.class]) {
            UIBackgroundConfiguration *bc = [(id)cell backgroundConfiguration];
            if (bc && AACBgPageColor(bc.backgroundColor ?: UIColor.systemBackgroundColor, cell.traitCollection)) {
                ref = bc.backgroundColor ?: UIColor.systemBackgroundColor;
                bc.backgroundColor = glass;
                [(id)cell setBackgroundConfiguration:bc];
            }
        }
    }
    if (AACBgPageColor(cell.backgroundColor, cell.traitCollection)) { ref = cell.backgroundColor; cell.backgroundColor = glass; }
    UIView *cv = [cell respondsToSelector:@selector(contentView)] ? [(id)cell contentView] : nil;
    if (cv && AACBgPageColor(cv.backgroundColor, cv.traitCollection)) { ref = ref ?: cv.backgroundColor; cv.backgroundColor = UIColor.clearColor; }
    if (!ref) ref = dark ? UIColor.blackColor : UIColor.whiteColor;
    int budget = 80;
    for (UIView *sub in cv.subviews) AACBgSweep(sub, cell.bounds.size, 0, &budget, ref);
}

static void AACBgSweep(UIView *v, CGSize win, int depth, int *budget, UIColor *ref) {
    if (!v || depth > 11 || (*budget)-- <= 0 || v.hidden) return;
    if ([v isKindOfClass:AACMeshView.class] || objc_getAssociatedObject(v, kNoTouch)) return;
    if ([v isKindOfClass:UITableViewCell.class] || [v isKindOfClass:UICollectionViewCell.class]) {
        if (gBgCells) { AACBgCell(v); return; }
        // Ô vốn trong suốt: vẫn dọn phần lót nền cùng màu trang bên trong (nhãn, ô icon nền trắng…)
        UIView *cv = [v respondsToSelector:@selector(contentView)] ? [(id)v contentView] : v;
        CGFloat r0 = 0, g0 = 0, b0 = 0, a0 = 0, a1 = 0;
        BOOL cellClear = !v.backgroundColor || !AACBgRGB(v.backgroundColor, v.traitCollection, &r0, &g0, &b0, &a0) || a0 < 0.05;
        BOOL cvClear = !cv.backgroundColor || !AACBgRGB(cv.backgroundColor, cv.traitCollection, &r0, &g0, &b0, &a1) || a1 < 0.05;
        if (ref && cellClear && cvClear) { int b2 = 80; for (UIView *sub in cv.subviews) AACBgSweep(sub, win, 0, &b2, ref); }
        return;
    }
    if ([v isKindOfClass:UINavigationBar.class]) { AACBgNavBar((UINavigationBar *)v); }
    if ([v isKindOfClass:UIVisualEffectView.class] || [v isKindOfClass:UITabBar.class] ||
        [v isKindOfClass:UIToolbar.class] || [v isKindOfClass:UIImageView.class]) return;
    UIColor *c = AACBgOrigOf(v) ?: (v.backgroundColor ?: (v.layer.backgroundColor ? [UIColor colorWithCGColor:v.layer.backgroundColor] : nil));
    CGSize s = v.bounds.size;
    BOOL big = s.width >= win.width * 0.6 && s.height >= win.height * 0.25;
    if (AACBgPageColor(c, v.traitCollection)) {
        BOOL filler = ref && AACBgSameAs(c, ref, v.traitCollection) && s.width >= 8 && s.height >= 8;
        BOOL wide = s.width >= win.width * 0.9 && ![v isKindOfClass:UIControl.class];   // thanh đầu/cuối trang trải hết chiều ngang
        if (big || [v isKindOfClass:UIScrollView.class] || filler || (wide && ref)) {
            AACBgClearView(v);
            ref = c;
        }
    }
    if ([v isKindOfClass:UIControl.class] && ![v isKindOfClass:UIScrollView.class]) return;
    for (UIView *sub in v.subviews) AACBgSweep(sub, win, depth + 1, budget, ref);
}

static void AACBgEnsure(UIWindow *w) {
    AACMeshView *m = objc_getAssociatedObject(w, kBgMesh);
    if (!gBgOn || AACBgSkipWindow(w)) {
        if (m) { [m removeFromSuperview]; objc_setAssociatedObject(w, kBgMesh, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC); }
        return;
    }
    if (!m) {
        m = [[AACMeshView alloc] initWithFrame:w.bounds];
        m.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        m.followSettings = YES;
        objc_setAssociatedObject(w, kBgMesh, m, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    if (m.superview != w) [w insertSubview:m atIndex:0];
    else if (w.subviews.firstObject != m) [w sendSubviewToBack:m];
    if (!CGRectEqualToRect(m.frame, w.bounds)) m.frame = w.bounds;
}

static const void *kBgSweepTime = &kBgSweepTime;
static void AACBgSweepVC(UIViewController *vc) {
    if (!gBgOn || !vc.isViewLoaded) return;
    UIWindow *w = vc.view.window;
    if (!w || AACBgSkipWindow(w) || [NSStringFromClass(vc.class) hasPrefix:@"AAC"]) return;
    // gộp các lần quét dồn dập (bố cục lại liên tục) thành một lần sau 0.2 giây
    NSNumber *last = objc_getAssociatedObject(vc, kBgSweepTime);
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (last && now - last.doubleValue < 0.25) {
        if (last.doubleValue > now) return;
        objc_setAssociatedObject(vc, kBgSweepTime, @(now + 0.2), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        __weak UIViewController *wv = vc;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            UIViewController *s = wv;
            if (!s) return;
            objc_setAssociatedObject(s, kBgSweepTime, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            AACBgSweepVC(s);
        });
        return;
    }
    objc_setAssociatedObject(vc, kBgSweepTime, @(now), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    AACBgEnsure(w);
    int budget = 900;
    AACBgSweep(vc.view, w.bounds.size, 0, &budget, nil);
    // cả các view nằm thẳng trên cửa sổ (thanh đầu trang, nền thanh trạng thái…)
    UIColor *pg = w.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark ? UIColor.blackColor : UIColor.whiteColor;
    budget = 300;
    for (UIView *sub in w.subviews) if (![sub isKindOfClass:AACMeshView.class]) AACBgSweep(sub, w.bounds.size, 0, &budget, pg);
}

static NSArray<UIWindow *> *AACAllWindows(void) {
    NSMutableArray *a = [NSMutableArray array];
    for (UIScene *sc in UIApplication.sharedApplication.connectedScenes)
        if ([sc isKindOfClass:UIWindowScene.class]) [a addObjectsFromArray:((UIWindowScene *)sc).windows];
    return a;
}

static void AACBgApplyAll(void) {
    if (!gBgLoaded) AACBgLoad();
    if (!gBgOn) {   // tắt: trả lại nền gốc
        for (UIView *v in gBgCleared.allObjects) {
            id o = objc_getAssociatedObject(v, kBgOrig);
            objc_setAssociatedObject(v, kBgOrig, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            v.backgroundColor = [o isKindOfClass:UIColor.class] ? o : nil;
        }
        [gBgCleared removeAllObjects];
    }
    for (UIWindow *w in AACAllWindows()) {
        AACBgEnsure(w);
        if (!gBgOn || AACBgSkipWindow(w)) continue;
        int budget = 1200;
        AACBgSweep(w.rootViewController.view, w.bounds.size, 0, &budget, nil);
        UIViewController *p = w.rootViewController.presentedViewController;
        while (p) { budget = 600; AACBgSweep(p.view, w.bounds.size, 0, &budget, nil); p = p.presentedViewController; }
    }
    [NSNotificationCenter.defaultCenter postNotificationName:kAACBgChanged object:nil];
}

// ---- Điều khiển kiểu Joi
// Thanh trượt: rãnh dày bo tròn, phần đã chọn màu đậm, núm trắng hình viên thuốc
@interface AACPillSlider : UIControl
@property (nonatomic, assign) CGFloat value;
@end
@implementation AACPillSlider
- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) { self.backgroundColor = UIColor.clearColor; self.opaque = NO; self.contentMode = UIViewContentModeRedraw; }
    return self;
}
- (CGSize)intrinsicContentSize { return CGSizeMake(UIViewNoIntrinsicMetric, 28); }
- (void)setValue:(CGFloat)v { _value = MAX(0, MIN(1, v)); [self setNeedsDisplay]; }
- (void)setEnabled:(BOOL)e { [super setEnabled:e]; self.alpha = e ? 1 : 0.45; }
- (void)drawRect:(CGRect)r {
    CGSize s = self.bounds.size;
    CGFloat tw = 36, th = 22, th2 = 5, x0 = tw / 2, x1 = s.width - tw / 2, cx = x0 + (x1 - x0) * self.value, cy = s.height / 2;
    [[UIColor.labelColor colorWithAlphaComponent:0.1] setFill];
    [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, cy - th2 / 2, s.width, th2) cornerRadius:th2 / 2] fill];
    [UIColor.labelColor setFill];
    [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, cy - th2 / 2, cx, th2) cornerRadius:th2 / 2] fill];
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGContextSaveGState(ctx);
    CGContextSetShadowWithColor(ctx, CGSizeMake(0, 2), 6, [UIColor colorWithWhite:0 alpha:0.18].CGColor);
    [UIColor.whiteColor setFill];
    [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(cx - tw / 2, cy - th / 2, tw, th) cornerRadius:th / 2] fill];
    CGContextRestoreGState(ctx);
}
- (void)aacTrack:(UITouch *)t {
    CGFloat x = [t locationInView:self].x, w = self.bounds.size.width - 36;
    self.value = w > 0 ? (x - 18) / w : 0;
    [self sendActionsForControlEvents:UIControlEventValueChanged];
}
- (BOOL)beginTrackingWithTouch:(UITouch *)t withEvent:(UIEvent *)e { [self aacTrack:t]; return YES; }
- (BOOL)continueTrackingWithTouch:(UITouch *)t withEvent:(UIEvent *)e { [self aacTrack:t]; return YES; }
@end

// Nút hai lựa chọn: rãnh mờ, lựa chọn đang bật là viên thuốc trắng
@interface AACCapsuleSeg : UIControl
@property (nonatomic, assign) NSInteger selectedIndex;
@property (nonatomic, strong) NSArray<NSString *> *titles;
@end
@implementation AACCapsuleSeg {
    UIView *_pill;
    NSArray<UILabel *> *_labels;
}
- (instancetype)initWithTitles:(NSArray<NSString *> *)t {
    if ((self = [super initWithFrame:CGRectZero])) {
        _titles = t;
        self.backgroundColor = [UIColor.labelColor colorWithAlphaComponent:0.07];
        _pill = [UIView new];
        _pill.backgroundColor = AACDyn(UIColor.whiteColor, [UIColor colorWithWhite:0.22 alpha:1]);
        _pill.layer.shadowColor = UIColor.blackColor.CGColor;
        _pill.layer.shadowOpacity = 0.12;
        _pill.layer.shadowRadius = 6;
        _pill.layer.shadowOffset = CGSizeMake(0, 2);
        _pill.userInteractionEnabled = NO;
        [self addSubview:_pill];
        NSMutableArray *ls = [NSMutableArray array];
        for (NSString *s in t) {
            UILabel *l = [UILabel new];
            l.text = s;
            l.textAlignment = NSTextAlignmentCenter;
            l.font = AACRoundedFont(14, UIFontWeightBold);
            [self addSubview:l];
            [ls addObject:l];
        }
        _labels = ls;
        [self addTarget:self action:@selector(aacTap:forEvent:) forControlEvents:UIControlEventTouchUpInside];
    }
    return self;
}
- (CGSize)intrinsicContentSize { return CGSizeMake(UIViewNoIntrinsicMetric, 48); }
- (void)layoutSubviews {
    [super layoutSubviews];
    CGSize s = self.bounds.size;
    self.layer.cornerRadius = s.height / 2;
    CGFloat w = s.width / MAX(1, _labels.count);
    for (NSUInteger i = 0; i < _labels.count; i++) {
        _labels[i].frame = CGRectMake(w * i, 0, w, s.height);
        _labels[i].textColor = (NSInteger)i == self.selectedIndex ? UIColor.labelColor : UIColor.secondaryLabelColor;
    }
    _pill.frame = CGRectMake(w * self.selectedIndex + 3, 3, w - 6, s.height - 6);
    _pill.layer.cornerRadius = (s.height - 6) / 2;
}
- (void)setSelectedIndex:(NSInteger)i { _selectedIndex = i; [self setNeedsLayout]; }
- (void)aacTap:(UIControl *)c forEvent:(UIEvent *)e {
    UITouch *t = e.allTouches.anyObject;
    NSInteger i = (NSInteger)([t locationInView:self].x / MAX(1, self.bounds.size.width / MAX(1, _labels.count)));
    i = MAX(0, MIN((NSInteger)_labels.count - 1, i));
    if (i == self.selectedIndex) return;
    self.selectedIndex = i;
    [UIView animateWithDuration:0.3 delay:0 usingSpringWithDamping:0.8 initialSpringVelocity:0.3 options:0 animations:^{ [self layoutIfNeeded]; } completion:nil];
    [[UISelectionFeedbackGenerator new] selectionChanged];
    [self sendActionsForControlEvents:UIControlEventValueChanged];
}
@end


// ---- Trang Màu nền (bố cục như Joi, bỏ “Theo ảnh bìa”)
@interface AACBgVC : AACBaseTableVC <UIColorPickerViewControllerDelegate>
@property (nonatomic, strong) AACMeshView *pageBg, *preview;
@property (nonatomic, strong) UIView *content;
@property (nonatomic, assign) NSInteger editIndex;
@property (nonatomic, assign) BOOL previewDark;
@end

@implementation AACBgVC
- (instancetype)init { return [super initWithStyle:UITableViewStylePlain]; }
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 0; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return 0; }

- (void)viewDidLoad {
    [super viewDidLoad];
    if (!gBgLoaded) AACBgLoad();
    self.title = AACL(@"Màu nền");
    self.previewDark = self.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    // Nút sáng/tối (xem trước) nằm cùng hàng nút quay lại
    self.navigationItem.rightBarButtonItem = AACGlassItem(AACCircleButton(self.previewDark ? @"moon.fill" : @"sun.max.fill", self, @selector(aacToggleStyleBtn:)));
    self.preview = [AACMeshView new];
    self.preview.followSettings = YES;
    self.preview.forceStyle = self.previewDark ? 2 : 1;
    [self aacBuild];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat w = self.tableView.bounds.size.width;
    if (w > 10 && fabs(self.content.bounds.size.width - w) > 0.5) [self aacBuild];
}

- (UILabel *)aacLabel:(NSString *)t font:(UIFont *)f color:(UIColor *)c {
    UILabel *l = [UILabel new];
    l.text = t;
    l.font = f;
    l.textColor = c;
    l.numberOfLines = 0;
    return l;
}

// Ô xem trước hình điện thoại (lưới màu bên trong) + tên bên dưới
- (UIView *)aacPhoneTile:(AACMeshView *)mesh name:(NSString *)name size:(CGSize)sz selected:(BOOL)sel tag:(NSInteger)tag {
    UIControl *box = [[UIControl alloc] initWithFrame:CGRectMake(0, 0, sz.width, sz.height + 40)];
    box.tag = tag;
    UIView *fr = [[UIView alloc] initWithFrame:CGRectMake(0, 0, sz.width, sz.height)];
    fr.userInteractionEnabled = NO;
    fr.layer.cornerRadius = MIN(26, sz.width * 0.26);
    fr.layer.cornerCurve = kCACornerCurveContinuous;
    fr.clipsToBounds = YES;
    fr.layer.borderWidth = sel ? 3 : 1;
    fr.layer.borderColor = (sel ? UIColor.labelColor : [UIColor.labelColor colorWithAlphaComponent:0.08]).CGColor;
    mesh.frame = fr.bounds;
    mesh.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [fr addSubview:mesh];
    if (sel) {
        UIImageView *chk = [[UIImageView alloc] initWithImage:AACGlyph(@"checkmark.circle.fill", 20, UIImageSymbolWeightBold, UIColor.labelColor)];
        chk.center = CGPointMake(sz.width - 18, sz.height - 18);
        [fr addSubview:chk];
    }
    [box addSubview:fr];
    UILabel *l = [self aacLabel:name font:AACRoundedFont(14, UIFontWeightBold) color:UIColor.labelColor];
    l.textAlignment = NSTextAlignmentCenter;
    l.frame = CGRectMake(-14, sz.height + 8, sz.width + 28, 20);
    l.adjustsFontSizeToFitWidth = YES;
    l.minimumScaleFactor = 0.7;
    [box addSubview:l];
    return box;
}

- (UIButton *)aacDot:(UIColor *)c tag:(NSInteger)tag d:(CGFloat)d {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    b.tag = tag;
    b.frame = CGRectMake(0, 0, d, d);
    CAGradientLayer *ring = [CAGradientLayer layer];
    if (@available(iOS 12.0, *)) ring.type = kCAGradientLayerConic;
    ring.startPoint = CGPointMake(0.5, 0.5);
    ring.endPoint = CGPointMake(0.5, 0);
    ring.colors = @[(id)UIColor.systemRedColor.CGColor, (id)UIColor.systemYellowColor.CGColor, (id)UIColor.systemGreenColor.CGColor,
                    (id)UIColor.systemTealColor.CGColor, (id)UIColor.systemBlueColor.CGColor, (id)UIColor.systemPurpleColor.CGColor, (id)UIColor.systemRedColor.CGColor];
    ring.frame = b.bounds;
    ring.cornerRadius = d / 2;
    [b.layer addSublayer:ring];
    CALayer *gap = [CALayer layer];
    gap.frame = CGRectInset(b.bounds, 3, 3);
    gap.cornerRadius = (d - 6) / 2;
    gap.backgroundColor = UIColor.whiteColor.CGColor;
    [b.layer addSublayer:gap];
    CALayer *core = [CALayer layer];
    core.frame = CGRectInset(b.bounds, 6, 6);
    core.cornerRadius = (d - 12) / 2;
    core.backgroundColor = c.CGColor;
    [b.layer addSublayer:core];
    [b addTarget:self action:@selector(aacEditColor:) forControlEvents:UIControlEventTouchUpInside];
    return b;
}

- (UIButton *)aacRound:(NSString *)sym action:(SEL)sel d:(CGFloat)d {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    b.frame = CGRectMake(0, 0, d, d);
    [b setImage:AACGlyph(sym, 13, UIImageSymbolWeightBold, UIColor.labelColor) forState:UIControlStateNormal];
    b.backgroundColor = AACCardColor();
    b.layer.cornerRadius = d / 2;
    b.layer.borderWidth = 0.5;
    b.layer.borderColor = [UIColor colorWithWhite:0 alpha:0.06].CGColor;
    [b addTarget:self action:sel forControlEvents:UIControlEventTouchUpInside];
    return b;
}

- (NSInteger)aacPresetCode {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    return [d objectForKey:kBgPresetKey] ? [d integerForKey:kBgPresetKey] : 2;
}

// Hàng cuộn ngang các ô lớn (Trung tính / Rực rỡ)
- (CGFloat)aacBigRow:(NSString *)title presets:(const AACBgPreset *)ps count:(int)n base:(int)base at:(CGFloat)y width:(CGFloat)W {
    UIView *c = self.content;
    UILabel *h = [self aacLabel:title font:AACRoundedFont(28, UIFontWeightHeavy) color:UIColor.labelColor];
    h.frame = CGRectMake(24, y, W - 120, 38);
    [c addSubview:h];
    UILabel *cnt = [self aacLabel:[NSString stringWithFormat:@"%d", n] font:AACRoundedFont(17, UIFontWeightSemibold) color:UIColor.secondaryLabelColor];
    cnt.textAlignment = NSTextAlignmentRight;
    cnt.frame = CGRectMake(W - 84, y + 6, 60, 26);
    [c addSubview:cnt];
    y += 52;
    CGSize sz = CGSizeMake(round(W * 0.34), round(W * 0.34 * 2.15));
    UIScrollView *sv = [[UIScrollView alloc] initWithFrame:CGRectMake(0, y, W, sz.height + 44)];
    sv.showsHorizontalScrollIndicator = NO;
    sv.clipsToBounds = NO;
    NSInteger cur = [self aacPresetCode];
    CGFloat x = 24;
    for (int i = 0; i < n; i++) {
        AACMeshView *m = [AACMeshView new];
        NSMutableArray *cs = [NSMutableArray array];
        for (int k = 0; k < ps[i].n; k++) [cs addObject:AACHexColor(ps[i].c[k], 1)];
        m.animated = NO;
        m.strength = gBgStrength;
        m.forceStyle = self.previewDark ? 2 : 1;
        m.colors = cs;
        UIView *t = [self aacPhoneTile:m name:AACL([NSString stringWithUTF8String:ps[i].name]) size:sz selected:cur == base + i tag:base + i];
        t.frame = CGRectMake(x, 0, sz.width, sz.height + 40);
        [(UIControl *)t addTarget:self action:@selector(aacPresetTile:) forControlEvents:UIControlEventTouchUpInside];
        [sv addSubview:t];
        x += sz.width + 18;
    }
    sv.contentSize = CGSizeMake(x + 6, sz.height + 44);
    [c addSubview:sv];
    return y + sz.height + 64;
}

- (UIView *)aacSettingRow:(NSString *)title sym:(NSString *)sym on:(BOOL)on action:(SEL)sel width:(CGFloat)w {
    UIView *r = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, 52)];
    UIImageView *ic = [[UIImageView alloc] initWithImage:AACIconSquare(sym, [UIColor colorWithWhite:0.56 alpha:1])];
    ic.frame = CGRectMake(14, 11, 30, 30);
    [r addSubview:ic];
    UILabel *l = [self aacLabel:title font:AACRoundedFont(16, UIFontWeightBold) color:UIColor.labelColor];
    l.frame = CGRectMake(56, 0, w - 140, 52);
    [r addSubview:l];
    UISwitch *s = [UISwitch new];
    s.on = on;
    s.onTintColor = UIColor.systemGreenColor;
    s.center = CGPointMake(w - 14 - s.bounds.size.width / 2, 26);
    [s addTarget:self action:sel forControlEvents:UIControlEventValueChanged];
    [r addSubview:s];
    return r;
}

- (void)aacBuild {
    CGFloat W = self.tableView.bounds.size.width;
    if (W < 10) W = UIScreen.mainScreen.bounds.size.width;
    UIView *c = [[UIView alloc] initWithFrame:CGRectMake(0, 0, W, 100)];
    self.content = c;
    BOOL dark = self.previewDark;
    CGFloat y = 14;
    UILabel *h = [self aacLabel:AACL(@"Theo cá nhân") font:AACRoundedFont(20, UIFontWeightHeavy) color:UIColor.labelColor];
    h.frame = CGRectMake(20, y, W - 40, 26);
    [c addSubview:h];
    y += 28;
    UILabel *sub = [self aacLabel:AACL(@"Lưới màu tự chọn, chuyển động phía sau nội dung ứng dụng.") font:AACDescFont(13) color:UIColor.secondaryLabelColor];
    sub.frame = CGRectMake(20, y, W - 40, 40);
    [sub sizeToFit];
    sub.frame = CGRectMake(20, y, W - 40, sub.bounds.size.height);
    [c addSubview:sub];
    y += sub.bounds.size.height + 16;
    // Ô xem trước (cỡ như Joi) + điều khiển bên phải
    CGSize tsz = CGSizeMake(round(W * 0.24), round(W * 0.24 * 2.2));
    self.preview.forceStyle = dark ? 2 : 1;
    [self.preview removeFromSuperview];
    UIView *tile = [self aacPhoneTile:self.preview name:AACL(@"Theo cá nhân") size:tsz selected:[self aacPresetCode] < 0 tag:-1];
    tile.frame = CGRectMake(20, y, tsz.width, tsz.height + 34);
    tile.userInteractionEnabled = NO;
    [c addSubview:tile];
    CGFloat rx = 20 + tsz.width + 20, rw = W - rx - 20, ry = y;
    // Các chấm màu luôn nằm trên một hàng: nhiều màu thì chấm nhỏ lại
    NSUInteger nd = MAX((NSUInteger)1, gBgColors.count);
    CGFloat gap = nd > 5 ? 5 : 8, d = MIN(30, floor((rw - gap * (nd - 1)) / nd));
    for (NSUInteger i = 0; i < gBgColors.count; i++) {
        UIButton *b = [self aacDot:gBgColors[i] tag:(NSInteger)i d:d];
        b.frame = CGRectMake(rx + i * (d + gap), ry + (30 - d) / 2, d, d);
        [c addSubview:b];
    }
    ry += 30 + 10;
    UIButton *plus = [self aacRound:@"plus" action:@selector(aacAdd) d:32], *minus = [self aacRound:@"minus" action:@selector(aacRemove) d:32];
    plus.frame = CGRectMake(rx, ry, 32, 32);
    minus.frame = CGRectMake(rx + 40, ry, 32, 32);
    plus.alpha = gBgColors.count < AACBG_MAXC ? 1 : 0.4;
    minus.alpha = gBgColors.count > 2 ? 1 : 0.4;
    [c addSubview:plus];
    [c addSubview:minus];
    ry += 32 + 12;
    AACCapsuleSeg *seg = [[AACCapsuleSeg alloc] initWithTitles:@[AACL(@"Tĩnh"), AACL(@"Động")]];
    seg.selectedIndex = gBgAnim ? 1 : 0;
    seg.frame = CGRectMake(rx, ry, rw, 34);
    [seg addTarget:self action:@selector(aacAnim:) forControlEvents:UIControlEventValueChanged];
    [c addSubview:seg];
    ry += 34 + 12;
    NSArray *names = @[AACL(@"Tốc độ"), AACL(@"Độ đậm")];
    for (int k = 0; k < 2; k++) {
        // Thước chỉnh (0–100 %), chấm là mức mặc định
        AACRulerRow *row = [[AACRulerRow alloc] initWithTitle:names[k] min:0 max:100 step:1 def:(k == 0 ? 30 : 60)
                                                        value:round((k == 0 ? gBgSpeed : gBgStrength) * 100)
                                                       format:^NSString *(CGFloat v) { return [NSString stringWithFormat:@"%d %%", (int)lround(v)]; }];
        row.titleLabel.font = AACRoundedFont(14, UIFontWeightBold);
        row.frame = CGRectMake(rx, ry, rw, 58);
        if (k == 0) row.ruler.enabled = gBgAnim;
        [row.ruler addTarget:self action:k == 0 ? @selector(aacSpeed:) : @selector(aacStrength:) forControlEvents:UIControlEventValueChanged];
        [c addSubview:row];
        ry += 58 + 6;
    }
    y = MAX(y + tsz.height + 34, ry) + 16;
    // Bảng màu pastel: một hàng cuộn ngang, mỗi màn 5 mục
    CGFloat pw = floor((W - 20 - 4 * 12) / 5.0) + 4, ph = 34;
    UIScrollView *ps = [[UIScrollView alloc] initWithFrame:CGRectMake(0, y, W, ph + 26)];
    ps.showsHorizontalScrollIndicator = NO;
    ps.clipsToBounds = NO;
    NSInteger cur = [self aacPresetCode];
    CGFloat x = 16;
    for (int i = 0; i < AACBG_PRESETS; i++) {
        UIControl *b = [[UIControl alloc] initWithFrame:CGRectMake(x, 0, pw, ph + 26)];
        b.tag = i;
        UIView *sw = [[UIView alloc] initWithFrame:CGRectMake(0, 0, pw, ph)];
        sw.userInteractionEnabled = NO;
        sw.layer.cornerRadius = 10;
        sw.layer.cornerCurve = kCACornerCurveContinuous;
        sw.clipsToBounds = YES;
        sw.layer.borderWidth = cur == i ? 2.5 : 1;
        sw.layer.borderColor = (cur == i ? UIColor.labelColor : [UIColor colorWithWhite:0 alpha:0.08]).CGColor;
        int n = kAACBgPresets[i].n;
        for (int j = 0; j < n; j++) {
            UIView *st = [[UIView alloc] initWithFrame:CGRectMake(floor(pw * j / n), 0, ceil(pw / n) + 1, ph)];
            st.backgroundColor = AACHexColor(kAACBgPresets[i].c[j], 1);
            [sw addSubview:st];
        }
        objc_setAssociatedObject(sw, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [b addSubview:sw];
        UILabel *l = [self aacLabel:AACL([NSString stringWithUTF8String:kAACBgPresets[i].name]) font:AACRoundedFont(12, UIFontWeightBold) color:UIColor.secondaryLabelColor];
        l.textAlignment = NSTextAlignmentCenter;
        l.adjustsFontSizeToFitWidth = YES;
        l.minimumScaleFactor = 0.7;
        l.frame = CGRectMake(-4, ph + 6, pw + 8, 16);
        [b addSubview:l];
        [b addTarget:self action:@selector(aacPresetTile:) forControlEvents:UIControlEventTouchUpInside];
        [ps addSubview:b];
        x += pw + 12;
    }
    ps.contentSize = CGSizeMake(x + 4, ph + 26);
    [c addSubview:ps];
    y += ph + 26 + 22;
    // Thẻ cài đặt: bật màu nền, xuyên qua ô, nền hạt + thước chỉnh hạt
    CGFloat cw = W - 32;
    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(16, y, cw, 10)];
    card.backgroundColor = AACCardColor();
    card.layer.cornerRadius = 22;
    card.layer.cornerCurve = kCACornerCurveContinuous;
    CGFloat cy = 4;
    NSArray *rows = @[ @[AACL(@"Màu nền ứng dụng"), @"paintbrush.fill", @(gBgOn), NSStringFromSelector(@selector(aacOn:))],
                       @[AACL(@"Xuyên qua ô danh sách"), @"square.stack.fill", @(gBgCells), NSStringFromSelector(@selector(aacCells:))],
                       @[AACL(@"Nền hạt"), @"circle.dashed", @(gBgGrain), NSStringFromSelector(@selector(aacGrainOn:))] ];
    for (NSUInteger i = 0; i < rows.count; i++) {
        if (i) {
            UIView *sep = [[UIView alloc] initWithFrame:CGRectMake(56, cy, cw - 56, 0.5)];
            sep.backgroundColor = [UIColor.labelColor colorWithAlphaComponent:0.1];
            [card addSubview:sep];
        }
        UIView *r = [self aacSettingRow:rows[i][0] sym:rows[i][1] on:[rows[i][2] boolValue] action:NSSelectorFromString(rows[i][3]) width:cw];
        r.frame = CGRectMake(0, cy, cw, 52);
        [card addSubview:r];
        cy += 52;
    }
    NSArray *gl = @[AACL(@"Kích thước hạt"), AACL(@"Độ đậm hạt")];
    for (int k = 0; k < 2; k++) {
        AACRulerRow *row = k == 0
            ? [[AACRulerRow alloc] initWithTitle:gl[k] min:1 max:5 step:0.1 def:2.0 value:gBgGrainSize
                                          format:^NSString *(CGFloat v) { return [NSString stringWithFormat:@"%.1f", v]; }]
            : [[AACRulerRow alloc] initWithTitle:gl[k] min:0 max:100 step:1 def:25 value:round(gBgGrainAmt * 100)
                                          format:^NSString *(CGFloat v) { return [NSString stringWithFormat:@"%d %%", (int)lround(v)]; }];
        row.frame = CGRectMake(16, cy + 6, cw - 32, 58);
        row.ruler.enabled = gBgGrain;
        [row.ruler addTarget:self action:k == 0 ? @selector(aacGrainSize:) : @selector(aacGrainAmt:) forControlEvents:UIControlEventValueChanged];
        [card addSubview:row];
        cy += 6 + 58 + 4;
    }
    card.frame = CGRectMake(16, y, cw, cy + 6);
    [c addSubview:card];
    y += cy + 6 + 10;
    UILabel *note = [self aacLabel:AACL(@"Lưới màu chuyển động phía sau nội dung; nền trắng/đen của ứng dụng được làm trong suốt. Màn có nền riêng (ảnh, video) giữ nguyên. Tắt hẳn nên mở lại ứng dụng.") font:AACDescFont(12.5) color:UIColor.secondaryLabelColor];
    note.frame = CGRectMake(32, y, W - 64, 10);
    [note sizeToFit];
    note.frame = CGRectMake(32, y, W - 64, note.bounds.size.height);
    [c addSubview:note];
    y += note.bounds.size.height + 30;
    c.frame = CGRectMake(0, 0, W, y);
    self.tableView.tableHeaderView = c;
}

- (void)aacToggleStyleBtn:(UIButton *)b {
    self.previewDark = !self.previewDark;
    self.preview.forceStyle = self.previewDark ? 2 : 1;
    [b setImage:AACGlyph(self.previewDark ? @"moon.fill" : @"sun.max.fill", 18, UIImageSymbolWeightSemibold, AACLavender()) forState:UIControlStateNormal];
    [[UISelectionFeedbackGenerator new] selectionChanged];
}

- (void)aacChanged {
    AACBgSave();
    AACBgApplyAll();
}

- (void)aacOn:(UISwitch *)s { gBgOn = s.isOn; [self aacChanged]; }
- (void)aacCells:(UISwitch *)s { gBgCells = s.isOn; [self aacChanged]; }
- (void)aacGrainOn:(UISwitch *)s { gBgGrain = s.isOn; [self aacChanged]; [self aacBuild]; }
- (void)aacGrainSize:(AACRulerSlider *)r { gBgGrainSize = r.value; [self aacChanged]; }
- (void)aacGrainAmt:(AACRulerSlider *)r { gBgGrainAmt = r.value / 100.0; [self aacChanged]; }
- (void)aacAnim:(AACCapsuleSeg *)s { gBgAnim = s.selectedIndex == 1; [self aacChanged]; [self aacBuild]; }
- (void)aacSpeed:(AACRulerSlider *)s { gBgSpeed = s.value / 100.0; [self aacChanged]; }
- (void)aacStrength:(AACRulerSlider *)s { gBgStrength = s.value / 100.0; [self aacChanged]; }

- (void)aacCustom {
    [NSUserDefaults.standardUserDefaults setInteger:-1 forKey:kBgPresetKey];
    [self aacChanged];
    [self aacBuild];
}

- (void)aacAdd {
    if (gBgColors.count >= AACBG_MAXC) return;
    UIColor *last = gBgColors.lastObject ?: UIColor.whiteColor;
    CGFloat h = 0, s = 0, b = 0, a = 0;
    [last getHue:&h saturation:&s brightness:&b alpha:&a];
    gBgColors = [gBgColors arrayByAddingObject:[UIColor colorWithHue:fmod(h + 0.12, 1) saturation:MAX(0.18, s) brightness:MAX(0.85, b) alpha:1]];
    [self aacCustom];
}

- (void)aacRemove {
    if (gBgColors.count <= 2) return;
    gBgColors = [gBgColors subarrayWithRange:NSMakeRange(0, gBgColors.count - 1)];
    [self aacCustom];
}

- (void)aacEditColor:(UIButton *)b {
    if (@available(iOS 14.0, *)) {
        self.editIndex = b.tag;
        UIColorPickerViewController *p = [UIColorPickerViewController new];
        p.supportsAlpha = NO;
        p.selectedColor = gBgColors[(NSUInteger)MIN((NSInteger)gBgColors.count - 1, b.tag)];
        p.delegate = self;
        [self presentViewController:p animated:YES completion:nil];
    }
}

- (void)aacApplyPicked:(UIColor *)c API_AVAILABLE(ios(14.0)) {
    if (!c || self.editIndex < 0 || self.editIndex >= (NSInteger)gBgColors.count) return;
    NSMutableArray *m = [gBgColors mutableCopy];
    m[(NSUInteger)self.editIndex] = c;
    gBgColors = m;
    [self aacCustom];
}
- (void)colorPickerViewControllerDidSelectColor:(UIColorPickerViewController *)p API_AVAILABLE(ios(14.0)) { [self aacApplyPicked:p.selectedColor]; }
- (void)colorPickerViewControllerDidFinish:(UIColorPickerViewController *)p API_AVAILABLE(ios(14.0)) { [self aacApplyPicked:p.selectedColor]; }

- (void)aacPresetTile:(UIControl *)b {
    int i = (int)b.tag;
    if (!AACBgPresetFor(i)) return;
    gBgColors = AACBgPresetColors(i);
    [NSUserDefaults.standardUserDefaults setInteger:i forKey:kBgPresetKey];
    [[UISelectionFeedbackGenerator new] selectionChanged];
    [self aacChanged];
    CGPoint off = self.tableView.contentOffset;
    [self aacBuild];
    self.tableView.contentOffset = off;
}
@end


@interface AACSettingsVC : AACBaseTableVC <UIColorPickerViewControllerDelegate, UIDocumentPickerDelegate>
@property (nonatomic) BOOL aacPickDict;
@property (nonatomic) NSInteger aacPage;   // 0 = danh sách mục · k>0 = trang của nhóm (k-1)
@end

@implementation AACSettingsVC

- (instancetype)init { return [super initWithStyle:UITableViewStyleInsetGrouped]; }

- (NSString *)aacPageTitle {
    switch (self.aacPage - 1) {
        case 0: return AACL(@"Màu nhấn");
        case 1: return AACL(@"Bàn phím");
        case 2: return AACL(@"Hành vi");
        case 3: return AACL(@"Phông chữ");
        case 5: return AACL(@"Dịch ngôn ngữ app, dylib ngoài");
        default: return @"Accent";
    }
}

- (void)viewDidLoad {
    [super viewDidLoad];
    Crumb("settingsVC:viewDidLoad");
    self.title = [self aacPageTitle];
    [self aacRefreshNavItems];
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 56;
    if (self.aacPage == 0) [self buildAuthorFooter];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self aacRefreshNavItems];
    [self.tableView reloadData];
}

// Trang chính: trái = chế độ tối, phải = xong. Trang con: trái = quay lại.
- (void)aacRefreshNavItems {
    if (self.aacPage > 0) {
        self.navigationItem.hidesBackButton = YES;
        self.navigationItem.leftBarButtonItem = AACGlassItem(AACCircleButton(@"chevron.left", self, @selector(aacBack)));
        self.navigationItem.rightBarButtonItem = nil;
        return;
    }
    BOOL dark = (self.navigationController ? self.navigationController.traitCollection : self.traitCollection).userInterfaceStyle == UIUserInterfaceStyleDark;
    UIButton *t = AACCircleButton(dark ? @"sun.max.fill" : @"moon.fill", self, @selector(aacToggleTheme));
    t.accessibilityLabel = AACL(@"Chế độ tối");
    self.navigationItem.leftBarButtonItem = AACGlassItem(t);
    UIButton *x = AACCircleButton(@"checkmark", self, @selector(close));
    self.navigationItem.rightBarButtonItem = AACGlassItem(x);
}

- (void)aacShowThanks {
    AACThanksVC *t = [AACThanksVC new];
    t.item = (NSInteger)arc4random_uniform(4);
    t.modalPresentationStyle = UIModalPresentationOverFullScreen;
    t.modalTransitionStyle = UIModalTransitionStyleCrossDissolve;
    __weak typeof(self) ws = self;
    t.onDonate = ^(NSInteger item) {
        AACDonateVC *d = [AACDonateVC new];
        d.pick = item;
        [ws.navigationController pushViewController:d animated:YES];
    };
    [self presentViewController:t animated:NO completion:nil];
}

- (void)aacToggleTheme {
    UINavigationController *nav = self.navigationController;
    BOOL dark = nav.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark;
    [NSUserDefaults.standardUserDefaults setInteger:(dark ? 1 : 2) forKey:kThemeKey];
    UIButton *b = (UIButton *)self.navigationItem.leftBarButtonItem.customView;
    UIView *iv = [b isKindOfClass:UIButton.class] ? b.imageView : nil;
    // Hoạt ảnh: biểu tượng xoay và thu nhỏ biến mất, giao diện chuyển màu mượt, rồi biểu tượng mới xoay bật ra.
    [UIView animateWithDuration:0.2 delay:0 options:UIViewAnimationOptionCurveEaseIn animations:^{
        CGAffineTransform t = CGAffineTransformMakeRotation(M_PI_2);
        iv.transform = CGAffineTransformScale(t, 0.2, 0.2);
        iv.alpha = 0;
    } completion:^(BOOL f) {
        [UIView transitionWithView:nav.view duration:0.35 options:(UIViewAnimationOptionTransitionCrossDissolve | UIViewAnimationOptionAllowAnimatedContent) animations:^{
            nav.overrideUserInterfaceStyle = AACThemeStyle();
        } completion:nil];
        [self.tableView reloadData];
        AACGlassSetSymbol(b, dark ? @"moon.fill" : @"sun.max.fill");
        UIView *nv = b.imageView;
        CGAffineTransform t0 = CGAffineTransformMakeRotation(-M_PI_2);
        nv.transform = CGAffineTransformScale(t0, 0.2, 0.2);
        nv.alpha = 0;
        [UIView animateWithDuration:0.55 delay:0.05 usingSpringWithDamping:0.55 initialSpringVelocity:0.9 options:UIViewAnimationOptionAllowUserInteraction animations:^{
            nv.transform = CGAffineTransformIdentity;
            nv.alpha = 1;
        } completion:nil];
        [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight] impactOccurred];
    }];
}

- (void)buildAuthorFooter {
    UIView *box = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 320, 150)];
    // Pet tương tác phía trên dòng giới thiệu (đổi bé khác trong mục Trò chơi)
    AACPetDailyRotate();
    AACPetView *pet = [[AACPetView alloc] initWithFrame:CGRectMake(0, 0, 64, 70)];
    pet.followCurrent = YES;
    pet.wanders = YES;
    pet.cell = 1.7;   // ≈ cỡ pet của Rex; làm tròn theo điểm ảnh màn hình
    pet.translatesAutoresizingMaskIntoConstraints = NO;
    [box addSubview:pet];
    UILabel *a = [UILabel new];
    a.text = AACL(@"Tinh chỉnh nhỏ, khác biệt lớn — dành cho mọi ứng dụng.");
    a.font = AACDescFont(13);
    a.textColor = UIColor.secondaryLabelColor;
    a.textAlignment = NSTextAlignmentCenter;
    a.numberOfLines = 0;
    a.translatesAutoresizingMaskIntoConstraints = NO;
    [box addSubview:a];
    [NSLayoutConstraint activateConstraints:@[
        [pet.centerXAnchor constraintEqualToAnchor:box.centerXAnchor],
        [pet.topAnchor constraintEqualToAnchor:box.topAnchor constant:18],
        [pet.widthAnchor constraintEqualToConstant:64],
        [pet.heightAnchor constraintEqualToConstant:70],
        [a.centerXAnchor constraintEqualToAnchor:box.centerXAnchor],
        [a.topAnchor constraintEqualToAnchor:pet.bottomAnchor constant:8],
        [a.leadingAnchor constraintGreaterThanOrEqualToAnchor:box.leadingAnchor constant:24],
        [a.trailingAnchor constraintLessThanOrEqualToAnchor:box.trailingAnchor constant:-24],
    ]];
    self.tableView.tableFooterView = box;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    UIView *f = self.tableView.tableFooterView;
    CGFloat w = self.tableView.bounds.size.width;
    if (f && w > 0 && fabs(f.frame.size.width - w) > 0.5) {
        f.frame = CGRectMake(0, 0, w, f.frame.size.height);
        self.tableView.tableFooterView = f;
    }
}

- (void)openAuthor {
    NSURL *u = [NSURL URLWithString:@"https://www.facebook.com/profile.php?id=100091902503211"];
    if (u) [UIApplication.sharedApplication openURL:u options:@{} completionHandler:nil];
}

- (void)close { [self dismissViewControllerAnimated:YES completion:^{ ClosePanelWindow(); }]; }

// Trang chính: 2 nhóm (danh sách mục, ngôn ngữ) ứng với 6 và 7. Trang con: 1 nhóm duy nhất (k-1).
- (NSInteger)aacRealSec:(NSInteger)s {
    static const NSInteger home[4] = {11, 6, 7, 8};    // 11 = lời cảm ơn · 6 danh mục · 7 ngôn ngữ · 8 tác giả/donate/khác
    if (self.aacPage == 0) return (s >= 0 && s < 4) ? home[s] : 6;
    return self.aacPage - 1;
}
static const NSInteger kAACHomeSecs[9] = {0, 12, 1, 2, 9, 3, 8, 5, 10};

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return self.aacPage == 0 ? 4 : 1; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)sec {
    NSInteger s = [self aacRealSec:sec];
    if (s == 6) return 9;
    if (s == 8 && self.aacPage == 0) return 4;
    if (s == 11) return 1;
    if (s == 7) return 1;
    if (s == 5) return 8;
    if (s == 1) return 6;
    if (s == 2) return 3;
    if (s == 4) return 1;
    if (s == 3) return 3;
    return 2;
}
- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)sec {
    NSInteger s = [self aacRealSec:sec];
    if (s == 5) return AACL(@"“Dịch ứng dụng” dịch chữ của chính ứng dụng; “Dịch dylib ngoài” dịch chữ của tweak khác. Cả hai dịch mọi ngôn ngữ sang tiếng Việt bằng Google/Yandex/Bing. Không dịch chữ dạng ảnh, SwiftUI/Metal. Tắt cần mở lại ứng dụng.");
    if (s == 3) return [NSString stringWithFormat:@"%@\n%@",
        AACL(@"Phông riêng cho từng ứng dụng, áp dụng sau khi mở lại."),
        AACL(@"Cỡ chữ: kéo thanh để chỉnh, áp dụng sau khi mở lại ứng dụng.")];
    if (s == 2) return nil;
    return s == 1 ? AACL(@"Nút mờ: chưa dùng được. B/I/U sáng khi chữ chọn có định dạng. TrollPad: phím tắt ở hàng gợi ý.\nChỉ bật Kayoko hoặc CopyLog; nút ở góc phải dock.") : nil;
}

- (UITableViewCell *)aacHomeCell:(NSIndexPath *)ip {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    UIFont *tf = AACRoundedFont(17, UIFontWeightBold);
    NSString *title = nil, *sym = nil, *badge = nil, *val = nil;
    UIColor *col = nil;
    if ([self aacRealSec:ip.section] == 11) {
        title = AACL(@"Muốn cảm ơn?"); sym = @"gift.fill"; col = [UIColor colorWithRed:0.93 green:0.45 blue:0.42 alpha:1];
    } else if ([self aacRealSec:ip.section] == 8 && ip.row == 2) {
        title = AACL(@"Ghi công"); sym = @"heart.fill"; col = [UIColor colorWithRed:0.96 green:0.36 blue:0.50 alpha:1];
    } else if ([self aacRealSec:ip.section] == 8 && ip.row == 3) {
        title = AACL(@"Khác"); sym = @"ellipsis.circle.fill"; col = [UIColor colorWithWhite:0.45 alpha:1]; val = AACHasDebug() ? AACL(@"Gỡ lỗi") : nil;
    } else if ([self aacRealSec:ip.section] == 8) {
        if (ip.row == 0) { title = AACL(@"Tác giả"); sym = @"person.crop.circle.fill"; col = [UIColor colorWithRed:0.35 green:0.40 blue:0.95 alpha:1]; val = @"Trần Bình"; }
        else { title = @"Donate"; sym = nil; col = nil; val = nil; }
    } else if ([self aacRealSec:ip.section] == 7) {
        title = AACL(@"Ngôn ngữ"); sym = @"globe"; col = [UIColor colorWithRed:0.20 green:0.67 blue:0.86 alpha:1];
        badge = AACL(@"Mới"); val = AACLangName(gLangCode);
    } else {
        switch (kAACHomeSecs[ip.row]) {
            case 0: title = AACL(@"Màu nhấn"); sym = @"paintpalette.fill"; col = [UIColor colorWithRed:0.93 green:0.30 blue:0.52 alpha:1]; break;
            case 1: title = AACL(@"Bàn phím"); sym = @"keyboard.fill"; col = [UIColor colorWithRed:0.25 green:0.52 blue:0.96 alpha:1]; break;
            case 2: title = AACL(@"Hành vi"); sym = @"bolt.fill"; col = [UIColor colorWithRed:0.98 green:0.60 blue:0.15 alpha:1]; break;
            case 3: {
                title = AACL(@"Phông chữ"); sym = @"textformat"; col = [UIColor colorWithRed:0.20 green:0.74 blue:0.45 alpha:1];
                NSString *cf = AACFontCurrentTitle();
                val = cf.length ? cf : nil;
                break;
            }
            case 9: title = AACL(@"Cách mở Accent"); sym = @"wand.and.stars"; col = [UIColor colorWithRed:0.98 green:0.70 blue:0.16 alpha:1]; break;
            case 8: title = AACL(@"Hiển thị chạm"); sym = @"hand.tap.fill"; col = [UIColor colorWithRed:0.16 green:0.70 blue:0.76 alpha:1]; val = [NSUserDefaults.standardUserDefaults boolForKey:kTouchOnKey] ? AACL(@"Bật") : nil; break;
            case 12: title = AACL(@"Màu nền"); sym = @"drop.fill"; col = [UIColor colorWithRed:0.95 green:0.55 blue:0.70 alpha:1]; badge = AACL(@"Mới"); val = [NSUserDefaults.standardUserDefaults boolForKey:kBgOnKey] ? AACL(@"Bật") : nil; break;
            case 10: title = AACL(@"Trò chơi"); sym = @"gamecontroller.fill"; col = [UIColor colorWithRed:0.96 green:0.42 blue:0.62 alpha:1]; badge = AACL(@"Mới"); val = AACPetSpeciesName(AACPetCurrent().sp); break;
            default: title = AACL(@"Dịch ngôn ngữ app, dylib ngoài"); sym = @"character.bubble.fill"; col = [UIColor colorWithRed:0.45 green:0.40 blue:0.92 alpha:1]; break;
        }
    }
    cell.imageView.image = sym ? AACIconSquare(sym, col)
                               : (AACIconStyleIOS() ? AACDonateGlyph() : (AACPhosphorImage(@"hand-heart", 30, 28, [UIColor colorWithRed:1 green:0.36 blue:0.54 alpha:1]) ?: AACDonateGlyph()));
    cell.textLabel.attributedText = AACTitleWithBadge(title, badge, tf);
    cell.accessoryView = AACChevronAccessory(val);
    return cell;
}
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    NSInteger sec = [self aacRealSec:ip.section];
    if (sec >= 6) return [self aacHomeCell:ip];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
    if (sec == 5) return [self extCellForRow:ip.row];
    if (sec == 4) {
        cell.textLabel.text = AACL(@"Ngôn ngữ");
        cell.detailTextLabel.text = AACLangName(gLangCode);
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        return cell;
    }
    if (sec == 3) {
        if (ip.row == 0) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
            cell.tag = 9002;
            cell.textLabel.text = AACL(@"Bật phông chữ tuỳ chỉnh");
            cell.detailTextLabel.text = AACL(@"Phông riêng cho từng ứng dụng, áp dụng sau khi mở lại.");
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            UISwitch *fs = [UISwitch new];
            fs.on = [d boolForKey:kFontOnKey];
            [fs addTarget:self action:@selector(fontOnChanged:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = [self aacAccessoryInfo:AACL(@"Phông riêng cho từng ứng dụng, áp dụng sau khi mở lại.") preview:2 control:fs];
            return cell;
        }
        if (ip.row == 1) return [self aacFontScaleCell];
        if (ip.row == 3) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
            cell.tag = 9002;
            cell.textLabel.text = AACL(@"Kiểu chữ của Accent");
            cell.detailTextLabel.text = AACL(@"Chữ trong bảng cài đặt này.");
            cell.accessoryView = AACChevronAccessory(AACPanelFontLabel(AACPanelFontMode()));
            return cell;
        }
        cell.textLabel.text = AACL(@"Quản lý phông chữ");
        NSString *curFont = AACFontCurrentTitle();
        cell.detailTextLabel.text = curFont.length ? curFont : AACL(@"Mặc định");
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        return cell;
    }
    if (sec == 2) {
        UITableViewCell *kc = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
        kc.tag = 9002;
        kc.selectionStyle = UITableViewCellSelectionStyleNone;
        NSString *kinfo = nil;
        UISwitch *ksw = [UISwitch new];
        NSString *key = kKeepAliveKey;
        SEL act = @selector(keepAliveChanged:);
        if (ip.row == 0) {
            kc.textLabel.text = AACL(@"Chạy nền (Keep-Alive)");
            if (HostDeclaresAudioRaw())
                kinfo = AACL(@"Giữ ứng dụng hoạt động khi chạy nền, kể cả khi khoá hoặc tắt màn hình.");
            else if (gBgDeclare)
                kinfo = AACL(@"Giữ ứng dụng hoạt động khi chạy nền (khai báo tự động).");
            else
                kinfo = AACL(@"Chưa khai báo nền âm thanh trong Info.plist.");
        } else if (ip.row == 1) {
            kc.textLabel.text = AACL(@"Ẩn thanh trạng thái");
            kinfo = AACL(@"Ẩn giờ, pin, sóng.");
            key = kHideSBKey; act = @selector(hideSBChanged:);
        } else {
            kc.textLabel.text = AACL(@"Ẩn thanh Home");
            kinfo = AACL(@"Thanh Home tự ẩn khi không chạm.");
            key = kHideHomeKey; act = @selector(hideHomeChanged:);
        }
        kc.detailTextLabel.text = kinfo;
        ksw.on = [d boolForKey:key];
        [ksw addTarget:self action:act forControlEvents:UIControlEventValueChanged];
        kc.accessoryView = [self aacAccessoryInfo:kinfo preview:(ip.row == 0 ? 4 : (ip.row == 1 ? 5 : 6)) control:ksw];
        return kc;
    }
    if (sec == 1) {
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        UISwitch *ks = [UISwitch new];
        NSString *key = kKbBarKey;
        SEL act = @selector(kbBarChanged:);
        switch (ip.row) {
            case 0: cell.textLabel.text = AACL(@"Thanh phím tắt"); break;
            case 1: cell.textLabel.text = AACL(@"Dạng TrollPad"); key = kKbTopKey; act = @selector(kbTopChanged:); break;
            case 2: cell.textLabel.text = AACL(@"Kayoko — danh sách bảng tạm"); key = kClipKey; act = @selector(clipChanged:); break;
            case 3: cell.textLabel.text = AACL(@"CopyLog — thẻ bảng tạm"); key = kCopyLogKey; act = @selector(copyLogChanged:); break;
            case 4: cell.textLabel.text = AACL(@"Tự động dán khi chọn"); key = kClipAutoKey; act = @selector(clipAutoChanged:); break;
            default: cell.textLabel.text = AACL(@"Lưu cả hình ảnh"); key = kClipImgKey; act = @selector(clipImgChanged:); break;
        }
        ks.on = [d boolForKey:key];
        [ks addTarget:self action:act forControlEvents:UIControlEventValueChanged];
        // Kayoko / CopyLog: nút (i) mở tooltip xoá lịch sử bảng tạm
        cell.accessoryView = (ip.row == 2 || ip.row == 3) ? [self aacAccessoryInfo:AACL(@"Lịch sử chỉ lưu trong ứng dụng này.") preview:10 control:ks] : ks;
        return cell;
    }
    if (ip.row == 0) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
        cell.tag = 9002;
        cell.textLabel.text = AACL(@"Bật màu nhấn");
        cell.detailTextLabel.text = AACL(@"Đổi màu nhấn của ứng dụng theo màu bạn chọn.");
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        UISwitch *sw = [UISwitch new];
        sw.on = [d boolForKey:kMasterKey];
        [sw addTarget:self action:@selector(masterChanged:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = [self aacAccessoryInfo:AACL(@"Đổi màu nhấn của ứng dụng theo màu bạn chọn.") preview:1 control:sw];
    } else if (ip.row == 1) {
        cell.textLabel.text = AACL(@"Chọn màu…");
        UIView *sw = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 24, 24)];
        sw.layer.cornerRadius = 12;
        sw.backgroundColor = ColorFromHex(CurHex()) ?: ColorFromHex(kDefaultHex);
        sw.layer.borderWidth = 1;
        sw.layer.borderColor = UIColor.separatorColor.CGColor;
        cell.accessoryView = sw;
    } else {
        cell.textLabel.text = AACL(@"Lỗi crash lần trước");
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    }
    return cell;
}

- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    NSInteger sec = [self aacRealSec:ip.section];
    if (sec == 6 && kAACHomeSecs[ip.row] == 8) { [self.navigationController pushViewController:[AACTouchVC new] animated:YES]; return; }
    if (sec == 6 && kAACHomeSecs[ip.row] == 9) { [self.navigationController pushViewController:[AACTriggerVC new] animated:YES]; return; }
    if (sec == 6 && kAACHomeSecs[ip.row] == 12) { [self.navigationController pushViewController:[AACBgVC new] animated:YES]; return; }
    if (sec == 6 && kAACHomeSecs[ip.row] == 10) { [self.navigationController pushViewController:[AACEggGameVC new] animated:YES]; return; }
    if (sec == 6) {
        AACSettingsVC *vc = [AACSettingsVC new];
        vc.aacPage = kAACHomeSecs[ip.row] + 1;
        [self.navigationController pushViewController:vc animated:YES];
        return;
    }
    if (sec == 7) { [self.navigationController pushViewController:[AACLanguageVC new] animated:YES]; return; }
    if (sec == 8 && self.aacPage == 0) {
        UIViewController *vc = ip.row == 0 ? [AACAuthorVC new] : (ip.row == 1 ? [AACDonateVC new] : (ip.row == 2 ? (UIViewController *)[AACCreditVC new] : [AACDebugVC new]));
        [self.navigationController pushViewController:vc animated:YES];
        return;
    }
    if (sec == 11) { [self aacShowThanks]; return; }
    if (sec == 5) { [self extSelectRow:ip.row]; return; }
    if (sec == 4) {
        [self.navigationController pushViewController:[AACLanguageVC new] animated:YES];
        return;
    }
    if (sec == 3) {
        if (ip.row == 2) [self.navigationController pushViewController:[AACFontManagerVC new] animated:YES];
        return;
    }
    if (sec != 0) return;
    if (ip.row == 1) [self pickColor];
    else if (ip.row == 2) [self showCrash];
}

- (void)aacPickPanelFont:(UITableViewCell *)cell {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Kiểu chữ của Accent") message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    NSArray *names = AACPanelFontChoices();
    __weak typeof(self) ws = self;
    for (NSInteger i = 0; i < (NSInteger)names.count; i++) {
        NSString *t = names[i];
        if (AACPanelFontMode() == i) t = [@"✓ " stringByAppendingString:t];
        [ac addAction:[UIAlertAction actionWithTitle:t style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
            [NSUserDefaults.standardUserDefaults setInteger:i forKey:kPanelFontKey];
            gPanelFontMode = (int)i;
            AACSettingsVC *s = ws;
            if (!s) return;
            if (s.navigationController) AACStyleNavBar(s.navigationController);
            for (UIViewController *vc in s.navigationController.viewControllers)
                if ([vc isKindOfClass:UITableViewController.class]) [((UITableViewController *)vc).tableView reloadData];
        }]];
    }
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Huỷ") style:UIAlertActionStyleCancel handler:nil]];
    ac.popoverPresentationController.sourceView = cell ?: self.view;
    ac.popoverPresentationController.sourceRect = (cell ?: self.view).bounds;
    [self presentViewController:ac animated:YES completion:nil];
}

- (UITableViewCell *)aacFontScaleCell {
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    c.selectionStyle = UITableViewCellSelectionStyleNone;
    float cur = [NSUserDefaults.standardUserDefaults floatForKey:kFontScaleKey];
    if (cur < 0.6f || cur > 1.6f) cur = 1.0f;

    UILabel *title = [UILabel new];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = AACL(@"Cỡ chữ");
    title.font = AACRoundedFont(17, UIFontWeightBold);
    UILabel *val = [UILabel new];
    val.font = AACRoundedFont(15, UIFontWeightSemibold);
    val.translatesAutoresizingMaskIntoConstraints = NO;
    val.tag = 7312;
    val.textColor = UIColor.secondaryLabelColor;
    val.text = [NSString stringWithFormat:@"%d%%", (int)lroundf(cur * 100.0f)];
    UIButton *rb = [UIButton buttonWithType:UIButtonTypeSystem];
    rb.translatesAutoresizingMaskIntoConstraints = NO;
    [rb setTitle:AACL(@"Đặt lại") forState:UIControlStateNormal];
    rb.titleLabel.font = AACRoundedFont(15, UIFontWeightSemibold);
    [rb addTarget:self action:@selector(aacFontScaleReset:) forControlEvents:UIControlEventTouchUpInside];
    // Thước chỉnh 60–160 %, chấm là 100 % (mặc định): kéo qua rung, gần thì hút vào
    AACRulerSlider *sl = [[AACRulerSlider alloc] initWithFrame:CGRectZero];
    sl.translatesAutoresizingMaskIntoConstraints = NO;
    sl.tag = 7311;
    sl.minValue = 60;
    sl.maxValue = 160;
    sl.step = 1;
    sl.defaultValue = 100;
    sl.format = ^NSString *(CGFloat v) { return [NSString stringWithFormat:@"%d%%", (int)lround(v)]; };
    sl.valueLabel = val;
    sl.value = round(cur * 100);
    [sl addTarget:self action:@selector(aacFontScaleRuled:) forControlEvents:UIControlEventValueChanged];

    UIButton *ib = AACInfoButton(AACL(@"Cỡ chữ: kéo thanh để chỉnh, áp dụng sau khi mở lại ứng dụng."), 3, self);
    ib.translatesAutoresizingMaskIntoConstraints = NO;

    UIView *cv = c.contentView;
    [cv addSubview:title];
    [cv addSubview:ib];
    [cv addSubview:val];
    [cv addSubview:rb];
    [cv addSubview:sl];
    UILayoutGuide *g = cv.layoutMarginsGuide;
    [NSLayoutConstraint activateConstraints:@[
        [ib.leadingAnchor constraintEqualToAnchor:title.trailingAnchor constant:6],
        [ib.centerYAnchor constraintEqualToAnchor:title.centerYAnchor],
        [ib.widthAnchor constraintEqualToConstant:28],
        [ib.heightAnchor constraintEqualToConstant:28],
        [title.leadingAnchor constraintEqualToAnchor:g.leadingAnchor],
        [title.topAnchor constraintEqualToAnchor:cv.topAnchor constant:10],
        [rb.trailingAnchor constraintEqualToAnchor:g.trailingAnchor],
        [rb.centerYAnchor constraintEqualToAnchor:title.centerYAnchor],
        [val.trailingAnchor constraintEqualToAnchor:rb.leadingAnchor constant:-8],
        [val.centerYAnchor constraintEqualToAnchor:title.centerYAnchor],
        [sl.leadingAnchor constraintEqualToAnchor:g.leadingAnchor],
        [sl.trailingAnchor constraintEqualToAnchor:g.trailingAnchor],
        [sl.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:6],
        [sl.bottomAnchor constraintEqualToAnchor:cv.bottomAnchor constant:-8],
        [sl.heightAnchor constraintEqualToConstant:34],
    ]];
    return c;
}

- (float)aacSnapScale:(float)v {
    v = roundf(v * 100.0f) / 100.0f;
    if (fabsf(v - 1.0f) <= 0.04f) v = 1.0f;
    if (v < 0.6f) v = 0.6f;
    if (v > 1.6f) v = 1.6f;
    return v;
}

- (void)aacFontScaleChanging:(UISlider *)sl {
    float v = [self aacSnapScale:sl.value];
    if ([sl isKindOfClass:AACScaleSlider.class]) {
        AACScaleSlider *as = (AACScaleSlider *)sl;
        BOOL zone = (v == 1.0f);
        if (zone != as.aacInZone) {
            as.aacInZone = zone;
            if (zone) {
                if (!as.aacHaptic) as.aacHaptic = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
                [as.aacHaptic impactOccurred];
            }
        }
        if (zone && sl.value != 1.0f) sl.value = 1.0f;
    }
    UIView *l = [sl.superview viewWithTag:7312];
    if ([l isKindOfClass:UILabel.class]) ((UILabel *)l).text = [NSString stringWithFormat:@"%d%%", (int)lroundf(v * 100.0f)];
}

- (void)aacFontScaleCommit:(UISlider *)sl {
    float v = [self aacSnapScale:sl.value];
    sl.value = v;
    [self aacFontScaleChanging:sl];
    [NSUserDefaults.standardUserDefaults setFloat:v forKey:kFontScaleKey];
}

- (void)aacFontScaleRuled:(AACRulerSlider *)sl {
    float v = MAX(0.6f, MIN(1.6f, (float)(sl.value / 100.0)));
    [NSUserDefaults.standardUserDefaults setFloat:v forKey:kFontScaleKey];
}

- (void)aacFontScaleReset:(UIButton *)b {
    [NSUserDefaults.standardUserDefaults setFloat:1.0f forKey:kFontScaleKey];
    UIView *sv = [b.superview viewWithTag:7311];
    if ([sv isKindOfClass:AACRulerSlider.class]) {
        ((AACRulerSlider *)sv).value = 100;
        [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium] impactOccurred];
    }
}

- (void)fontNotice {
    // Đang mở tooltip (i): không bật hộp thoại chồng lên; dòng mô tả đã ghi "áp dụng sau khi mở lại".
    if ([self.presentedViewController isKindOfClass:AACInfoVC.class]) return;
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Mở lại ứng dụng")
        message:AACL(@"Đóng hẳn và mở lại ứng dụng để áp dụng phông chữ.") preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Đã hiểu") style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)fontOnChanged:(UISwitch *)sw {
    [NSUserDefaults.standardUserDefaults setBool:sw.isOn forKey:kFontOnKey];
    [self fontNotice];
}

- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls {
    if (self.aacPickDict) {
        self.aacPickDict = NO;
        NSUInteger total = 0;
        for (NSURL *u in urls) {
            BOOL sec = [u startAccessingSecurityScopedResource];
            total += AACExtImportFile(u);
            if (sec) [u stopAccessingSecurityScopedResource];
        }
        [self.tableView reloadSections:[NSIndexSet indexSetWithIndex:0] withRowAnimation:UITableViewRowAnimationNone];
        NSString *ttl = total ? AACL(@"Đã nhập") : AACL(@"Không nhập được");
        NSString *msg = total ? [NSString stringWithFormat:AACL(@"Đã nhập %lu bản dịch."), (unsigned long)total]
                              : AACL(@"Tệp không chứa bản dịch hợp lệ (.json hoặc .strings).");
        UIAlertController *ac = [UIAlertController alertControllerWithTitle:ttl message:msg preferredStyle:UIAlertControllerStyleAlert];
        [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Đóng") style:UIAlertActionStyleCancel handler:nil]];
        [self presentViewController:ac animated:YES completion:nil];
        return;
    }
}

- (UITableViewCell *)extCellForRow:(NSInteger)row {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    c.detailTextLabel.numberOfLines = 0;
    c.detailTextLabel.textColor = UIColor.secondaryLabelColor;
    if (row == 0) {
        c.tag = 9002;
        c.textLabel.text = AACL(@"Dịch ứng dụng");
        c.detailTextLabel.text = AACL(@"Dịch toàn bộ chữ của ứng dụng (ngôn ngữ hiện tại) sang tiếng Việt.");
        c.selectionStyle = UITableViewCellSelectionStyleNone;
        UISwitch *sw = [UISwitch new];
        sw.on = gExtApp;
        [sw addTarget:self action:@selector(extAppChanged:) forControlEvents:UIControlEventValueChanged];
        c.accessoryView = [self aacAccessoryInfo:AACL(@"Dịch chữ của chính ứng dụng này, kể cả tiếng Anh. Chuỗi giao diện được dịch trước ở nền.") preview:7 control:sw];
        return c;
    }
    if (row == 1) {
        // Gộp “Dịch dylib ngoài” và “Dịch mọi ngôn ngữ”: một công tắc dịch chữ của dylib khác, mọi ngôn ngữ.
        c.tag = 9002;
        c.textLabel.text = AACL(@"Dịch dylib ngoài");
        c.detailTextLabel.text = AACL(@"Dịch chữ của dylib (tweak) khác sang tiếng Việt, mọi ngôn ngữ: Anh, Trung, Nhật, Hàn…");
        c.selectionStyle = UITableViewCellSelectionStyleNone;
        UISwitch *sw = [UISwitch new];
        sw.on = [d boolForKey:kExtOnKey];
        [sw addTarget:self action:@selector(extOnChanged:) forControlEvents:UIControlEventValueChanged];
        c.accessoryView = [self aacAccessoryInfo:AACL(@"Dịch chữ của tweak khác được tiêm vào ứng dụng. Chọn dylib cụ thể ở dòng dưới, hoặc để dịch tất cả.") preview:7 control:sw];
        return c;
    }
    row -= 1;
    if (row == 1) {
        c.textLabel.text = AACL(@"Dylib cần dịch");
        c.detailTextLabel.text = gExtDylibs.count ? [gExtDylibs componentsJoinedByString:@", "] : AACL(@"Tất cả chữ ngoại ngữ");
        c.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    } else if (row == 2) {
        c.textLabel.text = AACL(@"Công cụ dịch");
        c.detailTextLabel.text = AACExtEngineName(gExtEngine);
        c.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    } else if (row == 3) {
        c.textLabel.text = AACL(@"Dịch trước toàn bộ chuỗi");
        c.textLabel.textColor = self.view.tintColor;
        c.detailTextLabel.text = AACExtStatus();
    } else if (row == 4) {
        c.textLabel.text = AACL(@"Nhập bản dịch (.json / .strings)…");
        c.textLabel.textColor = self.view.tintColor;
        c.accessoryView = [self aacAccessoryInfo:AACL(@"Dùng bản dịch riêng thay bản dịch tự động") preview:0 control:nil];
    } else if (row == 5) {
        c.textLabel.text = AACL(@"Xuất file dịch");
        c.textLabel.textColor = self.view.tintColor;
        c.accessoryView = [self aacAccessoryInfo:AACL(@"Lưu bản dịch ra tệp .strings hoặc .json") preview:0 control:nil];
    } else {
        c.textLabel.text = AACL(@"Xoá bộ nhớ dịch…");
        c.textLabel.textColor = UIColor.systemRedColor;
    }
    return c;
}

- (void)extSelectRow:(NSInteger)row {
    if (row <= 1) return;
    row -= 1;
    if (row == 1) {
        [self.navigationController pushViewController:[AACExtPickVC new] animated:YES];
    } else if (row == 2) {
        [self extPickEngine];
    } else if (row == 3) {
        NSUInteger n = AACExtPretranslate();
        NSUInteger na = 0;
        if (gExtApp) {
            NSMutableArray<NSString *> *arr = [NSMutableArray array];
            na = AACExtAppCollect(arr);
            for (NSString *t in arr) AACExtEnqueueLow(t);
        }
        NSString *msg;
        if (na) msg = [NSString stringWithFormat:AACL(@"Đang dịch %lu chuỗi ở nền, văn bản sẽ tự cập nhật khi xong."), (unsigned long)(n + na)];
        else if (!gExtDylibs.count) msg = AACL(@"Ở chế độ “Tất cả chữ ngoại ngữ”, chuỗi được dịch khi hiện trên màn hình. Chọn dylib cụ thể để dịch trước.");
        else if (n == 0) msg = AACL(@"Không tìm thấy chuỗi ngoại ngữ trong dylib đã chọn. Kiểm tra dylib đã được tiêm hoặc chọn “Tất cả chữ ngoại ngữ”.");
        else msg = [NSString stringWithFormat:AACL(@"Đang dịch %lu chuỗi ở nền, văn bản sẽ tự cập nhật khi xong."), (unsigned long)n];
        UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Dịch trước toàn bộ chuỗi") message:msg preferredStyle:UIAlertControllerStyleAlert];
        [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Đã hiểu") style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:ac animated:YES completion:nil];
    } else if (row == 4) {
        [self pickDict];
    } else if (row == 5) {
        [self exportTranslations];
    } else if (row == 6) {
        [self confirmExtClear];
    }
}

- (void)exportTranslations {
    NSDictionary *d = AACExtExportDict();
    if (!d.count) {
        UIAlertController *no = [UIAlertController alertControllerWithTitle:AACL(@"Xuất file dịch")
            message:AACL(@"Chưa có bản dịch để xuất. Hãy chạy “Dịch trước toàn bộ chuỗi” hoặc dùng ứng dụng một lúc.")
            preferredStyle:UIAlertControllerStyleAlert];
        [no addAction:[UIAlertAction actionWithTitle:AACL(@"Đã hiểu") style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:no animated:YES completion:nil];
        return;
    }
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Xuất file dịch")
        message:[NSString stringWithFormat:AACL(@"Có %lu chuỗi đã dịch. Chọn định dạng tệp."), (unsigned long)d.count]
        preferredStyle:UIAlertControllerStyleActionSheet];
    __weak typeof(self) ws = self;
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Tệp .strings") style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        [ws shareExport:d json:NO];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Tệp .json") style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        [ws shareExport:d json:YES];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Huỷ") style:UIAlertActionStyleCancel handler:nil]];
    UIPopoverPresentationController *pp = ac.popoverPresentationController;
    if (pp) {
        pp.sourceView = self.view;
        pp.sourceRect = CGRectMake(CGRectGetMidX(self.view.bounds), CGRectGetMidY(self.view.bounds), 1, 1);
        pp.permittedArrowDirections = 0;
    }
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)shareExport:(NSDictionary *)d json:(BOOL)json {
    NSURL *u = AACExtWriteExport(d, json);
    if (!u) {
        UIAlertController *bad = [UIAlertController alertControllerWithTitle:AACL(@"Không xuất được")
            message:AACL(@"Không thể ghi tệp dịch.") preferredStyle:UIAlertControllerStyleAlert];
        [bad addAction:[UIAlertAction actionWithTitle:AACL(@"Đóng") style:UIAlertActionStyleCancel handler:nil]];
        [self presentViewController:bad animated:YES completion:nil];
        return;
    }
    UIActivityViewController *av = [[UIActivityViewController alloc] initWithActivityItems:@[u] applicationActivities:nil];
    UIPopoverPresentationController *pp = av.popoverPresentationController;
    if (pp) {
        pp.sourceView = self.view;
        pp.sourceRect = CGRectMake(CGRectGetMidX(self.view.bounds), CGRectGetMidY(self.view.bounds), 1, 1);
        pp.permittedArrowDirections = 0;
    }
    [self presentViewController:av animated:YES completion:nil];
}

- (void)extOnChanged:(UISwitch *)sw {
    // Một công tắc cho cả “dịch mọi ngôn ngữ” của dylib ngoài
    [NSUserDefaults.standardUserDefaults setBool:sw.isOn forKey:kExtAllKey];
    gExtAllLang = sw.isOn;
    AACExtSetEnabled(sw.isOn);
}

- (void)extAppChanged:(UISwitch *)sw {
    AACExtSetApp(sw.isOn);
}

- (void)extAllChanged:(UISwitch *)sw {
    [NSUserDefaults.standardUserDefaults setBool:sw.isOn forKey:kExtAllKey];
    gExtAllLang = sw.isOn;
    if (sw.isOn && gExtOn) AACExtAutoSoon();
}

- (void)extPickEngine {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Công cụ dịch")
        message:AACL(@"Công cụ lỗi sẽ tự chuyển sang công cụ khác. Bản dịch đã lưu được giữ nguyên; xoá bộ nhớ dịch để dịch lại bằng công cụ mới.")
        preferredStyle:UIAlertControllerStyleActionSheet];
    __weak typeof(self) ws = self;
    for (NSInteger i = 0; i < 3; i++) {
        NSString *t = AACExtEngineName(i);
        if (gExtEngine == i) t = [@"✓ " stringByAppendingString:t];
        [ac addAction:[UIAlertAction actionWithTitle:t style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
            AACExtSetEngine(i);
            [ws.tableView reloadSections:[NSIndexSet indexSetWithIndex:0] withRowAnimation:UITableViewRowAnimationNone];
        }]];
    }
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Huỷ") style:UIAlertActionStyleCancel handler:nil]];
    UIPopoverPresentationController *pp = ac.popoverPresentationController;
    if (pp) {
        pp.sourceView = self.view;
        pp.sourceRect = CGRectMake(CGRectGetMidX(self.view.bounds), CGRectGetMidY(self.view.bounds), 1, 1);
        pp.permittedArrowDirections = 0;
    }
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)pickDict {
    self.aacPickDict = YES;
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    UIDocumentPickerViewController *p = [[UIDocumentPickerViewController alloc]
        initWithDocumentTypes:@[@"public.json", @"public.plain-text", @"public.data"]
                       inMode:UIDocumentPickerModeImport];
#pragma clang diagnostic pop
    p.delegate = self;
    p.allowsMultipleSelection = YES;
    [self presentViewController:p animated:YES completion:nil];
}

- (void)confirmExtClear {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Xoá bộ nhớ dịch") message:nil preferredStyle:UIAlertControllerStyleAlert];
    __weak typeof(self) ws = self;
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Xoá bộ nhớ dịch tự động") style:UIAlertActionStyleDestructive handler:^(UIAlertAction *a) {
        AACExtClear(NO);
        [ws.tableView reloadSections:[NSIndexSet indexSetWithIndex:0] withRowAnimation:UITableViewRowAnimationNone];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Xoá cả bản dịch nhập tay") style:UIAlertActionStyleDestructive handler:^(UIAlertAction *a) {
        AACExtClear(YES);
        [ws.tableView reloadSections:[NSIndexSet indexSetWithIndex:0] withRowAnimation:UITableViewRowAnimationNone];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Huỷ") style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)confirmClipClear {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Xoá lịch sử bảng tạm")
        message:AACL(@"Lịch sử chỉ lưu trong ứng dụng này.") preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Xoá lịch sử (giữ yêu thích)") style:UIAlertActionStyleDestructive handler:^(UIAlertAction *a) { ClipClear(0); }]];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Xoá tất cả (kể cả yêu thích)") style:UIAlertActionStyleDestructive handler:^(UIAlertAction *a) { ClipClear(1); }]];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Huỷ") style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)showCrash {
    NSString *t = PeekCrash();
    if (!t.length) return;
    NSString *shown = t.length > 1800 ? [t substringToIndex:1800] : t;
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Lỗi crash lần trước")
        message:shown preferredStyle:UIAlertControllerStyleAlert];
    __weak typeof(self) ws = self;
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Sao chép") style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        UIPasteboard.generalPasteboard.string = t;
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Xoá") style:UIAlertActionStyleDestructive handler:^(UIAlertAction *a) {
        ClearCrash();
        [ws.tableView reloadData];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Đóng") style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)masterChanged:(UISwitch *)sw {
    [NSUserDefaults.standardUserDefaults setBool:sw.isOn forKey:kMasterKey];
    ApplyAll();
}

- (void)keepAliveChanged:(UISwitch *)sw {
    IPATweaksSetBackgroundKeepAliveEnabled(sw.isOn);
}

- (void)setClip:(BOOL)kayoko on:(BOOL)on {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d setBool:on forKey:(kayoko ? kClipKey : kCopyLogKey)];
    if (kayoko) gClipOn = on; else gCopyLogOn = on;
    if (on) {
        [d setBool:NO forKey:(kayoko ? kCopyLogKey : kClipKey)];
        if (kayoko) gCopyLogOn = NO; else gClipOn = NO;
    }
    ClipHide(NO, nil);
    KbBarRefreshAll();
    // Tắt công tắc còn lại bằng hoạt ảnh (không tải lại dòng để công tắc chuyển động mượt như các nút khác).
    if (on) {
        UITableViewCell *other = [self.tableView cellForRowAtIndexPath:[NSIndexPath indexPathForRow:(kayoko ? 3 : 2) inSection:0]];
        UISwitch *osw = AACFindSwitch(other.accessoryView ?: other.contentView);
        if (osw.isOn) [osw setOn:NO animated:YES];
    }
}

- (void)clipChanged:(UISwitch *)sw { [self setClip:YES on:sw.isOn]; }

- (void)copyLogChanged:(UISwitch *)sw { [self setClip:NO on:sw.isOn]; }

- (void)clipAutoChanged:(UISwitch *)sw {
    [NSUserDefaults.standardUserDefaults setBool:sw.isOn forKey:kClipAutoKey];
    gClipAutoPaste = sw.isOn;
}

- (void)clipImgChanged:(UISwitch *)sw {
    [NSUserDefaults.standardUserDefaults setBool:sw.isOn forKey:kClipImgKey];
    gClipSaveImg = sw.isOn;
}

- (void)bgDeclareChanged:(UISwitch *)sw {
    [NSUserDefaults.standardUserDefaults setBool:sw.isOn forKey:kBgDeclareKey];
    gBgDeclare = sw.isOn;
    [self.tableView reloadRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:0 inSection:0]] withRowAnimation:UITableViewRowAnimationNone];
}

- (void)hideSBChanged:(UISwitch *)sw {
    [NSUserDefaults.standardUserDefaults setBool:sw.isOn forKey:kHideSBKey];
    gHideSB = sw.isOn;
    AACApplySystemBars();
}

- (void)hideHomeChanged:(UISwitch *)sw {
    [NSUserDefaults.standardUserDefaults setBool:sw.isOn forKey:kHideHomeKey];
    gHideHome = sw.isOn;
    AACApplySystemBars();
}

- (void)kbTopChanged:(UISwitch *)sw {
    [NSUserDefaults.standardUserDefaults setBool:sw.isOn forKey:kKbTopKey];
    gKbTopOn = sw.isOn;
    KbBarRefreshAll();
}

- (void)kbBarChanged:(UISwitch *)sw {
    [NSUserDefaults.standardUserDefaults setBool:sw.isOn forKey:kKbBarKey];
    gKbBarOn = sw.isOn;
    KbBarRefreshAll();
    dispatch_async(dispatch_get_main_queue(), ^{
        @try {
            [UIApplication.sharedApplication sendAction:@selector(reloadInputViews) to:nil from:nil forEvent:nil];
        } @catch (__unused id x) {}
    });
}

- (void)editHex {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Mã màu") message:AACL(@"Nhập #RRGGBB")
                                                         preferredStyle:UIAlertControllerStyleAlert];
    [ac addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.text = [@"#" stringByAppendingString:CurHex()];
        tf.placeholder = @"#RRGGBB";
        tf.autocapitalizationType = UITextAutocapitalizationTypeAllCharacters;
        tf.autocorrectionType = UITextAutocorrectionTypeNo;
    }];
    __weak UIAlertController *wac = ac;
    __weak typeof(self) ws = self;
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Lưu") style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        UIColor *col = ColorFromHex(wac.textFields.firstObject.text);
        if (col) [ws saveColor:col];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:AACL(@"Huỷ") style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)pickColor {
    UIColorPickerViewController *p = [UIColorPickerViewController new];
    p.delegate = self;
    p.supportsAlpha = NO;
    p.selectedColor = ColorFromHex(CurHex()) ?: ColorFromHex(kDefaultHex);
    [self presentViewController:p animated:YES completion:nil];
}

- (void)saveColor:(UIColor *)col {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d setObject:HexFromColor(col) forKey:kHexKey];
    [d setBool:YES forKey:kMasterKey];
    ApplyAll();
    [self.tableView reloadSections:[NSIndexSet indexSetWithIndex:0] withRowAnimation:UITableViewRowAnimationNone];
}

- (void)colorPickerViewControllerDidSelectColor:(UIColorPickerViewController *)vc { [self saveColor:vc.selectedColor]; }
- (void)colorPickerViewControllerDidFinish:(UIColorPickerViewController *)vc { [self saveColor:vc.selectedColor]; }
@end

static NSString *HexCG(CGColorRef c) {
    CGFloat r, g, b, a;
    if (!CGRGBA(c, &r, &g, &b, &a)) return c ? @"?" : @"nil";
    return [NSString stringWithFormat:@"%@@%.2f", HexFromRGB(r, g, b), a];
}

static void DumpLayer(CALayer *l, int depth, BOOL kb, NSMutableString *out, NSUInteger limit) {
    if (!l || depth > 16 || out.length > limit) return;
    CGSize s = l.bounds.size;
    BOOL shp = [l isKindOfClass:CAShapeLayer.class];
    BOOL txt = [l isKindOfClass:CATextLayer.class];
    BOOL small = s.width <= 64 && s.height <= 64;
    BOOL big = s.width >= 120 && s.height >= 120;
    BOOL grad = [l isKindOfClass:CAGradientLayer.class];
    BOOL show = kb ? (l.contents != nil || shp || txt)
                   : (l.shadowOpacity > 0 || shp || (l.contents && small) || grad ||
                      (big && (l.mask || l.contents || (l.backgroundColor && IsAccentCG(l.backgroundColor)))));
    if (show) {
        [out appendFormat:@"%d %@ %.0fx%.0f", depth, NSStringFromClass(l.class), s.width, s.height];
        id d = l.delegate;
        if (d) [out appendFormat:@" del=%@", NSStringFromClass([d class])];
        if ([d isKindOfClass:UIImageView.class]) {
            UIImage *dim = ((UIImageView *)d).image;
            if (dim) [out appendFormat:@" img=%.0fx%.0f rm=%ld", dim.size.width, dim.size.height, (long)dim.renderingMode];
        }
        if (l.mask) [out appendString:@" MASK"];
        if (grad) {
            for (id gc in ((CAGradientLayer *)l).colors) {
                if (gc && CFGetTypeID((__bridge CFTypeRef)gc) == CGColorGetTypeID())
                    [out appendFormat:@" g=%@", HexCG((__bridge CGColorRef)gc)];
            }
        }
        if (l.contents) [out appendString:@" contents"];
        if (l.hidden) [out appendString:@" HIDDEN"];
        if (l.opacity < 0.99) [out appendFormat:@" op=%.2f", l.opacity];
        if (l.shadowOpacity > 0)
            [out appendFormat:@" shadow(op=%.2f r=%.1f col=%@)", l.shadowOpacity, l.shadowRadius, HexCG(l.shadowColor)];
        if (l.backgroundColor) [out appendFormat:@" bg=%@", HexCG(l.backgroundColor)];
        if (shp) {
            CAShapeLayer *sh = (CAShapeLayer *)l;
            [out appendFormat:@" fill=%@ stroke=%@ lw=%.1f", HexCG(sh.fillColor), HexCG(sh.strokeColor), sh.lineWidth];
        }
        @try {
            id m = [l valueForKey:@"contentsMultiplyColor"];
            if (m) [out appendFormat:@" mult=%@", HexCG((__bridge CGColorRef)m)];
        } @catch (NSException *e) {}
        [out appendString:@"\n"];
    }
    for (CALayer *sub in [l.sublayers copy]) DumpLayer(sub, depth + 1, kb, out, limit);
}

static NSString *DumpAll(void) {
    NSMutableString *out = [NSMutableString new];
    for (UIScene *sc in UIApplication.sharedApplication.connectedScenes) {
        if (![sc isKindOfClass:UIWindowScene.class]) continue;
        for (UIWindow *w in [((UIWindowScene *)sc).windows copy]) {
            NSString *cn = NSStringFromClass(w.class);
            BOOL kb = KbName(cn) || [cn containsString:@"TextEffects"];
            [out appendFormat:@"== %@ level=%.0f kb=%d\n", cn, w.windowLevel, kb];
            DumpLayer(w.layer, 0, kb, out, out.length + 7000);
        }
    }
    return out;
}

@interface AACHelper : NSObject <UIGestureRecognizerDelegate, UIAdaptivePresentationControllerDelegate>
+ (instancetype)shared;
@end

static BOOL AACPanelAlive(void) {
    UIViewController *n = gPanelNav;
    return gPanelWin && !gPanelWin.hidden && n && n.presentingViewController && n.viewIfLoaded.window;
}

static UIWindowScene *AACActiveScene(void) {
    UIWindowScene *best = nil;
    for (UIScene *sc in UIApplication.sharedApplication.connectedScenes) {
        if (![sc isKindOfClass:UIWindowScene.class]) continue;
        if (sc.activationState == UISceneActivationStateForegroundActive) return (UIWindowScene *)sc;
        if (!best || sc.activationState == UISceneActivationStateForegroundInactive) best = (UIWindowScene *)sc;
    }
    return best;
}

static void ShowPanel(int attempt) {
    if (gPanelShown) {
        if (AACPanelAlive()) { gPanelPending = NO; [gPanelWin makeKeyAndVisible]; return; }
        ClosePanelWindow();   // bảng bị đóng ngoài ý muốn: dọn trạng thái để lần sau vẫn mở được
    }
    Crumb("ShowPanel:begin");
    UIWindowScene *scene = AACActiveScene();
    if (!scene) {
        if (attempt < 8) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ ShowPanel(attempt + 1); });
        } else {
            gPanelPending = NO;
        }
        return;
    }
    @try {
        Crumb("ShowPanel:create");
        UIWindow *key = nil;
        for (UIWindow *w in scene.windows) if (w.isKeyWindow) { key = w; break; }
        gPanelPrevKey = key;
        AACPanelWindow *win = [[AACPanelWindow alloc] initWithWindowScene:scene];
        win.windowLevel = 10000000;            // lớp cao nhất, trên cửa sổ của mọi tweak khác
        win.backgroundColor = UIColor.clearColor;
        AACPanelHostVC *host = [AACPanelHostVC new];
        host.aacHostTop = TopVC();
        win.rootViewController = host;
        if (key.tintColor) win.tintColor = key.tintColor;
        gPanelWin = win;
        [win makeKeyAndVisible];
        UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:[AACSettingsVC new]];
        nav.modalPresentationStyle = UIModalPresentationPageSheet;
        nav.overrideUserInterfaceStyle = AACThemeStyle();
        AACStyleNavBar(nav);
        nav.presentationController.delegate = [AACHelper shared];
        gPanelNav = nav;
        gPanelShown = YES;
        gAACPanelOpen = YES;
        gPanelPending = NO;
        Crumb("ShowPanel:present");
        [host presentViewController:nav animated:YES completion:^{ Crumb("ShowPanel:presented"); }];
    } @catch (NSException *e) {
        ClosePanelWindow();
    }
}

@implementation AACHelper
+ (instancetype)shared {
    static AACHelper *h; static dispatch_once_t once;
    dispatch_once(&once, ^{ h = [AACHelper new]; });
    return h;
}

static BOOL AACIsThreeFingerGR(UIGestureRecognizer *o) {
    if (!o || objc_getAssociatedObject(o, kOurGR)) return NO;
    if ([o isKindOfClass:UILongPressGestureRecognizer.class]) return ((UILongPressGestureRecognizer *)o).numberOfTouchesRequired >= 3;
    if ([o isKindOfClass:UITapGestureRecognizer.class])       return ((UITapGestureRecognizer *)o).numberOfTouchesRequired >= 3;
    if ([o isKindOfClass:UISwipeGestureRecognizer.class])     return ((UISwipeGestureRecognizer *)o).numberOfTouchesRequired >= 3;
    if ([o isKindOfClass:UIPanGestureRecognizer.class])       return ((UIPanGestureRecognizer *)o).minimumNumberOfTouches >= 3;
    return NO;
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)a shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)b {
    if (!objc_getAssociatedObject(a, kOurGR)) return NO;
    return AACIsThreeFingerGR(b);
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)a shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)b {
    if (objc_getAssociatedObject(a, kOurGR) && AACIsThreeFingerGR(b)) return NO;
    return YES;
}

- (void)onDump:(UILongPressGestureRecognizer *)g {
    if (g.state != UIGestureRecognizerStateBegan) return;
    UIPasteboard.generalPasteboard.string = DumpAll();
    [[UINotificationFeedbackGenerator new] notificationOccurred:UINotificationFeedbackTypeSuccess];
}

- (void)presentationControllerDidDismiss:(UIPresentationController *)pc {
    ClosePanelWindow();
}

- (void)onLongPress:(UILongPressGestureRecognizer *)g {
    if (g.state != UIGestureRecognizerStateBegan) return;
    if (gPanelShown || gPanelPending) return;
    Crumb("onLongPress");
    gPanelPending = YES;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        ShowPanel(0);
    });
}
@end

static void Setup(UIWindow *w) {
    if (!OnMain()) return;
    if (!objc_getAssociatedObject(w, kGestureFlag)) {
        NSString *cn = NSStringFromClass(w.class);
        BOOL skip = [cn containsString:@"Keyboard"] || [cn containsString:@"TextEffects"] ||
            [cn containsString:@"Shim"] || [cn containsString:@"StatusBar"];
        objc_setAssociatedObject(w, kGestureFlag, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        if (!skip) {
            dispatch_async(dispatch_get_main_queue(), ^{
                UILongPressGestureRecognizer *g2 = [[UILongPressGestureRecognizer alloc]
                    initWithTarget:[AACHelper shared] action:@selector(onDump:)];
                g2.numberOfTouchesRequired = 4;
                g2.minimumPressDuration = 1.0;
                g2.cancelsTouchesInView = NO;
                g2.delegate = [AACHelper shared];
                objc_setAssociatedObject(g2, kOurGR, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                [w addGestureRecognizer:g2];
            });
        }
    }
    gDark = (w.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark);
    NSNumber *tv = objc_getAssociatedObject(w, kTintVer);
    if (!tv || tv.intValue != gVersion) {
        objc_setAssociatedObject(w, kTintVer, @(gVersion), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        w.tintColor = gOn[AACIcon] ? gColor[AACIcon] : nil;
    }
}

%hook UIWindow
- (void)layoutSubviews { %orig; if (gBgOn) AACBgEnsure(self); }
- (void)makeKeyAndVisible { %orig; Setup(self); }
- (void)becomeKeyWindow { %orig; Setup(self); }
- (void)setRootViewController:(UIViewController *)vc { %orig; Setup(self); }
- (void)traitCollectionDidChange:(UITraitCollection *)prev {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig;
    BOOL d = (self.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark);
    if (d == gDark) return;
    gDark = d;
    static BOOL pending;
    if (pending) return;
    pending = YES;
    dispatch_async(dispatch_get_main_queue(), ^{ pending = NO; ApplyAll(); });
}
%end

%hook UIView
- (UIColor *)tintColor {
    if (gDepth > AAC_MAXDEPTH) return %orig;
    AAC_DEPTH_SCOPE;
    if (!gMaster || !gOn[AACIcon] || !gColor[AACIcon]) return %orig;
    if (gDark && BigImageView(self)) {
        UIColor *keep = objc_getAssociatedObject(self, kOrigTint);
        if (keep) return keep;
        return %orig;
    }
    if (gFillCount > 0 && gOn[AACFill] && OnMain() && TintOnFill(self) && !InControlView(self)) return UIColor.whiteColor;
    return gColor[AACIcon];
}
- (void)setTintColor:(UIColor *)c {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    if (gMaster && gOn[AACIcon] && c && OnMain() && IsInkColor(c)) {
        objc_setAssociatedObject(self, kOrigTint, c, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        %orig(gColor[AACIcon]);
        if ([self isKindOfClass:UIImageView.class]) MarkInk(self.layer);
        return;
    }
    if (objc_getAssociatedObject(self, kOrigTint)) objc_setAssociatedObject(self, kOrigTint, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    %orig;
}
- (void)setBackgroundColor:(UIColor *)c {
    // Màu nền ứng dụng: view đã làm trong suốt thì giữ trong suốt, chỉ ghi nhớ màu mới để trả lại khi tắt
    if (gBgOn && objc_getAssociatedObject(self, kBgOrig)) {
        objc_setAssociatedObject(self, kBgOrig, c ?: (id)NSNull.null, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        %orig(UIColor.clearColor);
        return;
    }
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    if (!gMaster || !c) { %orig; return; }
    if (!OnMain()) { UIColor *m = ColorRemap(c, AACFill, NULL); %orig(m ?: c); return; }
    int cls = 0;
    UIColor *n = ColorRemap(c, AACFill, &cls);
    if (n && cls == 2 && InGlassLayer(self.layer)) n = nil;
    %orig(n ?: c);
    if (n && cls == 1) MarkFill(self.layer, self);
    else if (!n && gOn[AACFill] && IsFillCandidateColor(c)) { SetOwner(self); ScheduleCheck(self.layer, NO); }
}
%end

%hook UIViewController
- (void)viewDidLayoutSubviews { %orig; if (gBgOn) AACBgSweepVC(self); }
- (void)viewDidAppear:(BOOL)a { %orig; if (gBgOn) AACBgSweepVC(self); }
%end

%hook UITableViewCell
- (void)layoutSubviews { %orig; if (gBgOn && gBgCells) AACBgCell(self); }
%end

%hook UICollectionViewCell
- (void)layoutSubviews { %orig; if (gBgOn && gBgCells) AACBgCell(self); }
%end

%hook CALayer
- (void)setBackgroundColor:(CGColorRef)c {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    if (!gMaster || !c) { %orig; return; }
    int cls = 0;
    CGColorRef n = LayerRemap(c, AACFill, &cls);
    if (n && cls == 2 && OnMain() && InGlassLayer(self)) n = NULL;
    if (n) { %orig(n); if (cls == 1 && OnMain()) MarkFill(self, nil); return; }
    %orig;
    if (gOn[AACFill] && IsFillCandidateCG(c)) ScheduleCheck(self, NO);
}
- (void)setBorderColor:(CGColorRef)c {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    CGColorRef n = gMaster ? LayerRemap(c, AACFill, NULL) : NULL;
    if (n) { %orig(n); return; }
    %orig;
    if (gMaster && gOn[AACFill] && IsBlackCG(c)) ScheduleCheck(self, NO);
}
- (void)setContentsMultiplyColor:(CGColorRef)c {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    CGColorRef n = NULL;
    BOOL inkSwap = NO;
    if (gMaster && c) {
        int mcls = 0;
        n = LayerRemap(c, AACIcon, &mcls);
        if (n && mcls == 2 && OnMain() && InGlassLayer(self)) n = NULL;
        if (!n && gOn[AACIcon] && OnMain() && IsInkCG(c) && !InGlassLayer(self)) {
            CGSize s = self.bounds.size;
            if (s.width <= 64 && s.height <= 64) { n = IconShapeColor(self); inkSwap = YES; }
        }
        if (gCGWhite && !IsWhiteCG(c) &&
            (objc_getAssociatedObject(self, kKbSrc) || objc_getAssociatedObject(self, kContentsSrc))) {
            n = gCGWhite;
        }
    }
    %orig(n ?: c);
    if (inkSwap) MarkInk(self);
}
- (void)setShadowOpacity:(float)v {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    if (v > 0 && ShadowEligible(self)) { %orig(0); return; }
    %orig;
}
- (void)setShadowColor:(CGColorRef)c {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig;
    if (self.shadowOpacity > 0 && ShadowEligible(self)) self.shadowOpacity = 0;
}
- (void)setShadowRadius:(CGFloat)r {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig;
    if (self.shadowOpacity > 0 && ShadowEligible(self)) self.shadowOpacity = 0;
}
- (void)setShadowOffset:(CGSize)o {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig;
    if (self.shadowOpacity > 0 && ShadowEligible(self)) self.shadowOpacity = 0;
}
- (void)layoutSublayers {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig;
    if (!gMaster || !OnMain()) return;
    LargeAccentFix(self);
    if (gHasPend) PendingRun(self);
    if (self.shadowOpacity > 0 && ShadowEligible(self)) self.shadowOpacity = 0;
    if (objc_getAssociatedObject(self, kContentsSrc)) RecheckContents(self);
    if (self.contents) KbLate(self);
    KbTextFix(self);
}
%end

%hook CAGradientLayer
- (void)setColors:(NSArray *)colors {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig;
    LargeAccentFix(self);
}
%end

%hook CATextLayer
- (void)setForegroundColor:(CGColorRef)c {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    CGColorRef n = (gMaster && c) ? LayerRemap(c, AACIcon, NULL) : NULL;
    if (!n && gMaster && gOn[AACIcon] && c && OnMain() && IsKeyboardLayer(self)) n = KbTextColor(c, self.string, self);
    %orig(n ?: c);
}
%end

%hook CAShapeLayer
- (void)setFillColor:(CGColorRef)c {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    if (!gMaster || !c) { %orig; return; }
    CGColorRef n = LayerRemap(c, AACIcon, NULL);
    if (n) { %orig(n); return; }
    %orig;
    StripWhiteShapeOutline(self);
    if (!gInTry && (gOn[AACFill] || gOn[AACIcon]) && (IsBlackCG(c) || (gOn[AACIcon] && IsInkCG(c)))) ScheduleCheck(self, YES);
}
- (void)setStrokeColor:(CGColorRef)c {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    if (!gMaster || !c) { %orig; return; }
    CGColorRef n = LayerRemap(c, AACIcon, NULL);
    if (n) { %orig(n); return; }
    %orig;
    StripWhiteShapeOutline(self);
    if (!gInTry && gOn[AACIcon] && IsInkCG(c)) ScheduleCheck(self, YES);
}
%end

%hook UISegmentedControl
- (void)setSelectedSegmentTintColor:(UIColor *)c {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    UIColor *n = (gMaster && gOn[AACFill] && c && OnMain() && IsBlackColor(c)) ? gColor[AACFill] : nil;
    %orig(n ?: c);
}
- (void)didMoveToWindow {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig;
    if (gMaster && gOn[AACFill] && OnMain()) {
        UIColor *cur = self.selectedSegmentTintColor;
        if (cur && IsBlackColor(cur)) self.selectedSegmentTintColor = gColor[AACFill];
    }
}
%end

%hook UILabel
- (void)setTextColor:(UIColor *)c {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    UIColor *n = gMaster ? ColorRemap(c, AACText, NULL) : nil;
    %orig(n ?: c);
    if (self.window) KbLabelFix(self);
}
- (void)setText:(NSString *)t {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig;
    if (self.window) KbLabelFix(self);
}
- (void)setAttributedText:(NSAttributedString *)t {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig;
    if (self.window) KbLabelFix(self);
}
- (void)didMoveToWindow {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig;
    if (self.window) { FixLabelBG(self); TabLabelFix(self); KbLabelFix(self); AACExtFixLabel(self); }
}
- (void)layoutSubviews {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig;
    FixLabelBG(self);
    TabLabelFix(self);
    KbLabelFix(self);
    if (self.window) AACExtFixLabel(self);
}
%end

%hook UIButton
- (void)didMoveToWindow {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig;
    if (self.window && gMaster && gOn[AACIcon] && OnMain() && ViewInKeyboard(self)) {
        UIColor *tc = [self titleColorForState:UIControlStateNormal];
        if (tc && IsInkColor(tc)) [self setTitleColor:gColor[AACIcon] forState:UIControlStateNormal];
    }
}
- (void)setTitleColor:(UIColor *)c forState:(UIControlState)st {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    UIColor *n = gMaster ? ColorRemap(c, AACText, NULL) : nil;
    %orig(n ?: c, st);
}
- (void)setImage:(UIImage *)img forState:(UIControlState)st {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig(IconFix(img), st);
}
%end

%hook UIBarButtonItem
- (void)setImage:(UIImage *)img {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig(IconFix(img));
}
%end

%hook UIImageView
- (void)layoutSubviews {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig;
    BigInkFix(self);
}
- (void)didMoveToWindow {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig;
    if (self.window) KbImageFix(self);
}
- (void)setImage:(UIImage *)img {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    if (OnMain() && !objc_getAssociatedObject(self.layer, kImgView))
        objc_setAssociatedObject(self.layer, kImgView, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (OnMain() && LooksLikeAvatarView(self)) { %orig(img); return; }
    UIImage *n = IconFix(img);
    if (n && gMaster && gOn[AACIcon] && OnMain()) {
        CGSize s = n.size;
        if (s.width <= 80 && s.height <= 80 && InTabBar(self)) n = TabColorize(n);
    }
    %orig(n);
    if (n && n != img && gMaster && gOn[AACIcon] && OnMain()) KillShadowUp(self.layer, 2);
    if (self.window) KbImageFix(self);
    if (n && objc_getAssociatedObject(n, kInkImg) && gMaster && OnMain()) MarkInk(self.layer);
}
%end

%hook UIImage
- (UIImage *)imageWithTintColor:(UIColor *)c renderingMode:(UIImageRenderingMode)m {
    if (gDepth > AAC_MAXDEPTH) return %orig;
    AAC_DEPTH_SCOPE;
    UIColor *n = IconTintFix(c);
    UIImage *o = %orig(n, m);
    if (o && c && n != c && OnMain()) {
        objc_setAssociatedObject(o, kInkImg, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        KeepInkOrig(o, self, c, (NSInteger)m);
    }
    return o;
}
- (UIImage *)imageWithTintColor:(UIColor *)c {
    if (gDepth > AAC_MAXDEPTH) return %orig;
    AAC_DEPTH_SCOPE;
    UIColor *n = IconTintFix(c);
    UIImage *o = %orig(n);
    if (o && c && n != c && OnMain()) {
        objc_setAssociatedObject(o, kInkImg, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        KeepInkOrig(o, self, c, (NSInteger)UIImageRenderingModeAlwaysOriginal);
    }
    return o;
}
%end

%hook UITabBar
- (void)layoutSubviews { %orig; TabBarFix(self); }
- (void)didMoveToWindow { %orig; if (self.window) TabBarFixLater(self); }
- (void)setSelectedItem:(UITabBarItem *)item { %orig; TabBarFixLater(self); }
- (void)traitCollectionDidChange:(UITraitCollection *)prev { %orig; TabBarFixLater(self); }
- (void)setUnselectedItemTintColor:(UIColor *)c {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig((gMaster && gOn[AACIcon] && c && OnMain() && IsInkColor(c)) ? gColor[AACIcon] : c);
}
%end

%hook UITabBarItemStateAppearance
- (void)setIconColor:(UIColor *)c {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig((gMaster && gOn[AACIcon] && c && OnMain() && IsInkColor(c)) ? gColor[AACIcon] : c);
}
- (void)setTitleTextAttributes:(NSDictionary<NSAttributedStringKey, id> *)attrs {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    if (gMaster && gOn[AACIcon] && gColor[AACIcon] && OnMain()) {
        NSMutableDictionary *m = attrs ? [attrs mutableCopy] : [NSMutableDictionary new];
        m[NSForegroundColorAttributeName] = gColor[AACIcon];
        attrs = m;
    }
    %orig(attrs);
}
%end

%hook UIImageSymbolConfiguration
+ (UIImageSymbolConfiguration *)configurationWithHierarchicalColor:(UIColor *)c {
    if (gDepth > AAC_MAXDEPTH) return %orig;
    AAC_DEPTH_SCOPE;
    return %orig(IconTintFix(c));
}
+ (UIImageSymbolConfiguration *)configurationWithPaletteColors:(NSArray<UIColor *> *)colors {
    if (gDepth > AAC_MAXDEPTH) return %orig;
    AAC_DEPTH_SCOPE;
    NSMutableArray *m = [NSMutableArray arrayWithCapacity:colors.count];
    for (UIColor *c in colors) [m addObject:(c ? IconTintFix(c) : c) ?: (id)NSNull.null];
    if ([m containsObject:NSNull.null]) return %orig(colors);
    return %orig(m);
}
%end

%hook UISlider
- (void)didMoveToWindow { %orig; TagControl(self); }
%end

%hook UIVisualEffectView
- (void)didMoveToWindow { %orig; TagControl(self); }
%end

%hook UISwitch
- (void)layoutSubviews { %orig; TagControl(self); }
- (void)setOnTintColor:(UIColor *)c {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig((gMaster && gOn[AACFill]) ? gColor[AACFill] : c);
}
- (UIColor *)onTintColor {
    if (gDepth > AAC_MAXDEPTH) return %orig;
    AAC_DEPTH_SCOPE;
    if (gMaster && gOn[AACFill]) return gColor[AACFill];
    return %orig;
}
- (void)didMoveToWindow {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    %orig;
    TagControl(self);
    if (gMaster && gOn[AACFill] && OnMain()) self.onTintColor = gColor[AACFill];
}
%end

%hook UIColor
+ (UIColor *)colorWithRed:(CGFloat)r green:(CGFloat)g blue:(CGFloat)b alpha:(CGFloat)a {
    if (gDepth > AAC_MAXDEPTH) return %orig;
    AAC_DEPTH_SCOPE;
    return RemapRGBA(r, g, b, a) ?: %orig;
}
+ (UIColor *)colorWithDisplayP3Red:(CGFloat)r green:(CGFloat)g blue:(CGFloat)b alpha:(CGFloat)a {
    if (gDepth > AAC_MAXDEPTH) return %orig;
    AAC_DEPTH_SCOPE;
    return RemapRGBA(r, g, b, a) ?: %orig;
}
- (UIColor *)initWithRed:(CGFloat)r green:(CGFloat)g blue:(CGFloat)b alpha:(CGFloat)a {
    if (gDepth > AAC_MAXDEPTH) return %orig;
    AAC_DEPTH_SCOPE;
    CGFloat nr = r, ng = g, nb = b, na = a;
    if (RemapComps(&nr, &ng, &nb, &na)) return %orig(nr, ng, nb, na);
    return %orig;
}
+ (UIColor *)systemBlueColor {
    if (gDepth > AAC_MAXDEPTH) return %orig;
    AAC_DEPTH_SCOPE;
    if (gMaster && gOn[AACIcon] && gColor[AACIcon]) return gColor[AACIcon];
    return %orig;
}
+ (UIColor *)linkColor {
    if (gDepth > AAC_MAXDEPTH) return %orig;
    AAC_DEPTH_SCOPE;
    if (gMaster && gOn[AACText] && gColor[AACText]) return gColor[AACText];
    return %orig;
}
%end

%hook UIFont
+ (UIFont *)fontWithName:(NSString *)name size:(CGFloat)size {
    if (gFontInner || (!gFontName && gFontScale == 1.0)) return %orig;
    BOOL icon = name.length ? AACIconFontName(name) : YES;
    CGFloat ns = icon ? size : AACScaled(size);
    AAC_FONT_INNER_SCOPE;
    if (gFontName && name.length && !icon && !AACOwnFontName(name)) {
        UIFont *f = %orig(AACFontPSFor(AACRankFromName(name)), ns);
        if (f) return f;
    }
    return %orig(name, ns);
}
+ (UIFont *)systemFontOfSize:(CGFloat)size {
    if (gFontInner || (!gFontName && gFontScale == 1.0)) return %orig;
    AAC_FONT_INNER_SCOPE;
    CGFloat ns = AACScaled(size);
    UIFont *f = AACFontMake(ns);
    return f ?: %orig(ns);
}
+ (UIFont *)systemFontOfSize:(CGFloat)size weight:(UIFontWeight)weight {
    if (gFontInner || (!gFontName && gFontScale == 1.0)) return %orig;
    AAC_FONT_INNER_SCOPE;
    CGFloat ns = AACScaled(size);
    UIFont *f = AACFontMakeW(ns, weight);
    return f ?: %orig(ns, weight);
}
+ (UIFont *)boldSystemFontOfSize:(CGFloat)size {
    if (gFontInner || (!gFontName && gFontScale == 1.0)) return %orig;
    AAC_FONT_INNER_SCOPE;
    CGFloat ns = AACScaled(size);
    UIFont *f = AACFontMakeR(ns, 700 * 2);
    return f ?: %orig(ns);
}
+ (UIFont *)italicSystemFontOfSize:(CGFloat)size {
    if (gFontInner || (!gFontName && gFontScale == 1.0)) return %orig;
    AAC_FONT_INNER_SCOPE;
    CGFloat ns = AACScaled(size);
    UIFont *f = AACFontMakeR(ns, 400 * 2 + 1);
    return f ?: %orig(ns);
}
+ (UIFont *)preferredFontForTextStyle:(UIFontTextStyle)style {
    if (gFontInner || (!gFontName && gFontScale == 1.0)) return %orig;
    AAC_FONT_INNER_SCOPE;
    UIFont *o = %orig;
    if (!o) return o;
    CGFloat ns = AACScaled(o.pointSize);
    UIFont *f = AACFontMakeR(ns, AACRankOfFont(o));
    if (f) return f;
    return ns != o.pointSize ? [o fontWithSize:ns] : o;
}
%end

// ---- Facebook/Messenger tự dựng phông bằng CoreText và UIFontDescriptor nên các hook UIFont ở trên không đủ.
// Hook thêm các đường tạo phông còn lại (chỉ nạp trong nhóm Facebook để không ảnh hưởng ứng dụng khác).
static CTFontRef (*o_CTWithName)(CFStringRef, CGFloat, const CGAffineTransform *);
static CTFontRef (*o_CTWithDesc)(CTFontDescriptorRef, CGFloat, const CGAffineTransform *);
static CTFontRef (*o_CTUIFont)(CTFontUIFontType, CGFloat, CFStringRef);

static CTFontRef n_CTWithName(CFStringRef name, CGFloat size, const CGAffineTransform *m) {
    if (gFontInner || (!gFontName && gFontScale == 1.0) || size <= 0) return o_CTWithName(name, size, m);
    AAC_FONT_INNER_SCOPE;
    NSString *nm = (__bridge NSString *)name;
    BOOL icon = nm.length ? AACIconFontName(nm) : YES;
    CGFloat ns = icon ? size : AACScaled(size);
    if (gFontName && nm.length && !icon && !AACOwnFontName(nm)) {
        CTFontRef f = o_CTWithName((__bridge CFStringRef)AACFontPSFor(AACRankFromName(nm)), ns, m);
        if (f) return f;
    }
    return o_CTWithName(name, ns, m);
}

static CTFontRef n_CTWithDesc(CTFontDescriptorRef d, CGFloat size, const CGAffineTransform *m) {
    if (gFontInner || gFontScale == 1.0 || size <= 0) return o_CTWithDesc(d, size, m);
    AAC_FONT_INNER_SCOPE;
    return o_CTWithDesc(d, AACScaled(size), m);
}

static CTFontRef n_CTUIFont(CTFontUIFontType t, CGFloat size, CFStringRef lang) {
    if (gFontInner || (!gFontName && gFontScale == 1.0) || size <= 0) return o_CTUIFont(t, size, lang);
    AAC_FONT_INNER_SCOPE;
    CGFloat ns = AACScaled(size);
    if (gFontName && o_CTWithName) {
        BOOL emph = (t == kCTFontUIFontEmphasizedSystem || t == kCTFontUIFontEmphasizedSystemDetail);
        CTFontRef f = o_CTWithName((__bridge CFStringRef)AACFontPSFor(emph ? 700 * 2 : 800), ns, NULL);
        if (f) return f;
    }
    return o_CTUIFont(t, ns, lang);
}

static void AACInstallCTFontHooks(void) {
    static BOOL done;
    if (done) return;
    done = YES;
    void *p1 = dlsym(RTLD_DEFAULT, "CTFontCreateWithName");
    void *p2 = dlsym(RTLD_DEFAULT, "CTFontCreateWithFontDescriptor");
    void *p3 = dlsym(RTLD_DEFAULT, "CTFontCreateUIFontForLanguage");
    if (p1) MSHookFunction(p1, (void *)n_CTWithName, (void **)&o_CTWithName);
    if (p2) MSHookFunction(p2, (void *)n_CTWithDesc, (void **)&o_CTWithDesc);
    if (p3) MSHookFunction(p3, (void *)n_CTUIFont, (void **)&o_CTUIFont);
}

%group AACFacebook
%hook UIFont
+ (UIFont *)fontWithDescriptor:(UIFontDescriptor *)d size:(CGFloat)size {
    if (gFontInner || gFontScale == 1.0 || size <= 0) return %orig;
    AAC_FONT_INNER_SCOPE;
    return %orig(d, AACScaled(size));
}
+ (UIFont *)monospacedDigitSystemFontOfSize:(CGFloat)size weight:(UIFontWeight)weight {
    if (gFontInner || (!gFontName && gFontScale == 1.0)) return %orig;
    AAC_FONT_INNER_SCOPE;
    CGFloat ns = AACScaled(size);
    UIFont *f = AACFontMakeW(ns, weight);
    return f ?: %orig(ns, weight);
}
+ (UIFont *)preferredFontForTextStyle:(UIFontTextStyle)style compatibleWithTraitCollection:(UITraitCollection *)tc {
    if (gFontInner || (!gFontName && gFontScale == 1.0)) return %orig;
    AAC_FONT_INNER_SCOPE;
    UIFont *o = %orig;
    if (!o) return o;
    CGFloat ns = AACScaled(o.pointSize);
    UIFont *f = AACFontMakeR(ns, AACRankOfFont(o));
    if (f) return f;
    return ns != o.pointSize ? [o fontWithSize:ns] : o;
}
%end
%end

%hook UITextField
- (UITextAutocorrectionType)autocorrectionType {
    UITextAutocorrectionType o = %orig;
    return (o == UITextAutocorrectionTypeNo && AACSugEligible(self)) ? UITextAutocorrectionTypeYes : o;
}
- (UITextSpellCheckingType)spellCheckingType {
    UITextSpellCheckingType o = %orig;
    return (o == UITextSpellCheckingTypeNo && AACSugEligible(self)) ? UITextSpellCheckingTypeYes : o;
}
%end

%hook UITextView
- (UITextAutocorrectionType)autocorrectionType {
    UITextAutocorrectionType o = %orig;
    return (o == UITextAutocorrectionTypeNo && AACSugEligible(self)) ? UITextAutocorrectionTypeYes : o;
}
- (UITextSpellCheckingType)spellCheckingType {
    UITextSpellCheckingType o = %orig;
    return (o == UITextSpellCheckingTypeNo && AACSugEligible(self)) ? UITextSpellCheckingTypeYes : o;
}
%end

%group AACContents
%hook CALayer
- (void)setContents:(id)contents {
    if (gDepth > AAC_MAXDEPTH) { %orig; return; }
    AAC_DEPTH_SCOPE;
    if (gInContents) { %orig; return; }
    if (objc_getAssociatedObject(self, kContentsSrc)) objc_setAssociatedObject(self, kContentsSrc, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (objc_getAssociatedObject(self, kKbSrc))       objc_setAssociatedObject(self, kKbSrc, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (objc_getAssociatedObject(self, kKbBlue))      objc_setAssociatedObject(self, kKbBlue, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (!contents || !gMaster || !gOn[AACIcon] || !OnMain() ||
        CFGetTypeID((__bridge CFTypeRef)contents) != CGImageGetTypeID()) { %orig; return; }

    CGImageRef cg = (__bridge CGImageRef)contents;
    size_t w = CGImageGetWidth(cg), h = CGImageGetHeight(cg);
    CGSize s = self.bounds.size;
    BOOL notShape = ![self isKindOfClass:CAShapeLayer.class];
    BOOL skip = objc_getAssociatedObject(self, kImgView) || !notShape ||
                (self.masksToBounds && self.cornerRadius > 0) ||
                w < 8 || h < 8 || w > 192 || h > 192 ||
                s.width > 48 || s.height > 48 ||
                (double)MIN(w, h) / (double)MAX(w, h) < 0.6;
    BOOL monoOK = !skip && !InBackdropLayer(self) && CGImageIsBlackMono(cg) == 1;
    if (!monoOK) {
        BOOL kbSize = notShape && w >= 8 && h >= 8 && w <= 1600 && h <= 500 && s.width <= 800 && s.height <= 240;
        if (kbSize && !objc_getAssociatedObject(self, kImgView) && IsKeyboardLayer(self)) {
            CGImageRef k = KbRecolor(cg, self);
            if (k) {
                objc_setAssociatedObject(self, kKbSrc, contents, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                %orig((__bridge id)k);
                FixDoubleTint(self);
                CGImageRelease(k);
                return;
            }
        }
        %orig;
        if (kbSize && !self.superlayer) {
            __weak CALayer *wl = self;
            dispatch_async(dispatch_get_main_queue(), ^{ KbLate(wl); });
        }
        return;
    }

    CGColorRef ic = IconShapeColor(self);
    CGImageRef t = CopyTintedCG(cg, ic);
    if (!t) { %orig; return; }
    objc_setAssociatedObject(self, kContentsSrc, contents, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    NoteTint(self, ic);
    %orig((__bridge id)t);
    FixDoubleTint(self);
    CGImageRelease(t);
    KillShadowUp(self, 2);
}
%end
%end

KEY(kKbBarView)
static NSHashTable *gDocks;
static __weak UIResponder *gGrabbed;

@interface UIResponder (AACGrab)
- (void)aac_grab:(id)sender;
@end
@implementation UIResponder (AACGrab)
- (void)aac_grab:(id)sender { gGrabbed = self; }
@end

static UIResponder *KbFirstResponder(void) {
    gGrabbed = nil;
    [UIApplication.sharedApplication sendAction:@selector(aac_grab:) to:nil from:nil forEvent:nil];
    return gGrabbed;
}

@interface AACKbActions : NSObject
+ (instancetype)shared;
- (void)tap:(UIButton *)b;
- (void)clip:(UIControl *)b;
@end

static void KbBarUpdateStatesSoon(void);
static void ClipToggle(int kind, UIWindow *kbWin);
static void ClipOutsideTouch(UIWindow *w, UIEvent *e);

static id KbObjSend(id t, NSString *sel) {
    SEL s = NSSelectorFromString(sel);
    if (t && [t respondsToSelector:s]) return ((id (*)(id, SEL))objc_msgSend)(t, s);
    return nil;
}

static void KbMoveCursor(int off) {
    UIResponder *fr = KbFirstResponder();
    if (![fr conformsToProtocol:@protocol(UITextInput)]) return;
    id<UITextInput> ti = (id<UITextInput>)fr;
    UITextRange *r = ti.selectedTextRange;
    if (!r) return;
    UITextPosition *t = r.isEmpty ? [ti positionFromPosition:r.start offset:off] : (off < 0 ? r.start : r.end);
    if (!t) return;
    ti.selectedTextRange = [ti textRangeFromPosition:t toPosition:t];
}

static void KbHideKeyboard(void) {
    UIResponder *fr = KbFirstResponder();
    if ([fr isKindOfClass:UIView.class]) [((UIView *)fr).window endEditing:YES];
    [fr resignFirstResponder];
}

static NSString *KbTextToCopy(UIResponder *fr, BOOL *hadSel) {
    *hadSel = NO;
    if (![fr conformsToProtocol:@protocol(UITextInput)]) return nil;
    id<UITextInput> ti = (id<UITextInput>)fr;
    NSString *str = nil;
    UITextRange *sel = ti.selectedTextRange;
    if (sel && !sel.isEmpty) {
        *hadSel = YES;
        str = [ti textInRange:sel];
    }
    if (!str.length) {
        UITextPosition *b = ti.beginningOfDocument, *e = ti.endOfDocument;
        if (b && e) {
            UITextRange *all = [ti textRangeFromPosition:b toPosition:e];
            if (all && !all.isEmpty) str = [ti textInRange:all];
        }
    }
    return str;
}

static void KbCopyAll(void) {
    UIApplication *app = UIApplication.sharedApplication;
    UIResponder *fr = KbFirstResponder();
    BOOL hadSel = NO;
    NSString *str = KbTextToCopy(fr, &hadSel);
    if (hadSel) {
        NSInteger cc = UIPasteboard.generalPasteboard.changeCount;
        BOOL ok = [app sendAction:@selector(copy:) to:nil from:nil forEvent:nil];
        if (ok && UIPasteboard.generalPasteboard.changeCount != cc) return;
    }
    if (str.length) {
        UIPasteboard.generalPasteboard.string = str;
        return;
    }
    if (![app sendAction:@selector(copy:) to:nil from:nil forEvent:nil]) {
        [app sendAction:@selector(selectAll:) to:nil from:nil forEvent:nil];
        [app sendAction:@selector(copy:) to:nil from:nil forEvent:nil];
    }
}

static __weak UIResponder *gUndoFr;
static NSMutableArray<NSString *> *gUndoPast;
static NSMutableArray<NSString *> *gUndoFuture;
static NSString *gUndoCur;
static CFAbsoluteTime gUndoLastChange, gUndoLastPush;
static BOOL gUndoApplying;

static BOOL KbIsSecure(UIResponder *fr) {
    SEL s = @selector(isSecureTextEntry);
    if (!fr || ![fr respondsToSelector:s]) return NO;
    return ((BOOL (*)(id, SEL))objc_msgSend)(fr, s);
}

static NSString *KbDocText(UIResponder *fr) {
    if (!fr || KbIsSecure(fr)) return nil;
    @try {
        if ([fr isKindOfClass:UITextField.class]) {
            NSString *t = ((UITextField *)fr).text ?: @"";
            return t.length > 60000 ? nil : t;
        }
        if ([fr isKindOfClass:UITextView.class]) {
            UITextView *tv = (UITextView *)fr;
            if (tv.textStorage.length > 60000) return nil;
            return tv.text ?: @"";
        }
        if (![fr conformsToProtocol:@protocol(UITextInput)]) return nil;
        if ([NSStringFromClass(fr.class) hasPrefix:@"WK"]) return nil;
        id<UITextInput> ti = (id<UITextInput>)fr;
        UITextPosition *b = ti.beginningOfDocument, *e = ti.endOfDocument;
        if (!b || !e || [ti offsetFromPosition:b toPosition:e] > 60000) return nil;
        UITextRange *r = [ti textRangeFromPosition:b toPosition:e];
        return r ? ([ti textInRange:r] ?: @"") : nil;
    } @catch (__unused id x) {}
    return nil;
}

static void KbUndoReset(UIResponder *fr) {
    if (!gUndoPast) { gUndoPast = [NSMutableArray new]; gUndoFuture = [NSMutableArray new]; }
    [gUndoPast removeAllObjects];
    [gUndoFuture removeAllObjects];
    gUndoFr = fr;
    gUndoCur = KbDocText(fr);
    gUndoLastChange = 0;
    gUndoLastPush = 0;
}

static void KbUndoTrack(UIResponder *fr) {
    if (gUndoApplying || !fr) return;
    if (fr != gUndoFr) { KbUndoReset(fr); return; }
    NSString *t = KbDocText(fr);
    if (!t) return;
    if (!gUndoCur) { gUndoCur = t; return; }
    if ([t isEqualToString:gUndoCur]) return;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (!gUndoPast.count || now - gUndoLastChange > 1.0 || now - gUndoLastPush > 4.0) {
        [gUndoPast addObject:gUndoCur];
        if (gUndoPast.count > 100) [gUndoPast removeObjectAtIndex:0];
        gUndoLastPush = now;
    }
    gUndoLastChange = now;
    [gUndoFuture removeAllObjects];
    gUndoCur = t;
}

static NSUndoManager *KbPrimaryUndo(UIResponder *fr) {
    id um = nil;
    @try {
        if (fr) um = fr.undoManager;
        if (![um isKindOfClass:NSUndoManager.class]) {
            id impl = KbObjSend((id)NSClassFromString(@"UIKeyboardImpl"), @"activeInstance");
            um = KbObjSend(KbObjSend(impl, @"privateInputDelegate"), @"undoManager");
        }
    } @catch (__unused id x) { um = nil; }
    return [um isKindOfClass:NSUndoManager.class] ? (NSUndoManager *)um : nil;
}

static BOOL KbCanUndoRedo(UIResponder *fr, BOOL redo) {
    if (!fr) return NO;
    NSUndoManager *um = KbPrimaryUndo(fr);
    @try {
        if (um && (redo ? um.canRedo : um.canUndo)) return YES;
    } @catch (__unused id x) {}
    if (fr == gUndoFr) return redo ? gUndoFuture.count > 0 : gUndoPast.count > 0;
    return NO;
}

static BOOL KbUndoApplyText(UIResponder *fr, NSString *target, NSUndoManager *um) {
    if (!target || ![fr conformsToProtocol:@protocol(UITextInput)]) return NO;
    NSString *cur = KbDocText(fr);
    if (!cur) return NO;
    if ([cur isEqualToString:target]) return YES;
    NSUInteger cl = cur.length, tl = target.length, mn = MIN(cl, tl), p = 0, s = 0;
    while (p < mn && [cur characterAtIndex:p] == [target characterAtIndex:p]) p++;
    while (s < mn - p && [cur characterAtIndex:cl - 1 - s] == [target characterAtIndex:tl - 1 - s]) s++;
    if (p < cl) p = MIN(p, [cur rangeOfComposedCharacterSequenceAtIndex:p].location);
    if (p < tl) p = MIN(p, [target rangeOfComposedCharacterSequenceAtIndex:p].location);
    NSUInteger ce = cl - s, te = tl - s;
    for (int k = 0; k < 4; k++) {
        NSUInteger d = 0;
        if (ce < cl) { NSRange r = [cur rangeOfComposedCharacterSequenceAtIndex:ce]; if (r.location < ce) d = NSMaxRange(r) - ce; }
        if (te < tl) { NSRange r = [target rangeOfComposedCharacterSequenceAtIndex:te]; if (r.location < te) d = MAX(d, NSMaxRange(r) - te); }
        if (!d) break;
        ce += d; te += d;
    }
    if (ce > cl || te > tl || p > ce || p > te) return NO;
    NSString *rep = [target substringWithRange:NSMakeRange(p, te - p)];
    id<UITextInput> ti = (id<UITextInput>)fr;
    UITextPosition *b = ti.beginningOfDocument;
    UITextPosition *ps = b ? [ti positionFromPosition:b offset:(NSInteger)p] : nil;
    UITextPosition *pe = b ? [ti positionFromPosition:b offset:(NSInteger)ce] : nil;
    UITextRange *rg = (ps && pe) ? [ti textRangeFromPosition:ps toPosition:pe] : nil;
    if (!rg) return NO;
    BOOL ok = YES;
    gUndoApplying = YES;
    if (um) [um disableUndoRegistration];
    @try { [ti replaceRange:rg withText:rep]; } @catch (__unused id x) { ok = NO; }
    if (um) [um enableUndoRegistration];
    gUndoApplying = NO;
    if (!ok) return NO;
    @try {
        UITextPosition *c = [ti positionFromPosition:ti.beginningOfDocument offset:(NSInteger)(p + rep.length)];
        if (c) ti.selectedTextRange = [ti textRangeFromPosition:c toPosition:c];
    } @catch (__unused id x) {}
    return YES;
}

static void KbUndoRedo(BOOL redo) {
    UIResponder *fr = KbFirstResponder();
    if (![fr conformsToProtocol:@protocol(UIKeyInput)]) fr = nil;
    KbUndoTrack(fr);
    NSUndoManager *um = KbPrimaryUndo(fr);
    NSString *before = KbDocText(fr);
    BOOL verifiable = [fr isKindOfClass:UITextView.class] || [fr isKindOfClass:UITextField.class];
    BOOL canSys = NO;
    @try { canSys = um && (redo ? um.canRedo : um.canUndo); } @catch (__unused id x) {}
    if (canSys) {
        BOOL ok = YES;
        gUndoApplying = YES;
        @try {
            if (redo) {
                if (um.groupingLevel > 0) [um endUndoGrouping];
                [um redo];
            } else {
                [um undo];
            }
        } @catch (__unused id x) { ok = NO; }
        gUndoApplying = NO;
        NSString *after = KbDocText(fr);
        BOOL changed = !before || !after || ![before isEqualToString:after];
        if (ok && (changed || !verifiable)) {
            if (fr && fr == gUndoFr && after) { gUndoCur = after; gUndoLastChange = 0; }
            return;
        }
    }
    if (!fr || fr != gUndoFr || !gUndoCur) return;
    NSMutableArray<NSString *> *from = redo ? gUndoFuture : gUndoPast;
    NSMutableArray<NSString *> *to = redo ? gUndoPast : gUndoFuture;
    if (!from.count) return;
    NSString *target = from.lastObject;
    NSString *cur = gUndoCur;
    if (KbUndoApplyText(fr, target, um)) {
        [from removeLastObject];
        [to addObject:cur];
        gUndoCur = target;
        gUndoLastChange = 0;
    }
}

@implementation AACKbActions
+ (instancetype)shared {
    static AACKbActions *a; static dispatch_once_t once;
    dispatch_once(&once, ^{ a = [AACKbActions new]; });
    return a;
}
- (void)tap:(UIButton *)b {
    @try {
        NSNumber *sc = objc_getAssociatedObject(b, kKbStyle);
        BOOL dim = sc && (sc.intValue & 3) == 1;
        UIApplication *app = UIApplication.sharedApplication;
        switch (b.tag) {
            case 0: KbUndoRedo(NO); break;
            case 1: KbUndoRedo(YES); break;
            case 2: [app sendAction:@selector(selectAll:) to:nil from:nil forEvent:nil]; break;
            case 3: KbCopyAll(); break;
            case 4: [app sendAction:@selector(cut:)   to:nil from:nil forEvent:nil]; break;
            case 5: {
                BOOL ok = [app sendAction:@selector(paste:) to:nil from:nil forEvent:nil];
                if (!ok) {
                    NSString *str = UIPasteboard.generalPasteboard.string;
                    UIResponder *fr = KbFirstResponder();
                    if (str.length && [fr conformsToProtocol:@protocol(UIKeyInput)]) [(id<UIKeyInput>)fr insertText:str];
                }
                break;
            }
            case 6: KbMoveCursor(-1); break;
            case 7: KbMoveCursor(1); break;
            case 8: KbHideKeyboard(); break;
            case 9:  [app sendAction:NSSelectorFromString(@"toggleBoldface:")  to:nil from:nil forEvent:nil]; break;
            case 10: [app sendAction:NSSelectorFromString(@"toggleItalics:")   to:nil from:nil forEvent:nil]; break;
            case 11: [app sendAction:NSSelectorFromString(@"toggleUnderline:") to:nil from:nil forEvent:nil]; break;
        }
        if (!dim) [[UIImpactFeedbackGenerator new] impactOccurred];
    } @catch (__unused id x) {}
    KbBarUpdateStatesSoon();
}
- (void)clip:(UIControl *)b {
    @try {
        [[UIImpactFeedbackGenerator new] impactOccurred];
        ClipToggle(b.tag == 21 ? 2 : 1, b.window);
    } @catch (__unused id x) {}
}
@end

static UIColor *KbStateColor(int st, BOOL dk, UITraitCollection *tc) {
    if (st == 2) {
        UIColor *a = gColor[0] ? [gColor[0] resolvedColorWithTraitCollection:tc] : nil;
        return a ?: UIColor.systemOrangeColor;
    }
    if (st == 1) return [UIColor colorWithWhite:(dk ? 1.0 : 0.0) alpha:(dk ? 0.30 : 0.26)];
    if (st == 3) return [UIColor colorWithWhite:(dk ? 0.90 : 0.30) alpha:1.0];
    return [UIColor colorWithWhite:(dk ? 1.0 : 0.0) alpha:1.0];
}

static void KbStyleButton(UIButton *b, int st) {
    if (!b) return;
    UITraitCollection *tc = b.traitCollection;
    BOOL dk = tc.userInterfaceStyle == UIUserInterfaceStyleDark;
    int code = (st & 3) | (dk ? 4 : 0) | (gVersion << 3);
    NSNumber *old = objc_getAssociatedObject(b, kKbStyle);
    if (old && old.intValue == code) return;
    objc_setAssociatedObject(b, kKbStyle, @(code), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    UIColor *c = KbStateColor(st, dk, tc);
    UIImage *base = objc_getAssociatedObject(b, kKbBase);
    if (base) {
        gTintBypass = YES;
        UIImage *im = [base imageWithTintColor:c renderingMode:UIImageRenderingModeAlwaysOriginal];
        gTintBypass = NO;
        if (im) {
            objc_setAssociatedObject(im, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            objc_setAssociatedObject(im, kKbImg, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            [b setImage:im forState:UIControlStateNormal];
        }
    } else {
        [b setTitleColor:c forState:UIControlStateNormal];
    }
}

static UIButton *KbMakeButton(NSInteger tag, NSString *title, NSString *symbol) {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    b.tag = tag;
    if (symbol) {
        UIImage *im = [UIImage systemImageNamed:symbol];
        if (im) {
            [b setImage:im forState:UIControlStateNormal];
            objc_setAssociatedObject(b, kKbBase, [im imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
        else [b setTitle:title forState:UIControlStateNormal];
    } else {
        [b setTitle:title forState:UIControlStateNormal];
    }
    b.titleLabel.font = [UIFont systemFontOfSize:14];
    b.titleLabel.adjustsFontSizeToFitWidth = YES;
    b.titleLabel.minimumScaleFactor = 0.6;
    b.tintColor = UIColor.labelColor;
    [b setTitleColor:UIColor.labelColor forState:UIControlStateNormal];
    b.backgroundColor = UIColor.clearColor;
    [b addTarget:[AACKbActions shared] action:@selector(tap:) forControlEvents:UIControlEventTouchDown];
    KbStyleButton(b, 0);
    return b;
}

static UIStackView *KbMakeBar(void) {
    NSArray *items = @[ KbMakeButton(0, AACL(@"Hoàn tác"),  @"arrow.uturn.backward"),
                        KbMakeButton(1, AACL(@"Làm lại"),   @"arrow.uturn.forward"),
                        KbMakeButton(3, AACL(@"Sao chép"),  @"doc.on.doc"),
                        KbMakeButton(4, AACL(@"Cắt"),       @"scissors"),
                        KbMakeButton(5, AACL(@"Dán"),       @"doc.on.clipboard"),
                        KbMakeButton(8, AACL(@"Ẩn phím"),   @"keyboard.chevron.compact.down") ];
    UIStackView *sv = [[UIStackView alloc] initWithArrangedSubviews:items];
    sv.axis = UILayoutConstraintAxisHorizontal;
    sv.distribution = UIStackViewDistributionFillEqually;
    sv.alignment = UIStackViewAlignmentFill;
    sv.spacing = 0;
    return sv;
}

static void KbCollectItems(UIView *root, UIView *dock, NSArray *skips, int depth, NSMutableArray *out) {
    if (depth > 6) return;
    for (UIView *v in root.subviews) {
        if ([skips indexOfObjectIdenticalTo:v] != NSNotFound || v.hidden || v.alpha < 0.05) continue;
        CGRect f = [dock convertRect:v.bounds fromView:v];
        BOOL small = f.size.width >= 14 && f.size.width <= 110 && f.size.height >= 14 && f.size.height <= 110;
        NSString *cn = NSStringFromClass(v.class);
        BOOL img = [v isKindOfClass:UIImageView.class];
        BOOL kind = img || [v isKindOfClass:UIControl.class] ||
                    [cn containsString:@"Button"] || [cn containsString:@"DockItem"] || [cn containsString:@"Globe"];
        if (small && kind) [out addObject:@{ @"r": [NSValue valueWithCGRect:f], @"img": @(img), @"v": v }];
        KbCollectItems(v, dock, skips, depth + 1, out);
    }
}

static NSArray *KbDockSkips(UIView *dock) {
    NSMutableArray *a = [NSMutableArray new];
    id o;
    if ((o = objc_getAssociatedObject(dock, kKbBarView))) [a addObject:o];
    if ((o = objc_getAssociatedObject(dock, kKbClipBtn))) [a addObject:o];
    if ((o = objc_getAssociatedObject(dock, kKbLogBtn)))  [a addObject:o];
    return a;
}

@interface AACDockIcon : UIControl
@property (nonatomic, strong) UIImageView *iv;
@property (nonatomic, copy) NSString *sym;
@property (nonatomic, copy) NSString *symAlt;
@property (nonatomic, assign) CGSize glyph;
@property (nonatomic, assign) NSInteger styleCode;
@end
@implementation AACDockIcon
- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        _iv = [UIImageView new];
        _iv.contentMode = UIViewContentModeScaleAspectFit;
        _iv.userInteractionEnabled = NO;
        self.backgroundColor = UIColor.clearColor;
        [self addSubview:_iv];
    }
    return self;
}
- (void)setHighlighted:(BOOL)h {
    [super setHighlighted:h];
    self.iv.alpha = h ? 0.35 : 1.0;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    CGSize g = self.glyph, b = self.bounds.size;
    self.iv.frame = CGRectMake((b.width - g.width) / 2.0, (b.height - g.height) / 2.0, g.width, g.height);
}
@end

static AACDockIcon *KbMakeDockIcon(NSInteger tag, NSString *sym, NSString *alt, NSString *label) {
    AACDockIcon *ic = [[AACDockIcon alloc] initWithFrame:CGRectMake(0, 0, 44, 44)];
    ic.tag = tag;
    ic.sym = sym;
    ic.symAlt = alt;
    ic.styleCode = -1;
    ic.accessibilityLabel = label;
    ic.isAccessibilityElement = YES;
    ic.accessibilityTraits = UIAccessibilityTraitButton;
    [ic addTarget:[AACKbActions shared] action:@selector(clip:) forControlEvents:UIControlEventTouchDown];
    return ic;
}

static void KbDockIconRender(AACDockIcon *ic, UIImage *globe, CGSize glyph) {
    UITraitCollection *tc = ic.traitCollection;
    BOOL dk = tc.userInterfaceStyle == UIUserInterfaceStyleDark;
    UIImageSymbolConfiguration *cfg = (globe.isSymbolImage && globe.symbolConfiguration) ? globe.symbolConfiguration : nil;
    BOOL acc = gMaster && gOn[AACIcon] && gColor[AACIcon];
    NSInteger code = (dk ? 1 : 0) | (cfg ? 2 : 0) | (acc ? 4 : 0) | ((NSInteger)lround(glyph.height * 4) << 3) |
                     ((NSInteger)lround(glyph.width * 4) << 13) | ((NSInteger)gVersion << 23);
    if (ic.iv.image && ic.styleCode == code) return;
    ic.styleCode = code;
    if (!cfg) cfg = [UIImageSymbolConfiguration configurationWithPointSize:MAX(14.0, glyph.height * 0.85) weight:UIImageSymbolWeightRegular];
    UIImage *im = [UIImage systemImageNamed:ic.sym withConfiguration:cfg] ?: [UIImage systemImageNamed:ic.symAlt withConfiguration:cfg];
    if (!im) return;
    gTintBypass = YES;
    UIColor *col = acc ? KbStateColor(2, dk, tc) : KbStateColor(3, dk, tc);
    UIImage *o = [[im imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] imageWithTintColor:col
                                                                                     renderingMode:UIImageRenderingModeAlwaysOriginal];
    gTintBypass = NO;
    if (!o) return;
    objc_setAssociatedObject(o, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(o, kKbImg, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    ic.iv.image = o;
}

static CGFloat KbClipPlace(UIView *dock) {
    AACDockIcon *ky = objc_getAssociatedObject(dock, kKbClipBtn);
    AACDockIcon *cl = objc_getAssociatedObject(dock, kKbLogBtn);
    if (gClipOn && gCopyLogOn) gCopyLogOn = NO;
    if (!gClipOn && ky) { [ky removeFromSuperview]; objc_setAssociatedObject(dock, kKbClipBtn, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC); ky = nil; }
    if (!gCopyLogOn && cl) { [cl removeFromSuperview]; objc_setAssociatedObject(dock, kKbLogBtn, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC); cl = nil; }
    if (!gClipOn && !gCopyLogOn) return CGFLOAT_MAX;
    if (gClipOn && !ky) {
        ky = KbMakeDockIcon(20, @"list.clipboard", @"doc.on.clipboard", AACL(@"Kayoko — lịch sử bảng tạm"));
        objc_setAssociatedObject(dock, kKbClipBtn, ky, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    if (gCopyLogOn && !cl) {
        cl = KbMakeDockIcon(21, @"list.clipboard.fill", @"doc.on.clipboard.fill", AACL(@"CopyLog — thẻ bảng tạm"));
        objc_setAssociatedObject(dock, kKbLogBtn, cl, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    NSMutableArray<AACDockIcon *> *order = [NSMutableArray new];
    if (ky) [order addObject:ky];
    if (cl) [order addObject:cl];
    for (AACDockIcon *ic in order) if (ic.superview != dock) [dock addSubview:ic];
    CGRect b = dock.bounds;
    if (b.size.height < 20.0 || b.size.width < 200.0) { for (AACDockIcon *ic in order) ic.hidden = YES; return CGFLOAT_MAX; }

    NSMutableArray *items = [NSMutableArray new];
    KbCollectItems(dock, dock, KbDockSkips(dock), 0, items);
    CGFloat gx = CGFLOAT_MAX, gy = b.size.height / 2.0, gArea = CGFLOAT_MAX, rmin = CGFLOAT_MAX;
    CGRect gRect = CGRectZero;
    UIView *gView = nil;
    BOOL gImg = NO;
    for (NSDictionary *it in items) {
        CGRect f = [it[@"r"] CGRectValue];
        BOOL img = [it[@"img"] boolValue];
        CGFloat mx = CGRectGetMidX(f), area = f.size.width * f.size.height;
        if (mx >= b.size.width / 2.0) { rmin = MIN(rmin, CGRectGetMinX(f)); continue; }
        BOOL farther = mx > gx + 6.0;
        BOOL nearer  = mx < gx - 6.0;
        BOOL better  = nearer || (!farther && ((img && !gImg) || (img == gImg && area < gArea)));
        if (gx == CGFLOAT_MAX || better) { gx = mx; gy = CGRectGetMidY(f); gArea = area; gImg = img; gRect = f; gView = it[@"v"]; }
    }
    CGSize glyph = CGSizeMake(24, 24);
    if (gImg && gRect.size.width >= 12 && gRect.size.height >= 12)
        glyph = CGSizeMake(MIN(36.0, gRect.size.width), MIN(36.0, gRect.size.height));
    else if (gx < CGFLOAT_MAX) {
        CGFloat d = MAX(18.0, MIN(28.0, MIN(gRect.size.width, gRect.size.height) * 0.55));
        glyph = CGSizeMake(d, d);
    }
    UIImage *globe = [gView isKindOfClass:UIImageView.class] ? ((UIImageView *)gView).image : nil;
    CGFloat hit = MAX(44.0, glyph.height + 16.0);
    CGFloat cx = gx < CGFLOAT_MAX ? b.size.width - gx : b.size.width - 16.0 - hit / 2.0;
    if (rmin < CGFLOAT_MAX && rmin < cx + hit / 2.0) cx = rmin - 4.0 - hit / 2.0;
    CGFloat step = MAX(hit, glyph.width + 28.0);
    CGFloat minX = CGFLOAT_MAX;
    for (NSUInteger i = 0; i < order.count; i++) {
        AACDockIcon *ic = order[i];
        CGFloat x = cx - step * (CGFloat)i;
        if (x - hit / 2.0 < b.size.width / 2.0) { ic.hidden = YES; continue; }
        ic.hidden = NO;
        ic.frame = CGRectMake(x - hit / 2.0, gy - hit / 2.0, hit, hit);
        ic.glyph = glyph;
        [ic setNeedsLayout];
        KbDockIconRender(ic, globe, glyph);
        [dock bringSubviewToFront:ic];
        minX = MIN(minX, CGRectGetMinX(ic.frame));
    }
    return minX;
}

static void KbBarPlace(UIView *dock, CGFloat clipMinX) {
    UIStackView *bar = objc_getAssociatedObject(dock, kKbBarView);
    if (!gKbBarOn) {
        if (bar) { [bar removeFromSuperview]; objc_setAssociatedObject(dock, kKbBarView, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC); }
        return;
    }
    if (!bar) {
        bar = KbMakeBar();
        objc_setAssociatedObject(dock, kKbBarView, bar, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        KbBarUpdateStatesSoon();
    }
    if (bar.superview != dock) [dock addSubview:bar];
    CGRect b = dock.bounds;
    if (b.size.height < 20.0) { bar.hidden = YES; return; }

    NSMutableArray *items = [NSMutableArray new];
    KbCollectItems(dock, dock, KbDockSkips(dock), 0, items);
    CGFloat cy = b.size.height / 2.0, left = 64.0, right = b.size.width - 12.0;
    CGFloat bestX = CGFLOAT_MAX, bestArea = CGFLOAT_MAX, rmin = CGFLOAT_MAX;
    BOOL bestImg = NO;
    for (NSDictionary *it in items) {
        CGRect f = [it[@"r"] CGRectValue];
        BOOL img = [it[@"img"] boolValue];
        CGFloat mx = CGRectGetMidX(f), area = f.size.width * f.size.height;
        if (mx >= b.size.width / 2.0) { rmin = MIN(rmin, CGRectGetMinX(f)); continue; }
        BOOL farther = mx > bestX + 6.0;
        BOOL nearer  = mx < bestX - 6.0;
        BOOL better  = nearer || (!farther && ((img && !bestImg) || (img == bestImg && area < bestArea)));
        if (bestX == CGFLOAT_MAX || better) {
            bestX = mx; bestArea = area; bestImg = img;
            cy = CGRectGetMidY(f);
            left = CGRectGetMaxX(f) + 8.0;
        }
    }
    if (rmin < CGFLOAT_MAX) right = rmin - 8.0;
    if (clipMinX < CGFLOAT_MAX) right = MIN(right, clipMinX - 6.0);
    CGFloat w = MIN(right - left, 340.0);
    if (w < 150.0) { bar.hidden = YES; return; }
    bar.hidden = NO;
    CGFloat h = 34.0;
    CGFloat cx = (left + right) / 2.0;
    bar.frame = CGRectMake(cx - w / 2.0, cy - h / 2.0, w, h);
    [dock bringSubviewToFront:bar];
}

KEY(kKbTopL) KEY(kKbTopR) KEY(kKbTopOrig) KEY(kKbTopTry)
static NSHashTable *gTops;
static BOOL gTopHooked;
static void (*orig_topLayout)(id, SEL);

static UIImage *KbCenteredSymbol(NSString *name, CGFloat pt) {
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:pt weight:UIImageSymbolWeightRegular];
    UIImage *img = [UIImage systemImageNamed:name withConfiguration:cfg];
    if (!img || !img.CGImage) return img;
    CGFloat scale = UIScreen.mainScreen.scale;
    size_t w = (size_t)ceil(img.size.width * scale), h = (size_t)ceil(img.size.height * scale);
    if (w == 0 || h == 0) return img;
    uint8_t *buf = calloc(w * h, 1);
    CGContextRef ctx = CGBitmapContextCreate(buf, w, h, 8, w, NULL, (CGBitmapInfo)kCGImageAlphaOnly);
    if (!ctx) { free(buf); return img; }
    CGContextDrawImage(ctx, CGRectMake(0, 0, w, h), img.CGImage);
    size_t minX = w, maxX = 0, minY = h, maxY = 0;
    for (size_t y = 0; y < h; y++)
        for (size_t x = 0; x < w; x++)
            if (buf[y * w + x] > 20) {
                if (x < minX) minX = x; if (x > maxX) maxX = x;
                if (y < minY) minY = y; if (y > maxY) maxY = y;
            }
    CGContextRelease(ctx); free(buf);
    if (maxX < minX || maxY < minY) return img;
    CGFloat cx = ((CGFloat)(minX + maxX + 1) / 2.0) / scale;
    CGFloat cy = ((CGFloat)(minY + maxY + 1) / 2.0) / scale;
    CGFloat S = ceil(pt * 1.8);
    UIGraphicsImageRendererFormat *fmt = [UIGraphicsImageRendererFormat preferredFormat];
    fmt.scale = scale; fmt.opaque = NO;
    UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(S, S) format:fmt];
    UIImage *out = [r imageWithActions:^(UIGraphicsImageRendererContext *c) {
        [[img imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] drawAtPoint:CGPointMake(S / 2.0 - cx, S / 2.0 - cy)];
    }];
    return [out imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
}

static UIStackView *KbMakeGroup(NSArray<NSNumber *> *tags) {
    NSMutableArray *bs = [NSMutableArray new];
    for (NSNumber *n in tags) {
        switch (n.integerValue) {
            case 0:  [bs addObject:KbMakeButton(0,  AACL(@"Hoàn tác"), @"arrow.uturn.backward")]; break;
            case 1:  [bs addObject:KbMakeButton(1,  AACL(@"Làm lại"),  @"arrow.uturn.forward")]; break;
            case 5:  [bs addObject:KbMakeButton(5,  AACL(@"Dán"),      @"doc.on.clipboard")]; break;
            case 9:  [bs addObject:KbMakeButton(9,  @"B",        @"bold")]; break;
            case 10: [bs addObject:KbMakeButton(10, @"I",        @"italic")]; break;
            case 11: [bs addObject:KbMakeButton(11, @"U",        @"underline")]; break;
        }
    }
    NSDictionary *syms = @{ @0: @"arrow.uturn.backward", @1: @"arrow.uturn.forward", @5: @"doc.on.clipboard",
                            @9: @"bold", @10: @"italic", @11: @"underline" };
    for (UIButton *b in bs) {
        UIImage *ci = KbCenteredSymbol(syms[@(b.tag)], 20);
        if (ci) {
            [b setImage:ci forState:UIControlStateNormal];
            b.imageView.contentMode = UIViewContentModeCenter;
            objc_setAssociatedObject(b, kKbBase, ci, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            objc_setAssociatedObject(b, kKbStyle, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            KbStyleButton(b, 0);
        }
    }
    UIStackView *sv = [[UIStackView alloc] initWithArrangedSubviews:bs];
    sv.axis = UILayoutConstraintAxisHorizontal;
    sv.distribution = UIStackViewDistributionFillEqually;
    sv.alignment = UIStackViewAlignmentFill;
    sv.spacing = 0;
    return sv;
}

static void KbLabelMids(UIView *root, UIView *P, UIView *skipA, UIView *skipB, int depth, CGFloat *sum, int *cnt) {
    if (depth > 7) return;
    for (UIView *v in root.subviews) {
        if (v == skipA || v == skipB || v.hidden || v.alpha < 0.05) continue;
        if ([v isKindOfClass:UILabel.class] && ((UILabel *)v).text.length) {
            CGRect f = [P convertRect:v.bounds fromView:v];
            *sum += CGRectGetMidY(f); (*cnt)++;
        }
        KbLabelMids(v, P, skipA, skipB, depth + 1, sum, cnt);
    }
}

static void KbTextLayerMids(CALayer *root, CALayer *P, CALayer *skipA, CALayer *skipB, int depth, CGFloat *sum, int *cnt) {
    if (depth > 8) return;
    for (CALayer *l in root.sublayers) {
        if (l == skipA || l == skipB || l.hidden || l.opacity < 0.05) continue;
        if ([l isKindOfClass:CATextLayer.class] && ((CATextLayer *)l).string) {
            CGRect f = [P convertRect:l.bounds fromLayer:l];
            *sum += CGRectGetMidY(f); (*cnt)++;
        }
        KbTextLayerMids(l, P, skipA, skipB, depth + 1, sum, cnt);
    }
}

static void KbSeparatorMids(UIView *root, UIView *P, UIView *skipA, UIView *skipB, int depth, CGFloat *sum, int *cnt) {
    if (depth > 7) return;
    for (UIView *v in root.subviews) {
        if (v == skipA || v == skipB || v.hidden || v.alpha < 0.05) continue;
        CGRect f = [P convertRect:v.bounds fromView:v];
        if (f.size.width > 0 && f.size.width <= 2.5 && f.size.height >= 12 && f.size.height <= 45) {
            *sum += CGRectGetMidY(f); (*cnt)++;
            continue;
        }
        KbSeparatorMids(v, P, skipA, skipB, depth + 1, sum, cnt);
    }
}

static void KbSeparatorLayerMids(CALayer *root, CALayer *P, CALayer *skipA, CALayer *skipB, int depth, CGFloat *sum, int *cnt) {
    if (depth > 8) return;
    for (CALayer *l in root.sublayers) {
        if (l == skipA || l == skipB || l.hidden || l.opacity < 0.05) continue;
        CGRect f = [P convertRect:l.bounds fromLayer:l];
        if (f.size.width > 0 && f.size.width <= 2.5 && f.size.height >= 12 && f.size.height <= 45) {
            *sum += CGRectGetMidY(f); (*cnt)++;
            continue;
        }
        KbSeparatorLayerMids(l, P, skipA, skipB, depth + 1, sum, cnt);
    }
}

static void KbTopPlace(UIView *P) {
    UIStackView *L = objc_getAssociatedObject(P, kKbTopL);
    UIStackView *R = objc_getAssociatedObject(P, kKbTopR);
    BOOL on = gKbBarOn && gKbTopOn;
    if (!on) {
        if (L || R) {
            [L removeFromSuperview]; [R removeFromSuperview];
            objc_setAssociatedObject(P, kKbTopL, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            objc_setAssociatedObject(P, kKbTopR, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            for (UIView *sv in P.subviews) {
                NSValue *o = objc_getAssociatedObject(sv, kKbTopOrig);
                if (o) { sv.frame = o.CGRectValue; objc_setAssociatedObject(sv, kKbTopOrig, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC); }
            }
            [P setNeedsLayout];
        }
        return;
    }
    if (!L) { L = KbMakeGroup(@[@0, @1, @5]);    objc_setAssociatedObject(P, kKbTopL, L, OBJC_ASSOCIATION_RETAIN_NONATOMIC); KbBarUpdateStatesSoon(); }
    if (!R) { R = KbMakeGroup(@[@9, @10, @11]);  objc_setAssociatedObject(P, kKbTopR, R, OBJC_ASSOCIATION_RETAIN_NONATOMIC); }
    if (L.superview != P) [P addSubview:L];
    if (R.superview != P) [P addSubview:R];
    CGRect pb = P.bounds;
    CGFloat bw = 36.0, gw = bw * 3.0, h = MIN(pb.size.height, 36.0);
    CGFloat sum = 0; int cnt = 0;
    KbSeparatorMids(P, P, L, R, 0, &sum, &cnt);
    if (!cnt) KbSeparatorLayerMids(P.layer, P.layer, L.layer, R.layer, 0, &sum, &cnt);
    if (!cnt) KbLabelMids(P, P, L, R, 0, &sum, &cnt);
    if (!cnt) KbTextLayerMids(P.layer, P.layer, L.layer, R.layer, 0, &sum, &cnt);
    CGFloat cy = pb.size.height / 2.0;
    if (cnt) cy = sum / cnt;
    else {
        for (UIView *sv in P.subviews) {
            if (sv == L || sv == R || sv.hidden) continue;
            NSValue *o = objc_getAssociatedObject(sv, kKbTopOrig);
            CGRect f = o ? o.CGRectValue : sv.frame;
            if (f.size.width >= pb.size.width * 0.8 && f.size.height >= 20) { cy = CGRectGetMidY(f) + 3.0; break; }
        }
    }
    static const CGFloat kTopNudge = 0.0;
    CGFloat cc = cy - kTopNudge;
    h = MAX(24.0, MIN(h, 2.0 * cc));
    CGFloat y = cc - h / 2.0;
    L.frame = CGRectMake(6.0, y, gw, h);
    R.frame = CGRectMake(pb.size.width - gw - 6.0, y, gw, h);
    CGFloat inset = gw + 10.0;
    for (UIView *sv in P.subviews) {
        if (sv == L || sv == R || sv.hidden) continue;
        if (sv.frame.size.width >= pb.size.width * 0.8) {
            if (!objc_getAssociatedObject(sv, kKbTopOrig))
                objc_setAssociatedObject(sv, kKbTopOrig, [NSValue valueWithCGRect:sv.frame], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            sv.frame = CGRectMake(inset, sv.frame.origin.y, pb.size.width - 2 * inset, sv.frame.size.height);
        }
    }
    [P bringSubviewToFront:L]; [P bringSubviewToFront:R];
    L.userInteractionEnabled = YES; R.userInteractionEnabled = YES;
    int up = 0;
    for (UIView *a = P; a && up < 8; a = a.superview, up++) a.userInteractionEnabled = YES;
}

static UIView *(*orig_topHit)(id, SEL, CGPoint, UIEvent *);
static UIView *new_topHit(id self, SEL _cmd, CGPoint pt, UIEvent *ev) {
    @try {
        UIView *P = (UIView *)self;
        const void *keys[2] = { kKbTopL, kKbTopR };
        for (int i = 0; i < 2; i++) {
            UIStackView *g = objc_getAssociatedObject(P, keys[i]);
            if (g && g.superview == P && !g.hidden && CGRectContainsPoint(g.frame, pt)) {
                UIView *h = [g hitTest:[g convertPoint:pt fromView:P] withEvent:ev];
                if (h) return h;
            }
        }
    } @catch (__unused id x) {}
    return orig_topHit ? orig_topHit(self, _cmd, pt, ev) : nil;
}

static void new_topLayout(id self, SEL _cmd) {
    if (orig_topLayout) orig_topLayout(self, _cmd);
    @try { KbTopPlace((UIView *)self); } @catch (__unused id x) {}
}

static UIView *KbFindPrediction(UIView *v, UIView *dock, int depth) {
    if (depth > 8) return nil;
    for (UIView *c in v.subviews) {
        NSString *cn = NSStringFromClass(c.class);
        if ([cn containsString:@"Prediction"] && ![cn containsString:@"Controller"] &&
            c.bounds.size.width >= dock.bounds.size.width * 0.6 && c.bounds.size.height >= 20 && c.bounds.size.height <= 90) return c;
        UIView *r = KbFindPrediction(c, dock, depth + 1);
        if (r) return r;
    }
    return nil;
}

static UIView *KbFindTop(UIView *dock) {
    UIView *a = dock.superview;
    for (int i = 0; a && i < 8; i++, a = a.superview) {
        UIView *p = KbFindPrediction(a, dock, 0);
        if (p) return p;
    }
    return nil;
}

static void KbBarRefreshAll(void) {
    for (UIView *d in [gDocks allObjects]) [d setNeedsLayout];
    for (UIView *t in [gTops allObjects]) { KbTopPlace(t); [t setNeedsLayout]; }
}

static void (*orig_dockLayout)(id, SEL);
static void new_dockLayout(id self, SEL _cmd) {
    if (orig_dockLayout) orig_dockLayout(self, _cmd);
    @try {
        UIView *dock = (UIView *)self;
        if (!gDocks) gDocks = [NSHashTable weakObjectsHashTable];
        [gDocks addObject:dock];
        CGFloat clipX = KbClipPlace(dock);
        if (gKbBarOn && gKbTopOn) {
            UIView *P = KbFindTop(dock);
            if (P) {
                UIStackView *old = objc_getAssociatedObject(dock, kKbBarView);
                if (old) { [old removeFromSuperview]; objc_setAssociatedObject(dock, kKbBarView, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC); }
                if (!gTops) gTops = [NSHashTable weakObjectsHashTable];
                [gTops addObject:P];
                if (!gTopHooked && P.class != UIView.class) {
                    gTopHooked = YES;
                    MSHookMessageEx(P.class, @selector(layoutSubviews), (IMP)new_topLayout, (IMP *)&orig_topLayout);
                    MSHookMessageEx(P.class, @selector(hitTest:withEvent:), (IMP)new_topHit, (IMP *)&orig_topHit);
                }
                KbTopPlace(P);
                return;
            }
            NSNumber *tr = objc_getAssociatedObject(dock, kKbTopTry);
            if (tr.intValue < 4) {
                objc_setAssociatedObject(dock, kKbTopTry, @(tr.intValue + 1), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                __weak UIView *wd = dock;
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [wd setNeedsLayout]; });
            }
        }
        KbBarPlace(dock, clipX);
    } @catch (__unused id x) {}
}

static void (*orig_winSend)(id, SEL, UIEvent *);
static __weak UITouch *gSwallow;
static CFAbsoluteTime gLastTouch;

static UIButton *KbTopButtonAt(UITouch *t) {
    if (!(gKbBarOn && gKbTopOn) || !t.window) return nil;
    const void *keys[2] = { kKbTopL, kKbTopR };
    for (UIView *P in [gTops allObjects]) {
        if (P.window != t.window || P.hidden) continue;
        for (int i = 0; i < 2; i++) {
            UIStackView *g = objc_getAssociatedObject(P, keys[i]);
            if (!g || g.hidden || g.superview != P) continue;
            CGPoint pt = [t locationInView:g];
            if (![g pointInside:pt withEvent:nil]) continue;
            for (UIView *b in g.arrangedSubviews)
                if ([b isKindOfClass:UIButton.class] && CGRectContainsPoint(b.frame, pt)) return (UIButton *)b;
        }
    }
    return nil;
}

static void new_winSend(id self, SEL _cmd, UIEvent *event) {
    @try { if (gTouchOn) AACTouchHandle((UIWindow *)self, event); } @catch (__unused id x) {}
    @try { AACTriggerHandle((UIWindow *)self, event); } @catch (__unused id x) {}
    @try {
        if (event.type == UIEventTypeTouches || event.type == UIEventTypePresses) gLastTouch = CFAbsoluteTimeGetCurrent();
        if (event.type == UIEventTypeTouches) ClipOutsideTouch((UIWindow *)self, event);
        if (event.type == UIEventTypeTouches && gTops.count > 0) {
            NSSet *ts = event.allTouches;
            if (ts.count == 1) {
                UITouch *t = ts.anyObject;
                if (t == gSwallow) {
                    if (t.phase == UITouchPhaseEnded || t.phase == UITouchPhaseCancelled) gSwallow = nil;
                    return;
                }
                if (t.phase == UITouchPhaseBegan) {
                    UIButton *b = KbTopButtonAt(t);
                    if (b) { gSwallow = t; [[AACKbActions shared] tap:b]; return; }
                }
            }
        }
    } @catch (__unused id x) {}
    if (orig_winSend) orig_winSend(self, _cmd, event);
}

static void InstallDockBar(void) {
    MSHookMessageEx(UIWindow.class, @selector(sendEvent:), (IMP)new_winSend, (IMP *)&orig_winSend);
    Class c = NSClassFromString(@"UIKeyboardDockView");
    if (!c) {
        unsigned int n = 0;
        Class *list = objc_copyClassList(&n);
        for (unsigned int i = 0; i < n; i++) {
            const char *nm = class_getName(list[i]);
            if (nm && strstr(nm, "KeyboardDock") && class_getSuperclass(list[i]) &&
                [list[i] isSubclassOfClass:UIView.class] && (!c || strlen(nm) < strlen(class_getName(c)))) c = list[i];
        }
        free(list);
    }
    if (!c) return;
    MSHookMessageEx(c, @selector(layoutSubviews), (IMP)new_dockLayout, (IMP *)&orig_dockLayout);
}

static BOOL gPbHas;
static CGRect gKbEnd;
static CFAbsoluteTime gPbChecked;
static NSTimer *gKbTimer;
static BOOL gKbUpdPending;

static void KbPbRefresh(BOOL force) {
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (!force && now - gPbChecked < 2.0) return;
    gPbChecked = now;
    @try {
        UIPasteboard *pb = UIPasteboard.generalPasteboard;
        gPbHas = pb.hasStrings || pb.hasImages || pb.hasURLs;
    } @catch (__unused id x) {}
}

static BOOL KbAttrsHas(NSDictionary *a, NSInteger tag) {
    if (![a isKindOfClass:NSDictionary.class]) return NO;
    if (tag == 11) {
        id u = a[NSUnderlineStyleAttributeName];
        return [u respondsToSelector:@selector(integerValue)] && [u integerValue] != 0;
    }
    UIFont *f = a[NSFontAttributeName];
    if (![f isKindOfClass:UIFont.class]) return NO;
    UIFontDescriptorSymbolicTraits tr = f.fontDescriptor.symbolicTraits;
    return (tr & (tag == 9 ? UIFontDescriptorTraitBold : UIFontDescriptorTraitItalic)) != 0;
}

static BOOL KbFmtOn(UIResponder *fr, NSInteger tag) {
    NSAttributedString *as = nil;
    NSDictionary *typing = nil;
    NSRange sel = NSMakeRange(NSNotFound, 0);
    if ([fr isKindOfClass:UITextView.class]) {
        UITextView *tv = (UITextView *)fr;
        if (!tv.allowsEditingTextAttributes) return NO;
        as = tv.attributedText;
        typing = tv.typingAttributes;
        sel = tv.selectedRange;
    } else if ([fr isKindOfClass:UITextField.class]) {
        UITextField *tf = (UITextField *)fr;
        if (!tf.allowsEditingTextAttributes) return NO;
        as = tf.attributedText;
        typing = tf.typingAttributes;
        UITextRange *r = tf.selectedTextRange;
        if (r) {
            NSInteger a = [tf offsetFromPosition:tf.beginningOfDocument toPosition:r.start];
            NSInteger n = [tf offsetFromPosition:r.start toPosition:r.end];
            if (a >= 0 && n >= 0) sel = NSMakeRange((NSUInteger)a, (NSUInteger)n);
        }
    } else {
        return NO;
    }
    if (as && sel.location != NSNotFound && sel.length > 0 && NSMaxRange(sel) <= as.length) {
        __block BOOL all = YES;
        [as enumerateAttributesInRange:sel options:0 usingBlock:^(NSDictionary *attrs, NSRange r, BOOL *stop) {
            if (!KbAttrsHas(attrs, tag)) { all = NO; *stop = YES; }
        }];
        return all;
    }
    return KbAttrsHas(typing, tag);
}

static int KbFmtState(UIResponder *fr, NSInteger tag) {
    if (!fr) return 1;
    if (KbFmtOn(fr, tag)) return 2;
    SEL s = NSSelectorFromString(tag == 9 ? @"toggleBoldface:" : (tag == 10 ? @"toggleItalics:" : @"toggleUnderline:"));
    BOOL can = NO;
    @try { can = [fr targetForAction:s withSender:nil] != nil; } @catch (__unused id x) {}
    return can ? 0 : 1;
}

static void KbTimerStop(void) {
    [gKbTimer invalidate];
    gKbTimer = nil;
}

static void KbBarUpdateStates(void);
static void KbTimerStart(void) {
    if (gKbTimer || !gKbBarOn) return;
    gKbTimer = [NSTimer timerWithTimeInterval:0.5 repeats:YES block:^(NSTimer *t) {
        KbPbRefresh(NO);
        KbBarUpdateStates();
    }];
    [NSRunLoop.mainRunLoop addTimer:gKbTimer forMode:NSRunLoopCommonModes];
}

static void KbBarUpdateStates(void) {
    if (!OnMain()) return;
    if (!gKbBarOn || CGRectIsEmpty(gKbEnd)) { KbTimerStop(); return; }
    NSMutableArray<UIStackView *> *groups = [NSMutableArray new];
    for (UIView *d in [gDocks allObjects]) {
        UIStackView *s = objc_getAssociatedObject(d, kKbBarView);
        if (s && s.window && !s.hidden) [groups addObject:s];
    }
    const void *keys[2] = { kKbTopL, kKbTopR };
    for (UIView *t in [gTops allObjects]) {
        for (int i = 0; i < 2; i++) {
            UIStackView *s = objc_getAssociatedObject(t, keys[i]);
            if (s && s.window && !s.hidden) [groups addObject:s];
        }
    }
    if (!groups.count) { KbTimerStop(); return; }
    KbTimerStart();
    @try {
        UIResponder *fr = KbFirstResponder();
        if (![fr conformsToProtocol:@protocol(UIKeyInput)]) fr = nil;
        KbUndoTrack(fr);
        BOOL hasText = NO, hasSel = NO, editable = fr != nil;
        if (fr) {
            hasText = [(id<UIKeyInput>)fr hasText];
            if ([fr conformsToProtocol:@protocol(UITextInput)]) {
                UITextRange *r = ((id<UITextInput>)fr).selectedTextRange;
                hasSel = r && !r.isEmpty;
            }
            if ([fr isKindOfClass:UITextView.class]) editable = ((UITextView *)fr).isEditable;
        }
        BOOL canU = KbCanUndoRedo(fr, NO), canR = KbCanUndoRedo(fr, YES);
        for (UIStackView *g in groups) {
            for (UIView *v in g.arrangedSubviews) {
                if (![v isKindOfClass:UIButton.class]) continue;
                UIButton *b = (UIButton *)v;
                int st = 0;
                switch (b.tag) {
                    case 0:  st = canU ? 0 : 1; break;
                    case 1:  st = canR ? 0 : 1; break;
                    case 2: case 3: case 6: case 7: st = hasText ? 0 : 1; break;
                    case 4:  st = (hasSel && editable) ? 0 : 1; break;
                    case 5:  st = (fr && editable && gPbHas) ? 0 : 1; break;
                    case 9: case 10: case 11: st = KbFmtState(fr, b.tag); break;
                    default: st = 0; break;
                }
                KbStyleButton(b, st);
            }
        }
    } @catch (__unused id x) {}
}

static void KbBarUpdateStatesSoon(void) {
    if (gKbUpdPending) return;
    gKbUpdPending = YES;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.08 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        gKbUpdPending = NO;
        KbBarUpdateStates();
    });
}

static NSMutableArray<NSMutableDictionary *> *gClip;
static BOOL gClipLoaded;
static NSInteger gClipLastCount = -1;
static BOOL gClipWriting;
static NSCache *gClipImgs;
static const NSUInteger kClipMax = 200;

static NSString *ClipDir(void) {
    static NSString *dir;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSString *base = NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES).firstObject ?: NSTemporaryDirectory();
        dir = [base stringByAppendingPathComponent:@"AACClip"];
        [NSFileManager.defaultManager createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
    });
    return dir;
}

static NSURL *ClipFileURL(void) {
    return [NSURL fileURLWithPath:[ClipDir() stringByAppendingPathComponent:@"history.plist"]];
}

static void ClipLoad(void) {
    if (gClipLoaded) return;
    gClipLoaded = YES;
    gClip = [NSMutableArray new];
    NSArray *a = [NSArray arrayWithContentsOfURL:ClipFileURL() error:nil];
    for (id o in a) {
        if (![o isKindOfClass:NSDictionary.class]) continue;
        NSDictionary *d = (NSDictionary *)o;
        if ([d[@"t"] isKindOfClass:NSString.class] || [d[@"img"] isKindOfClass:NSString.class]) [gClip addObject:[d mutableCopy]];
    }
}

static void ClipNotify(void);

static void ClipSaveSoon(void) {
    static BOOL pending;
    if (pending) return;
    pending = YES;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        pending = NO;
        NSMutableArray *copy = [NSMutableArray arrayWithCapacity:gClip.count];
        for (NSDictionary *o in gClip) [copy addObject:[o copy]];
        NSURL *url = ClipFileURL();
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{ [copy writeToURL:url error:nil]; });
    });
}

static void ClipDeleteFiles(NSDictionary *it) {
    NSString *n = it[@"img"];
    if (![n isKindOfClass:NSString.class] || !n.length) return;
    [NSFileManager.defaultManager removeItemAtPath:[ClipDir() stringByAppendingPathComponent:n] error:nil];
    [gClipImgs removeObjectForKey:n];
}

static void ClipTrim(void) {
    NSUInteger n = 0;
    NSMutableIndexSet *drop = [NSMutableIndexSet new];
    for (NSUInteger i = 0; i < gClip.count; i++) {
        if ([gClip[i][@"fav"] boolValue]) continue;
        if (++n > kClipMax) { [drop addIndex:i]; ClipDeleteFiles(gClip[i]); }
    }
    if (drop.count) [gClip removeObjectsAtIndexes:drop];
}

static void ClipInsertTop(NSMutableDictionary *it) {
    it[@"ts"] = @([NSDate date].timeIntervalSince1970);
    [gClip removeObjectIdenticalTo:it];
    [gClip insertObject:it atIndex:0];
    ClipTrim();
    ClipSaveSoon();
    ClipNotify();
}

static void ClipAddText(NSString *t) {
    if (![t isKindOfClass:NSString.class] || !t.length || t.length > 200000) return;
    if (![t stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet].length) return;
    ClipLoad();
    NSMutableDictionary *it = nil;
    for (NSMutableDictionary *o in gClip) {
        if ([o[@"t"] isEqual:t]) { it = o; break; }
    }
    if (!it) it = [@{ @"t": [t copy] } mutableCopy];
    ClipInsertTop(it);
}

static void ClipAddImage(UIImage *img) {
    if (!img || !gClipSaveImg) return;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
        UIImage *use = img;
        CGFloat sc = use.scale > 0 ? use.scale : 1;
        CGSize px = CGSizeMake(use.size.width * sc, use.size.height * sc);
        if (px.width < 1 || px.height < 1) return;
        CGFloat mx = MAX(px.width, px.height);
        if (mx > 2048) {
            CGFloat k = 2048 / mx;
            CGSize ns = CGSizeMake(floor(px.width * k), floor(px.height * k));
            UIGraphicsImageRendererFormat *fmt = [UIGraphicsImageRendererFormat preferredFormat];
            fmt.scale = 1;
            use = [[[UIGraphicsImageRenderer alloc] initWithSize:ns format:fmt] imageWithActions:^(UIGraphicsImageRendererContext *c) {
                [img drawInRect:CGRectMake(0, 0, ns.width, ns.height)];
            }];
            px = ns;
        }
        NSData *png = UIImagePNGRepresentation(use);
        if (!png.length || png.length > 16 * 1024 * 1024) return;
        unsigned char dg[CC_SHA256_DIGEST_LENGTH];
        CC_SHA256(png.bytes, (CC_LONG)png.length, dg);
        NSMutableString *hx = [NSMutableString new];
        for (int i = 0; i < 12; i++) [hx appendFormat:@"%02x", dg[i]];
        NSString *name = [hx stringByAppendingPathExtension:@"png"];
        NSString *path = [ClipDir() stringByAppendingPathComponent:name];
        if (![NSFileManager.defaultManager fileExistsAtPath:path]) [png writeToFile:path atomically:YES];
        dispatch_async(dispatch_get_main_queue(), ^{
            ClipLoad();
            NSMutableDictionary *it = nil;
            for (NSMutableDictionary *o in gClip) {
                if ([o[@"img"] isEqual:name]) { it = o; break; }
            }
            if (!it) it = [@{ @"img": name, @"w": @(px.width), @"h": @(px.height) } mutableCopy];
            ClipInsertTop(it);
        });
    });
}

// changeCount ngay sau lần chính ứng dụng này ghi vào bảng tạm. Chỉ đọc khi nội dung
// hiện tại là của chính ứng dụng → iOS không hiện hộp thoại "Cho phép dán".
static NSInteger gPbLocalCC = -2;
static BOOL gPbReading;

static void ClipCheckPasteboard(BOOL user) {
    if (!(gClipOn || gCopyLogOn) || !OnMain() || gClipWriting) return;
    @try {
        UIPasteboard *pb = UIPasteboard.generalPasteboard;
        NSInteger cc = pb.changeCount;
        if (cc == gClipLastCount) return;
        if (cc != gPbLocalCC) return;
        if (!user && CFAbsoluteTimeGetCurrent() - gLastTouch > 3.0) return;
        gClipLastCount = cc;
        gPbReading = YES;
        NSString *str = pb.hasStrings ? pb.string : nil;
        gPbReading = NO;
        if (str) { ClipAddText(str); return; }
        if (pb.hasURLs) {
            NSString *u = pb.URL.absoluteString;
            if (u.length) { ClipAddText(u); return; }
        }
        if (gClipSaveImg && pb.hasImages) ClipAddImage(pb.image);
    } @catch (__unused id x) {}
}

static void AACPbMarkLocal(UIPasteboard *pb) {
    @try {
        if (![pb.name isEqualToString:UIPasteboardNameGeneral]) return;
        gPbLocalCC = pb.changeCount;
    } @catch (__unused id x) {}
}

%hook UIPasteboard
- (void)setString:(NSString *)v { %orig; AACPbMarkLocal(self); }
- (void)setStrings:(NSArray *)v { %orig; AACPbMarkLocal(self); }
- (void)setURL:(NSURL *)v { %orig; AACPbMarkLocal(self); }
- (void)setURLs:(NSArray *)v { %orig; AACPbMarkLocal(self); }
- (void)setImage:(UIImage *)v { %orig; AACPbMarkLocal(self); }
- (void)setImages:(NSArray *)v { %orig; AACPbMarkLocal(self); }
- (void)setItems:(NSArray *)v { %orig; AACPbMarkLocal(self); }
- (void)addItems:(NSArray *)v { %orig; AACPbMarkLocal(self); }
- (void)setItems:(NSArray *)v options:(NSDictionary *)o { %orig; AACPbMarkLocal(self); }
- (void)setData:(NSData *)d forPasteboardType:(NSString *)t { %orig; AACPbMarkLocal(self); }
- (void)setValue:(id)v forPasteboardType:(NSString *)t { %orig; AACPbMarkLocal(self); }
- (void)setItemProviders:(NSArray *)v localOnly:(BOOL)l expirationDate:(NSDate *)e { %orig; AACPbMarkLocal(self); }
// Khi người dùng tự dán (đã được iOS cho phép), lưu luôn nội dung vào lịch sử mà không đọc thêm lần nào.
- (NSString *)string {
    NSString *r = %orig;
    if (gPbReading || gClipWriting || !(gClipOn || gCopyLogOn) || ![r isKindOfClass:NSString.class] || !r.length) return r;
    @try {
        if (![self.name isEqualToString:UIPasteboardNameGeneral]) return r;
        NSInteger cc = self.changeCount;
        NSString *copyR = [r copy];
        dispatch_async(dispatch_get_main_queue(), ^{
            if (cc == gClipLastCount) return;
            gClipLastCount = cc;
            ClipAddText(copyR);
        });
    } @catch (__unused id x) {}
    return r;
}
%end

static UIImage *ClipImageFull(NSDictionary *it) {
    NSString *n = it[@"img"];
    if (![n isKindOfClass:NSString.class] || !n.length) return nil;
    return [UIImage imageWithContentsOfFile:[ClipDir() stringByAppendingPathComponent:n]];
}

static UIImage *ClipDisplayImage(NSDictionary *it) {
    NSString *n = it[@"img"];
    if (![n isKindOfClass:NSString.class] || !n.length) return nil;
    if (!gClipImgs) { gClipImgs = [NSCache new]; gClipImgs.countLimit = 30; }
    UIImage *c = [gClipImgs objectForKey:n];
    if (c) return c;
    UIImage *im = ClipImageFull(it);
    if (!im) return nil;
    CGSize sz = im.size;
    CGFloat mx = MAX(sz.width, sz.height);
    UIImage *out = im;
    if (mx > 380) {
        CGFloat k = 380 / mx;
        CGSize ns = CGSizeMake(MAX(1.0, floor(sz.width * k)), MAX(1.0, floor(sz.height * k)));
        UIGraphicsImageRendererFormat *fmt = [UIGraphicsImageRendererFormat preferredFormat];
        out = [[[UIGraphicsImageRenderer alloc] initWithSize:ns format:fmt] imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
            [im drawInRect:CGRectMake(0, 0, ns.width, ns.height)];
        }];
    }
    if (out) {
        objc_setAssociatedObject(out, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(out, kKbImg, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [gClipImgs setObject:out forKey:n];
    }
    return out;
}

static NSString *ClipPreview(NSString *t) {
    NSString *s = t;
    if (s.length > 400) s = [s substringWithRange:[s rangeOfComposedCharacterSequencesForRange:NSMakeRange(0, 400)]];
    s = [[s componentsSeparatedByCharactersInSet:NSCharacterSet.newlineCharacterSet] componentsJoinedByString:@" "];
    s = [s stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
    return s.length ? s : AACL(@"(khoảng trắng)");
}

static NSString *ClipAgo(double ts) {
    if (ts <= 0) return @"";
    double d = [NSDate date].timeIntervalSince1970 - ts;
    if (d < 60) return AACL(@"Vừa xong");
    if (d < 3600) return [NSString stringWithFormat:AACL(@"%d phút trước"), (int)(d / 60)];
    if (d < 86400) return [NSString stringWithFormat:AACL(@"%d giờ trước"), (int)(d / 3600)];
    if (d < 86400 * 7) return [NSString stringWithFormat:AACL(@"%d ngày trước"), (int)(d / 86400)];
    static NSDateFormatter *f;
    if (!f) { f = [NSDateFormatter new]; f.dateFormat = @"dd/MM/yyyy"; }
    return [f stringFromDate:[NSDate dateWithTimeIntervalSince1970:ts]];
}

static NSString *ClipTimeShort(double ts) {
    if (ts <= 0) return @"";
    static NSDateFormatter *fT, *fD, *fY;
    if (!fT) {
        fT = [NSDateFormatter new]; fT.dateFormat = @"HH:mm";
        fD = [NSDateFormatter new]; fD.dateFormat = @"dd/MM";
        fY = [NSDateFormatter new]; fY.dateFormat = @"dd/MM/yy";
    }
    NSDate *d = [NSDate dateWithTimeIntervalSince1970:ts];
    NSCalendar *cal = NSCalendar.currentCalendar;
    if ([cal isDateInToday:d]) return [fT stringFromDate:d];
    if ([cal isDateInYesterday:d]) return AACL(@"Hôm qua");
    if ([cal component:NSCalendarUnitYear fromDate:d] == [cal component:NSCalendarUnitYear fromDate:[NSDate date]]) return [fD stringFromDate:d];
    return [fY stringFromDate:d];
}

__attribute__((unused)) static NSString *ClipTitle(NSDictionary *it) {
    NSString *t = it[@"t"];
    if (![t isKindOfClass:NSString.class]) return AACL(@"Hình ảnh");
    NSString *s = [t stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (s.length && s.length < 2048 && [s rangeOfCharacterFromSet:NSCharacterSet.whitespaceAndNewlineCharacterSet].location == NSNotFound) {
        NSURL *u = [NSURL URLWithString:s];
        if (u.scheme.length && u.host.length) {
            NSString *h = u.host;
            if ([h hasPrefix:@"www."]) h = [h substringFromIndex:4];
            return h;
        }
    }
    return AACL(@"Văn bản");
}

static void ClipRemove(NSMutableDictionary *it) {
    ClipDeleteFiles(it);
    [gClip removeObjectIdenticalTo:it];
    ClipSaveSoon();
    ClipNotify();
}

static void ClipToggleFav(NSMutableDictionary *it) {
    it[@"fav"] = @(![it[@"fav"] boolValue]);
    ClipSaveSoon();
    ClipNotify();
}

static void ClipClear(int mode) {
    ClipLoad();
    NSMutableIndexSet *drop = [NSMutableIndexSet new];
    for (NSUInteger i = 0; i < gClip.count; i++) {
        BOOL fav = [gClip[i][@"fav"] boolValue];
        if (mode == 1 || (mode == 0 && !fav) || (mode == 2 && fav)) { [drop addIndex:i]; ClipDeleteFiles(gClip[i]); }
    }
    [gClip removeObjectsAtIndexes:drop];
    ClipSaveSoon();
    ClipNotify();
}

static void ClipWritePasteboard(NSDictionary *it) {
    gClipWriting = YES;
    @try {
        UIPasteboard *pb = UIPasteboard.generalPasteboard;
        NSString *t = it[@"t"];
        if ([t isKindOfClass:NSString.class]) pb.string = t;
        else {
            UIImage *im = ClipImageFull(it);
            if (im) pb.image = im;
        }
        gClipLastCount = pb.changeCount;
        gPbLocalCC = gClipLastCount;
    } @catch (__unused id x) {}
    gClipWriting = NO;
}

static UIImage *AACGlyph(NSString *name, CGFloat pt, UIImageSymbolWeight w, UIColor *c) {
    UIImage *im = [UIImage systemImageNamed:name withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:pt weight:w]];
    if (!im) return nil;
    gTintBypass = YES;
    UIImage *o = [im imageWithTintColor:c renderingMode:UIImageRenderingModeAlwaysOriginal];
    gTintBypass = NO;
    if (o) {
        objc_setAssociatedObject(o, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(o, kKbImg, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return o;
}

@interface AACClipWindow : UIWindow
@property (nonatomic, assign) CGRect panelRect;
@end
@implementation AACClipWindow
- (BOOL)_canAffectStatusBarAppearance { return NO; }
- (BOOL)pointInside:(CGPoint)p withEvent:(UIEvent *)e { return CGRectContainsPoint(self.panelRect, p); }
@end

@interface AACClipRootVC : UIViewController
@end
@implementation AACClipRootVC
- (BOOL)prefersStatusBarHidden { return gHideSB; }
- (void)viewDidLoad { [super viewDidLoad]; self.view.backgroundColor = UIColor.clearColor; }
@end

@class AACPanelVC;
static AACPanelVC *gClipVC;
static AACClipWindow *gClipWin;
static int gClipKind;
static __weak UIResponder *gClipTarget;
static __weak UIWindow *gClipTargetWin;

// Ép dán: chèn thẳng nội dung vào ô nhập (không qua hộp thoại "Cho phép dán" của iOS).
static void ClipPasteInto(NSDictionary *it) {
    UIResponder *fr = gClipTarget ?: KbFirstResponder();
    @try {
        if (fr && !fr.isFirstResponder && fr.canBecomeFirstResponder) [fr becomeFirstResponder];
        NSString *t = it[@"t"];
        if ([t isKindOfClass:NSString.class] && [fr conformsToProtocol:@protocol(UITextInput)]) {
            id<UITextInput> ti = (id<UITextInput>)fr;
            UITextRange *sel = ti.selectedTextRange;
            if (sel && [fr respondsToSelector:@selector(replaceRange:withText:)]) [ti replaceRange:sel withText:t];
            else [ti insertText:t];
        } else if ([t isKindOfClass:NSString.class] && [fr conformsToProtocol:@protocol(UIKeyInput)]) {
            [(id<UIKeyInput>)fr insertText:t];
        } else {
            // Ảnh: nội dung vừa do chính ứng dụng ghi vào bảng tạm nên iOS không hỏi.
            if (![UIApplication.sharedApplication sendAction:@selector(paste:) to:fr from:nil forEvent:nil])
                [UIApplication.sharedApplication sendAction:@selector(paste:) to:nil from:nil forEvent:nil];
        }
    } @catch (__unused id x) {}
}

static void ClipCopy(NSMutableDictionary *it) {
    ClipWritePasteboard(it);
    if ([gClip indexOfObjectIdenticalTo:it] != NSNotFound) ClipInsertTop(it);
    [[UINotificationFeedbackGenerator new] notificationOccurred:UINotificationFeedbackTypeSuccess];
}

static void ClipUse(NSMutableDictionary *it, BOOL paste) {
    ClipWritePasteboard(it);
    if ([gClip indexOfObjectIdenticalTo:it] != NSNotFound) ClipInsertTop(it);
    [[UIImpactFeedbackGenerator new] impactOccurred];
    if (!paste || !gClipTarget) { ClipHide(YES, nil); return; }
    NSDictionary *snap = [it copy];
    ClipHide(YES, ^{ ClipPasteInto(snap); KbBarUpdateStatesSoon(); });
}

@interface AACPanelVC : UIViewController
@property (nonatomic, strong) UIVisualEffectView *panel;
@property (nonatomic, copy) NSArray *rows;
@property (nonatomic, assign) BOOL floating;
@property (nonatomic, assign) UIUserInterfaceStyle lastStyle;
@property (nonatomic, strong) UIControl *menuDim;
@property (nonatomic, strong) NSArray *menuBlocks;
- (CGFloat)cornerRadiusValue;
- (void)reload;
- (void)refreshGlyphs;
- (void)layoutContent:(CGSize)size;
- (CGFloat)bottomInset;
- (void)animateIn;
- (void)animateOut:(void (^)(BOOL finished))done;
- (void)onClose;
- (void)addCloseSwipeTo:(UIView *)v;
- (void)showMenu:(NSString *)title actions:(NSArray<NSDictionary *> *)acts;
- (void)closeMenu;
- (void)showActionsFor:(NSMutableDictionary *)it;
- (NSArray *)filteredRows:(BOOL)favOnly;
@end

@implementation AACPanelVC

- (BOOL)prefersStatusBarHidden { return gHideSB; }
- (CGFloat)cornerRadiusValue { return 28; }
- (void)reload {}
- (void)refreshGlyphs {}
- (void)layoutContent:(CGSize)size {}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.clearColor;
    self.panel = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThickMaterial]];
    self.panel.clipsToBounds = YES;
    self.panel.layer.cornerRadius = self.floating ? 20 : [self cornerRadiusValue];
    self.panel.layer.cornerCurve = kCACornerCurveContinuous;
    if (self.floating) {
        self.view.layer.shadowColor = UIColor.blackColor.CGColor;
        self.view.layer.shadowOpacity = 0.18;
        self.view.layer.shadowRadius = 18;
        self.view.layer.shadowOffset = CGSizeMake(0, 4);
        self.panel.layer.borderWidth = 0.5;
        self.panel.layer.borderColor = [UIColor colorWithWhite:0.5 alpha:0.25].CGColor;
    }
    [self.view addSubview:self.panel];
}

- (CGFloat)bottomInset { return self.floating ? 6 : MAX(self.view.safeAreaInsets.bottom, 8.0); }

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGSize s = self.view.bounds.size;
    self.panel.frame = CGRectMake(0, 0, s.width, s.height);
    if (self.floating)
        self.view.layer.shadowPath = [UIBezierPath bezierPathWithRoundedRect:self.view.bounds cornerRadius:20].CGPath;
    UIUserInterfaceStyle st = self.traitCollection.userInterfaceStyle;
    if (st != self.lastStyle) { self.lastStyle = st; [self refreshGlyphs]; [self reload]; }
    [self layoutContent:s];
    self.menuDim.frame = self.view.bounds;
}

- (void)addCloseSwipeTo:(UIView *)v {
    UISwipeGestureRecognizer *sw = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(onClose)];
    sw.direction = UISwipeGestureRecognizerDirectionDown;
    [v addGestureRecognizer:sw];
}

- (void)animateIn {
    UIView *v = self.view;
    if (self.floating) {
        v.alpha = 0;
        v.transform = CGAffineTransformConcat(CGAffineTransformMakeScale(0.96, 0.96), CGAffineTransformMakeTranslation(0, 14));
    } else {
        v.transform = CGAffineTransformMakeTranslation(0, v.bounds.size.height);
    }
    [UIView animateWithDuration:0.34 delay:0 usingSpringWithDamping:0.86 initialSpringVelocity:0.3 options:UIViewAnimationOptionAllowUserInteraction animations:^{
        v.alpha = 1;
        v.transform = CGAffineTransformIdentity;
    } completion:nil];
}

- (void)animateOut:(void (^)(BOOL finished))done {
    UIView *v = self.view;
    BOOL fl = self.floating;
    CGFloat h = v.bounds.size.height;
    [UIView animateWithDuration:0.2 delay:0 options:UIViewAnimationOptionCurveEaseIn animations:^{
        if (fl) {
            v.alpha = 0;
            v.transform = CGAffineTransformConcat(CGAffineTransformMakeScale(0.96, 0.96), CGAffineTransformMakeTranslation(0, 14));
        } else {
            v.transform = CGAffineTransformMakeTranslation(0, h);
        }
    } completion:done];
}

- (void)onClose { ClipHide(YES, nil); }

- (NSArray *)filteredRows:(BOOL)favOnly {
    ClipLoad();
    NSMutableArray *r = [NSMutableArray new];
    for (NSMutableDictionary *it in gClip) {
        if (favOnly && ![it[@"fav"] boolValue]) continue;
        [r addObject:it];
    }
    return r;
}

- (void)showMenu:(NSString *)title actions:(NSArray<NSDictionary *> *)acts {
    [self closeMenu];
    CGFloat W = self.view.bounds.size.width, H = self.view.bounds.size.height;
    if (W < 10 || H < 10 || !acts.count) return;
    UIControl *dim = [[UIControl alloc] initWithFrame:self.view.bounds];
    dim.backgroundColor = [UIColor colorWithWhite:0 alpha:0.28];
    [dim addTarget:self action:@selector(closeMenu) forControlEvents:UIControlEventTouchUpInside];

    CGFloat cw = MIN(W - 16, 420.0), x = (W - cw) / 2.0;
    CGFloat bottom = [self bottomInset];
    CGFloat titleH = title.length ? 34 : 0;
    NSUInteger n = acts.count;
    CGFloat rowH = 46;
    CGFloat need = titleH + rowH * (CGFloat)n + 8 + rowH + bottom + 8;
    if (need > H) rowH = MAX(32.0, (H - titleH - 8 - bottom - 8) / (CGFloat)(n + 1));
    CGFloat px = 1.0 / MAX(1.0, self.traitCollection.displayScale);
    UIColor *cardBg = UIColor.secondarySystemGroupedBackgroundColor;

    UIButton *cancel = [UIButton buttonWithType:UIButtonTypeSystem];
    [cancel setTitle:AACL(@"Huỷ") forState:UIControlStateNormal];
    cancel.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    cancel.backgroundColor = cardBg;
    cancel.layer.cornerRadius = 13;
    cancel.layer.cornerCurve = kCACornerCurveContinuous;
    cancel.frame = CGRectMake(x, H - bottom - rowH, cw, rowH);
    [cancel addTarget:self action:@selector(closeMenu) forControlEvents:UIControlEventTouchUpInside];
    [dim addSubview:cancel];

    CGFloat cardH = titleH + rowH * (CGFloat)n;
    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(x, CGRectGetMinY(cancel.frame) - 8 - cardH, cw, cardH)];
    card.backgroundColor = cardBg;
    card.layer.cornerRadius = 13;
    card.layer.cornerCurve = kCACornerCurveContinuous;
    card.clipsToBounds = YES;
    if (titleH > 0) {
        UILabel *tl = [[UILabel alloc] initWithFrame:CGRectMake(14, 0, cw - 28, titleH)];
        tl.text = title;
        tl.font = [UIFont systemFontOfSize:13];
        tl.textColor = UIColor.secondaryLabelColor;
        tl.textAlignment = NSTextAlignmentCenter;
        [card addSubview:tl];
    }
    NSMutableArray *blocks = [NSMutableArray new];
    for (NSUInteger i = 0; i < n; i++) {
        NSDictionary *a = acts[i];
        CGFloat y = titleH + rowH * (CGFloat)i;
        if (i > 0 || titleH > 0) {
            UIView *sep = [[UIView alloc] initWithFrame:CGRectMake(0, y, cw, px)];
            sep.backgroundColor = UIColor.separatorColor;
            [card addSubview:sep];
        }
        UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
        [b setTitle:a[@"t"] forState:UIControlStateNormal];
        b.titleLabel.font = [UIFont systemFontOfSize:17];
        if ([a[@"d"] boolValue]) [b setTitleColor:UIColor.systemRedColor forState:UIControlStateNormal];
        b.frame = CGRectMake(0, y, cw, rowH);
        b.tag = (NSInteger)i;
        [b addTarget:self action:@selector(menuTap:) forControlEvents:UIControlEventTouchUpInside];
        [card addSubview:b];
        id blk = a[@"b"];
        [blocks addObject:blk ?: (id)NSNull.null];
    }
    [dim addSubview:card];
    self.menuBlocks = blocks;
    self.menuDim = dim;
    [self.view addSubview:dim];

    dim.alpha = 0;
    CGAffineTransform off = CGAffineTransformMakeTranslation(0, 40);
    card.transform = off;
    cancel.transform = off;
    [UIView animateWithDuration:0.28 delay:0 usingSpringWithDamping:0.9 initialSpringVelocity:0.3 options:0 animations:^{
        dim.alpha = 1;
        card.transform = CGAffineTransformIdentity;
        cancel.transform = CGAffineTransformIdentity;
    } completion:nil];
}

- (void)closeMenu {
    UIControl *d = self.menuDim;
    if (!d) return;
    self.menuDim = nil;
    self.menuBlocks = nil;
    [UIView animateWithDuration:0.16 animations:^{ d.alpha = 0; } completion:^(BOOL f) { [d removeFromSuperview]; }];
}

- (void)menuTap:(UIButton *)b {
    NSArray *bl = self.menuBlocks;
    id blk = (b.tag >= 0 && b.tag < (NSInteger)bl.count) ? bl[(NSUInteger)b.tag] : nil;
    [self closeMenu];
    if (blk && blk != (id)NSNull.null) ((void (^)(void))blk)();
}

- (void)showActionsFor:(NSMutableDictionary *)it {
    if (!it) return;
    NSString *t = it[@"t"];
    NSString *title = [t isKindOfClass:NSString.class] ? ClipPreview(t) : AACL(@"Hình ảnh");
    if (title.length > 60) title = [[title substringWithRange:[title rangeOfComposedCharacterSequencesForRange:NSMakeRange(0, 60)]] stringByAppendingString:@"…"];
    NSMutableArray *acts = [NSMutableArray new];
    if (gClipTarget) [acts addObject:@{ @"t": AACL(@"Dán"), @"b": [^{ ClipUse(it, YES); } copy] }];
    [acts addObject:@{ @"t": AACL(@"Sao chép"), @"b": [^{ ClipCopy(it); } copy] }];
    [acts addObject:@{ @"t": ([it[@"fav"] boolValue] ? AACL(@"Bỏ yêu thích") : AACL(@"Yêu thích")), @"b": [^{ ClipToggleFav(it); } copy] }];
    [acts addObject:@{ @"t": AACL(@"Xoá"), @"d": @YES, @"b": [^{ ClipRemove(it); } copy] }];
    [self showMenu:title actions:acts];
}
@end

@interface AACKayokoCell : UITableViewCell
@property (nonatomic, strong) UILabel *timeL;
@property (nonatomic, strong) UIView *card;
@property (nonatomic, strong) UILabel *textL;
@property (nonatomic, strong) UIImageView *imgV;
@property (nonatomic, strong) UIView *line;
@end

@implementation AACKayokoCell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)rid {
    if ((self = [super initWithStyle:style reuseIdentifier:rid])) {
        self.backgroundColor = UIColor.clearColor;
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        _timeL = [UILabel new];
        _timeL.font = [UIFont monospacedDigitSystemFontOfSize:15 weight:UIFontWeightMedium];
        _timeL.textColor = UIColor.secondaryLabelColor;
        _timeL.textAlignment = NSTextAlignmentCenter;
        _timeL.adjustsFontSizeToFitWidth = YES;
        _timeL.minimumScaleFactor = 0.7;
        _card = [UIView new];
        _card.layer.cornerRadius = 8;
        _card.layer.cornerCurve = kCACornerCurveContinuous;
        _card.clipsToBounds = YES;
        _textL = [UILabel new];
        _textL.font = [UIFont systemFontOfSize:15];
        _textL.textColor = UIColor.labelColor;
        _textL.numberOfLines = 1;
        _imgV = [UIImageView new];
        _imgV.contentMode = UIViewContentModeScaleAspectFill;
        _imgV.clipsToBounds = YES;
        _line = [UIView new];
        _line.backgroundColor = UIColor.separatorColor;
        [_card addSubview:_imgV];
        [_card addSubview:_textL];
        [self.contentView addSubview:_timeL];
        [self.contentView addSubview:_card];
        [self.contentView addSubview:_line];
    }
    return self;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    CGSize s = self.contentView.bounds.size;
    self.timeL.frame = CGRectMake(8, 0, 62, s.height);
    CGFloat x = 76;
    self.card.frame = CGRectMake(x, 7, MAX(0, s.width - x - 16), MAX(0, s.height - 14));
    self.textL.frame = CGRectInset(self.card.bounds, 12, 0);
    self.imgV.frame = self.card.bounds;
    CGFloat px = 1.0 / MAX(1.0, self.traitCollection.displayScale);
    self.line.frame = CGRectMake(x, s.height - px, MAX(0, s.width - x - 16), px);
}
- (void)setHighlighted:(BOOL)h animated:(BOOL)a {
    [super setHighlighted:h animated:a];
    self.card.alpha = h ? 0.55 : 1.0;
}
@end

@interface AACKayokoVC : AACPanelVC <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong) UIView *head;
@property (nonatomic, strong) UIView *grabber;
@property (nonatomic, strong) UIButton *trashBtn;
@property (nonatomic, strong) UIButton *closeBtn;
@property (nonatomic, strong) UISegmentedControl *seg;
@property (nonatomic, strong) UITableView *table;
@property (nonatomic, strong) UILabel *empty;
@end

@implementation AACKayokoVC

- (void)viewDidLoad {
    [super viewDidLoad];
    UIView *cv = self.panel.contentView;

    self.head = [UIView new];
    [cv addSubview:self.head];
    [self addCloseSwipeTo:self.head];

    self.grabber = [UIView new];
    self.grabber.backgroundColor = UIColor.tertiaryLabelColor;
    self.grabber.layer.cornerRadius = 2.5;
    [self.head addSubview:self.grabber];

    self.trashBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    self.trashBtn.accessibilityLabel = AACL(@"Xoá lịch sử");
    [self.trashBtn addTarget:self action:@selector(onTrash) forControlEvents:UIControlEventTouchUpInside];
    [self.head addSubview:self.trashBtn];

    self.closeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    self.closeBtn.accessibilityLabel = AACL(@"Đóng");
    [self.closeBtn addTarget:self action:@selector(onClose) forControlEvents:UIControlEventTouchUpInside];
    [self.head addSubview:self.closeBtn];

    self.seg = [[UISegmentedControl alloc] initWithItems:@[AACL(@"Lịch sử ♡"), AACL(@"♥ Yêu thích")]];
    self.seg.selectedSegmentIndex = 0;
    [self.seg setTitleTextAttributes:@{ NSFontAttributeName: [UIFont systemFontOfSize:15 weight:UIFontWeightMedium] } forState:UIControlStateNormal];
    [self.seg setTitleTextAttributes:@{ NSFontAttributeName: [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold] } forState:UIControlStateSelected];
    [self.seg addTarget:self action:@selector(reload) forControlEvents:UIControlEventValueChanged];
    [self.head addSubview:self.seg];

    self.table = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    self.table.dataSource = self;
    self.table.delegate = self;
    self.table.backgroundColor = UIColor.clearColor;
    self.table.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.table.rowHeight = 46;
    self.table.tableFooterView = [UIView new];
    [self.table registerClass:AACKayokoCell.class forCellReuseIdentifier:@"k"];
    [self.table addGestureRecognizer:[[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(onLong:)]];
    [cv addSubview:self.table];

    self.empty = [UILabel new];
    self.empty.numberOfLines = 0;
    self.empty.textAlignment = NSTextAlignmentCenter;
    self.empty.font = [UIFont systemFontOfSize:15];
    self.empty.textColor = UIColor.secondaryLabelColor;
    self.empty.userInteractionEnabled = NO;
    [cv addSubview:self.empty];

    [self refreshGlyphs];
    [self reload];
}

- (void)refreshGlyphs {
    UIColor *c = [UIColor.secondaryLabelColor resolvedColorWithTraitCollection:self.traitCollection];
    [self.trashBtn setImage:AACGlyph(@"trash", 20, UIImageSymbolWeightRegular, c) forState:UIControlStateNormal];
    [self.closeBtn setImage:AACGlyph(@"chevron.compact.down", 26, UIImageSymbolWeightMedium, c) forState:UIControlStateNormal];
}

- (void)layoutContent:(CGSize)s {
    CGFloat W = s.width, hh = 62;
    self.head.frame = CGRectMake(0, 0, W, hh);
    self.grabber.frame = CGRectMake((W - 36) / 2.0, 6, 36, 5);
    self.trashBtn.frame = CGRectMake(12, 14, 44, 44);
    self.closeBtn.frame = CGRectMake(W - 56, 14, 44, 44);
    CGFloat sw = MAX(150.0, MIN(250.0, W - 130));
    self.seg.frame = CGRectMake((W - sw) / 2.0, 19, sw, 32);
    self.table.frame = CGRectMake(0, hh, W, MAX(0, s.height - hh));
    UIEdgeInsets in = self.table.contentInset;
    in.bottom = [self bottomInset];
    self.table.contentInset = in;
    self.empty.frame = CGRectInset(self.table.frame, 24, 0);
}

- (void)reload {
    BOOL fav = self.seg.selectedSegmentIndex == 1;
    self.rows = [self filteredRows:fav];
    [self.table reloadData];
    self.empty.hidden = self.rows.count > 0;
    self.empty.text = fav ? AACL(@"Chưa có mục yêu thích\nVuốt sang trái một mục trong Lịch sử để thêm")
                          : AACL(@"Chưa có nội dung nào được sao chép");
}

- (void)onTrash {
    BOOL fav = self.seg.selectedSegmentIndex == 1;
    [self showMenu:(fav ? AACL(@"Xoá tất cả mục yêu thích?") : AACL(@"Xoá lịch sử bảng tạm? Mục yêu thích được giữ lại."))
           actions:@[ @{ @"t": (fav ? AACL(@"Xoá mục yêu thích") : AACL(@"Xoá lịch sử")), @"d": @YES, @"b": [^{ ClipClear(fav ? 2 : 0); } copy] } ]];
}

- (void)onLong:(UILongPressGestureRecognizer *)g {
    if (g.state != UIGestureRecognizerStateBegan) return;
    NSIndexPath *ip = [self.table indexPathForRowAtPoint:[g locationInView:self.table]];
    if (!ip || ip.row >= (NSInteger)self.rows.count) return;
    [[UIImpactFeedbackGenerator new] impactOccurred];
    [self showActionsFor:self.rows[ip.row]];
}

- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return (NSInteger)self.rows.count; }

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    AACKayokoCell *c = [tv dequeueReusableCellWithIdentifier:@"k" forIndexPath:ip];
    NSDictionary *it = ip.row < (NSInteger)self.rows.count ? self.rows[ip.row] : nil;
    NSString *tm = ClipTimeShort([it[@"ts"] doubleValue]);
    c.timeL.text = [it[@"fav"] boolValue] ? [@"♥ " stringByAppendingString:tm] : tm;
    NSString *t = it[@"t"];
    if ([t isKindOfClass:NSString.class]) {
        c.card.backgroundColor = UIColor.tertiarySystemFillColor;
        c.textL.hidden = NO;
        c.textL.text = ClipPreview(t);
        c.imgV.hidden = YES;
        c.imgV.image = nil;
    } else {
        c.card.backgroundColor = UIColor.secondarySystemBackgroundColor;
        c.textL.hidden = YES;
        c.imgV.hidden = NO;
        c.imgV.image = ClipDisplayImage(it);
    }
    return c;
}

- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    if (ip.row >= (NSInteger)self.rows.count) return;
    ClipUse(self.rows[ip.row], gClipAutoPaste);
}

- (UISwipeActionsConfiguration *)tableView:(UITableView *)tv trailingSwipeActionsConfigurationForRowAtIndexPath:(NSIndexPath *)ip {
    if (ip.row >= (NSInteger)self.rows.count) return nil;
    NSMutableDictionary *it = self.rows[ip.row];
    BOOL fav = [it[@"fav"] boolValue];
    UIContextualAction *del = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleDestructive title:AACL(@"Xoá")
        handler:^(UIContextualAction *a, UIView *v, void (^done)(BOOL)) { ClipRemove(it); done(YES); }];
    del.image = AACGlyph(@"trash.fill", 17, UIImageSymbolWeightRegular, UIColor.whiteColor);
    UIContextualAction *fv = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleNormal title:(fav ? AACL(@"Bỏ thích") : AACL(@"Yêu thích"))
        handler:^(UIContextualAction *a, UIView *v, void (^done)(BOOL)) { ClipToggleFav(it); done(YES); }];
    fv.image = AACGlyph(fav ? @"heart.slash.fill" : @"heart.fill", 17, UIImageSymbolWeightRegular, UIColor.whiteColor);
    fv.backgroundColor = UIColor.systemPinkColor;
    return [UISwipeActionsConfiguration configurationWithActions:@[del, fv]];
}

- (UISwipeActionsConfiguration *)tableView:(UITableView *)tv leadingSwipeActionsConfigurationForRowAtIndexPath:(NSIndexPath *)ip {
    if (ip.row >= (NSInteger)self.rows.count) return nil;
    NSMutableDictionary *it = self.rows[ip.row];
    UIContextualAction *cp = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleNormal title:AACL(@"Sao chép")
        handler:^(UIContextualAction *a, UIView *v, void (^done)(BOOL)) { ClipCopy(it); done(YES); }];
    cp.image = AACGlyph(@"doc.on.doc.fill", 17, UIImageSymbolWeightRegular, UIColor.whiteColor);
    cp.backgroundColor = UIColor.systemGreenColor;
    return [UISwipeActionsConfiguration configurationWithActions:@[cp]];
}
@end

// ---- Thông tin ứng dụng chủ cho đầu thẻ CopyLog: tên, biểu tượng, màu chủ đạo của biểu tượng.
static NSString *AACHostAppName(void) {
    NSDictionary *inf = NSBundle.mainBundle.infoDictionary;
    NSString *n = inf[@"CFBundleDisplayName"];
    if (![n isKindOfClass:NSString.class] || !n.length) n = inf[@"CFBundleName"];
    return [n isKindOfClass:NSString.class] && n.length ? n : AACL(@"Ứng dụng");
}

static UIImage *AACHostAppIcon(void) {
    static UIImage *icon;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSDictionary *inf = NSBundle.mainBundle.infoDictionary;
        NSMutableArray<NSString *> *names = [NSMutableArray array];
        for (NSString *k in @[@"CFBundleIcons", @"CFBundleIcons~ipad"]) {
            NSDictionary *p = inf[k][@"CFBundlePrimaryIcon"];
            if (![p isKindOfClass:NSDictionary.class]) continue;
            NSArray *files = p[@"CFBundleIconFiles"];
            if ([files isKindOfClass:NSArray.class]) for (id f in files.reverseObjectEnumerator) if ([f isKindOfClass:NSString.class]) [names addObject:f];
            if ([p[@"CFBundleIconName"] isKindOfClass:NSString.class]) [names addObject:p[@"CFBundleIconName"]];
        }
        if ([inf[@"CFBundleIconFile"] isKindOfClass:NSString.class]) [names addObject:inf[@"CFBundleIconFile"]];
        for (NSString *n in names) { UIImage *i = [UIImage imageNamed:n]; if (i) { icon = i; break; } }
    });
    return icon;
}

static UIColor *AACHostAppColor(void) {
    static UIColor *col;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        UIImage *ic = AACHostAppIcon();
        CGImageRef cg = ic.CGImage;
        if (cg) {
            uint8_t px[4] = {0};
            CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
            CGContextRef ctx = CGBitmapContextCreate(px, 1, 1, 8, 4, cs, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
            CGColorSpaceRelease(cs);
            if (ctx) {
                CGContextSetInterpolationQuality(ctx, kCGInterpolationMedium);
                CGContextDrawImage(ctx, CGRectMake(0, 0, 1, 1), cg);
                CGContextRelease(ctx);
                UIColor *avg = [UIColor colorWithRed:px[0] / 255.0 green:px[1] / 255.0 blue:px[2] / 255.0 alpha:1];
                CGFloat h = 0, s = 0, b = 0, a = 1;
                if ([avg getHue:&h saturation:&s brightness:&b alpha:&a]) {
                    // Màu đầu thẻ đủ đậm để chữ trắng dễ đọc, giữ sắc độ của biểu tượng.
                    col = [UIColor colorWithHue:h saturation:MIN(1, s * 1.25 + 0.1) brightness:MIN(MAX(b, 0.35), 0.72) alpha:1];
                }
            }
        }
        if (!col) col = [UIColor colorWithRed:0.55 green:0.12 blue:0.33 alpha:1];
    });
    return col;
}

static NSString *AACClipAgoCaps(double ts) {
    if (ts <= 0) return @"";
    double d = [NSDate date].timeIntervalSince1970 - ts;
    NSString *s;
    if (d < 60) s = [NSString stringWithFormat:AACL(@"%d giây trước"), MAX(1, (int)d)];
    else s = ClipAgo(ts);
    return [s uppercaseStringWithLocale:[NSLocale localeWithLocaleIdentifier:@"vi_VN"]];
}

// ---- Thẻ CopyLog: đầu thẻ màu của ứng dụng (tên + thời gian + biểu tượng lớn bị cắt ở góc phải), thân thẻ trắng.
@interface AACCopyLogCell : UICollectionViewCell
@property (nonatomic, strong) UIView *head;
@property (nonatomic, strong) UIView *body;
@property (nonatomic, strong) UILabel *titleL;
@property (nonatomic, strong) UILabel *timeL;
@property (nonatomic, strong) UILabel *textL;
@property (nonatomic, strong) UIImageView *imgV;
@property (nonatomic, strong) UIImageView *favV;
@property (nonatomic, strong) UIImageView *appV;
@property (nonatomic, strong) CAGradientLayer *sheen;
@end

@implementation AACCopyLogCell
- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        self.contentView.layer.cornerRadius = 9;
        self.contentView.layer.cornerCurve = kCACornerCurveContinuous;
        self.contentView.clipsToBounds = YES;
        _head = [UIView new];
        _head.backgroundColor = AACHostAppColor();
        _head.clipsToBounds = YES;
        _sheen = [CAGradientLayer layer];
        _sheen.colors = @[(id)[UIColor colorWithWhite:1 alpha:0.0].CGColor, (id)[UIColor colorWithWhite:1 alpha:0.10].CGColor];
        _sheen.startPoint = CGPointMake(0, 0.5);
        _sheen.endPoint = CGPointMake(1, 0.5);
        _sheen.hidden = YES;
        [_head.layer addSublayer:_sheen];
        _appV = [[UIImageView alloc] initWithImage:AACHostAppIcon()];
        _appV.contentMode = UIViewContentModeScaleAspectFill;
        _appV.clipsToBounds = YES;
        _appV.layer.cornerCurve = kCACornerCurveContinuous;
        _body = [UIView new];
        _body.backgroundColor = UIColor.whiteColor;
        _body.clipsToBounds = YES;
        _titleL = [UILabel new];
        _titleL.font = AACSysFont(20, UIFontWeightRegular);
        _titleL.textColor = UIColor.whiteColor;
        _timeL = [UILabel new];
        _timeL.font = AACSysFont(11.5, UIFontWeightSemibold);
        _timeL.textColor = [UIColor colorWithWhite:1 alpha:0.6];
        _favV = [UIImageView new];
        _favV.contentMode = UIViewContentModeScaleAspectFit;
        _favV.image = AACGlyph(@"star.fill", 12, UIImageSymbolWeightRegular, [UIColor colorWithWhite:1 alpha:0.9]);
        _textL = [UILabel new];
        _textL.font = AACSysFont(15, UIFontWeightRegular);
        _textL.textColor = [UIColor colorWithWhite:0.13 alpha:1];
        _textL.numberOfLines = 0;
        _imgV = [UIImageView new];
        _imgV.contentMode = UIViewContentModeScaleAspectFill;
        _imgV.clipsToBounds = YES;
        [_head addSubview:_appV];
        [_head addSubview:_titleL];
        [_head addSubview:_timeL];
        [_head addSubview:_favV];
        [_body addSubview:_imgV];
        [_body addSubview:_textL];
        [self.contentView addSubview:_head];
        [self.contentView addSubview:_body];
    }
    return self;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    CGSize s = self.contentView.bounds.size;
    // Tỉ lệ theo CopyLog gốc: đầu thẻ ≈ 27% chiều rộng, biểu tượng lớn lệch phải, bị cắt dưới & phải.
    CGFloat hh = MIN(88.0, MAX(60.0, s.width * 0.27));
    hh = MIN(hh, MAX(44.0, s.height * 0.45));
    self.head.frame = CGRectMake(0, 0, s.width, hh);
    self.sheen.frame = self.head.bounds;
    CGFloat is = hh * 1.45;
    CGFloat ix = s.width - is * 0.6;
    self.appV.frame = CGRectMake(ix, hh * 0.17, is, is);
    self.appV.layer.cornerRadius = is * 0.225;
    CGFloat pad = MAX(18.0, round(s.width * 0.077));
    CGFloat tw = MAX(0, ix - pad - 8);
    self.titleL.frame = CGRectMake(pad, hh * 0.41 - 13, tw, 26);
    self.timeL.frame = CGRectMake(pad, hh * 0.66 - 8, tw, 16);
    CGSize tsz = [self.timeL sizeThatFits:CGSizeMake(tw, 16)];
    self.favV.frame = CGRectMake(pad + MIN(tsz.width, tw) + 6, CGRectGetMinY(self.timeL.frame) + 2, 12, 12);
    self.body.frame = CGRectMake(0, hh, s.width, MAX(0, s.height - hh));
    CGFloat bh = self.body.bounds.size.height;
    self.imgV.frame = CGRectMake(pad, pad, MAX(0, s.width - 2 * pad), MAX(0, bh - 2 * pad));
    CGFloat maxH = MAX(0, bh - 2 * pad);
    CGSize fit = [self.textL sizeThatFits:CGSizeMake(MAX(0, s.width - 2 * pad), maxH)];
    self.textL.frame = CGRectMake(pad, pad, MAX(0, s.width - 2 * pad), MIN(fit.height, maxH));
}
- (void)setHighlighted:(BOOL)h {
    [super setHighlighted:h];
    [UIView animateWithDuration:0.2 delay:0 usingSpringWithDamping:0.7 initialSpringVelocity:0.4 options:UIViewAnimationOptionAllowUserInteraction animations:^{
        self.contentView.transform = h ? CGAffineTransformMakeScale(0.97, 0.97) : CGAffineTransformIdentity;
    } completion:nil];
}
@end

@interface AACCopyLogVC : AACPanelVC <UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>
@property (nonatomic, strong) UIView *head;
@property (nonatomic, strong) UILabel *titleL;
@property (nonatomic, strong) UIButton *starBtn;
@property (nonatomic, strong) UICollectionViewFlowLayout *flow;
@property (nonatomic, strong) UICollectionView *collection;
@property (nonatomic, strong) UILabel *empty;
@property (nonatomic, strong) UIView *editView;
@property (nonatomic, strong) UIButton *favBtn;
@property (nonatomic, strong) UIButton *cancelBtn;
@property (nonatomic, strong) NSMutableDictionary *editItem;
@property (nonatomic, assign) BOOL favMode;
@end

@implementation AACCopyLogVC

static UIButton *AACEditAction(NSString *sym, NSString *title, id target, SEL sel) {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    UIImageView *iv = [[UIImageView alloc] initWithImage:AACGlyph(sym, 38, UIImageSymbolWeightRegular, [UIColor colorWithWhite:1 alpha:0.55])];
    iv.contentMode = UIViewContentModeCenter;
    iv.tag = 1;
    UILabel *l = [UILabel new];
    l.text = title;
    l.tag = 2;
    l.font = AACSysFont(20, UIFontWeightRegular);
    l.textColor = [UIColor colorWithWhite:1 alpha:0.55];
    l.textAlignment = NSTextAlignmentCenter;
    for (UIView *v in @[iv, l]) { v.translatesAutoresizingMaskIntoConstraints = NO; v.userInteractionEnabled = NO; [b addSubview:v]; }
    [NSLayoutConstraint activateConstraints:@[
        [iv.centerXAnchor constraintEqualToAnchor:b.centerXAnchor],
        [iv.topAnchor constraintEqualToAnchor:b.topAnchor],
        [iv.heightAnchor constraintEqualToConstant:48],
        [l.topAnchor constraintEqualToAnchor:iv.bottomAnchor constant:10],
        [l.centerXAnchor constraintEqualToAnchor:b.centerXAnchor],
        [l.bottomAnchor constraintEqualToAnchor:b.bottomAnchor],
    ]];
    [b addTarget:target action:sel forControlEvents:UIControlEventTouchUpInside];
    return b;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Giao diện CopyLog luôn tối: kính mờ tối, chữ trắng.
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    // Kính mờ tối giữ màu nền phía sau (như CopyLog gốc).
    self.panel.effect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleDark];
    UIView *cv = self.panel.contentView;
    UIView *tint = [[UIView alloc] initWithFrame:cv.bounds];
    tint.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    tint.backgroundColor = [UIColor colorWithRed:0.04 green:0.05 blue:0.12 alpha:0.18];
    tint.userInteractionEnabled = NO;
    [cv addSubview:tint];

    self.head = [UIView new];
    [cv addSubview:self.head];
    [self addCloseSwipeTo:self.head];

    self.titleL = [UILabel new];
    self.titleL.font = AACSysFont(30, UIFontWeightBold);
    self.titleL.textColor = UIColor.whiteColor;
    self.titleL.adjustsFontSizeToFitWidth = YES;
    self.titleL.minimumScaleFactor = 0.7;
    [self.head addSubview:self.titleL];

    self.starBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    self.starBtn.accessibilityLabel = AACL(@"Chỉ hiện mục yêu thích");
    [self.starBtn addTarget:self action:@selector(onStar) forControlEvents:UIControlEventTouchUpInside];
    [self.head addSubview:self.starBtn];


    self.flow = [UICollectionViewFlowLayout new];
    self.flow.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    self.flow.minimumLineSpacing = 12;
    self.flow.minimumInteritemSpacing = 0;
    self.collection = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:self.flow];
    self.collection.backgroundColor = UIColor.clearColor;
    self.collection.showsHorizontalScrollIndicator = NO;
    self.collection.alwaysBounceHorizontal = YES;
    self.collection.decelerationRate = UIScrollViewDecelerationRateFast;
    self.collection.dataSource = self;
    self.collection.delegate = self;
    [self.collection registerClass:AACCopyLogCell.class forCellWithReuseIdentifier:@"c"];
    UILongPressGestureRecognizer *lp = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(onLong:)];
    lp.minimumPressDuration = 0.4;
    [self.collection addGestureRecognizer:lp];
    [cv addSubview:self.collection];

    self.empty = [UILabel new];
    self.empty.numberOfLines = 0;
    self.empty.textAlignment = NSTextAlignmentCenter;
    self.empty.font = AACSysFont(15, UIFontWeightRegular);
    self.empty.textColor = [UIColor colorWithWhite:1 alpha:0.6];
    self.empty.userInteractionEnabled = NO;
    [cv addSubview:self.empty];

    // Chế độ Sửa: thẻ ẩn đi, Xoá / Yêu thích hiện thẳng trên nền kính, Huỷ ở dưới (như CopyLog gốc)
    UIView *ev = [UIView new];
    ev.backgroundColor = UIColor.clearColor;
    UIButton *rm = AACEditAction(@"trash.fill", AACL(@"Xoá"), self, @selector(onEditRemove));
    self.favBtn = AACEditAction(@"star.fill", AACL(@"Yêu thích"), self, @selector(onEditFav));
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[rm, self.favBtn]];
    row.axis = UILayoutConstraintAxisHorizontal;
    row.distribution = UIStackViewDistributionFillEqually;
    row.translatesAutoresizingMaskIntoConstraints = NO;
    [ev addSubview:row];
    [NSLayoutConstraint activateConstraints:@[
        [row.centerYAnchor constraintEqualToAnchor:ev.centerYAnchor],
        [row.centerXAnchor constraintEqualToAnchor:ev.centerXAnchor],
        [row.widthAnchor constraintEqualToAnchor:ev.widthAnchor multiplier:0.84],
    ]];
    ev.alpha = 0;
    ev.hidden = YES;
    [cv addSubview:ev];
    self.editView = ev;
    self.cancelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.cancelBtn setTitle:AACL(@"Huỷ") forState:UIControlStateNormal];
    [self.cancelBtn setTitleColor:[UIColor colorWithWhite:1 alpha:0.45] forState:UIControlStateNormal];
    self.cancelBtn.titleLabel.font = AACSysFont(17, UIFontWeightRegular);
    [self.cancelBtn addTarget:self action:@selector(onEditCancel) forControlEvents:UIControlEventTouchUpInside];
    self.cancelBtn.alpha = 0;
    self.cancelBtn.hidden = YES;
    [cv addSubview:self.cancelBtn];

    [self reload];
}

- (void)refreshGlyphs {
    UIImage *st = AACGlyph(self.favMode ? @"star.fill" : @"star", 22, UIImageSymbolWeightLight,
                           [UIColor colorWithRed:0.62 green:0.68 blue:0.80 alpha:self.favMode ? 1.0 : 0.85]);
    [self.starBtn setImage:st forState:UIControlStateNormal];
}

- (void)layoutContent:(CGSize)s {
    CGFloat W = s.width, hh = 64;
    self.head.frame = CGRectMake(0, 0, W, hh);
    self.titleL.frame = CGRectMake(22, 14, MAX(0, W - 90), 40);
    self.starBtn.frame = CGRectMake(W - 62, 12, 44, 44);
    CGFloat bottom = [self bottomInset];
    CGFloat ch = MAX(0, s.height - hh - bottom);
    self.collection.frame = CGRectMake(0, hh, W, ch);
    CGFloat cw = MIN(W * 0.84, 380.0);
    CGSize item = CGSizeMake(cw, MAX(1.0, ch));
    UIEdgeInsets ins = UIEdgeInsetsMake(0, 24, 0, W - cw - 24);
    if (!CGSizeEqualToSize(self.flow.itemSize, item) || !UIEdgeInsetsEqualToEdgeInsets(self.flow.sectionInset, ins)) {
        self.flow.itemSize = item;
        self.flow.sectionInset = ins;
        [self.flow invalidateLayout];
    }
    self.empty.frame = CGRectInset(self.collection.frame, 24, 0);
    CGFloat ew = MIN(W, 480.0), eh = MAX(80, ch - 44);
    self.editView.frame = CGRectMake((W - ew) / 2.0, hh, ew, eh);
    self.cancelBtn.frame = CGRectMake((W - 140) / 2.0, hh + eh + 2, 140, 36);
}

- (void)reload {
    if (self.editItem) return;
    self.rows = [self filteredRows:self.favMode];
    NSUInteger n = self.rows.count;
    self.titleL.text = self.favMode ? [NSString stringWithFormat:@"%lu %@", (unsigned long)n, AACL(@"mục yêu thích")]
                                    : [NSString stringWithFormat:@"%lu %@", (unsigned long)n, AACL(@"mục đã chép")];
    [self refreshGlyphs];
    [self.collection reloadData];
    self.empty.hidden = n > 0;
    self.empty.text = self.favMode ? AACL(@"Chưa có mục yêu thích\nGiữ một thẻ rồi chọn Yêu thích để thêm")
                                   : AACL(@"Chưa có nội dung nào được sao chép");
}

- (void)onStar {
    if (self.editItem) return;
    self.favMode = !self.favMode;
    [[UISelectionFeedbackGenerator new] selectionChanged];
    [UIView transitionWithView:self.collection duration:0.25 options:UIViewAnimationOptionTransitionCrossDissolve animations:^{
        [self reload];
    } completion:nil];
    [self.collection setContentOffset:CGPointZero animated:NO];
}

- (void)aacSetEditing:(NSMutableDictionary *)it {
    BOOL on = it != nil;
    self.editItem = it;
    if (on) {
        BOOL fav = [it[@"fav"] boolValue];
        UIImageView *iv = [self.favBtn viewWithTag:1];
        UILabel *l = [self.favBtn viewWithTag:2];
        iv.image = AACGlyph(fav ? @"star.slash.fill" : @"star.fill", 38, UIImageSymbolWeightRegular, [UIColor colorWithWhite:1 alpha:0.55]);
        l.text = fav ? AACL(@"Bỏ yêu thích") : AACL(@"Yêu thích");
        self.titleL.text = AACL(@"Sửa");
    }
    self.editView.hidden = NO;
    self.cancelBtn.hidden = NO;
    self.editView.transform = on ? CGAffineTransformMakeScale(0.94, 0.94) : CGAffineTransformIdentity;
    [UIView animateWithDuration:0.38 delay:0 usingSpringWithDamping:0.82 initialSpringVelocity:0.4 options:UIViewAnimationOptionAllowUserInteraction animations:^{
        self.editView.alpha = on ? 1 : 0;
        self.editView.transform = on ? CGAffineTransformIdentity : CGAffineTransformMakeScale(0.94, 0.94);
        self.cancelBtn.alpha = on ? 1 : 0;
        self.collection.alpha = on ? 0.0 : 1;
        self.collection.transform = on ? CGAffineTransformMakeScale(0.95, 0.95) : CGAffineTransformIdentity;
    } completion:^(BOOL f) {
        if (self.editItem) return;
        self.editView.hidden = YES;
        self.cancelBtn.hidden = YES;
    }];
    if (!on) [self reload];
}

- (void)onLong:(UILongPressGestureRecognizer *)g {
    if (g.state != UIGestureRecognizerStateBegan || self.editItem) return;
    NSIndexPath *ip = [self.collection indexPathForItemAtPoint:[g locationInView:self.collection]];
    if (!ip || ip.item >= (NSInteger)self.rows.count) return;
    [[UIImpactFeedbackGenerator new] impactOccurred];
    [self aacSetEditing:self.rows[ip.item]];
}

- (void)onEditCancel { [self aacSetEditing:nil]; }

- (void)onEditRemove {
    NSMutableDictionary *it = self.editItem;
    if (!it) return;
    [[UINotificationFeedbackGenerator new] notificationOccurred:UINotificationFeedbackTypeSuccess];
    self.editItem = nil;
    ClipRemove(it);
    [self aacSetEditing:nil];
}

- (void)onEditFav {
    NSMutableDictionary *it = self.editItem;
    if (!it) return;
    [[UISelectionFeedbackGenerator new] selectionChanged];
    self.editItem = nil;
    ClipToggleFav(it);
    [self aacSetEditing:nil];
}

- (NSInteger)collectionView:(UICollectionView *)cv numberOfItemsInSection:(NSInteger)s { return (NSInteger)self.rows.count; }

- (UICollectionViewCell *)collectionView:(UICollectionView *)cv cellForItemAtIndexPath:(NSIndexPath *)ip {
    AACCopyLogCell *c = [cv dequeueReusableCellWithReuseIdentifier:@"c" forIndexPath:ip];
    NSDictionary *it = ip.item < (NSInteger)self.rows.count ? self.rows[ip.item] : nil;
    c.titleL.text = AACHostAppName();
    c.timeL.text = AACClipAgoCaps([it[@"ts"] doubleValue]);
    c.favV.hidden = ![it[@"fav"] boolValue];
    NSString *t = it[@"t"];
    if ([t isKindOfClass:NSString.class]) {
        c.textL.hidden = NO;
        c.textL.text = t.length > 1500 ? [t substringWithRange:[t rangeOfComposedCharacterSequencesForRange:NSMakeRange(0, 1500)]] : t;
        c.imgV.hidden = YES;
        c.imgV.image = nil;
    } else {
        c.textL.hidden = YES;
        c.textL.text = nil;
        c.imgV.hidden = NO;
        c.imgV.image = ClipDisplayImage(it);
    }
    [c setNeedsLayout];
    return c;
}

- (void)collectionView:(UICollectionView *)cv didSelectItemAtIndexPath:(NSIndexPath *)ip {
    if (self.editItem || ip.item >= (NSInteger)self.rows.count) return;
    ClipUse(self.rows[ip.item], gClipAutoPaste);
}

- (void)scrollViewWillEndDragging:(UIScrollView *)sv withVelocity:(CGPoint)v targetContentOffset:(inout CGPoint *)t {
    CGFloat step = self.flow.itemSize.width + self.flow.minimumLineSpacing;
    if (step <= 1 || !self.rows.count) return;
    CGFloat idx = round(t->x / step);
    idx = MAX(0, MIN(idx, (CGFloat)self.rows.count - 1));
    t->x = idx * step;
}
@end

static CGRect ClipHostFrame(UIView *sup, BOOL floating) {
    CGRect sb = sup.bounds;
    CGFloat W = sb.size.width, H = sb.size.height;
    id<UICoordinateSpace> sp = sup.window.windowScene.screen.coordinateSpace ?: UIScreen.mainScreen.coordinateSpace;
    CGFloat kbTop = H;
    if (!CGRectIsEmpty(gKbEnd) && sp) {
        CGRect kb = [sup convertRect:gKbEnd fromCoordinateSpace:sp];
        if (CGRectGetMinY(kb) > 40 && CGRectGetMinY(kb) < H - 20) kbTop = CGRectGetMinY(kb);
    }
    if (!floating) {
        CGFloat top = kbTop < H ? kbTop : H * 0.58;
        if (gKbBarOn && gKbTopOn) {
            for (UIView *P in [gTops allObjects]) {
                UIView *L = objc_getAssociatedObject(P, kKbTopL);
                if (!L || L.superview != P || L.hidden || P.hidden || !P.window) continue;
                CGRect pr = [sup convertRect:P.bounds fromCoordinateSpace:P];
                CGFloat b = CGRectGetMaxY(pr);
                if (b > top && b < top + 90) top = b;
            }
        }
        top = MAX(top, H * 0.25);
        return CGRectMake(0, top, W, H - top);
    }
    CGFloat safeTop = sup.safeAreaInsets.top;
    CGFloat bottom = kbTop < H ? kbTop - 2.0 : H - MAX(sup.safeAreaInsets.bottom, 8.0);
    CGFloat h = MAX(180.0, MIN(340.0, bottom - safeTop - 8.0));
    return CGRectMake(8, bottom - h, MAX(0, W - 16), h);
}

static void ClipLayoutHost(BOOL animated) {
    AACPanelVC *vc = gClipVC;
    UIView *h = vc.view, *sup = h.superview;
    if (!vc || !sup) return;
    CGRect f = ClipHostFrame(sup, vc.floating);
    void (^apply)(void) = ^{
        h.bounds = CGRectMake(0, 0, f.size.width, f.size.height);
        h.center = CGPointMake(CGRectGetMidX(f), CGRectGetMidY(f));
        [h layoutIfNeeded];
    };
    if (animated) [UIView animateWithDuration:0.25 animations:apply];
    else apply();
    if (gClipWin) gClipWin.panelRect = f;
    if (!vc.floating) [sup bringSubviewToFront:h];
}

static UIView *(*orig_kbHit)(id, SEL, CGPoint, UIEvent *);
static Class gKbHitClass;
static UIView *new_kbHit(id self, SEL _cmd, CGPoint pt, UIEvent *ev) {
    @try {
        AACPanelVC *vc = gClipVC;
        UIView *h = vc.view;
        if (vc && !vc.floating && h.window == self && !h.hidden) {
            CGPoint p = [h convertPoint:pt fromView:(UIView *)self];
            if ([h pointInside:p withEvent:ev]) {
                UIView *r = [h hitTest:p withEvent:ev];
                return r ?: h;
            }
        }
    } @catch (__unused id x) {}
    return orig_kbHit ? orig_kbHit(self, _cmd, pt, ev) : nil;
}

static void ClipHookKbHit(Class c) {
    if (gKbHitClass || !c) return;
    gKbHitClass = c;
    MSHookMessageEx(c, @selector(hitTest:withEvent:), (IMP)new_kbHit, (IMP *)&orig_kbHit);
}

static void ClipNotify(void) {
    static BOOL pending;
    if (pending) return;
    pending = YES;
    dispatch_async(dispatch_get_main_queue(), ^{
        pending = NO;
        [gClipVC reload];
    });
}

static void ClipHide(BOOL restore, void (^done)(void)) {
    AACPanelVC *vc = gClipVC;
    if (!vc) { if (done) done(); return; }
    gClipVC = nil;
    gClipKind = 0;
    AACClipWindow *w = gClipWin;
    gClipWin = nil;
    BOOL over = !vc.floating;
    [vc.view endEditing:YES];
    void (^fin)(BOOL) = ^(BOOL finished) {
        [vc.view removeFromSuperview];
        [vc removeFromParentViewController];
        w.hidden = YES;
        if (over && gOwnUI > 0) gOwnUI--;
        if (restore) {
            UIResponder *fr = gClipTarget;
            UIWindow *tw = gClipTargetWin;
            if (tw && !tw.isKeyWindow && fr && !fr.isFirstResponder) [tw makeKeyWindow];
            if (fr && !fr.isFirstResponder && fr.canBecomeFirstResponder) [fr becomeFirstResponder];
        }
        if (done) done();
    };
    [vc animateOut:fin];
}

static void ClipOpen(int kind, UIWindow *kbWin) {
    if (!(kind == 2 ? gCopyLogOn : gClipOn)) return;
    UIResponder *fr = KbFirstResponder();
    if (![fr conformsToProtocol:@protocol(UIKeyInput)]) fr = nil;
    gClipTarget = fr;
    UIWindow *fw = [fr isKindOfClass:UIView.class] ? ((UIView *)fr).window : nil;
    UIWindowScene *scene = fw.windowScene ?: kbWin.windowScene;
    if (!scene) {
        for (UIScene *sc in UIApplication.sharedApplication.connectedScenes) {
            if ([sc isKindOfClass:UIWindowScene.class] && sc.activationState == UISceneActivationStateForegroundActive) { scene = (UIWindowScene *)sc; break; }
        }
    }
    if (!fw && scene) {
        for (UIWindow *x in scene.windows) if (x.isKeyWindow) { fw = x; break; }
    }
    gClipTargetWin = fw;
    ClipLoad();
    ClipCheckPasteboard(YES);

    BOOL over = gClipOver && kbWin != nil;
    AACPanelVC *vc = kind == 2 ? (AACPanelVC *)[AACCopyLogVC new] : (AACPanelVC *)[AACKayokoVC new];
    vc.floating = !over;
    if (over) {
        gOwnUI++;
        ClipHookKbHit(kbWin.class);
        UIView *v = vc.view;
        objc_setAssociatedObject(v, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(v.layer, kNoTouch, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [kbWin addSubview:v];
    } else {
        if (!scene) return;
        AACClipWindow *w = [[AACClipWindow alloc] initWithWindowScene:scene];
        w.frame = scene.coordinateSpace.bounds;
        w.windowLevel = UIWindowLevelAlert + 10;
        w.backgroundColor = UIColor.clearColor;
        AACClipRootVC *root = [AACClipRootVC new];
        w.rootViewController = root;
        [root addChildViewController:vc];
        [root.view addSubview:vc.view];
        [vc didMoveToParentViewController:root];
        gClipWin = w;
        w.hidden = NO;
    }
    gClipVC = vc;
    gClipKind = kind;
    ClipLayoutHost(NO);
    [vc animateIn];
}

static void ClipToggle(int kind, UIWindow *kbWin) {
    if (!OnMain()) return;
    if (gClipVC) {
        BOOL same = gClipKind == kind;
        ClipHide(YES, same ? nil : ^{ ClipOpen(kind, kbWin); });
        return;
    }
    ClipOpen(kind, kbWin);
}

static void ClipOutsideTouch(UIWindow *w, UIEvent *e) {
    if (!gClipVC || !w || w == gClipWin) return;
    if (w.windowLevel > UIWindowLevelNormal + 1) return;
    NSString *cn = NSStringFromClass(w.class);
    if (KbName(cn) || [cn containsString:@"TextEffects"]) return;
    for (UITouch *t in e.allTouches) {
        if (t.phase == UITouchPhaseBegan && t.window == w) {
            dispatch_async(dispatch_get_main_queue(), ^{ ClipHide(NO, nil); });
            return;
        }
    }
}

static void KbInstallObservers(void) {
    NSNotificationCenter *nc = NSNotificationCenter.defaultCenter;
    NSOperationQueue *mq = NSOperationQueue.mainQueue;
    [nc addObserverForName:UIKeyboardWillShowNotification object:nil queue:mq usingBlock:^(NSNotification *n) {
        AACInstallForceSuggest();
    }];
    [nc addObserverForName:UIKeyboardWillChangeFrameNotification object:nil queue:mq usingBlock:^(NSNotification *n) {
        NSValue *v = n.userInfo[UIKeyboardFrameEndUserInfoKey];
        if (v) gKbEnd = v.CGRectValue;
        if (gClipVC) ClipLayoutHost(YES);
    }];
    [nc addObserverForName:UIKeyboardDidShowNotification object:nil queue:mq usingBlock:^(NSNotification *n) {
        NSValue *v = n.userInfo[UIKeyboardFrameEndUserInfoKey];
        if (v) gKbEnd = v.CGRectValue;
        KbPbRefresh(YES);
        KbBarUpdateStatesSoon();
        if (gClipVC) ClipLayoutHost(NO);
    }];
    [nc addObserverForName:UIKeyboardDidHideNotification object:nil queue:mq usingBlock:^(NSNotification *n) {
        gKbEnd = CGRectZero;
        KbTimerStop();
        if (gClipVC) ClipHide(NO, nil);
    }];
    void (^began)(NSNotification *) = ^(NSNotification *n) {
        if ([n.object isKindOfClass:UIResponder.class]) KbUndoTrack((UIResponder *)n.object);
        KbBarUpdateStatesSoon();
    };
    [nc addObserverForName:UITextFieldTextDidBeginEditingNotification object:nil queue:mq usingBlock:began];
    [nc addObserverForName:UITextViewTextDidBeginEditingNotification object:nil queue:mq usingBlock:began];
    void (^changed)(NSNotification *) = ^(NSNotification *n) {
        UIResponder *fr = gUndoFr;
        if (fr && n.object == fr) KbUndoTrack(fr);
        KbBarUpdateStatesSoon();
    };
    [nc addObserverForName:UITextFieldTextDidChangeNotification object:nil queue:mq usingBlock:changed];
    [nc addObserverForName:UITextViewTextDidChangeNotification object:nil queue:mq usingBlock:changed];
    [nc addObserverForName:UIPasteboardChangedNotification object:nil queue:mq usingBlock:^(NSNotification *n) {
        UIPasteboard *pb = n.object;
        if ([pb isKindOfClass:UIPasteboard.class] && ![pb.name isEqualToString:UIPasteboardNameGeneral]) return;
        KbPbRefresh(YES);
        ClipCheckPasteboard(NO);
        KbBarUpdateStatesSoon();
    }];
    [nc addObserverForName:UIApplicationDidBecomeActiveNotification object:nil queue:mq usingBlock:^(NSNotification *n) {
        KbPbRefresh(YES);
    }];
}


static NSString *const kIPATweaksImmortalizerAltKey = @"immortalized";
static NSString *const kIPATweaksPrefsNotify        = @"com.sergy.immortalizerjailed.updateprefs";
static NSString *const kIPATweaksAVCategoryPlayback = @"AVAudioSessionCategoryPlayback";

@protocol IPATweaksAudioSession <NSObject>
- (NSString *)category;
- (BOOL)setCategory:(NSString *)category withOptions:(NSUInteger)options error:(NSError **)outError;
- (BOOL)setActive:(BOOL)active error:(NSError **)outError;
@end

@protocol IPATweaksAudioPlayer <NSObject>
- (BOOL)isPlaying;
- (BOOL)play;
- (void)stop;
- (BOOL)prepareToPlay;
- (void)setVolume:(float)volume;
- (void)setNumberOfLoops:(NSInteger)loops;
@end

static Class IPATweaksAVClass(const char *name) {
    Class c = objc_getClass(name);
    if (!c) {
        dlopen("/System/Library/Frameworks/AVFAudio.framework/AVFAudio", RTLD_LAZY);
        dlopen("/System/Library/Frameworks/AVFoundation.framework/AVFoundation", RTLD_LAZY);
        c = objc_getClass(name);
    }
    return c;
}

static id<IPATweaksAudioSession> IPATweaksAudioSessionShared(void) {
    Class c = IPATweaksAVClass("AVAudioSession");
    return c ? ((id (*)(id, SEL))objc_msgSend)((id)c, sel_registerName("sharedInstance")) : nil;
}

static void IPATweaksRefreshBackgroundKeepAlive(void);
static void IPATweaksReadImmortalizerPrefs(void);
static NSInteger IPATweaksRealAppState(void);

@interface IPATweaksBackgroundKeepAliveService : NSObject
@property (nonatomic, strong) id<IPATweaksAudioPlayer> audioPlayer;
@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic, assign) NSUInteger bgTask;
@property (nonatomic, assign) BOOL isImmortalized;
@property (atomic, assign) BOOL playbackRunning;
+ (instancetype)sharedInstance;
- (BOOL)isRunning;
- (void)applyEnabled:(BOOL)enabled;
- (void)userDefaultsDidChange:(NSNotification *)n;
- (void)startTimer;
- (void)stopTimer;
- (void)timerFired;
- (BOOL)canHoldTask;
- (void)beginBackgroundAssertion;
- (void)endBackgroundAssertion;
- (void)startPlayingSilentAudio;
- (void)stopPlayingSilentAudio;
- (void)handleAudioInterruption:(NSNotification *)n;
- (void)handleRouteChange:(NSNotification *)n;
- (void)handleMediaServicesReset:(NSNotification *)n;
- (void)applicationDidEnterBackground:(NSNotification *)n;
- (void)applicationWillResignActive:(NSNotification *)n;
- (void)applicationDidBecomeActive:(NSNotification *)n;
- (void)aacLockEvent;
@end

// Sự kiện khoá / tắt màn hình (Darwin notification của SpringBoard).
static void AACLockNotify(CFNotificationCenterRef c, void *obs, CFNotificationName name, const void *o, CFDictionaryRef ui) {
    dispatch_async(dispatch_get_main_queue(), ^{ [[IPATweaksBackgroundKeepAliveService sharedInstance] aacLockEvent]; });
}

@implementation IPATweaksBackgroundKeepAliveService

+ (instancetype)sharedInstance {
    static IPATweaksBackgroundKeepAliveService *shared;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ shared = [[IPATweaksBackgroundKeepAliveService alloc] init]; });
    return shared;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _bgTask = UIBackgroundTaskInvalid;
        _isImmortalized = NO;
        NSNotificationCenter *nc = NSNotificationCenter.defaultCenter;
        [nc addObserver:self selector:@selector(userDefaultsDidChange:)      name:NSUserDefaultsDidChangeNotification          object:nil];
        [nc addObserver:self selector:@selector(applicationDidEnterBackground:) name:UIApplicationDidEnterBackgroundNotification object:nil];
        [nc addObserver:self selector:@selector(applicationWillResignActive:)   name:UIApplicationWillResignActiveNotification   object:nil];
        [nc addObserver:self selector:@selector(applicationDidBecomeActive:)    name:UIApplicationDidBecomeActiveNotification    object:nil];
        [nc addObserver:self selector:@selector(applicationDidBecomeActive:)    name:UIApplicationWillEnterForegroundNotification object:nil];
        id<IPATweaksAudioSession> session = IPATweaksAudioSessionShared();
        [nc addObserver:self selector:@selector(handleAudioInterruption:) name:@"AVAudioSessionInterruptionNotification"           object:session];
        [nc addObserver:self selector:@selector(handleRouteChange:)       name:@"AVAudioSessionRouteChangeNotification"            object:session];
        [nc addObserver:self selector:@selector(handleMediaServicesReset:) name:@"AVAudioSessionMediaServicesWereResetNotification" object:session];
        [nc addObserver:self selector:@selector(aacLockEvent) name:UIApplicationProtectedDataWillBecomeUnavailable object:nil];
        CFNotificationCenterRef dc = CFNotificationCenterGetDarwinNotifyCenter();
        CFNotificationCenterAddObserver(dc, (__bridge const void *)self, AACLockNotify, CFSTR("com.apple.springboard.lockcomplete"), NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
        CFNotificationCenterAddObserver(dc, (__bridge const void *)self, AACLockNotify, CFSTR("com.apple.springboard.hasBlankedScreen"), NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
        CFNotificationCenterAddObserver(dc, (__bridge const void *)self, AACLockNotify, CFSTR("com.apple.springboard.lockstate"), NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
    }
    return self;
}

// Khoá / tắt màn hình: giữ phiên âm thanh nền và quyền chạy nền để ứng dụng không bị tạm ngưng.
- (void)aacLockEvent {
    if (!self.isImmortalized) return;   // Chạy nền đã gồm cả khi tắt / khoá màn hình
    [self beginBackgroundAssertion];
    id<IPATweaksAudioSession> session = IPATweaksAudioSessionShared();
    [session setCategory:kIPATweaksAVCategoryPlayback withOptions:1 error:nil];
    [session setActive:YES error:nil];
    if (!self.timer) [self startTimer];
    if (!(self.audioPlayer && [self.audioPlayer isPlaying])) [self startPlayingSilentAudio];
}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
    CFNotificationCenterRemoveEveryObserver(CFNotificationCenterGetDarwinNotifyCenter(), (__bridge const void *)self);
    [self.timer invalidate];
    [self endBackgroundAssertion];
    [self stopPlayingSilentAudio];
}

- (BOOL)isRunning {
    return self.playbackRunning;
}

- (void)applyEnabled:(BOOL)enabled {
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{ [self applyEnabled:enabled]; });
        return;
    }
    if (enabled) {
        UIApplication *app = UIApplication.sharedApplication;
        if (!app) return;
        if (!self.isImmortalized) {
            self.isImmortalized = YES;
            [self startTimer];
            return;
        }
        if (self.bgTask == UIBackgroundTaskInvalid || self.bgTask == 0) [self beginBackgroundAssertion];
        if (self.audioPlayer && [self.audioPlayer isPlaying]) return;
        [self startPlayingSilentAudio];
    } else if (self.isImmortalized) {
        self.isImmortalized = NO;
        [self stopTimer];
    }
}

- (void)userDefaultsDidChange:(NSNotification *)n {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    BOOL on = [d boolForKey:kKeepAliveKey] ?: [d boolForKey:kIPATweaksImmortalizerAltKey];
    if (on == self.isImmortalized) return;
    IPATweaksRefreshBackgroundKeepAlive();
}

- (void)startTimer {
    [self.timer invalidate];
    [self beginBackgroundAssertion];
    self.timer = [NSTimer timerWithTimeInterval:1.5 target:self selector:@selector(timerFired) userInfo:nil repeats:YES];
    self.timer.tolerance = 0.5;
    [[NSRunLoop mainRunLoop] addTimer:self.timer forMode:NSRunLoopCommonModes];
    [self startPlayingSilentAudio];
}

- (void)stopTimer {
    [self endBackgroundAssertion];
    [self stopPlayingSilentAudio];
    [self.timer invalidate];
    self.timer = nil;
}

- (void)timerFired {
    if (!self.isImmortalized) return;
    if ((self.bgTask == UIBackgroundTaskInvalid || self.bgTask == 0) && [self canHoldTask]) [self beginBackgroundAssertion];
    id<IPATweaksAudioSession> session = IPATweaksAudioSessionShared();
    if (![[session category] isEqualToString:kIPATweaksAVCategoryPlayback]) {
        [session setCategory:kIPATweaksAVCategoryPlayback withOptions:1 error:nil];
        [session setActive:YES error:nil];
    }
    if (self.audioPlayer && [self.audioPlayer isPlaying]) {
        self.playbackRunning = YES;
    } else {
        [self startPlayingSilentAudio];
    }
}

- (BOOL)canHoldTask {
    UIApplication *app = UIApplication.sharedApplication;
    if (!app) return NO;
    if (IPATweaksRealAppState() != UIApplicationStateBackground) return YES;
    // Đã ở nền: nếu hệ thống không còn cấp thêm thời gian (không có nền âm thanh thật) thì để app tạm ngủ bình thường,
    // không xin task mới liên tục (xin liên tục khi đã hết giờ khiến hệ thống kết thúc tiến trình -> app mở lại từ đầu).
    return app.backgroundTimeRemaining > 6.0;
}

- (void)beginBackgroundAssertion {
    UIApplication *app = UIApplication.sharedApplication;
    if (!app) return;
    if (self.bgTask != UIBackgroundTaskInvalid && self.bgTask != 0) return;
    if (![self canHoldTask]) return;
    UIBackgroundTaskIdentifier old = self.bgTask;
    __weak IPATweaksBackgroundKeepAliveService *weakSelf = self;
    __block UIBackgroundTaskIdentifier taskId = UIBackgroundTaskInvalid;
    taskId = [app beginBackgroundTaskWithName:@"imj.keepalive" expirationHandler:^{
        IPATweaksBackgroundKeepAliveService *strongSelf = weakSelf;
        UIBackgroundTaskIdentifier t = taskId;
        taskId = UIBackgroundTaskInvalid;
        if (strongSelf && strongSelf.bgTask == t) strongSelf.bgTask = UIBackgroundTaskInvalid;
        if (t != UIBackgroundTaskInvalid) [UIApplication.sharedApplication endBackgroundTask:t];
    }];
    self.bgTask = taskId;
    if (old && old != UIBackgroundTaskInvalid && old != taskId) [app endBackgroundTask:old];
}

- (void)endBackgroundAssertion {
    if (self.bgTask != UIBackgroundTaskInvalid && self.bgTask != 0) {
        [UIApplication.sharedApplication endBackgroundTask:self.bgTask];
        self.bgTask = UIBackgroundTaskInvalid;
    }
}

- (void)startPlayingSilentAudio {
    id<IPATweaksAudioSession> session = IPATweaksAudioSessionShared();
    [session setCategory:kIPATweaksAVCategoryPlayback withOptions:1 error:nil];
    [session setActive:YES error:nil];
    if (self.audioPlayer) {
        [self.audioPlayer play];
        self.playbackRunning = [self.audioPlayer isPlaying];
    } else {
        NSData *wav = [[NSData alloc] initWithBase64EncodedString:
    @"UklGRkZWAABXQVZFZm10IBAAAAABAAEAIlYAACJWAAABAAgAZGF0YSJWAACAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA"
    @"gICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIA="
            options:NSDataBase64DecodingIgnoreUnknownCharacters];
        if (wav) {
            Class pc = IPATweaksAVClass("AVAudioPlayer");
            id p = pc ? [pc alloc] : nil;
            p = p ? ((id (*)(id, SEL, NSData *, NSError **))objc_msgSend)(p, sel_registerName("initWithData:error:"), wav, NULL) : nil;
            self.audioPlayer = p;
            [self.audioPlayer setVolume:1.0f];
            [self.audioPlayer setNumberOfLoops:-1];
            [self.audioPlayer prepareToPlay];
            [self.audioPlayer play];
            self.playbackRunning = [self.audioPlayer isPlaying];
        }
    }
}

- (void)stopPlayingSilentAudio {
    [self.audioPlayer stop];
    self.audioPlayer = nil;
    self.playbackRunning = NO;
}

- (void)handleAudioInterruption:(NSNotification *)n {
    if (!self.isImmortalized) return;
    id<IPATweaksAudioSession> session = IPATweaksAudioSessionShared();
    [session setCategory:kIPATweaksAVCategoryPlayback withOptions:1 error:nil];
    [session setActive:YES error:nil];
    [self.audioPlayer play];
    self.playbackRunning = [self.audioPlayer isPlaying];
}

- (void)handleRouteChange:(NSNotification *)n {
    if (!self.isImmortalized) return;
    id<IPATweaksAudioSession> session = IPATweaksAudioSessionShared();
    [session setCategory:kIPATweaksAVCategoryPlayback withOptions:1 error:nil];
    [session setActive:YES error:nil];
    if (![self.audioPlayer isPlaying]) [self.audioPlayer play];
    self.playbackRunning = [self.audioPlayer isPlaying];
}

- (void)handleMediaServicesReset:(NSNotification *)n {
    if (!self.isImmortalized) return;
    self.audioPlayer = nil;
    [self startPlayingSilentAudio];
}

- (void)applicationDidEnterBackground:(NSNotification *)n {
    if (!self.isImmortalized) return;
    [self beginBackgroundAssertion];
    id<IPATweaksAudioSession> session = IPATweaksAudioSessionShared();
    [session setCategory:kIPATweaksAVCategoryPlayback withOptions:1 error:nil];
    [session setActive:YES error:nil];
    if (self.audioPlayer && [self.audioPlayer isPlaying]) return;
    [self startPlayingSilentAudio];
}

- (void)applicationWillResignActive:(NSNotification *)n {
    if (!self.isImmortalized) return;
    [self beginBackgroundAssertion];
    id<IPATweaksAudioSession> session = IPATweaksAudioSessionShared();
    [session setCategory:kIPATweaksAVCategoryPlayback withOptions:1 error:nil];
    [session setActive:YES error:nil];
    if (self.audioPlayer && [self.audioPlayer isPlaying]) return;
    [self startPlayingSilentAudio];
}

- (void)applicationDidBecomeActive:(NSNotification *)n {
    IPATweaksRefreshBackgroundKeepAlive();
}

@end

static void IPATweaksApplyKeepAliveFromPrefs(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    BOOL on = [d boolForKey:kKeepAliveKey] ?: [d boolForKey:kIPATweaksImmortalizerAltKey];
    [[IPATweaksBackgroundKeepAliveService sharedInstance] applyEnabled:on];
}

static void IPATweaksRefreshBackgroundKeepAlive(void) {
    if ([NSThread isMainThread]) IPATweaksApplyKeepAliveFromPrefs();
    else dispatch_async(dispatch_get_main_queue(), ^{ IPATweaksApplyKeepAliveFromPrefs(); });
}

static BOOL IPATweaksIsBackgroundKeepAliveRunning(void) {
    return [[IPATweaksBackgroundKeepAliveService sharedInstance] isRunning];
}

static IMP gKAOrigSetActive;
static IMP gKAOrigSetActiveOpts;

static BOOL IPATweaksHook_setActive(id self, SEL _cmd, BOOL active, NSError **err) {
    if (!active && IPATweaksIsBackgroundKeepAliveRunning()) {
        if (err) *err = nil;
        return YES;
    }
    return gKAOrigSetActive ? ((BOOL (*)(id, SEL, BOOL, NSError **))gKAOrigSetActive)(self, _cmd, active, err) : YES;
}

static BOOL IPATweaksHook_setActiveOpts(id self, SEL _cmd, BOOL active, NSUInteger opts, NSError **err) {
    if (!active && IPATweaksIsBackgroundKeepAliveRunning()) {
        if (err) *err = nil;
        return YES;
    }
    return gKAOrigSetActiveOpts ? ((BOOL (*)(id, SEL, BOOL, NSUInteger, NSError **))gKAOrigSetActiveOpts)(self, _cmd, active, opts, err) : YES;
}

// App chủ hay tự đổi phiên âm thanh sang Ambient / SoloAmbient khi ra nền -> iOS tạm ngưng rồi đóng app,
// mở lại thì app khởi động lại từ đầu. Khi Chạy nền đang hoạt động, giữ loại Playback (trộn với âm thanh khác).
static IMP gKAOrigSetCat, gKAOrigSetCatOpts, gKAOrigSetCatModeOpts;
static BOOL AACKAFixCategory(NSString **cat, NSUInteger *opts) {
    if (!IPATweaksIsBackgroundKeepAliveRunning() || !cat || ![*cat isKindOfClass:NSString.class]) return NO;
    if (![*cat isEqualToString:@"AVAudioSessionCategoryAmbient"] && ![*cat isEqualToString:@"AVAudioSessionCategorySoloAmbient"]) return NO;
    *cat = kIPATweaksAVCategoryPlayback;
    if (opts) *opts |= 1;
    return YES;
}
static BOOL IPATweaksHook_setCategory(id self, SEL _cmd, NSString *cat, NSError **err) {
    NSUInteger o = 0;
    if (AACKAFixCategory(&cat, &o) && gKAOrigSetCatOpts)
        return ((BOOL (*)(id, SEL, NSString *, NSUInteger, NSError **))gKAOrigSetCatOpts)(self, sel_registerName("setCategory:withOptions:error:"), cat, o, err);
    return gKAOrigSetCat ? ((BOOL (*)(id, SEL, NSString *, NSError **))gKAOrigSetCat)(self, _cmd, cat, err) : YES;
}
static BOOL IPATweaksHook_setCategoryOpts(id self, SEL _cmd, NSString *cat, NSUInteger opts, NSError **err) {
    AACKAFixCategory(&cat, &opts);
    return gKAOrigSetCatOpts ? ((BOOL (*)(id, SEL, NSString *, NSUInteger, NSError **))gKAOrigSetCatOpts)(self, _cmd, cat, opts, err) : YES;
}
static BOOL IPATweaksHook_setCategoryModeOpts(id self, SEL _cmd, NSString *cat, NSString *mode, NSUInteger opts, NSError **err) {
    AACKAFixCategory(&cat, &opts);
    return gKAOrigSetCatModeOpts ? ((BOOL (*)(id, SEL, NSString *, NSString *, NSUInteger, NSError **))gKAOrigSetCatModeOpts)(self, _cmd, cat, mode, opts, err) : YES;
}

static void IPATweaksInstallAudioSessionHooks(void) {
    Class c = IPATweaksAVClass("AVAudioSession");
    if (!c) return;
    Method mc = class_getInstanceMethod(c, sel_registerName("setCategory:withOptions:error:"));
    if (mc) { gKAOrigSetCatOpts = method_getImplementation(mc); method_setImplementation(mc, (IMP)IPATweaksHook_setCategoryOpts); }
    mc = class_getInstanceMethod(c, sel_registerName("setCategory:error:"));
    if (mc) { gKAOrigSetCat = method_getImplementation(mc); method_setImplementation(mc, (IMP)IPATweaksHook_setCategory); }
    mc = class_getInstanceMethod(c, sel_registerName("setCategory:mode:options:error:"));
    if (mc) { gKAOrigSetCatModeOpts = method_getImplementation(mc); method_setImplementation(mc, (IMP)IPATweaksHook_setCategoryModeOpts); }
    Method m = class_getInstanceMethod(c, sel_registerName("setActive:error:"));
    if (m) {
        gKAOrigSetActive = method_getImplementation(m);
        method_setImplementation(m, (IMP)IPATweaksHook_setActive);
    }
    m = class_getInstanceMethod(c, sel_registerName("setActive:withOptions:error:"));
    if (m) {
        gKAOrigSetActiveOpts = method_getImplementation(m);
        method_setImplementation(m, (IMP)IPATweaksHook_setActiveOpts);
    }
}

static void IPATweaksKeepAlivePoll(NSUInteger attempt) {
    if (UIApplication.sharedApplication) {
        IPATweaksRefreshBackgroundKeepAlive();
        return;
    }
    if (attempt <= 0x2ed) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 20000000ull), dispatch_get_main_queue(), ^{
            IPATweaksKeepAlivePoll(attempt + 1);
        });
    }
}

static void IPATweaksBackgroundKeepAliveBootstrap(void) {
    static dispatch_once_t once, hooksOnce;
    dispatch_once(&once, ^{
        dispatch_once(&hooksOnce, ^{ IPATweaksInstallAudioSessionHooks(); });
        dispatch_async(dispatch_get_main_queue(), ^{ IPATweaksKeepAlivePoll(0); });
    });
}



// ---- Theo dõi trạng thái chạy để biết lần trước app có bị iOS đóng khi đang ở nền không (nguyên nhân "vào lại bị tải lại").
static void AACRunMark(BOOL bg) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d setObject:@{ @"bg": @(bg), @"t": @(NSDate.date.timeIntervalSince1970) } forKey:kRunStateKey];
}

static void AACRunCheckPrevious(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    NSDictionary *prev = [d dictionaryForKey:kRunStateKey];
    if ([prev[@"bg"] boolValue] && !PeekCrash().length) {
        NSTimeInterval since = NSDate.date.timeIntervalSince1970 - [prev[@"t"] doubleValue];
        NSDateFormatter *f = [NSDateFormatter new];
        f.dateFormat = @"dd/MM HH:mm:ss";
        NSString *when = [f stringFromDate:[NSDate dateWithTimeIntervalSince1970:[prev[@"t"] doubleValue]]];
        NSString *line = [NSString stringWithFormat:@"%@ — vào nền rồi bị iOS đóng (mở lại sau %.0f giây). Chạy nền: %@. Thường do thiếu bộ nhớ (Jetsam) hoặc app bị tạm ngưng khi đang giữ tệp/cơ sở dữ liệu.",
                          when, since, [d boolForKey:kKeepAliveKey] ? @"bật" : @"tắt"];
        NSString *old = [d stringForKey:kLastKillKey] ?: @"";
        NSString *all = old.length ? [line stringByAppendingFormat:@"\n%@", old] : line;
        if (all.length > 4000) all = [all substringToIndex:4000];
        [d setObject:all forKey:kLastKillKey];
    }
    AACRunMark(NO);
}

// ---- MetricKit: iOS gửi chẩn đoán crash / treo / watchdog của lần chạy trước (kể cả lỗi không bắt được bằng signal).
@interface AACMXSub : NSObject
@end
@implementation AACMXSub
- (void)aacSave:(NSArray *)payloads {
    if (![payloads isKindOfClass:NSArray.class] || !payloads.count) return;
    NSMutableString *s = [NSMutableString string];
    for (id p in payloads) {
        if (![p respondsToSelector:NSSelectorFromString(@"JSONRepresentation")]) continue;
        NSData *j = ((NSData *(*)(id, SEL))objc_msgSend)(p, NSSelectorFromString(@"JSONRepresentation"));
        NSString *t = j ? [[NSString alloc] initWithData:j encoding:NSUTF8StringEncoding] : nil;
        if (t.length) [s appendFormat:@"%@\n", t.length > 60000 ? [t substringToIndex:60000] : t];
    }
    if (!s.length) return;
    NSString *old = AACMXText() ?: @"";
    NSString *all = [s stringByAppendingString:old];
    if (all.length > 200000) all = [all substringToIndex:200000];
    [all writeToFile:AACMXPath() atomically:YES encoding:NSUTF8StringEncoding error:nil];
}
- (void)didReceiveDiagnosticPayloads:(NSArray *)payloads { [self aacSave:payloads]; }
- (void)didReceiveMetricPayloads:(NSArray *)payloads {}
@end

static void AACMetricKitStart(void) {
    static AACMXSub *sub;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        dlopen("/System/Library/Frameworks/MetricKit.framework/MetricKit", RTLD_LAZY);
        Class M = NSClassFromString(@"MXMetricManager");
        if (!M) return;
        Protocol *pr = objc_getProtocol("MXMetricManagerSubscriber");
        if (pr) class_addProtocol(AACMXSub.class, pr);
        sub = [AACMXSub new];
        @try {
            id mgr = [M valueForKey:@"sharedManager"];
            SEL past = NSSelectorFromString(@"pastDiagnosticPayloads");
            if ([mgr respondsToSelector:past]) [sub aacSave:((NSArray *(*)(id, SEL))objc_msgSend)(mgr, past)];
            SEL add = NSSelectorFromString(@"addSubscriber:");
            if ([mgr respondsToSelector:add]) ((void (*)(id, SEL, id))objc_msgSend)(mgr, add, sub);
        } @catch (__unused id x) {}
    });
}

typedef struct { __unsafe_unretained Class cls; SEL sel; IMP orig; } IPATweaksIMHookEntry;

static IMP  gIMOrigAppState, gIMOrigPostName, gIMOrigPost, gIMOrigSetDelegate, gIMOrigWillPresent;
static BOOL gIMInBackground;
static BOOL gIMEnabled;
static NSUInteger gIMSuppressed;
static NSSet *gIMBgNames;
static IPATweaksIMHookEntry gIMHooks[32];
static NSUInteger gIMHookCount;

static NSInteger IPATweaksRealAppState(void) {
    UIApplication *app = UIApplication.sharedApplication;
    if (!app) return UIApplicationStateActive;
    if (gIMOrigAppState) return ((NSInteger (*)(id, SEL))gIMOrigAppState)(app, @selector(applicationState));
    return (NSInteger)app.applicationState;
}

// Dọn cache của tweak khi vào nền / thiếu bộ nhớ để tiến trình nhẹ hơn, đỡ bị hệ thống thu hồi khi đang ngủ.
static void AACTrimMemory(void) {
    @try {
        [gKbCache removeAllObjects];
        [gClipImgs removeAllObjects];
    } @catch (__unused id x) {}
}

static BOOL IPATweaksIMIsSuppressedName(NSString *name) {
    if (!name || name.length < 12 || [name characterAtIndex:0] != 'U') return NO;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        gIMBgNames = [[NSSet alloc] initWithObjects:UIApplicationWillResignActiveNotification,
                                                    UIApplicationDidEnterBackgroundNotification,
                                                    UISceneWillDeactivateNotification,
                                                    UISceneDidEnterBackgroundNotification, nil];
    });
    return [gIMBgNames containsObject:name];
}

static void IPATweaksIMTrackState(NSString *name) {
    if (!name || name.length < 12 || [name characterAtIndex:0] != 'U') return;
    if (name == UIApplicationDidEnterBackgroundNotification || [name isEqualToString:UIApplicationDidEnterBackgroundNotification]) {
        if (!gIMInBackground) dispatch_async(dispatch_get_main_queue(), ^{ AACTrimMemory(); AACRunMark(YES); });
        gIMInBackground = YES;
    } else if (name == UIApplicationWillEnterForegroundNotification || [name isEqualToString:UIApplicationWillEnterForegroundNotification]) {
        if (gIMInBackground) dispatch_async(dispatch_get_main_queue(), ^{ AACRunMark(NO); });
        gIMInBackground = NO;
    }
}

static NSInteger IPATweaksIMHook_applicationState(id self, SEL _cmd) {
    if (gIMEnabled) return UIApplicationStateActive;
    return gIMOrigAppState ? ((NSInteger (*)(id, SEL))gIMOrigAppState)(self, _cmd) : UIApplicationStateActive;
}

static void IPATweaksIMHook_postNameObjUser(id self, SEL _cmd, NSString *name, id obj, NSDictionary *ui) {
    IPATweaksIMTrackState(name);
    if (gIMEnabled && IPATweaksIMIsSuppressedName(name)) {
        gIMSuppressed++;
    } else if (gIMOrigPostName) {
        ((void (*)(id, SEL, id, id, id))gIMOrigPostName)(self, _cmd, name, obj, ui);
    }
}

static void IPATweaksIMHook_postNotification(id self, SEL _cmd, NSNotification *n) {
    if (n) IPATweaksIMTrackState(n.name);
    if (gIMEnabled && n && IPATweaksIMIsSuppressedName(n.name)) {
        gIMSuppressed++;
    } else if (gIMOrigPost) {
        ((void (*)(id, SEL, id))gIMOrigPost)(self, _cmd, n);
    }
}

static void IPATweaksIMHook_willPresent(id self, SEL _cmd, id center, id notification, void (^handler)(NSUInteger)) {
    if (gIMEnabled && gIMInBackground == YES) {
        handler(0x13);
    } else if (gIMOrigWillPresent) {
        ((void (*)(id, SEL, id, id, id))gIMOrigWillPresent)(self, _cmd, center, notification, handler);
    } else {
        handler(0);
    }
}

static void IPATweaksIMHook_setDelegate(id self, SEL _cmd, id delegate) {
    if (gIMOrigSetDelegate) ((void (*)(id, SEL, id))gIMOrigSetDelegate)(self, _cmd, delegate);
    if (!delegate) return;
    Method m = class_getInstanceMethod([delegate class], sel_registerName("userNotificationCenter:willPresentNotification:withCompletionHandler:"));
    if (!m) return;
    IMP imp = method_getImplementation(m);
    if (imp == (IMP)IPATweaksIMHook_willPresent) return;
    gIMOrigWillPresent = imp;
    method_setImplementation(m, (IMP)IPATweaksIMHook_willPresent);
}

static void IPATweaksIMHook_delegateEvent(id self, SEL _cmd, id arg) {
    if (gIMEnabled) { gIMSuppressed++; return; }
    Class cls = object_getClass(self);
    for (NSUInteger i = 0; i < gIMHookCount; i++) {
        if (gIMHooks[i].sel == _cmd && (gIMHooks[i].cls == cls || [self isKindOfClass:gIMHooks[i].cls])) {
            if (gIMHooks[i].orig) ((void (*)(id, SEL, id))gIMHooks[i].orig)(self, _cmd, arg);
            return;
        }
    }
}

static void IPATweaksIMHookInstanceMethod(id obj, SEL sel) {
    if (!obj || !sel || gIMHookCount > 0x1f) return;
    Class cls = object_getClass(obj);
    if (!cls) return;
    Method m = class_getInstanceMethod(cls, sel);
    if (!m) return;
    IMP imp = method_getImplementation(m);
    if (imp == (IMP)IPATweaksIMHook_delegateEvent) return;
    for (NSUInteger i = 0; i < gIMHookCount; i++)
        if (gIMHooks[i].cls == cls && gIMHooks[i].sel == sel) return;
    if (!class_addMethod(cls, sel, (IMP)IPATweaksIMHook_delegateEvent, method_getTypeEncoding(m)))
        method_setImplementation(m, (IMP)IPATweaksIMHook_delegateEvent);
    gIMHooks[gIMHookCount].cls = cls;
    gIMHooks[gIMHookCount].sel = sel;
    gIMHooks[gIMHookCount].orig = imp;
    gIMHookCount++;
}

static void IPATweaksIMInstallDelegateHooks(void) {
    UIApplication *app = UIApplication.sharedApplication;
    if (!app) return;
    id del = app.delegate;
    if (del) {
        IPATweaksIMHookInstanceMethod(del, sel_registerName("applicationWillResignActive:"));
        IPATweaksIMHookInstanceMethod(del, sel_registerName("applicationDidEnterBackground:"));
    }
    if ([app respondsToSelector:sel_registerName("connectedScenes")]) {
        for (UIScene *scene in app.connectedScenes) {
            if ([scene respondsToSelector:sel_registerName("delegate")]) {
                id sd = scene.delegate;
                if (sd) {
                    IPATweaksIMHookInstanceMethod(sd, sel_registerName("sceneWillResignActive:"));
                    IPATweaksIMHookInstanceMethod(sd, sel_registerName("sceneDidEnterBackground:"));
                }
            }
        }
    }
}

static void IPATweaksReadImmortalizerPrefs(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    gIMEnabled = [d boolForKey:kKeepAliveKey] ?: [d boolForKey:kIPATweaksImmortalizerAltKey];
    IPATweaksRefreshBackgroundKeepAlive();
}

static void IPATweaksPrefsDarwinCallback(CFNotificationCenterRef c, void *o, CFNotificationName n, const void *obj, CFDictionaryRef u) {
    IPATweaksReadImmortalizerPrefs();
}

static void IPATweaksReplaceMethod(Class c, SEL sel, IMP imp, IMP *orig) {
    Method m = c ? class_getInstanceMethod(c, sel) : NULL;
    if (!m) return;
    *orig = method_getImplementation(m);
    method_setImplementation(m, imp);
}

static void IPATweaksInstallImmortalizerRuntimeHooks(void) {
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        IPATweaksReplaceMethod(objc_getClass("UIApplication"), sel_registerName("applicationState"),
                               (IMP)IPATweaksIMHook_applicationState, &gIMOrigAppState);
        Class nc = [NSNotificationCenter class];
        IPATweaksReplaceMethod(nc, sel_registerName("postNotificationName:object:userInfo:"),
                               (IMP)IPATweaksIMHook_postNameObjUser, &gIMOrigPostName);
        IPATweaksReplaceMethod(nc, sel_registerName("postNotification:"),
                               (IMP)IPATweaksIMHook_postNotification, &gIMOrigPost);
        IPATweaksReplaceMethod(objc_getClass("UNUserNotificationCenter"), sel_registerName("setDelegate:"),
                               (IMP)IPATweaksIMHook_setDelegate, &gIMOrigSetDelegate);

        NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
        (void)[center addObserverForName:UIApplicationDidEnterBackgroundNotification object:nil queue:nil usingBlock:^(NSNotification *n) {
            gIMInBackground = YES;
            IPATweaksRefreshBackgroundKeepAlive();
        }];
        (void)[center addObserverForName:UIApplicationWillEnterForegroundNotification object:nil queue:nil usingBlock:^(NSNotification *n) {
            gIMInBackground = NO;
            IPATweaksRefreshBackgroundKeepAlive();
        }];
        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), NULL, IPATweaksPrefsDarwinCallback,
                                        (__bridge CFStringRef)kIPATweaksPrefsNotify, NULL,
                                        CFNotificationSuspensionBehaviorDeliverImmediately);
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 1000000000ull), dispatch_get_main_queue(), ^{
            IPATweaksIMInstallDelegateHooks();
        });
        IPATweaksReadImmortalizerPrefs();
    });
}

static void IPATweaksSetBackgroundKeepAliveEnabled(BOOL on) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d setBool:on forKey:kKeepAliveKey];
    [d setBool:on forKey:kIPATweaksImmortalizerAltKey];
    [d synchronize];
    notify_post(kIPATweaksPrefsNotify.UTF8String);
    IPATweaksRefreshBackgroundKeepAlive();
}


static BOOL gBarHooksDone;

static BOOL AACIsVCClass(Class c) {
    Class vc = UIViewController.class;
    for (Class k = c; k; k = class_getSuperclass(k)) if (k == vc) return YES;
    return NO;
}

static void AACHookBarGetter(Method m, BOOL home) {
    SEL sel = method_getName(m);
    IMP orig = method_getImplementation(m);
    if (!orig) return;
    BOOL (^blk)(id) = ^BOOL(id s) {
        if (home ? gHideHome : gHideSB) return YES;
        return ((BOOL (*)(id, SEL))orig)(s, sel);
    };
    method_setImplementation(m, imp_implementationWithBlock(blk));
}

static void AACScanBarClass(Class c, NSMutableSet *seen) {
    if (!c || !AACIsVCClass(c)) return;
    NSValue *key = [NSValue valueWithPointer:(__bridge const void *)c];
    if ([seen containsObject:key]) return;
    [seen addObject:key];
    unsigned int n = 0;
    Method *ml = class_copyMethodList(c, &n);
    if (!ml) return;
    SEL s1 = @selector(prefersStatusBarHidden), s2 = @selector(prefersHomeIndicatorAutoHidden);
    for (unsigned int i = 0; i < n; i++) {
        SEL s = method_getName(ml[i]);
        if (s == s1) AACHookBarGetter(ml[i], NO);
        else if (s == s2) AACHookBarGetter(ml[i], YES);
    }
    free(ml);
}

static void AACInstallBarHooks(void) {
    if (gBarHooksDone || !OnMain()) return;
    gBarHooksDone = YES;
    NSMutableSet *seen = [NSMutableSet new];
    for (NSString *n in @[@"UIViewController", @"UINavigationController", @"UITabBarController",
                          @"UISplitViewController", @"UIPageViewController"])
        AACScanBarClass(NSClassFromString(n), seen);
    NSString *bp = NSBundle.mainBundle.bundlePath;
    NSString *tail = [[bp.stringByDeletingLastPathComponent lastPathComponent] stringByAppendingPathComponent:bp.lastPathComponent];
    const char *needle = tail.UTF8String;
    uint32_t cnt = _dyld_image_count();
    for (uint32_t i = 0; needle && i < cnt; i++) {
        const char *path = _dyld_get_image_name(i);
        if (!path || !strstr(path, needle)) continue;
        unsigned int nc = 0;
        const char **names = objc_copyClassNamesForImage(path, &nc);
        if (!names) continue;
        for (unsigned int j = 0; j < nc; j++) AACScanBarClass(objc_getClass(names[j]), seen);
        free(names);
    }
    Class ac = UIApplication.class;
    SEL l1 = sel_registerName("setStatusBarHidden:");
    Method m1 = class_getInstanceMethod(ac, l1);
    if (m1) {
        IMP o1 = method_getImplementation(m1);
        void (^b1)(id, BOOL) = ^(id a, BOOL h) { ((void (*)(id, SEL, BOOL))o1)(a, l1, gHideSB ? YES : h); };
        method_setImplementation(m1, imp_implementationWithBlock(b1));
    }
    SEL l2 = sel_registerName("setStatusBarHidden:withAnimation:");
    Method m2 = class_getInstanceMethod(ac, l2);
    if (m2) {
        IMP o2 = method_getImplementation(m2);
        void (^b2)(id, BOOL, NSInteger) = ^(id a, BOOL h, NSInteger an) { ((void (*)(id, SEL, BOOL, NSInteger))o2)(a, l2, gHideSB ? YES : h, an); };
        method_setImplementation(m2, imp_implementationWithBlock(b2));
    }
}

static void AACVCWalk(UIViewController *vc, int depth) {
    if (!vc || depth > 14) return;
    [vc setNeedsStatusBarAppearanceUpdate];
    [vc setNeedsUpdateOfHomeIndicatorAutoHidden];
    for (UIViewController *c in [vc.childViewControllers copy]) AACVCWalk(c, depth + 1);
    UIViewController *p = vc.presentedViewController;
    if (p && p.presentingViewController == vc) AACVCWalk(p, depth + 1);
}

static void AACApplySystemBars(void) {
    if (!OnMain()) { dispatch_async(dispatch_get_main_queue(), ^{ AACApplySystemBars(); }); return; }
    if (gHideSB || gHideHome) AACInstallBarHooks();
    if (!gBarHooksDone) return;
    UIApplication *app = UIApplication.sharedApplication;
    if (!app) return;
    id vb = [NSBundle.mainBundle objectForInfoDictionaryKey:@"UIViewControllerBasedStatusBarAppearance"];
    BOOL vcBased = [vb respondsToSelector:@selector(boolValue)] ? [vb boolValue] : YES;
    static BOOL legacySet;
    if (!vcBased) {
        SEL l1 = sel_registerName("setStatusBarHidden:");
        if ([app respondsToSelector:l1] && (gHideSB || legacySet)) {
            ((void (*)(id, SEL, BOOL))objc_msgSend)(app, l1, gHideSB);
            legacySet = gHideSB;
        }
    }
    for (UIScene *s in app.connectedScenes) {
        if (![s isKindOfClass:UIWindowScene.class]) continue;
        for (UIWindow *w in [((UIWindowScene *)s).windows copy]) AACVCWalk(w.rootViewController, 0);
    }
}

static __unsafe_unretained NSBundle *gMainBundleRef;

static NSArray *AACPatchedModes(id orig) {
    NSMutableArray *m = [orig isKindOfClass:NSArray.class] ? [(NSArray *)orig mutableCopy] : [NSMutableArray new];
    if (![m containsObject:@"audio"]) [m addObject:@"audio"];
    return m;
}

static NSDictionary *AACMakePatchedInfo(NSDictionary *d) {
    NSMutableDictionary *m = [d mutableCopy];
    m[@"UIBackgroundModes"] = AACPatchedModes(d[@"UIBackgroundModes"]);
    return m;
}

static NSDictionary *AACPatchedInfo(NSDictionary *d) {
    static NSDictionary *src, *out;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ src = d; out = AACMakePatchedInfo(d); });
    return d == src ? out : AACMakePatchedInfo(d);
}

%hook NSBundle
- (NSDictionary *)infoDictionary {
    NSDictionary *d = %orig;
    if (!gBgDeclare || !d || self != gMainBundleRef) return d;
    return AACPatchedInfo(d);
}
- (id)objectForInfoDictionaryKey:(NSString *)key {
    id r = %orig;
    if (gBgDeclare && self == gMainBundleRef && [key isKindOfClass:NSString.class] && [key isEqualToString:@"UIBackgroundModes"])
        return AACPatchedModes(r);
    return r;
}
- (NSString *)localizedStringForKey:(NSString *)key value:(NSString *)value table:(NSString *)tableName {
    NSString *r = %orig;
    if (!gExtOn) return r;
    return AACExtLocalized(r, self, __builtin_return_address(0));
}
%end

static BOOL IsFacebookFamily(void) {
    NSBundle *b = NSBundle.mainBundle;
    NSString *bid = [b.bundleIdentifier lowercaseString] ?: @"";
    NSString *exe = [[b objectForInfoDictionaryKey:@"CFBundleExecutable"] lowercaseString] ?: @"";
    return [bid containsString:@"facebook"] || [bid containsString:@"messenger"] ||
           [exe isEqualToString:@"facebook"] || [exe isEqualToString:@"messenger"];
}

static NSUncaughtExceptionHandler *gPrevEH;

static void AACExceptionHandler(NSException *e) {
    @try {
        NSMutableString *t = [NSMutableString stringWithFormat:@"%@: %@\n", e.name, e.reason];
        for (NSString *l in e.callStackSymbols) {
            [t appendFormat:@"%@\n", l];
            if (t.length > 6000) break;
        }
        // Ảnh nhị phân của tweak/dylib (không gồm thư viện hệ thống) để biết dylib nào gây lỗi.
        [t appendString:@"Images:\n"];
        uint32_t ic = _dyld_image_count();
        for (uint32_t i = 0; i < ic; i++) {
            const char *nm = _dyld_get_image_name(i);
            if (!nm || !strncmp(nm, "/System/", 8) || !strncmp(nm, "/usr/lib/", 9)) continue;
            [t appendFormat:@"%p %s\n", (const void *)_dyld_get_image_header(i), nm];
            if (t.length > 12000) break;
        }
        NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
        [d setObject:t forKey:kCrashKey];
        [d synchronize];
    } @catch (__unused id x) {}
    if (gPrevEH) gPrevEH(e);
}

static void InstallEH(int n) {
    ReinstallSignals();
    NSUncaughtExceptionHandler *cur = NSGetUncaughtExceptionHandler();
    if (cur != AACExceptionHandler) {
        gPrevEH = cur;
        NSSetUncaughtExceptionHandler(AACExceptionHandler);
    }
    if (n < 8) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ InstallEH(n + 1); });
}

static NSString *SigPathStr(void) { return gSigPath[0] ? [NSString stringWithUTF8String:gSigPath] : nil; }

static NSString *PeekCrash(void) {
    NSString *t = [NSUserDefaults.standardUserDefaults stringForKey:kCrashKey];
    NSString *sp = SigPathStr();
    NSString *sg = sp ? [NSString stringWithContentsOfFile:sp encoding:NSUTF8StringEncoding error:nil] : nil;
    if (!t.length && !sg.length) return nil;
    NSMutableString *m = [NSMutableString new];
    if (t.length) [m appendFormat:@"[NSException]\n%@\n", t];
    if (sg.length) [m appendFormat:@"[Signal]\n%@\n", sg];
    return m;
}

static void ClearCrash(void) {
    [NSUserDefaults.standardUserDefaults removeObjectForKey:kCrashKey];
    NSString *sp = SigPathStr();
    if (sp) [NSFileManager.defaultManager removeItemAtPath:sp error:nil];
}

static void NotifyPrevCrash(int attempt) {
    NSUserDefaults *ud = NSUserDefaults.standardUserDefaults;
    NSString *t = PeekCrash();
    if (!t.length || [[ud stringForKey:@"AccentColorAll_CrashNotified"] isEqualToString:t]) return;
    UIViewController *top = TopVC();
    if (!top || VCBusy(top)) {
        if (attempt < 12) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ NotifyPrevCrash(attempt + 1); });
        return;
    }
    [ud setObject:t forKey:@"AccentColorAll_CrashNotified"];
    UIPasteboard.generalPasteboard.string = t;
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:AACL(@"Lần chạy trước bị crash")
        message:AACL(@"Nhật ký lỗi đã được sao chép. Hãy gửi cho tác giả để khắc phục. Xem lại tại Accent → Khác.")
        preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [top presentViewController:ac animated:YES completion:nil];
}

%ctor {
    @autoreleasepool {
        NSString *bp = NSBundle.mainBundle.bundlePath;
        if (!bp || [bp.pathExtension isEqualToString:@"appex"]) return;
        [NSUserDefaults.standardUserDefaults registerDefaults:@{ kMasterKey: @YES, kKbBarKey: @YES, kKbTopKey: @NO, kKeepAliveKey: @YES,
                                                                 kClipKey: @YES, kCopyLogKey: @NO, kClipAutoKey: @YES, kClipImgKey: @YES,
                                                                 kBgDeclareKey: @YES, kHideSBKey: @NO, kHideHomeKey: @NO,
                                                                 kTouchOnKey: @NO, kTouchRecKey: @NO,
                                                                 kTrigTap2Key: @YES, kTrigHold3Key: @NO,
                                                                 kTrigTap3Key: @NO, kTrigSwDownKey: @NO, kTrigSwUpKey: @NO }];
        AACLangInit();
        InstallSignals();
        InstallEH(0);
        AACRunCheckPrevious();
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ AACMetricKitStart(); });
        gSafe = IsFacebookFamily();
        gMainBundleRef = NSBundle.mainBundle;
        RefreshCache();
        %init;
        %init(AACContents);
        InstallDockBar();
        @try { AACExtInit(); } @catch (__unused id x) {}
        AACFontSetup();
        AACFontScaleInit();
        AACTouchReload();
        AACTriggerReload();
        AACBgLoad();
        if (gBgOn) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.8 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ @try { AACBgApplyAll(); } @catch (__unused id x) {} });
        if (gSafe) { %init(AACFacebook); AACInstallCTFontHooks(); }
        AACInstallForceSuggest();
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ AACInstallForceSuggest(); });
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ AACInstallForceSuggest(); });
        KbInstallObservers();
        (void)[NSNotificationCenter.defaultCenter addObserverForName:UIApplicationDidReceiveMemoryWarningNotification object:nil queue:nil
                                                          usingBlock:^(NSNotification *n) { AACTrimMemory(); }];
        dispatch_async(dispatch_get_main_queue(), ^{ @try { AACApplySystemBars(); } @catch (__unused id x) {} });
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            @try { AACApplySystemBars(); } @catch (__unused id x) {}
        });
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(4.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            @try { NotifyPrevCrash(0); } @catch (__unused id x) {}
        });
        IPATweaksBackgroundKeepAliveBootstrap();
        dispatch_async(dispatch_get_main_queue(), ^{ IPATweaksInstallImmortalizerRuntimeHooks(); });
    }
}
