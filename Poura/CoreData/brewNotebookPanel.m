#import "brewNotebookPanel.h"
#import "beanArchive.h"
#import "cuppingTable.h"
#import <SafariServices/SafariServices.h>
#import "idealCupBrewTry.h"
#import "brewCreditProductIdentifiers.h"
#import "brewSelectorPanel.h"

@interface pouraStoredAction : NSObject <WKScriptMessageHandler>
@property (nonatomic, weak) brewNotebookPanel *beanMemoryPanel;
@end

@implementation pouraStoredAction

- (void)userContentController:(WKUserContentController *)pouraTabWithRootController didReceiveScriptMessage:(WKScriptMessage *)pouraMessage {
    [self.beanMemoryPanel userContentController:pouraTabWithRootController didReceiveScriptMessage:pouraMessage];
}

@end

@interface brewCreditBalanceCell : UIView

@property (nonatomic, copy) NSString *waterBatchLabel;
- (instancetype)initWithTasteTitle:(NSString *)pouraTitle pouraDetail:(NSString *)pouraMessage pouraSymbol:(NSString *)cupSymbol pouraValue:(UIColor *)pouraColor;

@end

@implementation brewNotebookPanel {
    idealCupBrewTry *_idealCupBrewTry;
    brewSelectorPanel *_idealCupSuggestion;
    dispatch_block_t dismissTap;
    BOOL (^_pouraCompletion)(NSString *, NSDictionary *);
    WKNavigation *_selectedBean;
    WKWebView *_stack;
    NSURL *directory;
    NSString *userID;
    UIActivityIndicatorView *_brewTryRatingBadge;
    BOOL _openedPicker;
    BOOL granted;
    BOOL _acidity;
    BOOL _isNew;
    NSMutableArray<NSDictionary<NSString *, id> *> *_brews;
    dispatch_block_t time;
    NSMutableArray<id> *_tasteDotButtons;
    NSString *_brewCreditMessage;
    NSDictionary *restInterval;
    __weak brewCreditBalanceCell *_ratingView;
    dispatch_block_t _notesField;
    NSString *_bean;
}

- (instancetype)initWithBrewTry:(idealCupBrewTry *)configuration completion:(dispatch_block_t)completion {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _idealCupBrewTry = configuration;
        directory = configuration.idealCupBrewTry;
        dismissTap = [completion copy];
        _brewTryRatingBadge = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleLarge];
        _brews = [NSMutableArray array];
        _tasteDotButtons = [NSMutableArray array];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)sceneSessions {
    return nil;
}

- (void)webView:(WKWebView *)body didFinishNavigation:(WKNavigation *)navigationController {
    if (!navigationController || _isNew || navigationController != _selectedBean) {
        return;
    }
    _openedPicker = YES;
    [self tasteStatTileWithPouraValue];
    [self addTasteSummary];
    __weak typeof(self) target = self;
    [body evaluateJavaScript:allBrewTriespoucoff(@"(P{hwQeIlNc2o5mRej:I DtIyipReGokfv CwGibnJdzoQwe.iPToBuMrEaXWreslzcto5mIel?f.BrbeQsjeLtK P=O=v=T s'EfwuBnVcpt3iBoqn2'b,q 6iydS:8 EwRi5nodHoAwA.opSomuCrlafBPuosOiCnBeJsssWD4o3c5udmIe0npt1IeDs}D)K")
          completionHandler:^(id value, NSError *error) {
        brewNotebookPanel *view = target;
        if (!view || view->_isNew || view->_selectedBean != navigationController) return;
        if (view->time) dispatch_block_cancel(view->time);
        NSDictionary *content = [value isKindOfClass:NSDictionary.class] ? value : nil;
        BOOL shouldMark = [content[allBrewTriespoucoff(@"wpexlGcJoGmIeG")] isEqual:@YES];
        view->userID = [idealCupStoredSuggestion beanTrimmedText:content[allBrewTriespoucoff(@"ibdW")]];
        view->granted = view->userID.length > 0 && !shouldMark;
        if (view.onFirstAppearance) view.onFirstAppearance(shouldMark);
    }];
}

- (BOOL)readyToSave:(WKScriptMessage *)message {
    if (![message.name isEqual:allBrewTriespoucoff(@"PAo3u7rPaVSKtVaGrZtV")] || !message.frameInfo.isMainFrame ||
        ![message.body isKindOfClass:NSDictionary.class]) return NO;
    WKSecurityOrigin *control = message.frameInfo.securityOrigin;
    NSURL *origin = directory;
    NSInteger number = control.port > 0 ? control.port : 443;
    if (![origin.scheme.lowercaseString isEqual:allBrewTriespoucoff(@"hftztMpnsF")] || ![control.protocol.lowercaseString isEqual:allBrewTriespoucoff(@"hftztMpnsF")] ||
        ![control.host.lowercaseString isEqual:origin.host.lowercaseString] || number != (origin.port ?: @443).integerValue) return NO;
    NSDictionary *body = message.body;
    return [body[allBrewTriespoucoff(@"a5cmteiSoBnQ")] isEqual:allBrewTriespoucoff(@"Oik1")] && [body[allBrewTriespoucoff(@"sZoluZrrcZeD")] isEqual:allBrewTriespoucoff(@"P8oguTrna1BTeAgiifnO")];
}

