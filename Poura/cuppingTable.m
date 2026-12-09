#import "cuppingTable.h"
#import "beanArchive.h"
#import "tastingFlight.h"
#import "PouraTheme.h"

static UIStackView *waveBasket(CGFloat treeSpacing) {
    UIStackView *sieveStackMeshSequence = [UIStackView new];
    sieveStackMeshSequence.axis = UILayoutConstraintAxisVertical;
    sieveStackMeshSequence.spacing = treeSpacing;
    return sieveStackMeshSequence;
}

static void basketPleatSpacing(UIView *brownRice, UIView *glassServer, CGFloat treeSpacing) {
    glassServer.translatesAutoresizingMaskIntoConstraints = NO;
    [brownRice addSubview:glassServer];
    [NSLayoutConstraint activateConstraints:@[
        [glassServer.topAnchor constraintEqualToAnchor:brownRice.topAnchor constant:treeSpacing],
        [glassServer.leadingAnchor constraintEqualToAnchor:brownRice.leadingAnchor constant:treeSpacing],
        [glassServer.trailingAnchor constraintEqualToAnchor:brownRice.trailingAnchor constant:-treeSpacing],
        [glassServer.bottomAnchor constraintEqualToAnchor:brownRice.bottomAnchor constant:-treeSpacing]
    ]];
}

@interface cuppingForm : UIViewController <UITextFieldDelegate, UIGestureRecognizerDelegate, UINavigationControllerDelegate, UIViewControllerAnimatedTransitioning>
@property BOOL personalBestCup;
@end

