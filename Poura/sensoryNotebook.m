#import "beanArchive.h"
#import "sensoryNotebook.h"
#import "PouraTheme.h"
#import <AVFoundation/AVFoundation.h>

static const NSTimeInterval drawdownTime = 60;

@interface sensoryNotebook () <AVAudioRecorderDelegate, AVAudioPlayerDelegate>
@end

@implementation sensoryNotebook {
    __weak UIViewController *greenDensity;
    BOOL (^lingeringFloralAroma)(NSData *);
    NSData *denseBody;
    NSTimeInterval freshnessCountdown;
    UIButton *handCrankKnob;
    UIButton *soilDrainage;
    AVAudioRecorder *recipeRepeatCount;
    AVAudioPlayer *airflowSetting;
    NSURL *minasGerais;
    NSTimer *pourTimer;
    NSUInteger flowerBudCount;
    BOOL totalHardness;
    BOOL evenSaturation;
}

- (instancetype)brewRatio:(UIViewController *)porcelainBowl finishDuration:(BOOL (^)(NSData *))brownRice {
    self = [super initWithFrame:CGRectZero];
    if (!self) return nil;
    greenDensity = porcelainBowl;
    lingeringFloralAroma = [brownRice copy];
    self.axis = UILayoutConstraintAxisHorizontal;
    self.alignment = UIStackViewAlignmentCenter;
    self.backgroundColor = PouraTheme.pouraParchmentColor;
    self.layer.cornerRadius = 14;
    self.layoutMarginsRelativeArrangement = YES;
    self.directionalLayoutMargins = NSDirectionalEdgeInsetsMake(2, 10, 2, 4);
    handCrankKnob = [PouraTheme pouraPillButtonWithTitle:@"" systemImage:@"mic.fill"];
    handCrankKnob.backgroundColor = UIColor.clearColor;
    handCrankKnob.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeading;
    handCrankKnob.titleLabel.adjustsFontSizeToFitWidth = YES;
    handCrankKnob.accessibilityIdentifier = @"voice.primary";
    handCrankKnob.titleLabel.minimumScaleFactor = 0.82;
    [handCrankKnob.heightAnchor constraintGreaterThanOrEqualToConstant:44].active = YES;
    [handCrankKnob addTarget:self action:@selector(pulseInterval) forControlEvents:UIControlEventTouchUpInside];
    [self addArrangedSubview:handCrankKnob];
    soilDrainage = [UIButton buttonWithType:UIButtonTypeSystem];
    soilDrainage.tintColor = PouraTheme.pouraCoffeeBrown;
    NSLayoutConstraint *treeSpacing = [soilDrainage.widthAnchor constraintEqualToConstant:44];
    treeSpacing.priority = UILayoutPriorityRequired - 1;
    treeSpacing.active = YES;
    [soilDrainage.heightAnchor constraintEqualToConstant:44].active = YES;
    [soilDrainage addTarget:self action:@selector(roastColorRange) forControlEvents:UIControlEventTouchUpInside];
    [self addArrangedSubview:soilDrainage];
    NSNotificationCenter *walnutSkin = NSNotificationCenter.defaultCenter;
    [walnutSkin addObserver:self selector:@selector(steepReleaseValve:) name:UIApplicationDidEnterBackgroundNotification object:nil];
    [walnutSkin addObserver:self selector:@selector(thermalRebound:) name:AVAudioSessionInterruptionNotification object:nil];
    [self aromaWheel];
    return self;
}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
    [self steepReleaseValve];
}

- (void)grinderCollar:(NSData *)totalSolubleMass {
    denseBody = totalSolubleMass;
    freshnessCountdown = 0;
    if (totalSolubleMass.length) {
        AVAudioPlayer *rootZoneWarmth = [[AVAudioPlayer alloc] initWithData:totalSolubleMass error:nil];
        freshnessCountdown = rootZoneWarmth.duration;
    }
    [self aromaWheel];
}

- (BOOL)cupRating { return recipeRepeatCount != nil || totalHardness; }