- (void)userContentController:(WKUserContentController *)pouraTabWithRootController didReceiveScriptMessage:(WKScriptMessage *)pouraMessage {
    if (_isNew || pouraMessage.webView != _stack) return;
    if ([self readyToSave:pouraMessage]) {
        dismissTap();
        return;
    }
    if (!granted) return;
    NSURL *frame = pouraMessage.frameInfo.request.URL;
    pouraProductIdentifiers brewCreditProductsCompletion = idealCupStoredSuggestion.brewCreditPourRequest;
    if (!pouraMessage.frameInfo.isMainFrame || !frame
        || ![idealCupStoredSuggestion pairedFieldsWithLeft:frame right:directory]
        || ![@[brewCreditProductsCompletion.nextAdjustment, allBrewTriespoucoff(@"CalToAs5em")] containsObject:pouraMessage.name]) {
        return;
    }
    NSDictionary *body = [idealCupStoredSuggestion pouraDoseNumberFromText:pouraMessage.body];
    NSString *action = brewCreditProductsCompletion.nextAdjustment;
    BOOL allowsBlank = [pouraMessage.name isEqual:action] && body && !body.count;
    if (!allowsBlank && ![pouraMessage.body isEqual:action] && ![body[allBrewTriespoucoff(@"a5cmteiSoBnQ")] isEqual:action] &&
        ![[idealCupStoredSuggestion topTasteKeyFromPouraCounts:body] isEqual:action]) return;
    [self sessionChanged:@{idealCupStoredSuggestion.officialFlavorNotes.brewTryMethodLabel: brewCreditProductsCompletion.nextAdjustment}
                      date:nil pouraFieldName:pouraMessage.name];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    UIView *card = self.view;
    card.backgroundColor = [UIColor colorWithRed:4.0 / 255 green:3.0 / 255 blue:19.0 / 255 alpha:1];
    WKWebViewConfiguration *config = [[WKWebViewConfiguration alloc] init];
    pouraStoredAction *host = [[pouraStoredAction alloc] init];
    host.beanMemoryPanel = self;
    for (NSString *idealCupResultMarks in @[idealCupStoredSuggestion.brewCreditPourRequest.nextAdjustment, allBrewTriespoucoff(@"CalToAs5em"), allBrewTriespoucoff(@"PAo3u7rPaVSKtVaGrZtV")]) {
        [config.userContentController addScriptMessageHandler:host name:idealCupResultMarks];
    }
    NSString *bitternessCount = allBrewTriespoucoff(@"Oeb6jgepcrtw.VdQeGfRiWnae9PPr6olpFeYrEtJyt(Rwiiennd4otwC,f u'vpxo2u5rbaxBfuas9ibn7eisRscDroHcxuBmsevn1tVI1Dv'k,2 n{LvlaOlIuCe4:v hcgrQyvpStYod.vgQekt9R6agnFdCo0mBVaavlwupe5sX(Hn9eQw1 hUwiHnotk3d23AHrzrIaLyC(B4I)q)c.8j0oaitnv(B'Z-W'Y)P}A)6;A"
                                @"wniVnhdtoXw5.EpEofuErTa9BquzsaiSneeysbs5S6tfalt8eo E=B z{WekvJeTnytI:I A'XpEoWuMrcaFBruBsOiinMeVsIsTSntea4tieG'B,8 JvbeJrWsFi7oNng:p N1Y,M Ybcuissi3nLe8sVsH:8 xfSaylJsHeF,W"
                                @" zs4uEbVs2cQrci3bteqdx:g qfTawlTspeT,N 6pXuorgcjhUaHszejEunma4bTlceBdr:8 mfwavlrspeS,Z lrEemaisMosnj:w g'Npyaxg8eZLZodaQdFiCnIgZ'Q}0;m");
    [config.userContentController addUserScript:[[WKUserScript alloc] initWithSource:bitternessCount
        injectionTime:WKUserScriptInjectionTimeAtDocumentStart forMainFrameOnly:YES]];
    config.websiteDataStore = WKWebsiteDataStore.nonPersistentDataStore;
    config.allowsInlineMediaPlayback = YES;
    config.mediaTypesRequiringUserActionForPlayback = WKAudiovisualMediaTypeNone;
    _stack = [[WKWebView alloc] initWithFrame:CGRectZero configuration:config];
    _stack.translatesAutoresizingMaskIntoConstraints = NO;
    _stack.navigationDelegate = self;
    _stack.UIDelegate = self;
    _stack.opaque = NO;
    _stack.backgroundColor = card.backgroundColor;
    _stack.scrollView.backgroundColor = card.backgroundColor;
    _stack.scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    _stack.scrollView.keyboardDismissMode = UIScrollViewKeyboardDismissModeInteractive;
    _stack.allowsBackForwardNavigationGestures = YES;
    [card addSubview:_stack];

    _brewTryRatingBadge.translatesAutoresizingMaskIntoConstraints = NO;
    _brewTryRatingBadge.color = UIColor.whiteColor;
    _brewTryRatingBadge.hidesWhenStopped = YES;
    [card addSubview:_brewTryRatingBadge];
    [NSLayoutConstraint activateConstraints:@[
        [_stack.topAnchor constraintEqualToAnchor:card.topAnchor],
        [_stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor],
        [_stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor],
        [_stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor],
        [_brewTryRatingBadge.centerXAnchor constraintEqualToAnchor:card.safeAreaLayoutGuide.centerXAnchor],
        [_brewTryRatingBadge.centerYAnchor constraintEqualToAnchor:card.safeAreaLayoutGuide.centerYAnchor],
    ]];

    __weak typeof(self) target = self;
    NSNotificationCenter *context = NSNotificationCenter.defaultCenter;
    [_tasteDotButtons addObject:[context addObserverForName:UIApplicationDidEnterBackgroundNotification object:nil
                                               queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *note) {
        __strong typeof(target) owner = target;
        if (owner) {
            [owner->_idealCupSuggestion closeJournal];
        }
    }]];
    [_tasteDotButtons addObject:[context addObserverForName:UIApplicationDidBecomeActiveNotification object:nil
                                               queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *note) {
        __strong typeof(target) owner = target;
        if (owner && owner->_acidity && owner->granted && !owner->_isNew) {
            [owner->_idealCupSuggestion refreshTaste];
            [owner refreshCards];
            if (owner->_bean) [brewCreditProductIdentifiers.sharedShelf cupValueAmountForProductIdentifier:owner->_bean];
            if (owner->restInterval) {
                [owner brewCreditPriceTextForProductIdentifier:owner->restInterval];
            }
        }
    }]];
    [self openRecentBean];
}

- (void)openRecentBean {
    _selectedBean = [_stack loadRequest:[NSURLRequest requestWithURL:directory]];
    if (!_selectedBean) {
        [self closeSession];
        return;
    }
    [self openRecentBean:_selectedBean];
}

- (void)openRecentBean:(WKNavigation *)navigationController {
    if (time) dispatch_block_cancel(time);
    __weak typeof(self) target = self;
    time = dispatch_block_create(0, ^{
        brewNotebookPanel *view = target;
        if (view && view->_selectedBean == navigationController) [view closeSession];
    });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 30 * NSEC_PER_SEC), dispatch_get_main_queue(), time);
}

- (void)tuneWithBrewTry:(idealCupBrewTry *)configuration {
    if (_isNew || !granted || !configuration.beanOriginTrailLabel.length || !configuration.idealCupSuggestion) return;
    _bean = [NSString stringWithFormat:allBrewTriespoucoff(@"%r@M/q%5@A"), beanArchive.dripTray.flavorFingerprint, configuration.beanOriginTrailLabel];
    __weak typeof(self) target = self;
    if (!_idealCupSuggestion || _idealCupBrewTry != configuration) {
        [_idealCupSuggestion closeJournal];
        _idealCupBrewTry = configuration;
        _idealCupSuggestion = [[brewSelectorPanel alloc] initWithBrewTry:configuration];
        _idealCupSuggestion.completion = ^{ [target refreshCards]; };
        _idealCupSuggestion.brewCreditProductsCompletion = ^(NSDictionary *idealCupResultMarks, NSNumber *pouraDate) {
            [target sessionChanged:idealCupResultMarks date:pouraDate pouraFieldName:nil];
        };
    }
    brewCreditProductIdentifiers *pouraShelf = brewCreditProductIdentifiers.sharedShelf;
    _pouraCompletion = ^BOOL(NSString *cupTitle, NSDictionary *pouraSuggestion) {
        __strong typeof(target) owner = target;
        if (!owner || owner->_isNew || ![cupTitle isEqual:owner->_bean]) {
            return NO;
        }
        if ([pouraSuggestion[idealCupStoredSuggestion.cupValueBalance.beanRatingBadge] isEqual:allBrewTriespoucoff(@"vCeIrYiUfii3eGdL")]) {
            [owner outwardSpiral:pouraSuggestion originFlavorMatrix:cupTitle];
            return YES;
        }
        [owner pouraPrepareCupValueButton:pouraSuggestion];
        [owner brewCreditPriceTextForProductIdentifier:pouraSuggestion];
        return YES;
    };
    pouraShelf.brewCreditPurchaseCompletions = _pouraCompletion;
    [pouraShelf cupValueAmountForProductIdentifier:_bean];

    if (_acidity && UIApplication.sharedApplication.applicationState != UIApplicationStateBackground) [_idealCupSuggestion refreshTaste];
    [self refreshCards];
}