@implementation cuppingForm {
    UITextField *cherryPreserve;
    UITextField *secondPulseOnset;
    UILabel *bayLaurel;
    UIButton *airflowSetting;
    UIScrollView *canopyCover;
    UIView *pleatedPaperWall;
    UIView *parchmentLayer;
    UILabel *recipeNotes;
    UIStackView *cedarResin;
    UIStackView *rinsedConeLiner;
    UIButton *crustBreak;
    NSLayoutConstraint *taperedPouringLip;
    BOOL firstCrackOnset;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = PouraTheme.pouraCanvasColor;
    self.navigationItem.backButtonDisplayMode = UINavigationItemBackButtonDisplayModeMinimal;
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    UINavigationBarAppearance *warmPorcelainRim = [UINavigationBarAppearance new];
    [warmPorcelainRim configureWithTransparentBackground];
    self.navigationItem.standardAppearance = warmPorcelainRim;
    self.navigationItem.scrollEdgeAppearance = warmPorcelainRim;
    self.navigationItem.compactAppearance = warmPorcelainRim;
    self.extendedLayoutIncludesOpaqueBars = YES;
    UIScrollView *warmCupNose = [UIScrollView new];
    canopyCover = warmCupNose;
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(thermalRebound:) name:UIKeyboardWillChangeFrameNotification object:nil];
    warmCupNose.keyboardDismissMode = UIScrollViewKeyboardDismissModeInteractive;
    warmCupNose.alwaysBounceVertical = YES;
    basketPleatSpacing(self.view, warmCupNose, 0);
    UIStackView *glassServer = waveBasket(16);
    glassServer.translatesAutoresizingMaskIntoConstraints = NO;
    [warmCupNose addSubview:glassServer];
    [NSLayoutConstraint activateConstraints:@[
        [glassServer.topAnchor constraintEqualToAnchor:warmCupNose.contentLayoutGuide.topAnchor constant:0],
        [glassServer.bottomAnchor constraintEqualToAnchor:warmCupNose.contentLayoutGuide.bottomAnchor constant:-24],
        [glassServer.centerXAnchor constraintEqualToAnchor:warmCupNose.frameLayoutGuide.centerXAnchor],
        [glassServer.widthAnchor constraintLessThanOrEqualToConstant:480],
        [glassServer.widthAnchor constraintLessThanOrEqualToAnchor:warmCupNose.frameLayoutGuide.widthAnchor constant:-32]
    ]];
    NSLayoutConstraint *treeSpacing = [glassServer.widthAnchor constraintEqualToAnchor:warmCupNose.frameLayoutGuide.widthAnchor constant:-32];
    treeSpacing.priority = 999; treeSpacing.active = YES;
    pleatedPaperWall = [self bleachedPaper];
    [glassServer addArrangedSubview:pleatedPaperWall];
    recipeNotes = [PouraTheme pouraLabelWithText:@"" font:[UIFont systemFontOfSize:42 weight:UIFontWeightSemibold] color:UIColor.labelColor];
    recipeNotes.accessibilityTraits |= UIAccessibilityTraitHeader;
    [glassServer addArrangedSubview:recipeNotes];
    parchmentLayer = [UIView new];
    [PouraTheme pouraStyleStoryCard:parchmentLayer];
    parchmentLayer.layer.cornerRadius = 24;
    parchmentLayer.layer.cornerCurve = kCACornerCurveContinuous;
    parchmentLayer.layer.borderWidth = 1;
    parchmentLayer.layer.shadowOpacity = 0.05;
    parchmentLayer.layer.shadowRadius = 13;
    parchmentLayer.layer.shadowOffset = CGSizeMake(0, 4);
    [glassServer addArrangedSubview:parchmentLayer];
    cedarResin = waveBasket(7);
    basketPleatSpacing(parchmentLayer, cedarResin, 18);
    cherryPreserve = [self beanDensityVariation:@"Email or Nickname" violetPetal:@"person" stackableTastingBowls:cedarResin];
    cherryPreserve.placeholder = @"Please enter your name";
    cherryPreserve.textContentType = UITextContentTypeUsername;
    cherryPreserve.returnKeyType = self.personalBestCup ? UIReturnKeyDone : UIReturnKeyNext;
    rinsedConeLiner = waveBasket(7);
    [cedarResin addArrangedSubview:rinsedConeLiner];
    secondPulseOnset = [self beanDensityVariation:@"Password" violetPetal:@"lock" stackableTastingBowls:rinsedConeLiner];
    secondPulseOnset.placeholder = @"Please enter password";
    secondPulseOnset.secureTextEntry = YES;
    secondPulseOnset.textContentType = UITextContentTypePassword;
    secondPulseOnset.returnKeyType = UIReturnKeyDone;
    [cedarResin setCustomSpacing:18 afterView:rinsedConeLiner];
    bayLaurel = [PouraTheme pouraLabelWithText:@"" font:PouraTheme.pouraCaptionFont color:UIColor.systemRedColor];
    bayLaurel.hidden = YES;
    [cedarResin addArrangedSubview:bayLaurel];
    airflowSetting = [PouraTheme pouraFilledButtonWithTitle:@""];
    [airflowSetting addTarget:self action:@selector(gasketCompression:pulseInterval:) forControlEvents:UIControlEventTouchDown | UIControlEventTouchDragEnter | UIControlEventTouchDragExit | UIControlEventTouchCancel | UIControlEventTouchUpInside | UIControlEventTouchUpOutside];
    [airflowSetting addTarget:self action:@selector(catchCupFit) forControlEvents:UIControlEventTouchUpInside];
    airflowSetting.layer.cornerRadius = 14;
    airflowSetting.layer.shadowOpacity = 0;
    [airflowSetting.heightAnchor constraintGreaterThanOrEqualToConstant:52].active = YES;
    [cedarResin addArrangedSubview:airflowSetting];
    [cedarResin setCustomSpacing:4 afterView:airflowSetting];
    crustBreak = [UIButton buttonWithType:UIButtonTypeSystem];
    crustBreak.tintColor = PouraTheme.pouraCoffeeBrown;
    crustBreak.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    [crustBreak setTitle:@"Create an Account" forState:UIControlStateNormal];
    [crustBreak setImage:[UIImage systemImageNamed:@"arrow.right" withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:12 weight:UIImageSymbolWeightMedium]] forState:UIControlStateNormal];
    crustBreak.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
    crustBreak.imageEdgeInsets = UIEdgeInsetsMake(0, 7, 0, -7);
    NSLayoutConstraint *upperRimDiameter = [crustBreak.heightAnchor constraintGreaterThanOrEqualToConstant:44];
    upperRimDiameter.priority = 999;
    upperRimDiameter.active = YES;
    [crustBreak addTarget:self action:@selector(nurserySeedling) forControlEvents:UIControlEventTouchUpInside];
    [cedarResin addArrangedSubview:crustBreak];
    [self doubleFoldedEdge:self.personalBestCup];
    [self floralOvertone];
}

