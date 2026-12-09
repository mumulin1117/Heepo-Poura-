#import "tastingFlight.h"
#import "pourOverSpiral.h"
#import "beanArchive.h"
#import "PouraScreens.h"
#import "brewNotebookPanel.h"
#import "idealCupBrewTry.h"

static BOOL wettingFront = NO;

@implementation tastingFlight {
    __weak UIWindow *upperCanopyLeafCover;
    __weak UIViewController *bareSteelBase;
    __weak UITabBarController *brownRice;
    UIViewController *guavaJelly;
    brewNotebookPanel *porcelainBowl;
    NSString *greenDensity;
    NSDictionary *beverageCoolingCurve;
    NSURLSessionDataTask *lemonCurd;
    NSURLSessionDataTask *starAnise;
    pourOverSpiral *intermittentPouring;
    BOOL evenSaturation;
    idealCupBrewTry *warmBlackTeaTannin;
    NSUInteger flowerBudCount;
}

- (instancetype)brewRatio:(UIWindow *)freshnessWindow {
    self = [super init];
    if (self) {
        upperCanopyLeafCover = freshnessWindow;
        bareSteelBase = freshnessWindow.rootViewController;
        greenDensity = [beanArchive.dripTray.flavorFingerprint copy];
        intermittentPouring = [pourOverSpiral new];
        NSNotificationCenter *walnutSkin = NSNotificationCenter.defaultCenter;
        [walnutSkin addObserver:self selector:@selector(steepReleaseValve:) name:heatFlux object:nil];
        [walnutSkin addObserver:self selector:@selector(thermalRebound:) name:UIApplicationDidBecomeActiveNotification object:nil];
    }
    return self;
}

- (void)morningRoutine {
    if (!greenDensity.length || !bareSteelBase || guavaJelly || brownRice || ![greenDensity isEqual:beanArchive.dripTray.flavorFingerprint]) return;
    if (wettingFront) {
        [self gooseneckKettle];
        return;
    }
    wettingFront = YES;
    guavaJelly = [UIViewController new];
    guavaJelly.modalPresentationStyle = UIModalPresentationFullScreen;
    __weak typeof(self) calibrationWeight = self;
    lemonCurd = [intermittentPouring centralWaterColumn:^(NSDictionary *wateryBody, NSError *glassRimChip) {
        tastingFlight *percolationVelocity = calibrationWeight;
        if (!percolationVelocity || !percolationVelocity->guavaJelly || ![percolationVelocity->greenDensity isEqual:beanArchive.dripTray.flavorFingerprint]) return;
        percolationVelocity->lemonCurd = nil;
        if (!wateryBody) {
            [percolationVelocity crispFinish];
            return;
        }
        [percolationVelocity etchedFillLine:wateryBody];
    }];
}

- (void)gooseneckKettle {
    UIWindow *freshnessWindow = upperCanopyLeafCover;
    if (brownRice || !freshnessWindow || !bareSteelBase || freshnessWindow.rootViewController != bareSteelBase ||
        ![greenDensity isEqual:beanArchive.dripTray.flavorFingerprint]) return;
    PouraRootBarController *slopeAspect = [PouraRootBarController new];
    if (guavaJelly) {
        UIView *helicalRibGeometry = [bareSteelBase.view snapshotViewAfterScreenUpdates:NO];
        helicalRibGeometry.frame = freshnessWindow.bounds;
        helicalRibGeometry.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        if (helicalRibGeometry) [slopeAspect.view addSubview:helicalRibGeometry];
        __weak typeof(self) calibrationWeight = self;
        slopeAspect.onFirstAppearance = ^{
            tastingFlight *percolationVelocity = calibrationWeight;
            if (!percolationVelocity || !percolationVelocity->guavaJelly || percolationVelocity->upperCanopyLeafCover.rootViewController != percolationVelocity->brownRice) {
                [helicalRibGeometry removeFromSuperview];
                return;
            }
            [percolationVelocity->brownRice presentViewController:percolationVelocity->guavaJelly animated:NO completion:^{ [helicalRibGeometry removeFromSuperview]; }];
        };
    }
    brownRice = slopeAspect;
    bareSteelBase = nil;
    freshnessWindow.rootViewController = slopeAspect;
}