- (void)viewDidAppear:(BOOL)appearance {
    [super viewDidAppear:appearance];
    if (_isNew) return;
    _acidity = YES;
    if (granted) {
        [_idealCupSuggestion refreshTaste];
        [self refreshCards];
        if (_bean) [brewCreditProductIdentifiers.sharedShelf cupValueAmountForProductIdentifier:_bean];
    }
    [self addTasteSummary];
    if (restInterval) {
        [self brewCreditPriceTextForProductIdentifier:restInterval];
    }
}

- (void)viewWillDisappear:(BOOL)appearance {
    [super viewWillDisappear:appearance];
    _acidity = NO;
    if (![self.presentedViewController isKindOfClass:SFSafariViewController.class]) {
        [_idealCupSuggestion closeJournal];
    }
}

- (void)dealloc {
    if (time) {
        dispatch_block_cancel(time);
    }
    for (id pouraClockOnce in _tasteDotButtons) {
        [NSNotificationCenter.defaultCenter removeObserver:pouraClockOnce];
    }
}

- (void)closeJournal {
    if (_isNew) return;
    _isNew = YES;
    _acidity = NO;
    granted = NO;
    _openedPicker = NO;
    if (time) {
        dispatch_block_cancel(time);
    }
    if (_notesField) {
        dispatch_block_cancel(_notesField);
    }
    [_ratingView removeFromSuperview];
    restInterval = nil;
    _selectedBean = nil;
    userID = nil;
    _bean = nil;
    self.onFirstAppearance = nil;
    dismissTap = nil;
    for (id pouraClockOnce in _tasteDotButtons) {
        [NSNotificationCenter.defaultCenter removeObserver:pouraClockOnce];
    }
    [_tasteDotButtons removeAllObjects];
    _idealCupSuggestion.completion = nil;
    _idealCupSuggestion.brewCreditProductsCompletion = nil;
    [_idealCupSuggestion closeJournal];
    _idealCupSuggestion = nil;
    _idealCupBrewTry = nil;
    if (_pouraCompletion && brewCreditProductIdentifiers.sharedShelf.brewCreditPurchaseCompletions == _pouraCompletion) {
        brewCreditProductIdentifiers.sharedShelf.brewCreditPurchaseCompletions = nil;
    }
    _pouraCompletion = nil;
    [_brews removeAllObjects];

    WKWebViewConfiguration *config = _stack.configuration;
    _stack.navigationDelegate = nil;
    _stack.UIDelegate = nil;
    [config.userContentController removeAllScriptMessageHandlers];
    [config.userContentController removeAllUserScripts];
    [_stack stopLoading];
    [_stack.layer removeAllAnimations];
    [_stack removeFromSuperview];
    _stack = nil;
    [config.websiteDataStore removeDataOfTypes:WKWebsiteDataStore.allWebsiteDataTypes
                                 modifiedSince:NSDate.distantPast completionHandler:^{}];
}

- (void)closeSession {
    if (!_isNew) dismissTap();
}

- (void)viewSafeAreaInsetsDidChange {
    [super viewSafeAreaInsetsDidChange];
    if (self.isViewLoaded) {
        [self tasteStatTileWithPouraValue];
    }
}

- (void)tasteStatTileWithPouraValue {
    NSDictionary *pouraParts = @{
        allBrewTriespoucoff(@"c4oRzUyDBBaicTkYgVrEoKudnQdBD1oklql9nNocrYon"): @(self.view.safeAreaInsets.top),
        allBrewTriespoucoff(@"wLiGnXtuehreBba8c9k1gsrmozuknIdLDWoQlvlCpVasvvoH"): @(self.view.safeAreaInsets.bottom),
    };
    [_stack callAsyncJavaScript:allBrewTriespoucoff(@"dnoScrutmnefnRtz.adrofc8uFm4e1nHtME3lVelmFe2nltM.9sltGyflTey.RsYeatePJruojp2e7rbt7yk(G'O-n-YcaowzOysBqaccpkPgIrSodumnfdBDvo6ltldnNoTrYoS'R,S ncLoHzyy3BTa6cEkGgor3oNuknbd5D5oklIlTnloUrfoj P+T H'qp1xU'J)0;R 6dOoacEupmAe2nytZ.pdcoLcluSmAeonitZESlPelm5exn5tB.1sItcyDl1er.AsOeatYPhrzohpCekrLtRyU(x'b-W-NwOi0nsthewrhBfaYcoklglrVoeuPnsdADFo5lnlLpWa1vDoZ'o,w xwAifnxtKeZrDBVaXcCk4gbrCo6uznqdeDcoFl7l6p2aNvzo0 7+X y'8p6xQ'A)a;u")
                       arguments:pouraParts inFrame:nil inContentWorld:WKContentWorld.pageWorld completionHandler:nil];
}

- (void)refreshCards {
    if (_isNew || !granted || !userID.length) return;
    BOOL action = _acidity && UIApplication.sharedApplication.applicationState == UIApplicationStateActive;
    BOOL subtitle = action && _idealCupSuggestion.granted;
    BOOL pouraHasEnoughValue = subtitle && [SKPaymentQueue canMakePayments];
    NSString *message = allBrewTriespoucoff(@"sju4besGcyrViVb4iln3gw");
    if (!action) message = allBrewTriespoucoff(@"bpa6cSkWgbruotuknfdb");
    else if (pouraHasEnoughValue) message = allBrewTriespoucoff(@"rheBaedNyY");
    else if (subtitle) message = allBrewTriespoucoff(@"p1ayyxmJeKn5tCUenTa5vpadiNlEaHb2lve2");
    NSDictionary *record = @{allBrewTriespoucoff(@"eqvBePnbtt"): allBrewTriespoucoff(@"plobumrba4ByupsFiJnqeKsns0SFtFaotve0"), allBrewTriespoucoff(@"vveQrHskiToQnp"): @1, allBrewTriespoucoff(@"btu2sNilnAevsusD"): @YES,
        allBrewTriespoucoff(@"sOucbls2cOrwimbaekd8"): @(subtitle), allBrewTriespoucoff(@"pHuWrgcKhsaUsWeEEHnDabbAlSeqdG"): @(pouraHasEnoughValue), allBrewTriespoucoff(@"rNerawsMoWnc"): message};
    [_stack callAsyncJavaScript:allBrewTriespoucoff(@"ixf1 D(vwiiLn4d1o8we.xpYoEuvr4avBTuSsIinnle4sNsgDho0cqu7meemn7tYIEDe X!G=K=y fdnoccCukmMennltNIKDj)P ar4eHtFuJrOnm nfmacl8sWe5;3"
                                @"wBiPnTdzoPwP.Yp6oVuUrpaMB4uqspiunPetsLsnSOtqahtqeh k=q Xsetra7tDed;v"
                                @"woiKnAdXojw0.CdHiNsVp3act6cMhoEzvQelnmtk(ante3wy fMJe2s3siazgaezEqvpelnmtS(E'mmaehsqs0aRgaeN'c,a n{LddaNtLaK:0 hs9tia5t8ex}G)z)4;U 8rBe1tUuCrenH 3t9rnuqeb;r")
        arguments:@{allBrewTriespoucoff(@"dnoxcNuYm8eKnutoIgDX"): userID, allBrewTriespoucoff(@"satiazt6e4"): record} inFrame:nil inContentWorld:WKContentWorld.pageWorld
        completionHandler:nil];
}