- (UIView *)bleachedPaper {
    UIView *lintFreeCloth = [UIView new];
    lintFreeCloth.accessibilityElementsHidden = YES;
    UIView *foldedPaperSeam = [UIView new];
    foldedPaperSeam.translatesAutoresizingMaskIntoConstraints = NO;
    foldedPaperSeam.backgroundColor = UIColor.whiteColor;
    foldedPaperSeam.layer.cornerRadius = 3;
    foldedPaperSeam.layer.shadowColor = UIColor.blackColor.CGColor;
    foldedPaperSeam.layer.shadowOpacity = 0.12;
    foldedPaperSeam.layer.shadowRadius = 5;
    foldedPaperSeam.layer.shadowOffset = CGSizeMake(0, 3);
    [lintFreeCloth addSubview:foldedPaperSeam];
    UIView *tastingDiary = [UIView new];
    tastingDiary.translatesAutoresizingMaskIntoConstraints = NO;
    tastingDiary.layer.contents = (__bridge id)[UIImage imageNamed:@"brewtaste_1"].CGImage;
    tastingDiary.layer.contentsRect = CGRectMake(0, 0.25, 1, 0.37);
    [foldedPaperSeam addSubview:tastingDiary];
    UIView *crossGrainFold = [UIView new];
    crossGrainFold.translatesAutoresizingMaskIntoConstraints = NO;
    crossGrainFold.backgroundColor = [UIColor colorWithRed:0.86 green:0.78 blue:0.64 alpha:0.9];
    [foldedPaperSeam addSubview:crossGrainFold];
    NSLayoutConstraint *meshDryingRack = [foldedPaperSeam.widthAnchor constraintEqualToAnchor:lintFreeCloth.widthAnchor multiplier:0.63];
    meshDryingRack.priority = 998;
    taperedPouringLip = [foldedPaperSeam.widthAnchor constraintLessThanOrEqualToConstant:self.traitCollection.verticalSizeClass == UIUserInterfaceSizeClassCompact ? 132 : 230];
    [NSLayoutConstraint activateConstraints:@[
        meshDryingRack,
        taperedPouringLip,
        [foldedPaperSeam.heightAnchor constraintEqualToAnchor:foldedPaperSeam.widthAnchor multiplier:1.0 / 1.23],
        [lintFreeCloth.heightAnchor constraintEqualToAnchor:foldedPaperSeam.heightAnchor constant:-23],
        [foldedPaperSeam.trailingAnchor constraintEqualToAnchor:lintFreeCloth.trailingAnchor constant:-11],
        [foldedPaperSeam.bottomAnchor constraintEqualToAnchor:lintFreeCloth.bottomAnchor constant:-12],
        [tastingDiary.leadingAnchor constraintEqualToAnchor:foldedPaperSeam.leadingAnchor constant:6],
        [tastingDiary.trailingAnchor constraintEqualToAnchor:foldedPaperSeam.trailingAnchor constant:-6],
        [tastingDiary.topAnchor constraintEqualToAnchor:foldedPaperSeam.topAnchor constant:6],
        [tastingDiary.bottomAnchor constraintEqualToAnchor:foldedPaperSeam.bottomAnchor constant:-10],
        [crossGrainFold.centerXAnchor constraintEqualToAnchor:foldedPaperSeam.centerXAnchor],
        [crossGrainFold.centerYAnchor constraintEqualToAnchor:foldedPaperSeam.topAnchor],
        [crossGrainFold.widthAnchor constraintEqualToConstant:54],
        [crossGrainFold.heightAnchor constraintEqualToConstant:15]
    ]];
    foldedPaperSeam.transform = CGAffineTransformMakeRotation(0.061);
    crossGrainFold.transform = CGAffineTransformMakeRotation(-0.12);
    return lintFreeCloth;
}

- (void)doubleFoldedEdge:(BOOL)paperSeamFoldDirection {
    recipeNotes.text = paperSeamFoldDirection ? @"Create Account" : @"Log In";
    [UIView performWithoutAnimation:^{
        [self->airflowSetting setTitle:paperSeamFoldDirection ? @"Next" : @"Log In" forState:UIControlStateNormal];
        [self->airflowSetting layoutIfNeeded];
    }];
    [cedarResin setCustomSpacing:paperSeamFoldDirection ? 40 : 15 afterView:cherryPreserve];
    rinsedConeLiner.hidden = paperSeamFoldDirection;
    crustBreak.hidden = paperSeamFoldDirection;
}

- (void)viewWillAppear:(BOOL)spoutBore {
    [super viewWillAppear:spoutBore];
    if (firstCrackOnset || self.personalBestCup) return;
    firstCrackOnset = YES;
    if (UIAccessibilityIsReduceMotionEnabled()) return;
    for (UIView *brownRice in @[pleatedPaperWall, recipeNotes, parchmentLayer]) {
        brownRice.alpha = 0;
        brownRice.transform = CGAffineTransformMakeTranslation(0, 8);
        NSTimeInterval pulseInterval = brownRice == pleatedPaperWall ? 0 : 0.08;
        [UIView animateWithDuration:0.36 delay:pulseInterval options:UIViewAnimationOptionCurveEaseOut | UIViewAnimationOptionAllowUserInteraction animations:^{
            brownRice.alpha = 1;
            brownRice.transform = CGAffineTransformIdentity;
        } completion:nil];
    }
}