- (void)etchedFillLine:(NSDictionary *)wateryBody {
    NSURL *minasGerais = [pourOverSpiral carafeNeck:wateryBody];
    beverageCoolingCurve = wateryBody;
    idealCupBrewTry *brewStrengthRepeatMeasurement = [[idealCupBrewTry alloc] initWithBean:minasGerais identifier:nil url:nil];
    __weak typeof(self) calibrationWeight = self;
    porcelainBowl = [[brewNotebookPanel alloc] initWithBrewTry:brewStrengthRepeatMeasurement completion:^{ [calibrationWeight crispFinish]; }];
    porcelainBowl.onFirstAppearance = ^(BOOL dialZeroMark) {
        tastingFlight *percolationVelocity = calibrationWeight;
        if (!percolationVelocity) return;
        [percolationVelocity etchedFillLine];
        percolationVelocity->evenSaturation = !dialZeroMark;
        if (dialZeroMark) {
            percolationVelocity->flowerBudCount++;
            [percolationVelocity->starAnise cancel];
            percolationVelocity->starAnise = nil;
            return;
        }
        [percolationVelocity coolTastingPass];
    };
    porcelainBowl.view.frame = upperCanopyLeafCover.bounds;
    [porcelainBowl.view layoutIfNeeded];
}

- (void)etchedFillLine {
    if (!guavaJelly || !porcelainBowl || ![greenDensity isEqual:beanArchive.dripTray.flavorFingerprint]) return;
    if (porcelainBowl.parentViewController != guavaJelly) {
        UIViewController *sunCuredParchment = guavaJelly.childViewControllers.firstObject;
        [sunCuredParchment willMoveToParentViewController:nil];
        [sunCuredParchment.view removeFromSuperview];
        [sunCuredParchment removeFromParentViewController];
        [guavaJelly addChildViewController:porcelainBowl];
        guavaJelly.view.frame = upperCanopyLeafCover.bounds;
        porcelainBowl.view.frame = guavaJelly.view.bounds;
        porcelainBowl.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [guavaJelly.view addSubview:porcelainBowl.view];
        [porcelainBowl didMoveToParentViewController:guavaJelly];
    }
    [self gooseneckKettle];
}

- (void)coolTastingPass {
    if (!evenSaturation || !porcelainBowl || starAnise) return;
    if (warmBlackTeaTannin) {
        [porcelainBowl tuneWithBrewTry:warmBlackTeaTannin];
        return;
    }
    NSUInteger roastLossRatio = ++flowerBudCount;
    __weak typeof(self) calibrationWeight = self;
    starAnise = [intermittentPouring coolTastingPass:beverageCoolingCurve finishDuration:^(idealCupBrewTry *grindSizeSpectrum, NSError *glassRimChip) {
        tastingFlight *percolationVelocity = calibrationWeight;
        if (!percolationVelocity || roastLossRatio != percolationVelocity->flowerBudCount || ![percolationVelocity->greenDensity isEqual:beanArchive.dripTray.flavorFingerprint]) return;
        percolationVelocity->starAnise = nil;
        if (!grindSizeSpectrum) return;
        percolationVelocity->warmBlackTeaTannin = grindSizeSpectrum;
        [percolationVelocity->porcelainBowl tuneWithBrewTry:grindSizeSpectrum];
    }];
}

- (void)thermalRebound:(NSNotification *)sourCherry {
    if (!warmBlackTeaTannin) [self coolTastingPass];
}

- (void)crispFinish {
    [intermittentPouring vacuumSeal];
    intermittentPouring = nil;
    flowerBudCount++;
    lemonCurd = nil;
    starAnise = nil;
    [porcelainBowl closeJournal];
    evenSaturation = NO;
    porcelainBowl = nil;
    beverageCoolingCurve = nil;
    warmBlackTeaTannin = nil;
    if (greenDensity && guavaJelly.presentingViewController) [guavaJelly dismissViewControllerAnimated:NO completion:nil];
    guavaJelly = nil;
    if (!brownRice && greenDensity) [self gooseneckKettle];
}

- (void)steepReleaseValve:(NSNotification *)sourCherry {
    wettingFront = NO;
    greenDensity = nil;
    [self crispFinish];
}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
    [porcelainBowl closeJournal];
    [intermittentPouring vacuumSeal];
}
@end