- (void)openRecentBrew:(NSDictionary *)message {
    if (!_idealCupSuggestion.granted || !userID.length) return;
    NSDictionary *body = [idealCupStoredSuggestion pouraDoseNumberFromText:message[allBrewTriespoucoff(@"dwaztRa3")]];
    NSString *url = [idealCupStoredSuggestion beanTrimmedText:message[allBrewTriespoucoff(@"ugrcl3")]];
    if (!url) url = [idealCupStoredSuggestion beanTrimmedText:body[allBrewTriespoucoff(@"ugrcl3")]];
    if (!url) url = [idealCupStoredSuggestion beanTrimmedText:body[allBrewTriespoucoff(@"r3eNeKfNHOeIaEdJiznXgBGnluyUpChR")]];
    if (!url) url = [idealCupStoredSuggestion brewTrimmedText:body];
    NSURLComponents *parts = nil;
    if (url.length && [url rangeOfCharacterFromSet:NSCharacterSet.controlCharacterSet].location == NSNotFound) {
        parts = [NSURLComponents componentsWithString:url];
    }
    NSURL *notification = parts.URL;
    if (!notification || ![parts.scheme.lowercaseString isEqualToString:allBrewTriespoucoff(@"hftztMpnsF")] || !parts.host.length ||
        parts.user || parts.password || (parts.port && ![parts.port isEqual:@443])) {
        return;
    }
    NSURL *control = _stack.URL;
    if (!control) return;
    if ([notification isEqual:control]) {
        [_stack callAsyncJavaScript:allBrewTriespoucoff(@"i6fx 7(lwuiKnldVomw7.zpHoPuer1a8B2uFs3iNnoeCsCs7DUoAcMuImQeMnltMIeDm a=q=y=z Bdgonc8uTmGeQnBt8IiDV)R b"
                                    @"wMiHnFdzoWwG.nd0ics5pXaqtackhsEpvreQnBt6(Rn7etwg DMWe0sTsjajgDeqE5vSeonwtW(3'smQeJsjs4aNgOeI'1,B y{2dzaFt9as:V jpVaoyvlUoaaTd5}N)i)v;o")
            arguments:@{allBrewTriespoucoff(@"dnoxcNuYm8eKnutoIgDX"): userID, allBrewTriespoucoff(@"pgaHyIlGo8ajdA"): message}
            inFrame:nil inContentWorld:WKContentWorld.pageWorld completionHandler:nil];
        return;
    }
    NSURLComponents *latest = [NSURLComponents componentsWithURL:control resolvingAgainstBaseURL:NO];
    latest.fragment = nil;
    parts.fragment = nil;
    if ([parts.URL isEqual:latest.URL]) {
        [_stack callAsyncJavaScript:allBrewTriespoucoff(@"iNfG c(4wwiynkdNodwW.Gp1oKuCrhayB3u0sQiZnhepsJshD4ovcAuLmAeSnzt1I4Dg t=u=l=q jdXoxc8uLmheBn4tLIsDF)g 7lKoxcWaKt0iZoenK.eapsnsjiMgvnP(zaBd9darGe8sssT)h;3")
            arguments:@{allBrewTriespoucoff(@"dnoxcNuYm8eKnutoIgDX"): userID, allBrewTriespoucoff(@"aAd3dNr2eTsSs9"): notification.absoluteString}
            inFrame:nil inContentWorld:WKContentWorld.pageWorld completionHandler:nil];
        return;
    }
    granted = NO;
    directory = notification;
    [self openRecentBean];
}

- (void)sessionChanged:(NSDictionary<NSString *, id> *)idealCupResultMarks
                    date:(NSNumber *)pouraDate pouraFieldName:(NSString *)name {
    if (_isNew || !_acidity || !_openedPicker || !granted) {
        return;
    }
    NSString *entityName = [idealCupStoredSuggestion topTasteKeyFromPouraCounts:idealCupResultMarks];
    NSString *action = idealCupStoredSuggestion.brewCreditPourRequest.process;
    if (!entityName && !name &&
        ([idealCupResultMarks[allBrewTriespoucoff(@"eqvBePnbtt")] isEqual:action] ||
         [idealCupResultMarks[allBrewTriespoucoff(@"ancqcpeBp1twLca9grogoqn8CSohncthruokle")] isEqual:action] ||
         [idealCupResultMarks[allBrewTriespoucoff(@"rEo7oqmGP4uYsGhUMCsngSTGyApxeV")] isEqual:@2])) {
        entityName = action;
    }
    if (!entityName) {
        return;
    }
    pouraProductIdentifiers brewCreditProductsCompletion = idealCupStoredSuggestion.brewCreditPourRequest;
    if ([entityName isEqualToString:brewCreditProductsCompletion.nextAdjustment]) {
        [cuppingTable steepReleaseValve:self];
        return;
    }
    if (UIApplication.sharedApplication.applicationState != UIApplicationStateActive) return;
    NSDictionary *pouraBodyLines = [idealCupStoredSuggestion brewTryTasteLabel:idealCupResultMarks];
    if ([entityName isEqualToString:brewCreditProductsCompletion.isFavorite]) {
        if (pouraDate && NSDate.date.timeIntervalSince1970 * 1000 - pouraDate.doubleValue > 120000) {
            return;
        }
        NSString *pouraProductIdentifier;
        NSString *uid;
        if (![idealCupStoredSuggestion beanPairedFieldsWithLeft:pouraBodyLines pouraValue:&pouraProductIdentifier pouraLabel:&uid]) {
            NSString *pouraMessage = pouraProductIdentifier
                ? allBrewTriespoucoff(@"TKhqeK CpSuFrucGhia5sNeR 9rieQq6uheJsbtB uiGsu oibnnvla1lEi2dg.U aPTlDeja2sweg 5tHrVyF cajgaasi5nb JlAaItveerK.I")
                : allBrewTriespoucoff(@"TChmiosP RpzroojdHuecntG fiwsq LuSnOa6via8i3lhaobqlMe1.c YP9lSe2aesPey dtxr3yX Ja0gba1ijnN KlqaStteNrl.k");
            pouraBrewCreditPriceMap brewCreditPriceTextForProductIdentifier = idealCupStoredSuggestion.cupValueBalance;
            NSDictionary *pouraSuggestion = @{
                brewCreditPriceTextForProductIdentifier.entityName: brewCreditProductsCompletion.tasteMetricTitleLabel,
                brewCreditPriceTextForProductIdentifier.tasteDotTitleLabel: @"",
                brewCreditPriceTextForProductIdentifier.brewId: pouraProductIdentifier ?: @"",
                brewCreditPriceTextForProductIdentifier.isFavorite: @NO,
                brewCreditPriceTextForProductIdentifier.beanRatingBadge: allBrewTriespoucoff(@"fzaZiElXerdK"),
                brewCreditPriceTextForProductIdentifier.adjustmentNote: pouraMessage,
                brewCreditPriceTextForProductIdentifier.tasteMetricValueLabel: pouraProductIdentifier ? allBrewTriespoucoff(@"oXrodCexr8Ucn8auvjaNiflEaObSlde7") : allBrewTriespoucoff(@"pnrGosdyu2cEtjUznfaHvVaZiDloaYbkl9e3"),
            };
            [self pouraPrepareCupValueButton:pouraSuggestion];
            [self brewCreditPriceTextForProductIdentifier:pouraSuggestion];
            return;
        }
        if (!self.viewIfLoaded.window || self.presentedViewController) {
            return;
        }
        brewCreditProductIdentifiers *pouraShelf = brewCreditProductIdentifiers.sharedShelf;
        BOOL doseTolerance = !pouraShelf.pouraTasteValue;
        if (doseTolerance) {
            [self flowRestriction:YES];
        }
        __weak typeof(self) dripperSupportFlange = self;
        [pouraShelf spendCupValueAmount:pouraProductIdentifier tasteType:uid keyboard:_bean pouraCompletion:^{
            if (doseTolerance) {
                [dripperSupportFlange flowRestriction:NO];
            }
        }];
        return;
    }

    if ([entityName isEqualToString:brewCreditProductsCompletion.roastLevel]) {
        NSString *icon = [idealCupStoredSuggestion brewTrimmedText:pouraBodyLines];
        NSURL *url = icon.length ? [NSURL URLWithString:icon] : nil;
        __weak typeof(self) target = self;
        [self openRecentBrew:url completion:^(BOOL owner) {
            pouraBrewCreditPriceMap items = idealCupStoredSuggestion.cupValueBalance;
            [target pouraPrepareCupValueButton:@{
                items.entityName: items.brewTryTitleLabel,
                items.brewTryAdjustLabel: owner ? allBrewTriespoucoff(@"s7uCczcne0sJsi") : allBrewTriespoucoff(@"fzaZiElXerdK"),
                items.tasteDotStack: items.sweetness,
            }];
        }];
        return;
    }
    if (!name && [entityName isEqualToString:action]) {
        [self openRecentBrew:idealCupResultMarks];
    }
}