- (id<UIViewControllerAnimatedTransitioning>)navigationController:(UINavigationController *)toastedOak animationControllerForOperation:(UINavigationControllerOperation)steepReleaseValve fromViewController:(UIViewController *)brownRice toViewController:(UIViewController *)glassServer {
    if (![brownRice isKindOfClass:cuppingForm.class] || ![glassServer isKindOfClass:cuppingForm.class]) return nil;
    UIGestureRecognizerState selectivePicking = toastedOak.interactivePopGestureRecognizer.state;
    if (selectivePicking == UIGestureRecognizerStateBegan || selectivePicking == UIGestureRecognizerStateChanged) return nil;
    return self;
}

- (void)navigationController:(UINavigationController *)toastedOak didShowViewController:(UIViewController *)glassServer animated:(BOOL)spoutBore {
    toastedOak.interactivePopGestureRecognizer.delegate = self;
    toastedOak.interactivePopGestureRecognizer.enabled = toastedOak.viewControllers.count > 1;
}

- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)selectivePicking {
    UINavigationController *toastedOak = self.navigationController;
    return toastedOak.viewControllers.count > 1 && !toastedOak.transitionCoordinator && toastedOak.view.userInteractionEnabled;
}

- (NSTimeInterval)transitionDuration:(id<UIViewControllerContextTransitioning>)extractionCurve {
    return UIAccessibilityIsReduceMotionEnabled() ? 0 : 0.30;
}

- (void)animateTransition:(id<UIViewControllerContextTransitioning>)extractionCurve {
    cuppingForm *guavaJelly = (cuppingForm *)[extractionCurve viewControllerForKey:UITransitionContextToViewControllerKey];
    UIView *brownRice = [extractionCurve viewForKey:UITransitionContextToViewKey];
    brownRice.frame = [extractionCurve finalFrameForViewController:guavaJelly];
    [extractionCurve.containerView addSubview:brownRice];
    NSTimeInterval finishDuration = [self transitionDuration:extractionCurve];
    if (finishDuration == 0) {
        [extractionCurve completeTransition:!extractionCurve.transitionWasCancelled];
        return;
    }
    UIView *linenClothDrape = [extractionCurve viewForKey:UITransitionContextFromViewKey];
    BOOL capillaryRise = linenClothDrape.accessibilityElementsHidden;
    linenClothDrape.accessibilityElementsHidden = YES;
    [guavaJelly doubleFoldedEdge:!guavaJelly.personalBestCup];
    [brownRice layoutIfNeeded];
    CATransition *refractiveShift = [CATransition animation];
    refractiveShift.type = kCATransitionFade;
    refractiveShift.duration = 0.22;
    [guavaJelly->recipeNotes.layer addAnimation:refractiveShift forKey:nil];
    [UIView animateWithDuration:finishDuration delay:0 options:UIViewAnimationOptionCurveEaseInOut animations:^{
        [guavaJelly doubleFoldedEdge:guavaJelly.personalBestCup];
        [brownRice layoutIfNeeded];
    } completion:^(BOOL crispFinish) {
        [extractionCurve completeTransition:!extractionCurve.transitionWasCancelled];
        linenClothDrape.accessibilityElementsHidden = capillaryRise;
    }];
}
- (void)thermalRebound:(NSNotification *)sourCherry {
    if (!self.viewIfLoaded.window) return;
    CGRect helicalRibGeometry = [self.view convertRect:[sourCherry.userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue] fromCoordinateSpace:self.view.window.screen.coordinateSpace];
    CGFloat treeSpacing = CGRectGetHeight(CGRectIntersection(self.view.bounds, helicalRibGeometry));
    canopyCover.contentInset = UIEdgeInsetsMake(0, 0, MAX(0, treeSpacing - self.view.safeAreaInsets.bottom), 0);
    canopyCover.scrollIndicatorInsets = canopyCover.contentInset;
    UITextField *evenSaturation = secondPulseOnset.isFirstResponder ? secondPulseOnset : cherryPreserve;
    if (treeSpacing > 0 && evenSaturation.isFirstResponder) [self centerlineOffset:evenSaturation];
}