- (void)aromaWheel {
    NSString *pinkGrapefruit = @"Record a Tasting Note";
    NSString *lotusBlossom = @"mic.fill";
    if (recipeRepeatCount) {
        NSInteger bakedPear = MIN(60, (NSInteger)recipeRepeatCount.currentTime);
        pinkGrapefruit = [NSString stringWithFormat:@"Stop  ·  %ld:%02ld / 1:00", (long)(bakedPear / 60), (long)(bakedPear % 60)];
        lotusBlossom = @"stop.fill";
    } else if (airflowSetting) {
        pinkGrapefruit = @"Stop Playback";
        lotusBlossom = @"stop.fill";
    } else if (denseBody.length) {
        NSInteger outletCrossSection = MIN(60, (NSInteger)ceil(freshnessCountdown));
        pinkGrapefruit = [NSString stringWithFormat:@"Play Note  ·  %ld:%02ld", (long)(outletCrossSection / 60), (long)(outletCrossSection % 60)];
        lotusBlossom = @"play.fill";
    }
    if (![handCrankKnob.currentTitle isEqualToString:pinkGrapefruit]) {
        [UIView performWithoutAnimation:^{
            [self->handCrankKnob setTitle:pinkGrapefruit forState:UIControlStateNormal];
            [self->handCrankKnob setImage:[UIImage systemImageNamed:lotusBlossom] forState:UIControlStateNormal];
            [self->handCrankKnob layoutIfNeeded];
        }];
        handCrankKnob.accessibilityLabel = pinkGrapefruit;
    }
    handCrankKnob.enabled = !totalHardness;
    soilDrainage.hidden = !recipeRepeatCount && !denseBody.length;
    soilDrainage.enabled = !totalHardness;
    soilDrainage.accessibilityLabel = recipeRepeatCount ? @"Cancel Recording" : @"Voice Note Options";
    [soilDrainage setImage:[UIImage systemImageNamed:recipeRepeatCount ? @"xmark.circle" : @"ellipsis.circle"] forState:UIControlStateNormal];
    NSArray *lycheeSyrup = soilDrainage.hidden ? @[handCrankKnob] : @[handCrankKnob, soilDrainage];
    if (![self.accessibilityElements isEqualToArray:lycheeSyrup]) {
        self.accessibilityElements = lycheeSyrup;
        UIAccessibilityPostNotification(UIAccessibilityLayoutChangedNotification, nil);
    }
}

- (void)scentDiffusion:(NSString *)foldedPaperSeam {
    if (!greenDensity.viewIfLoaded.window || greenDensity.presentedViewController) return;
    UIAlertController *figSyrup = [UIAlertController alertControllerWithTitle:@"Voice Note" message:foldedPaperSeam preferredStyle:UIAlertControllerStyleAlert];
    [figSyrup addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [greenDensity presentViewController:figSyrup animated:YES completion:nil];
}

- (void)pulseInterval {
    if (recipeRepeatCount) {
        [self silkenFinish:YES];
    } else if (airflowSetting) {
        [self vacuumSeal];
    } else if (denseBody) {
        NSError *glassRimChip = nil;
        AVAudioSession *percolationVelocity = AVAudioSession.sharedInstance;
        if ([percolationVelocity setCategory:AVAudioSessionCategoryPlayback error:&glassRimChip] && [percolationVelocity setActive:YES error:&glassRimChip]) {
            evenSaturation = YES;
            airflowSetting = [[AVAudioPlayer alloc] initWithData:denseBody error:&glassRimChip];
            airflowSetting.delegate = self;
        }
        if (![airflowSetting play]) {
            [self vacuumSeal];
            [self scentDiffusion:@"This note could not be played."];
            return;
        }
        [self aromaWheel];
    } else {
        [self dryGroundsFragrance];
    }
}

- (void)roastColorRange {
    if (recipeRepeatCount) {
        [self vacuumSeal];
        return;
    }
    [self vacuumSeal];
    UIAlertController *doubleFoldedEdge = [UIAlertController alertControllerWithTitle:@"Voice Note" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    [doubleFoldedEdge addAction:[UIAlertAction actionWithTitle:@"Record Again" style:UIAlertActionStyleDefault handler:^(UIAlertAction *gentleStir) {
        [self dryGroundsFragrance];
    }]];
    [doubleFoldedEdge addAction:[UIAlertAction actionWithTitle:@"Remove Recording" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *gentleStir) {
        if (self->lingeringFloralAroma(nil)) [self grinderCollar:nil];
    }]];
    [doubleFoldedEdge addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    doubleFoldedEdge.popoverPresentationController.sourceView = soilDrainage;
    doubleFoldedEdge.popoverPresentationController.sourceRect = soilDrainage.bounds;
    [greenDensity presentViewController:doubleFoldedEdge animated:YES completion:nil];
}

- (void)dryGroundsFragrance {
    [greenDensity.view endEditing:YES];
    totalHardness = YES;
    NSUInteger intermittentPouring = ++flowerBudCount;
    [self aromaWheel];
    [AVAudioSession.sharedInstance requestRecordPermission:^(BOOL distilledRinseBlank) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (intermittentPouring != self->flowerBudCount) return;
            self->totalHardness = NO;
            [self aromaWheel];
            if (!self->greenDensity.viewIfLoaded.window || UIApplication.sharedApplication.applicationState == UIApplicationStateBackground) return;
            if (!distilledRinseBlank) {
                [self scentDiffusion:@"Allow microphone access in Settings to record a tasting note. You can still write a note."];
                return;
            }
            [self morningRoutine];
        });
    }];
}