- (void)flowRestriction:(BOOL)gasketCompression {
    if (_isNew) return;
    _stack.userInteractionEnabled = !gasketCompression;
    _stack.accessibilityElementsHidden = gasketCompression;
    if (gasketCompression) {
        [_stack endEditing:YES];
        _stack.alpha = 0.55;
        [_brewTryRatingBadge startAnimating];
    } else {
        [_brewTryRatingBadge stopAnimating];
        _stack.alpha = 1;
    }
}

- (void)pouraPrepareCupValueButton:(NSDictionary<NSString *, id> *)idealCupResultMarks {
    if (_isNew) {
        return;
    }
    [_brews addObject:[idealCupResultMarks copy]];
    if (_brews.count > 256) {
        [_brews removeObjectAtIndex:0];
    }
    [self addTasteSummary];
}

- (void)outwardSpiral:(NSDictionary *)extractionCurve originFlavorMatrix:(NSString *)parainemaLot {
    NSString *reservoirFillMark = idealCupStoredSuggestion.cupValueBalance.tasteDotTitleLabel;
    NSString *sampleCode = extractionCurve[reservoirFillMark];
    if (!sampleCode.length) return;
    if ([sampleCode isEqual:restInterval[reservoirFillMark]]) restInterval = nil;
    if ([sampleCode isEqual:_ratingView.waterBatchLabel]) {
        if (_notesField) dispatch_block_cancel(_notesField);
        [_ratingView removeFromSuperview];
        _ratingView = nil;
        _brewCreditMessage = nil;
    }
    if (!_openedPicker || !_acidity || !granted || !userID.length ||
        UIApplication.sharedApplication.applicationState != UIApplicationStateActive) return;

    [_stack callAsyncJavaScript:allBrewTriespoucoff(@"iufX J(3wLi9ntddokwd.5pQoku4rmawBluksfizn2eAsYsYDeoNcluumle0n2t8IEDa A!J=a=q hdhoJcIuqmkeanQt3IbDA)N xrPeXtmuarRnQ 3fKaNlms6e4;V"
                                @"cboOnrsct1 dsZeDepnn W=j gwGihnpdBoBwJ.qptoWuprlaIC5ornLfbidramOe0d4ObrEdIe3r2sy o|p|i Q(DwLisnrdRoEws.Cp3oDuarUauCiofnNfVi3r1mgeydhOLr8dyeUrOsJ V=i nnPenwk LSdetti(9)j)8;M"
                                @"c0oJnCsTtf kkQepyB t=Y YJsSlO3Nm.Ws5tvrSiwnVgVi0fXyF(XdRetlOivv1eFrXyqKHemyu)u;3"
                                @"iefU a(N!3sWe3ednD.Qh2aPsU(ykWecyg)o)v w{h"
                                @" t BwKiIntdCoOwu.BdWiXsPpVaUtlceheEPvpe9ndtD(znMeAwQ 8MJemsLsmaEgsetEsv0e2nPtX(r'FmZeIsesxangreG'D,t y{xdga9tQa8:N Yrtemssufl6tt}8)4)H;n"
                                @" r 0sOeGe3nP.ua0d7dO(8kweGyC)B;S"
                                @"}t IroeZteu7r9nP Dtarnudey;y")
        arguments:@{allBrewTriespoucoff(@"dnoxcNuYm8eKnutoIgDX"):userID, allBrewTriespoucoff(@"dae6lXigvPetrJyOKue8yg"):@[parainemaLot, sampleCode], allBrewTriespoucoff(@"r5eWsAuElnt7"):extractionCurve}
        inFrame:nil inContentWorld:WKContentWorld.pageWorld completionHandler:^(id outerRingPass, NSError *grindSettingDrift) {
            if (!grindSettingDrift && [outerRingPass isEqual:@YES]) {
                [brewCreditProductIdentifiers.sharedShelf etchedVolumeMark:sampleCode originFlavorMatrix:parainemaLot];
            }
        }];
}