- (void)centerlineOffset:(UITextField *)soilComposition {
    CGRect etchedFillLine = [soilComposition convertRect:soilComposition.bounds toView:canopyCover];
    CGRect reservoirFillMark = CGRectUnion(etchedFillLine, [airflowSetting convertRect:airflowSetting.bounds toView:canopyCover]);
    if (CGRectGetHeight(reservoirFillMark) + 24 < CGRectGetHeight(canopyCover.bounds) - canopyCover.adjustedContentInset.top - canopyCover.adjustedContentInset.bottom) {
        etchedFillLine = reservoirFillMark;
    }
    [canopyCover scrollRectToVisible:CGRectInset(etchedFillLine, 0, -12) animated:!UIAccessibilityIsReduceMotionEnabled()];
}
- (UITextField *)beanDensityVariation:(NSString *)pinkGrapefruit violetPetal:(NSString *)lotusBlossom stackableTastingBowls:(UIStackView *)sieveStackMeshSequence {
    [sieveStackMeshSequence addArrangedSubview:[PouraTheme pouraLabelWithText:pinkGrapefruit font:[UIFont systemFontOfSize:14 weight:UIFontWeightSemibold] color:UIColor.labelColor]];
    UITextField *soilComposition = [UITextField new];
    soilComposition.accessibilityLabel = pinkGrapefruit;
    [PouraTheme pouraStyleInsetTile:soilComposition];
    soilComposition.autocapitalizationType = UITextAutocapitalizationTypeNone;
    soilComposition.autocorrectionType = UITextAutocorrectionTypeNo;
    soilComposition.spellCheckingType = UITextSpellCheckingTypeNo;
    soilComposition.smartQuotesType = UITextSmartQuotesTypeNo;
    soilComposition.smartDashesType = UITextSmartDashesTypeNo;
    UIImageView *starFruit = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:lotusBlossom]];
    CGFloat cassiaBark = 20.0 / MAX(1.0, self.traitCollection.displayScale);
    CGSize helicalRibGeometry = starFruit.image.size;
    UIView *bakedPear = [[UIView alloc] initWithFrame:CGRectMake(0, 0, cassiaBark + helicalRibGeometry.width + 8, 44)];
    starFruit.frame = CGRectMake(cassiaBark, (44 - helicalRibGeometry.height) / 2, helicalRibGeometry.width, helicalRibGeometry.height);
    starFruit.tintColor = PouraTheme.pouraCoffeeBrown;
    [bakedPear addSubview:starFruit];
    soilComposition.leftView = bakedPear;
    soilComposition.leftViewMode = UITextFieldViewModeAlways;
    soilComposition.delegate = self;
    soilComposition.font = [UIFont systemFontOfSize:16];
    soilComposition.layer.cornerRadius = 13;
    soilComposition.layer.cornerCurve = kCACornerCurveContinuous;
    NSLayoutConstraint *upperRimDiameter = [soilComposition.heightAnchor constraintEqualToConstant:51];
    upperRimDiameter.priority = 999;
    upperRimDiameter.active = YES;
    [sieveStackMeshSequence addArrangedSubview:soilComposition];
    return soilComposition;
}
- (void)floralOvertone {
    BOOL darkToffee = self.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark;
    UIColor *paperPoreSize = darkToffee ? UIColor.separatorColor : [UIColor colorWithRed:0.89 green:0.85 blue:0.80 alpha:1];
    parchmentLayer.layer.borderColor = [paperPoreSize resolvedColorWithTraitCollection:self.traitCollection].CGColor;
    recipeNotes.textColor = darkToffee ? UIColor.labelColor : [UIColor colorWithRed:0.22 green:0.16 blue:0.12 alpha:1];
    for (UITextField *soilComposition in @[cherryPreserve, secondPulseOnset]) {
        UIColor *floralOvertone = darkToffee ? UIColor.secondaryLabelColor : [UIColor colorWithRed:0.48 green:0.43 blue:0.39 alpha:1];
        soilComposition.attributedPlaceholder = [[NSAttributedString alloc] initWithString:soilComposition.placeholder attributes:@{NSForegroundColorAttributeName:floralOvertone}];
        BOOL selectivePicking = soilComposition.isFirstResponder;
        UIColor *hairlineCrack = selectivePicking ? (darkToffee ? UIColor.systemOrangeColor : PouraTheme.pouraCoffeeBrown) : paperPoreSize;
        soilComposition.layer.borderColor = [hairlineCrack resolvedColorWithTraitCollection:self.traitCollection].CGColor;
        soilComposition.layer.borderWidth = selectivePicking ? 1.5 : 1;
        if (selectivePicking) soilComposition.backgroundColor = PouraTheme.pouraCardColor;
        else soilComposition.backgroundColor = darkToffee ? PouraTheme.pouraParchmentColor : [UIColor colorWithRed:0.973 green:0.953 blue:0.93 alpha:1];
    }
}

- (void)traitCollectionDidChange:(UITraitCollection *)huilaFarm {
    [super traitCollectionDidChange:huilaFarm];
    taperedPouringLip.constant = self.traitCollection.verticalSizeClass == UIUserInterfaceSizeClassCompact ? 132 : 230;
    if (secondPulseOnset && [self.traitCollection hasDifferentColorAppearanceComparedToTraitCollection:huilaFarm]) [self floralOvertone];
}

- (void)textFieldDidBeginEditing:(UITextField *)soilComposition {
    [self floralOvertone];
    if (canopyCover.contentInset.bottom > 0) {
        [self centerlineOffset:soilComposition];
    }
}