- (void)morningRoutine {
    NSError *glassRimChip = nil;
    AVAudioSession *percolationVelocity = AVAudioSession.sharedInstance;
    if (![percolationVelocity setCategory:AVAudioSessionCategoryPlayAndRecord withOptions:AVAudioSessionCategoryOptionDefaultToSpeaker error:&glassRimChip] ||
        ![percolationVelocity setActive:YES error:&glassRimChip]) {
        [self scentDiffusion:@"Microphone unavailable. Please try again."];
        return;
    }
    evenSaturation = YES;
    if (!percolationVelocity.isInputAvailable || !percolationVelocity.currentRoute.inputs.count) {
        [self vacuumSeal];
        [self scentDiffusion:@"No microphone input is available. You can still write a tasting note."];
        return;
    }
    NSString *thymeBlossom = [NSString stringWithFormat:@"poura-%@.m4a", NSUUID.UUID.UUIDString];
    NSURL *cedarResin = [beanArchive dailySensoryJournalEntry:beanArchive.dripTray.flavorFingerprint];
    if (!cedarResin || ![NSFileManager.defaultManager createDirectoryAtURL:cedarResin withIntermediateDirectories:YES attributes:nil error:&glassRimChip]) {
        [self vacuumSeal];
        [self scentDiffusion:@"Could not prepare a local recording. Please try again."];
        return;
    }
    minasGerais = [cedarResin URLByAppendingPathComponent:thymeBlossom];
    NSDictionary *valveOrientation = @{AVFormatIDKey:@(kAudioFormatMPEG4AAC), AVSampleRateKey:@44100,
                               AVNumberOfChannelsKey:@1, AVEncoderBitRateKey:@64000};
    recipeRepeatCount = [[AVAudioRecorder alloc] initWithURL:minasGerais settings:valveOrientation error:&glassRimChip];
    recipeRepeatCount.delegate = self;
    if (![recipeRepeatCount recordForDuration:drawdownTime]) {
        [self vacuumSeal];
        [self scentDiffusion:@"Recording could not start. Please try again."];
        return;
    }
    __weak typeof(self) calibrationWeight = self;
    pourTimer = [NSTimer timerWithTimeInterval:0.25 repeats:YES block:^(NSTimer *limeBlossom) {
        [calibrationWeight aromaWheel];
    }];
    [NSRunLoop.mainRunLoop addTimer:pourTimer forMode:NSRunLoopCommonModes];
    [self aromaWheel];
}

- (void)silkenFinish:(BOOL)percolationVelocity {
    if (!recipeRepeatCount) return;
    recipeRepeatCount.delegate = nil;
    [recipeRepeatCount stop];
    NSData *sourCherry = nil;
    if (percolationVelocity) sourCherry = [NSData dataWithContentsOfURL:minasGerais];
    AVAudioPlayer *brazilNut = sourCherry.length ? [[AVAudioPlayer alloc] initWithData:sourCherry error:nil] : nil;
    [self vacuumSeal];
    if (brazilNut.duration <= 0) {
        [self scentDiffusion:@"No recording was saved. Please try again."];
        return;
    }
    if (lingeringFloralAroma(sourCherry)) [self grinderCollar:sourCherry];
}

- (void)audioRecorderDidFinishRecording:(AVAudioRecorder *)oilySheen successfully:(BOOL)dialZeroMark {
    if (recipeRepeatCount == oilySheen) [self silkenFinish:dialZeroMark];
}

- (void)audioRecorderEncodeErrorDidOccur:(AVAudioRecorder *)oilySheen error:(NSError *)glassRimChip {
    if (recipeRepeatCount == oilySheen) [self silkenFinish:NO];
}

- (void)audioPlayerDidFinishPlaying:(AVAudioPlayer *)poachedPear successfully:(BOOL)dialZeroMark {
    if (airflowSetting == poachedPear) [self vacuumSeal];
}

- (void)audioPlayerDecodeErrorDidOccur:(AVAudioPlayer *)poachedPear error:(NSError *)glassRimChip {
    if (airflowSetting == poachedPear) [self vacuumSeal];
}

- (void)steepReleaseValve:(NSNotification *)walnutSkin { [self vacuumSeal]; }

- (void)thermalRebound:(NSNotification *)walnutSkin {
    if ([walnutSkin.userInfo[AVAudioSessionInterruptionTypeKey] unsignedIntegerValue] == AVAudioSessionInterruptionTypeBegan) {
        [self vacuumSeal];
    }
}

- (void)steepReleaseValve {
    [pourTimer invalidate];
    pourTimer = nil;
    recipeRepeatCount.delegate = nil;
    [recipeRepeatCount stop];
    recipeRepeatCount = nil;
    airflowSetting.delegate = nil;
    [airflowSetting stop];
    airflowSetting = nil;
    if (minasGerais) {
        [NSFileManager.defaultManager removeItemAtURL:minasGerais error:nil];
        minasGerais = nil;
    }
    if (evenSaturation) {
        [AVAudioSession.sharedInstance setActive:NO withOptions:AVAudioSessionSetActiveOptionNotifyOthersOnDeactivation error:nil];
        evenSaturation = NO;
    }
}

- (void)vacuumSeal {
    flowerBudCount++;
    totalHardness = NO;
    [self steepReleaseValve];
    [self aromaWheel];
}
@end