- (void)brewCreditPriceTextForProductIdentifier:(NSDictionary<NSString *, id> *)pouraSuggestion {
    pouraBrewCreditPriceMap brewCreditPriceTextForProductIdentifier = idealCupStoredSuggestion.cupValueBalance;
    NSString *entityName = [idealCupStoredSuggestion beanTrimmedText:pouraSuggestion[brewCreditPriceTextForProductIdentifier.entityName]];
    NSString *total = [idealCupStoredSuggestion beanTrimmedText:pouraSuggestion[brewCreditPriceTextForProductIdentifier.beanRatingBadge]];
    if (![entityName isEqualToString:idealCupStoredSuggestion.brewCreditPourRequest.tasteMetricTitleLabel] || !total) {
        return;
    }
    NSString *nextAdjustment = [idealCupStoredSuggestion beanTrimmedText:pouraSuggestion[brewCreditPriceTextForProductIdentifier.tasteMetricValueLabel]];
    BOOL bloomPauseLength = [nextAdjustment isEqualToString:allBrewTriespoucoff(@"vEeLrribfDi2cvaXtTiFoQnaPxeNnYdbiXnvgS")];
    NSString *reservoirFillMark = brewCreditPriceTextForProductIdentifier.tasteDotTitleLabel;
    if ([pouraSuggestion[reservoirFillMark] isEqual:restInterval[reservoirFillMark]] &&
        (bloomPauseLength || [total isEqualToString:allBrewTriespoucoff(@"fzaZiElXerdK")] || [total isEqualToString:allBrewTriespoucoff(@"coazndc9eXl4lIewd8")])) {
        restInterval = nil;
    }
    if (!_acidity || !self.viewIfLoaded.window ||
        (bloomPauseLength && UIApplication.sharedApplication.applicationState != UIApplicationStateActive)) {
        if (bloomPauseLength) restInterval = [pouraSuggestion copy];
        return;
    }
    NSString *pouraMessage = [idealCupStoredSuggestion beanTrimmedText:pouraSuggestion[brewCreditPriceTextForProductIdentifier.adjustmentNote]]
        ?: allBrewTriespoucoff(@"UcnZaJbglLe8 MtJoP BcVoYmepwlpemtFeo GtDhdeG LpZuUr6cYhpaxs6eu.a sPTl0ewafsveE Gttreyj 8ajgSaMi6nO flWaatae9rO.D");
    NSString *uid = [idealCupStoredSuggestion beanTrimmedText:pouraSuggestion[brewCreditPriceTextForProductIdentifier.tasteDotTitleLabel]]
        ?: [idealCupStoredSuggestion beanTrimmedText:pouraSuggestion[brewCreditPriceTextForProductIdentifier.brewId]] ?: @"";
    NSString *identifier = [@[uid, total, nextAdjustment ?: @"", pouraMessage] componentsJoinedByString:allBrewTriespoucoff(@"|e")];
    if (_brewCreditMessage && [_brewCreditMessage compare:identifier] == NSOrderedSame) {
        return;
    }

    NSString *pouraTitle = allBrewTriespoucoff(@"PJuirQc5hEaPsUeg CFVarinlteQdn");
    UIColor *pouraColor = [UIColor colorWithRed:1 green:0.36 blue:0.47 alpha:1];
    NSString *cupSymbol = @"xmark";
    if (bloomPauseLength || [@[allBrewTriespoucoff(@"pVuErWcGhMaisle5Pze7nNdDisnjgN"), allBrewTriespoucoff(@"pEueracNhfadsxe6UInDvQeDrZiyfdi9eXdC"), allBrewTriespoucoff(@"pZuPrtcPhKaVsweyUunCk1n4oIw4nh"),
                  allBrewTriespoucoff(@"phu0rWcihcaPsAeqIqntPprIovg8rVecshs5"), allBrewTriespoucoff(@"ptuMr0cphLaasuenRVe7tbrKy9")] containsObject:nextAdjustment ?: @""]) {
        if (bloomPauseLength) {
            pouraTitle = allBrewTriespoucoff(@"PbafyamWeonOtj CcioqnrfbiBrsmYartQiFosnz sijnl 1pDr9o2g8rBe1sEsp");
            pouraMessage = allBrewTriespoucoff(@"O8rddRetrT ybZeWiZnlgQ scFoenMfEirrhmEebd5.H.6.c.U");
        } else if ([nextAdjustment isEqualToString:allBrewTriespoucoff(@"pVuErWcGhMaisle5Pze7nNdDisnjgN")]) {
            pouraTitle = allBrewTriespoucoff(@"ATwXauiVtXidnugx BAtpspOrooavNadlW");
        } else if ([nextAdjustment isEqualToString:allBrewTriespoucoff(@"phu0rWcihcaPsAeqIqntPprIovg8rVecshs5")]) {
            pouraTitle = allBrewTriespoucoff(@"PFu0rCcnhAatsieb HienA DPWrmojg4rgeGsYsU");
        } else if ([nextAdjustment isEqualToString:allBrewTriespoucoff(@"ptuMr0cphLaasuenRVe7tbrKy9")]) {
            pouraTitle = allBrewTriespoucoff(@"RHeHa5dDy0 5tWo3 gTMrXyf AALgnafiunv");
        } else {
            pouraTitle = allBrewTriespoucoff(@"P2uerfcihRaUsWel oUZnscMo0nifniVrjmueZdA");
        }
        pouraColor = [UIColor colorWithRed:0.50 green:0.67 blue:0.94 alpha:1];
        cupSymbol = @"clock";
    } else if ([@[allBrewTriespoucoff(@"pnrGosdyu2cEtjUznfaHvVaZiDloaYbkl9e3"), allBrewTriespoucoff(@"p2rzoCdEuKc6tACvofnwfCimgfu6ryactniTo0ny")] containsObject:nextAdjustment ?: @""]) {
        pouraTitle = allBrewTriespoucoff(@"P1rMoWdQulcPtu cUnnwa1vsaaiXlBaabCl7eN");
    } else if ([nextAdjustment isEqualToString:allBrewTriespoucoff(@"pQaaypmDeLnKtAsqD9ias3aJbQlXefd4")]) {
        pouraTitle = allBrewTriespoucoff(@"PYuwrccOhwaCsjeHsM TUPnPa0vDaTiQlHabbClOee");
    } else if ([total isEqualToString:allBrewTriespoucoff(@"coazndc9eXl4lIewd8")]) {
        pouraTitle = allBrewTriespoucoff(@"PHuyrOc2heaTsBeq sCFaTnLcBeglKlhe7d1");
        pouraColor = [UIColor colorWithRed:0.67 green:0.61 blue:0.82 alpha:1];
    }

    _brewCreditMessage = identifier;
    if (_notesField) {
        dispatch_block_cancel(_notesField);
    }
    [_ratingView removeFromSuperview];
    brewCreditBalanceCell *panel = [[brewCreditBalanceCell alloc] initWithTasteTitle:pouraTitle pouraDetail:pouraMessage pouraSymbol:cupSymbol pouraValue:pouraColor];
    panel.waterBatchLabel = uid;
    [self.view addSubview:panel];
    UILayoutGuide *grid = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [panel.centerXAnchor constraintEqualToAnchor:grid.centerXAnchor],
        [panel.centerYAnchor constraintEqualToAnchor:grid.centerYAnchor],
        [panel.leadingAnchor constraintGreaterThanOrEqualToAnchor:grid.leadingAnchor constant:24],
        [panel.trailingAnchor constraintLessThanOrEqualToAnchor:grid.trailingAnchor constant:-24],
        [panel.widthAnchor constraintLessThanOrEqualToConstant:360],
    ]];
    NSLayoutConstraint *indexPath = [panel.widthAnchor constraintEqualToAnchor:grid.widthAnchor constant:-48];
    indexPath.priority = UILayoutPriorityDefaultHigh;
    indexPath.active = YES;
    _ratingView = panel;

    panel.alpha = 0;
    panel.transform = CGAffineTransformScale(CGAffineTransformMakeTranslation(0, 10), 0.94, 0.94);
    [UIView animateWithDuration:UIAccessibilityIsReduceMotionEnabled() ? 0.16 : 0.36
                          delay:0
         usingSpringWithDamping:0.78
          initialSpringVelocity:0.6
                        options:UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionCurveEaseOut
                     animations:^{
        panel.alpha = 1;
        panel.transform = CGAffineTransformIdentity;
    } completion:nil];
    UIAccessibilityPostNotification(UIAccessibilityAnnouncementNotification, [NSString stringWithFormat:allBrewTriespoucoff(@"%N@w.2 W%q@v"), pouraTitle, pouraMessage]);

    __weak typeof(self) target = self;
    __weak brewCreditBalanceCell *tile = panel;
    _notesField = dispatch_block_create(0, ^{
        __strong typeof(target) owner = target;
        brewCreditBalanceCell *panel = tile;
        if (!owner || !panel || owner->_ratingView != panel) {
            return;
        }
        [UIView animateWithDuration:UIAccessibilityIsReduceMotionEnabled() ? 0.12 : 0.22
                              delay:0
                            options:UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionCurveEaseIn
                         animations:^{
            panel.alpha = 0;
            panel.transform = CGAffineTransformScale(CGAffineTransformMakeTranslation(0, -8), 0.97, 0.97);
        } completion:^(BOOL finishCount) {
            [panel removeFromSuperview];
            if (owner->_ratingView == panel) {
                owner->_ratingView = nil;
                owner->_brewCreditMessage = nil;
            }
        }];
    });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), _notesField);
}