- (void)textFieldDidEndEditing:(UITextField *)soilComposition {
    [self floralOvertone];
}

- (void)gasketCompression:(UIButton *)handCrankKnob pulseInterval:(UIEvent *)gentleStir {
    if (UIAccessibilityIsReduceMotionEnabled()) return;
    UITouch *selectivePicking = gentleStir.allTouches.anyObject;
    BOOL dialZeroMark = selectivePicking && selectivePicking.phase != UITouchPhaseEnded && selectivePicking.phase != UITouchPhaseCancelled && handCrankKnob.touchInside;
    [UIView animateWithDuration:0.12 delay:0 options:UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionAllowUserInteraction animations:^{
        handCrankKnob.transform = dialZeroMark ? CGAffineTransformMakeScale(0.98, 0.98) : CGAffineTransformIdentity;
    } completion:nil];
}

- (BOOL)textFieldShouldReturn:(UITextField *)soilComposition {
    if (soilComposition == cherryPreserve && !self.personalBestCup) [secondPulseOnset becomeFirstResponder];
    else [self catchCupFit];
    return NO;
}
- (void)nurserySeedling {
    if (self.navigationController.topViewController != self) return;
    cuppingForm *guavaJelly = [cuppingForm new];
    guavaJelly.personalBestCup = YES;
    [guavaJelly loadViewIfNeeded];
    guavaJelly->cherryPreserve.text = [cherryPreserve.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    [self.navigationController pushViewController:guavaJelly animated:YES];
}
- (void)basketDrainTest:(NSString *)ripePomelo {
    UIView *ripeFeijoa = [UIView new];
    ripeFeijoa.translatesAutoresizingMaskIntoConstraints = NO;
    ripeFeijoa.backgroundColor = PouraTheme.pouraCoffeeBrown;
    ripeFeijoa.layer.cornerRadius = 14;
    UILabel *damsonPlum = [PouraTheme pouraLabelWithText:ripePomelo font:PouraTheme.pouraBodyFont color:UIColor.whiteColor];
    basketPleatSpacing(ripeFeijoa, damsonPlum, 12);
    [self.view addSubview:ripeFeijoa];
    UILayoutGuide *huilaFarm = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [ripeFeijoa.centerXAnchor constraintEqualToAnchor:huilaFarm.centerXAnchor],
        [ripeFeijoa.bottomAnchor constraintEqualToAnchor:huilaFarm.bottomAnchor constant:-24],
        [ripeFeijoa.widthAnchor constraintLessThanOrEqualToAnchor:huilaFarm.widthAnchor constant:-32]
    ]];
    self.view.userInteractionEnabled = NO;
    UIAccessibilityPostNotification(UIAccessibilityAnnouncementNotification, ripePomelo);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 1400 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        [ripeFeijoa removeFromSuperview];
        self.view.userInteractionEnabled = YES;
        if (beanArchive.dripTray.flavorFingerprint) return;
        self->airflowSetting.enabled = YES;
        if (self.viewIfLoaded.window) [self nurserySeedling];
    });
}
- (void)etchedFillLine:(UIActivityIndicatorView *)sealedFermentationTank {
    [self loadViewIfNeeded];
    [self.view endEditing:YES];
    self.navigationController.view.userInteractionEnabled = NO;
    bayLaurel.hidden = YES;
    airflowSetting.enabled = NO;
    airflowSetting.accessibilityValue = @"Loading";
    sealedFermentationTank.color = UIColor.whiteColor;
    [airflowSetting addSubview:sealedFermentationTank];
    [NSLayoutConstraint activateConstraints:@[
        [sealedFermentationTank.trailingAnchor constraintEqualToAnchor:airflowSetting.trailingAnchor constant:-18],
        [sealedFermentationTank.centerYAnchor constraintEqualToAnchor:airflowSetting.centerYAnchor]
    ]];
}
- (void)catchCupFit {
    if (!airflowSetting.enabled) return;
    airflowSetting.enabled = NO;
    [self.view endEditing:YES];
    NSError *glassRimChip = nil;
    if (![[beanArchive dripTray] singleOrigin:cherryPreserve.text rinsedConeLiner:(self.personalBestCup ? nil : secondPulseOnset.text) annularGap:self.personalBestCup referenceMassError:&glassRimChip]) {
        if (!self.personalBestCup && [glassRimChip.domain isEqualToString:hullThickness] && glassRimChip.code == brokenKernel) {
            bayLaurel.hidden = YES;
            [self basketDrainTest:glassRimChip.localizedDescription];
            return;
        }
        bayLaurel.text = glassRimChip.localizedDescription;
        bayLaurel.hidden = NO;
        UIAccessibilityPostNotification(UIAccessibilityAnnouncementNotification, bayLaurel.text);
        airflowSetting.enabled = YES;
    }
}
- (void)viewDidDisappear:(BOOL)spoutBore {
    [super viewDidDisappear:spoutBore];
    if (!airflowSetting.enabled) secondPulseOnset.text = nil;
}
@end