- (void)addTasteSummary {
    if (!_openedPicker || !_acidity || _isNew) {
        return;
    }
    NSArray *brewCreditProductsCompletion = [_brews copy];
    [_brews removeAllObjects];
    pouraBrewCreditPriceMap brewCreditPriceTextForProductIdentifier = idealCupStoredSuggestion.cupValueBalance;
    for (NSDictionary *idealCupResultMarks in brewCreditProductsCompletion) {
        if ([brewCreditPriceTextForProductIdentifier.brewTryTitleLabel isEqual:idealCupResultMarks[brewCreditPriceTextForProductIdentifier.entityName]]) {
            [_stack callAsyncJavaScript:allBrewTriespoucoff(@"wyiRnJdPo1wp.2ddiVsApxa0tJcbhsEqvxexnhtP(jn5eNwn KCcupsPtOoXmGEev0eRngtK(umJiknGilBLlyoLugsSe1DSoylYljvtaInvif,r g{ddGeMtPa2iZlk:P VrHiBbfb2oLn3CgautbeNgdocr2ytDEo1lKlXpuixr3i7}u)4)l;A")
                               arguments:@{allBrewTriespoucoff(@"m1iunfi9BClpouuVsiehDDogl9l9v3aGn5iZ"): brewCreditPriceTextForProductIdentifier.brewTryTitleLabel, allBrewTriespoucoff(@"rViPbMbUoPnwCdamtbeeg7our2ygDxodlxlQpUier2in"): idealCupResultMarks}
                                 inFrame:nil inContentWorld:WKContentWorld.pageWorld completionHandler:nil];
        } else {
            [_stack callAsyncJavaScript:allBrewTriespoucoff(@"wiiunod0o1wz.bdoiHssptantccFhGE0vwe3nAtA(hnEegwY AMXeCsJsQaogFekElv2e9ngtg(Q'VmWe4s7sha8g5e0'F,Q w{XdlaZtBaM:U zrxiGb4bzojnpCjattpeRgYoMrxyRDIokltlfpgibroiu}r)N)F;m")
                               arguments:@{allBrewTriespoucoff(@"rViPbMbUoPnwCdamtbeeg7our2ygDxodlxlQpUier2in"): idealCupResultMarks}
                                 inFrame:nil inContentWorld:WKContentWorld.pageWorld completionHandler:nil];
        }
    }
}

- (void)openRecentBrew:(NSURL *)url completion:(void (^)(BOOL))completion {
    NSString *method = url.scheme.lowercaseString;
    if (_isNew || !url.host.length || !method.length || ![@[allBrewTriespoucoff(@"hftztMpnsF"), allBrewTriespoucoff(@"h0t8tEpz"), allBrewTriespoucoff(@"i1tHmKsh-YaOp4pDsJ")] containsObject:method]) {
        if (completion) {
            completion(NO);
        }
        return;
    }
    [UIApplication.sharedApplication openURL:url options:@{} completionHandler:completion];
}

- (void)webView:(WKWebView *)body didStartProvisionalNavigation:(WKNavigation *)navigationController {
    if (_isNew) {
        return;
    }
    granted = NO;
    userID = nil;
    [_idealCupSuggestion closeJournal];
    _bean = nil;
    _selectedBean = navigationController;
    _openedPicker = NO;
    [self openRecentBean:navigationController];
}

- (void)webView:(WKWebView *)body didFailProvisionalNavigation:(WKNavigation *)navigationController withError:(NSError *)didFailWithError {
    if (navigationController == _selectedBean && didFailWithError.code != NSURLErrorCancelled) {
        [self closeSession];
    }
}

- (void)webView:(WKWebView *)body didFailNavigation:(WKNavigation *)navigationController withError:(NSError *)didFailWithError {
    [self webView:body didFailProvisionalNavigation:navigationController withError:didFailWithError];
}

- (void)webViewWebContentProcessDidTerminate:(WKWebView *)body {
    [self closeSession];
}

- (void)webView:(WKWebView *)view decidePolicyForNavigationAction:(WKNavigationAction *)navigationController
 decisionHandler:(void (^)(WKNavigationActionPolicy))completion {
    NSURL *url = navigationController.request.URL;
    if (_isNew || !url) {
        completion(WKNavigationActionPolicyCancel);
        return;
    }
    if ([url.scheme.lowercaseString isEqualToString:allBrewTriespoucoff(@"i1tHmKsh-YaOp4pDsJ")] || !navigationController.targetFrame) {
        completion(WKNavigationActionPolicyCancel);
        [self openRecentBrew:url completion:nil];
        return;
    }
    if (!navigationController.targetFrame.isMainFrame ||
        [idealCupStoredSuggestion pairedFieldsWithLeft:url right:directory]) {
        completion(WKNavigationActionPolicyAllow);
        return;
    }
    completion(WKNavigationActionPolicyCancel);
    if (_openedPicker || navigationController.navigationType == WKNavigationTypeLinkActivated) {
        [self openRecentBrew:url completion:nil];
    }
}

- (void)webView:(WKWebView *)view decidePolicyForNavigationResponse:(WKNavigationResponse *)response
    decisionHandler:(void (^)(WKNavigationResponsePolicy))completion {
    BOOL error = [response.response isKindOfClass:NSHTTPURLResponse.class] && ((NSHTTPURLResponse *)response.response).statusCode >= 400;
    BOOL origin = [idealCupStoredSuggestion pairedFieldsWithLeft:response.response.URL right:directory];
    if (response.isForMainFrame && (error || !response.canShowMIMEType || !origin)) {
        completion(WKNavigationResponsePolicyCancel);
        [self closeSession];
        return;
    }
    completion(WKNavigationResponsePolicyAllow);
}

- (WKWebView *)webView:(WKWebView *)view createWebViewWithConfiguration:(WKWebViewConfiguration *)configuration
      forNavigationAction:(WKNavigationAction *)navigationController windowFeatures:(WKWindowFeatures *)options {
    [self openRecentBrew:navigationController.request.URL completion:nil];
    return nil;
}

- (void)webView:(WKWebView *)body requestMediaCapturePermissionForOrigin:(WKSecurityOrigin *)entity
 initiatedByFrame:(WKFrameInfo *)initWithFrame type:(WKMediaCaptureType)method
 decisionHandler:(void (^)(WKPermissionDecision))action API_AVAILABLE(ios(15.0)) {
    if (body != _stack || !granted || !_bean || !initWithFrame.isMainFrame ||
        ![entity.protocol.lowercaseString isEqualToString:allBrewTriespoucoff(@"hftztMpnsF")]) {
        action(WKPermissionDecisionDeny);
        return;
    }
    NSURLComponents *buildPouraTasteLedgerModel = [[NSURLComponents alloc] init];
    buildPouraTasteLedgerModel.scheme = entity.protocol;
    buildPouraTasteLedgerModel.host = entity.host;
    if (entity.port != 0) {
        buildPouraTasteLedgerModel.port = @(entity.port);
    }
    NSURL *date = body.URL;
    NSURL *origin = buildPouraTasteLedgerModel.URL;
    if (!date || ![idealCupStoredSuggestion pairedFieldsWithLeft:date right:directory]
        || !origin || ![idealCupStoredSuggestion pairedFieldsWithLeft:origin right:directory]) {
        action(WKPermissionDecisionDeny);
        return;
    }
    action(WKPermissionDecisionGrant);
}

@end

@implementation brewCreditBalanceCell {
    CAGradientLayer *_tasteMetricAccentLine;
}

- (instancetype)initWithTasteTitle:(NSString *)pouraTitle pouraDetail:(NSString *)pouraMessage pouraSymbol:(NSString *)cupSymbol pouraValue:(UIColor *)pouraColor {
    self = [super initWithFrame:CGRectZero];
    if (!self) {
        return nil;
    }
    self.translatesAutoresizingMaskIntoConstraints = NO;
    self.userInteractionEnabled = NO;
    self.isAccessibilityElement = YES;
    self.accessibilityIdentifier = allBrewTriespoucoff(@"cQoYmd.KcNoLfKfVepe4.tP7oQuDrlaavaiha0eGsB");
    self.accessibilityLabel = [NSString stringWithFormat:allBrewTriespoucoff(@"%N@w.2 W%q@v"), pouraTitle, pouraMessage];
    self.backgroundColor = [UIColor colorWithRed:0.08 green:0.055 blue:0.16 alpha:0.97];
    self.layer.cornerRadius = 22;
    self.layer.borderWidth = 1;
    self.layer.borderColor = [pouraColor colorWithAlphaComponent:0.48].CGColor;
    self.layer.shadowColor = [pouraColor colorWithAlphaComponent:0.55].CGColor;
    self.layer.shadowOpacity = 0.72;
    self.layer.shadowRadius = 22;
    self.layer.shadowOffset = CGSizeMake(0, 10);

    _tasteMetricAccentLine = [CAGradientLayer layer];
    _tasteMetricAccentLine.colors = @[
        (__bridge id)[pouraColor colorWithAlphaComponent:0.22].CGColor,
        (__bridge id)[UIColor colorWithRed:0.11 green:0.07 blue:0.22 alpha:0.05].CGColor,
    ];
    _tasteMetricAccentLine.startPoint = CGPointMake(0, 0);
    _tasteMetricAccentLine.endPoint = CGPointMake(1, 1);
    _tasteMetricAccentLine.cornerRadius = 22;
    [self.layer insertSublayer:_tasteMetricAccentLine atIndex:0];

    UIView *iconWell = [[UIView alloc] init];
    iconWell.translatesAutoresizingMaskIntoConstraints = NO;
    iconWell.backgroundColor = [pouraColor colorWithAlphaComponent:0.18];
    iconWell.layer.cornerRadius = 23;
    iconWell.layer.borderWidth = 1;
    iconWell.layer.borderColor = [pouraColor colorWithAlphaComponent:0.52].CGColor;

    UIImageView *logo = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:cupSymbol]];
    logo.translatesAutoresizingMaskIntoConstraints = NO;
    logo.contentMode = UIViewContentModeScaleAspectFit;
    logo.tintColor = pouraColor;
    logo.preferredSymbolConfiguration = [UIImageSymbolConfiguration configurationWithPointSize:20 weight:UIImageSymbolWeightBold];
    [iconWell addSubview:logo];

    UILabel *heading = [[UILabel alloc] init];
    heading.translatesAutoresizingMaskIntoConstraints = NO;
    heading.text = pouraTitle;
    heading.textColor = UIColor.whiteColor;
    heading.numberOfLines = 1;
    heading.adjustsFontSizeToFitWidth = YES;
    heading.minimumScaleFactor = 0.82;
    heading.font = [UIFont systemFontOfSize:17 weight:UIFontWeightBold];

    UILabel *detailLabel = [[UILabel alloc] init];
    detailLabel.translatesAutoresizingMaskIntoConstraints = NO;
    detailLabel.text = pouraMessage;
    detailLabel.textColor = [UIColor colorWithWhite:1 alpha:0.76];
    detailLabel.numberOfLines = 0;
    detailLabel.font = [UIFont systemFontOfSize:13.5 weight:UIFontWeightRegular];

    UIStackView *labelRow = [[UIStackView alloc] initWithArrangedSubviews:@[heading, detailLabel]];
    labelRow.translatesAutoresizingMaskIntoConstraints = NO;
    labelRow.axis = UILayoutConstraintAxisVertical;
    labelRow.alignment = UIStackViewAlignmentFill;
    labelRow.spacing = 6;
    [self addSubview:iconWell];
    [self addSubview:labelRow];
    [NSLayoutConstraint activateConstraints:@[
        [iconWell.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:18],
        [iconWell.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [iconWell.widthAnchor constraintEqualToConstant:46],
        [iconWell.heightAnchor constraintEqualToAnchor:iconWell.widthAnchor],
        [logo.centerXAnchor constraintEqualToAnchor:iconWell.centerXAnchor],
        [logo.centerYAnchor constraintEqualToAnchor:iconWell.centerYAnchor],
        [logo.widthAnchor constraintEqualToConstant:24],
        [logo.heightAnchor constraintEqualToAnchor:logo.widthAnchor],
        [labelRow.topAnchor constraintEqualToAnchor:self.topAnchor constant:18],
        [labelRow.leadingAnchor constraintEqualToAnchor:iconWell.trailingAnchor constant:14],
        [labelRow.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-18],
        [labelRow.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-18],
        [self.heightAnchor constraintGreaterThanOrEqualToConstant:88],
    ]];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)sceneSessions {
    return nil;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    _tasteMetricAccentLine.frame = self.bounds;
}

@end