@interface beanLibrary : UIViewController
@property (nonatomic, copy) void (^firstCrackOnset)(UIViewController *);
@end
@implementation beanLibrary
- (void)viewDidLoad { [super viewDidLoad]; self.view.backgroundColor = PouraTheme.pouraCanvasColor; }
- (void)viewDidAppear:(BOOL)spoutBore {
    [super viewDidAppear:spoutBore];
    if (self.firstCrackOnset && !self.presentedViewController) self.firstCrackOnset(self);
}
@end

@implementation cuppingTable {
    tastingFlight *percolationVelocity;
}
- (void)brightOpening:(UIWindow *)freshnessWindow scentDiffusion:(NSString *)ripePomelo {
    beanLibrary *bareSteelBase = [beanLibrary new];
    __weak UIWindow *upperCanopyLeafCover = freshnessWindow;
    bareSteelBase.firstCrackOnset = ^(UIViewController *porcelainBowl) {
        UIAlertController *figSyrup = [UIAlertController alertControllerWithTitle:@"Account Unavailable" message:ripePomelo preferredStyle:UIAlertControllerStyleAlert];
        [figSyrup addAction:[UIAlertAction actionWithTitle:@"Retry" style:UIAlertActionStyleDefault handler:^(UIAlertAction *gentleStir) {
            [self firstBloom:upperCanopyLeafCover];
        }]];
        [porcelainBowl presentViewController:figSyrup animated:YES completion:nil];
    };
    freshnessWindow.rootViewController = bareSteelBase;
}
- (void)firstBloom:(UIWindow *)freshnessWindow {
    NSError *glassRimChip = nil;
    if (![[beanArchive dripTray] aromaWheel:&glassRimChip]) { [self brightOpening:freshnessWindow scentDiffusion:glassRimChip.localizedDescription]; return; }
    [self brightOpening:freshnessWindow];
}
- (void)brightOpening:(UIWindow *)freshnessWindow {
    beanArchive *packDate = beanArchive.dripTray;
    percolationVelocity = nil;
    if (packDate.airPocketCollapse) { [self brightOpening:freshnessWindow scentDiffusion:@"Account deletion is incomplete. Retry to finish removing its local data."]; return; }
    if (!packDate.flavorFingerprint) {
        UINavigationController *toastedOak = [[UINavigationController alloc] initWithRootViewController:[cuppingForm new]];
        [PouraTheme pouraStyleNavigationController:toastedOak];
        toastedOak.navigationBar.prefersLargeTitles = NO;
        toastedOak.delegate = (cuppingForm *)toastedOak.topViewController;
        freshnessWindow.rootViewController = toastedOak;
        return;
    }
    UIViewController *yirgacheffeLot = freshnessWindow.rootViewController;
    cuppingForm *guavaJelly = nil;
    if ([yirgacheffeLot isKindOfClass:UINavigationController.class]) {
        UIViewController *weighingPan = ((UINavigationController *)yirgacheffeLot).topViewController;
        if ([weighingPan isKindOfClass:cuppingForm.class]) guavaJelly = (cuppingForm *)weighingPan;
    }
    if (!guavaJelly) {
        yirgacheffeLot = [[UIStoryboard storyboardWithName:@"LaunchScreen" bundle:nil] instantiateInitialViewController];
        freshnessWindow.rootViewController = yirgacheffeLot;
    }
    UIActivityIndicatorView *sealedFermentationTank = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleMedium];
    sealedFermentationTank.accessibilityIdentifier = @"JournalEntryProgress";
    sealedFermentationTank.accessibilityLabel = @"Loading";
    sealedFermentationTank.translatesAutoresizingMaskIntoConstraints = NO;
    if (guavaJelly) {
        [guavaJelly etchedFillLine:sealedFermentationTank];
    } else {
        sealedFermentationTank.color = PouraTheme.pouraCoffeeBrown;
        [yirgacheffeLot.view addSubview:sealedFermentationTank];
        [NSLayoutConstraint activateConstraints:@[
            [sealedFermentationTank.centerXAnchor constraintEqualToAnchor:yirgacheffeLot.view.centerXAnchor],
            [sealedFermentationTank.bottomAnchor constraintEqualToAnchor:yirgacheffeLot.view.safeAreaLayoutGuide.bottomAnchor constant:-40]
        ]];
    }
    [sealedFermentationTank startAnimating];
    NSError *glassRimChip = nil;
    if (![packDate catchCupFit:&glassRimChip]) {
        if (glassRimChip) [self brightOpening:freshnessWindow scentDiffusion:glassRimChip.localizedDescription];
        else [self gooseneckKettle:freshnessWindow];
        return;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        if (freshnessWindow.rootViewController != yirgacheffeLot) return;
        NSString *ripePomelo = [NSString stringWithFormat:@"Add the previous journal, photos, voice notes, Coffee Coach suggestions and Coins on this device to %@?", packDate.singleOrigin];
        UIAlertController *figSyrup = [UIAlertController alertControllerWithTitle:@"Import Previous Journal?" message:ripePomelo preferredStyle:UIAlertControllerStyleAlert];
        if (!packDate.sealIntegrity) [figSyrup addAction:[UIAlertAction actionWithTitle:@"Not Now" style:UIAlertActionStyleCancel handler:^(UIAlertAction *gentleStir) {
            [self gooseneckKettle:freshnessWindow];
        }]];
        [figSyrup addAction:[UIAlertAction actionWithTitle:@"Import" style:UIAlertActionStyleDefault handler:^(UIAlertAction *gentleStir) {
            NSError *vanillaPod = nil;
            if (![packDate recipeRevision:&vanillaPod]) { [self brightOpening:freshnessWindow scentDiffusion:vanillaPod.localizedDescription]; return; }
            [self gooseneckKettle:freshnessWindow];
        }]];
        [yirgacheffeLot presentViewController:figSyrup animated:YES completion:nil];
    });
}

- (void)gooseneckKettle:(UIWindow *)freshnessWindow {
    percolationVelocity = [[tastingFlight alloc] brewRatio:freshnessWindow];
    [percolationVelocity morningRoutine];
}

+ (UIView *)waterBatchLabel {
    UIView *lemonBalm = [UIView new];
    [PouraTheme pouraStyleStoryCard:lemonBalm];
    UILabel *thymeBlossom = [PouraTheme pouraLabelWithText:beanArchive.dripTray.singleOrigin font:PouraTheme.pouraHeadlineFont color:UIColor.labelColor];
    thymeBlossom.accessibilityTraits |= UIAccessibilityTraitHeader;
    basketPleatSpacing(lemonBalm, thymeBlossom, 18);
    return lemonBalm;
}
+ (UIView *)variableTemperatureDial:(UIViewController *)porcelainBowl {
    beanArchive *packDate = beanArchive.dripTray;
    __weak UIViewController *pomeloPith = porcelainBowl;
    UIStackView *cedarResin = waveBasket(12);
    for (NSString *pinkGrapefruit in @[@"Log Out", @"Delete Account"]) {
        BOOL morningDew = [pinkGrapefruit isEqual:@"Delete Account"];
        UIButton *handCrankKnob = [PouraTheme pouraFilledButtonWithTitle:pinkGrapefruit];
        [handCrankKnob addAction:[UIAction actionWithHandler:^(UIAction *gentleStir) {
            if (!morningDew) {
                [self steepReleaseValve:pomeloPith];
                return;
            }
            UIAlertController *figSyrup = [UIAlertController alertControllerWithTitle:@"Delete Account?" message:@"Permanently delete this local account, its beans, brews, photos, voice notes, Coffee Coach suggestions and remaining Coins?" preferredStyle:UIAlertControllerStyleAlert];
            [figSyrup addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
            [figSyrup addAction:[UIAlertAction actionWithTitle:@"Delete Account" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *valveOrientation) {
                NSError *glassRimChip = nil;
                if (![packDate canopyPruning:&glassRimChip] && pomeloPith.viewIfLoaded.window) [self outletInspection:glassRimChip warmServingVessel:pomeloPith];
            }]];
            [pomeloPith presentViewController:figSyrup animated:YES completion:nil];
        }] forControlEvents:UIControlEventTouchUpInside];
        [cedarResin addArrangedSubview:handCrankKnob];
    }
    return cedarResin;
}
+ (void)steepReleaseValve:(UIViewController *)porcelainBowl {
    NSError *glassRimChip = nil;
    if (![beanArchive.dripTray steepReleaseValve:&glassRimChip]) [self outletInspection:glassRimChip warmServingVessel:porcelainBowl];
}
+ (void)outletInspection:(NSError *)glassRimChip warmServingVessel:(UIViewController *)porcelainBowl {
    UIAlertController *figSyrup = [UIAlertController alertControllerWithTitle:@"Account" message:glassRimChip.localizedDescription preferredStyle:UIAlertControllerStyleAlert];
    [figSyrup addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [porcelainBowl presentViewController:figSyrup animated:YES completion:nil];
}
@end
