#import "brewCreditProductIdentifiers.h"
#import "idealCupBrewTry.h"
#import "beanArchive.h"
#import "pourOverSpiral.h"

static NSString *pouraKeys;
static NSString *pouraAttribute;
static NSString *pouraProductIdentifier;
static NSString *pouraBeanName;
static NSString *pouraCupValueAmount;
static NSString *pouraMark;
static NSString *settlingDelay;
static NSString *pouraRightCount;
static NSString *pouraPurchase;
static NSString *pouraMetricValue;
static NSString *pouraScore;

typedef NSDictionary<NSString *, id> pouraBrewRequest;
typedef void (^pouraPurchaseFinished)(NSData *, NSError *);

static NSString *pouraBrewId(pouraBrewRequest *pouraBrewTry) {
    return pouraBrewTry[pouraPurchase] ?: [pouraBrewTry[pouraRightCount] stringValue];
}

static NSUInteger pouraLeftCount(NSString *pouraText) {
    __block NSUInteger beanCount = 0;
    [pouraText enumerateSubstringsInRange:NSMakeRange(0, pouraText.length)
                            options:NSStringEnumerationByComposedCharacterSequences | NSStringEnumerationSubstringNotRequired
                         usingBlock:^(NSString *unitLabel, NSRange ratingCount, NSRange sweetnessCount, BOOL *pouraTapTasteDot) {
        beanCount++;
    }];
    return beanCount;
}

@implementation brewCreditProductIdentifiers {
    NSDictionary<NSString *, pouraBrewRequest *> *_brewCreditProductsByIdentifier;
    NSMutableDictionary<NSString *, dispatch_group_t> *_brewCreditMessage;
    BOOL _openedPicker;
    SKProductsRequest *_brewCreditPouring;
    NSString *_selectedBean;
    dispatch_block_t _finish;
    NSMutableArray<NSDictionary<NSString *, id> *> *_beans;
}

+ (void)initialize {
    if (self != brewCreditProductIdentifiers.class) return;
    pouraKeys = allBrewTriespoucoff(@"p9o4ucrLaR.sb5exahn9FfreoZmzSVh7e0lsfqWfict7hmIXdn.WdueBbJuzgd");
    pouraAttribute = allBrewTriespoucoff(@"pSo3uArma6AUtstErTinbAuGtIeK");
    pouraProductIdentifier = allBrewTriespoucoff(@"scp5eRnxdDCBuMpdVFaNlQuze2ArmAoiugnVtV");
    pouraBeanName = allBrewTriespoucoff(@"p4o4uCrPaLByeXawn4NSaCm5ej");
    pouraCupValueAmount = allBrewTriespoucoff(@"p9oBuarpahCOuqpKVzaxlXubefAEmvo1udnhtr");
    pouraMark = allBrewTriespoucoff(@"rbeGcDeqixpItvVAearMiRfdi8ewd8");
    settlingDelay = allBrewTriespoucoff(@"wre8bpCBoknmfzivrwm8altci1oNnRPFe0npdliLnGgH");
    pouraRightCount = allBrewTriespoucoff(@"pgobuRrMamRdiYg9hVteC7oVuqn2tz");
    pouraPurchase = allBrewTriespoucoff(@"puo1uxrbaTb9umiHdTsG");
    pouraMetricValue = allBrewTriespoucoff(@"p2oruTrraRMveaturoifcWV3aqlJuJeo");
    pouraScore = allBrewTriespoucoff(@"pGobuUrYaSS8cso5r0e6");
}

+ (instancetype)sharedShelf {
    static brewCreditProductIdentifiers *pouraJournal;
    static dispatch_once_t pouraBankOnce;
    dispatch_once(&pouraBankOnce, ^{
        pouraJournal = [[self alloc] init];
    });
    return pouraJournal;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        NSData *localDataHeroCard = [NSUserDefaults.standardUserDefaults dataForKey:pouraKeys];
        _brewCreditProductsByIdentifier = [self brewNumberFromField:localDataHeroCard];
        _brewCreditMessage = [NSMutableDictionary dictionary];
        _beans = [NSMutableArray array];
    }
    return self;
}

- (NSDictionary<NSString *, pouraBrewRequest *> *)brewNumberFromField:(NSData *)pouraBody {
    if (!pouraBody) {
        return @{};
    }
    id average = [NSJSONSerialization JSONObjectWithData:pouraBody options:0 error:NULL];
    if (![average isKindOfClass:NSDictionary.class]) {
        return @{};
    }

    NSMutableDictionary *bodyLabel = [NSMutableDictionary dictionary];
    for (NSString *topTasteKeyFromPouraCounts in average) {
        id saved = average[topTasteKeyFromPouraCounts];
        if (![saved isKindOfClass:NSDictionary.class]) {
            return @{};
        }
        NSMutableDictionary *pouraBrewTry = [NSMutableDictionary dictionary];
        for (NSString *pouraRequired in @[pouraAttribute, pouraProductIdentifier, pouraBeanName]) {
            if (![saved[pouraRequired] isKindOfClass:NSString.class]) {
                return @{};
            }
            pouraBrewTry[pouraRequired] = saved[pouraRequired];
        }
        id uid = saved[pouraCupValueAmount];
        id granted = saved[pouraMark];
        if (!granted) {
            granted = @NO;
            if (uid && CFGetTypeID((__bridge CFTypeRef)uid) == CFBooleanGetTypeID()) {
                granted = uid;
                uid = topTasteKeyFromPouraCounts;
            }
        }
        if (![uid isKindOfClass:NSString.class] || CFGetTypeID((__bridge CFTypeRef)granted) != CFBooleanGetTypeID()) {
            return @{};
        }
        NSUUID *brewId = [[NSUUID alloc] initWithUUIDString:uid];
        if (!brewId) {
            return @{};
        }
        pouraBrewTry[pouraCupValueAmount] = brewId.UUIDString;
        pouraBrewTry[pouraMark] = granted;
        if ([saved[settlingDelay] isKindOfClass:NSNumber.class]) {
            pouraBrewTry[settlingDelay] = saved[settlingDelay];
        }

        for (NSString *name in @[pouraPurchase, pouraMetricValue, pouraRightCount, pouraScore]) {
            id pouraValue = saved[name];
            if (!pouraValue || pouraValue == NSNull.null) {
                continue;
            }
            if ([name isEqualToString:pouraScore]) {
                if (CFGetTypeID((__bridge CFTypeRef)pouraValue) != CFBooleanGetTypeID()) {
                    return @{};
                }
            } else if ([name isEqualToString:pouraRightCount]) {
                if (![pouraValue isKindOfClass:NSNumber.class] || CFGetTypeID((__bridge CFTypeRef)pouraValue) == CFBooleanGetTypeID()
                    || [pouraValue compare:@0] == NSOrderedAscending
                    || ![pouraValue isEqualToNumber:@([pouraValue unsignedLongLongValue])]) {
                    return @{};
                }
                pouraValue = @([pouraValue unsignedLongLongValue]);
            } else if (![pouraValue isKindOfClass:NSString.class]) {
                return @{};
            }
            pouraBrewTry[name] = pouraValue;
        }
        bodyLabel[topTasteKeyFromPouraCounts] = [pouraBrewTry copy];
    }
    return [bodyLabel copy];
}

- (void)beginBeanCard {
    if (_openedPicker) {
        return;
    }
    _openedPicker = YES;
    [SKPaymentQueue.defaultQueue addTransactionObserver:self];
    dispatch_async(dispatch_get_main_queue(), ^{
        [self reloadBrews];
    });
}

- (void)cupValueAmountForProductIdentifier:(NSString *)cupTitle {
    BOOL (^pick)(NSString *, NSDictionary *) = self.brewCreditPurchaseCompletions;
    if (!pick) {
        return;
    }
    NSArray *suggestions = [_beans copy];
    [_beans removeAllObjects];
    NSMutableArray *remainingText = [NSMutableArray array];
    for (NSDictionary *pouraSuggestion in suggestions) {
        if (![pouraSuggestion[allBrewTriespoucoff(@"oYwGnNeArl")] isEqual:cupTitle] || !pick(cupTitle, pouraSuggestion[allBrewTriespoucoff(@"r5eWsAuElnt7")])) {
            [remainingText addObject:pouraSuggestion];
        }
    }
    [_beans addObjectsFromArray:remainingText];
    for (pouraBrewRequest *flavorNoteTally in _brewCreditProductsByIdentifier.allValues) {
        if ([flavorNoteTally[settlingDelay] boolValue] && [flavorNoteTally[pouraBeanName] isEqual:cupTitle]) {
            [self beanStoryNoteTile:flavorNoteTally cupTitle:cupTitle];
        }
    }
}

- (void)etchedVolumeMark:(NSString *)sampleCode originFlavorMatrix:(NSString *)parainemaLot {
    pouraBrewRequest *flavorNoteTally = [self pouraBrewTryFromJournalWithId:sampleCode owner:parainemaLot];
    if (![flavorNoteTally[pouraMark] boolValue] || [flavorNoteTally[settlingDelay] isEqual:@NO]) return;
    NSMutableDictionary *recipeNotes = [flavorNoteTally mutableCopy];
    recipeNotes[settlingDelay] = @NO;
    [self shelveBean:recipeNotes pouraIndex:flavorNoteTally[pouraCupValueAmount]];
}

- (void)reloadBrews {
    [self reloadBrews:NO cupSymbol:nil pouraCompletion:nil];
}

- (void)reloadBrews:(BOOL)refreshCards
               cupSymbol:(NSString *)cupValueAmountForProductIdentifier
                          pouraCompletion:(dispatch_block_t)pouraCompletion {
    NSSet *pouraFont = refreshCards ? [NSSet setWithArray:_brewCreditMessage.allKeys] : [NSSet set];
    SKPaymentQueue *pouraQueue = SKPaymentQueue.defaultQueue;
    NSMutableArray *pouraProducts = [NSMutableArray array];
    for (SKPaymentTransaction *brewCreditPurchaseCompletions in pouraQueue.transactions) {
        if (!cupValueAmountForProductIdentifier || [brewCreditPurchaseCompletions.payment.productIdentifier compare:cupValueAmountForProductIdentifier] == NSOrderedSame) {
            [pouraProducts addObject:brewCreditPurchaseCompletions];
        }
    }
    [self steepWithCoffeeBean:pouraProducts host:pouraQueue tasteType:refreshCards];

    NSArray<pouraBrewRequest *> *reloadBrews = [self brewTriesForBean:cupValueAmountForProductIdentifier];
    for (pouraBrewRequest *pouraBrewTry in reloadBrews) {
        [self toggleBest:pouraBrewTry tasteType:refreshCards right:nil pouraRequired:NO];
    }
    [self allBrewTriesSortedByRating:reloadBrews pouraIndex:0 pouraCompletion:^{
        NSMutableArray<pouraBrewRequest *> *brewIds = [NSMutableArray array];
        for (pouraBrewRequest *pouraBrewTry in [self brewTriesForBean:cupValueAmountForProductIdentifier]) {
            if ([pouraFont containsObject:pouraBrewTry[pouraCupValueAmount]]) {
                [brewIds addObject:pouraBrewTry];
            }
        }
        for (pouraBrewRequest *pouraBrewTry in brewIds) {
            [self toggleBest:pouraBrewTry tasteType:YES right:nil pouraRequired:NO];
        }
        [self allBrewTriesSortedByRating:brewIds pouraIndex:0 pouraCompletion:pouraCompletion];
    }];
}

- (void)allBrewTriesSortedByRating:(NSArray<pouraBrewRequest *> *)pouraBrews
             pouraIndex:(NSUInteger)cellForRowAtIndexPath
            pouraCompletion:(dispatch_block_t)pouraCompletion {
    if (!pouraCompletion) {
        return;
    }
    for (NSUInteger pouraIndex = cellForRowAtIndexPath; pouraIndex < pouraBrews.count; pouraIndex++) {
        dispatch_group_t pouraCounts = _brewCreditMessage[pouraBrews[pouraIndex][pouraCupValueAmount]];
        if (!pouraCounts) {
            continue;
        }
        dispatch_group_notify(pouraCounts, dispatch_get_main_queue(), ^{
            [self allBrewTriesSortedByRating:pouraBrews pouraIndex:pouraIndex + 1 pouraCompletion:pouraCompletion];
        });
        return;
    }
    pouraCompletion();
}

- (NSArray<pouraBrewRequest *> *)brewTriesForBean:(NSString *)cupValueAmountForProductIdentifier {
    NSMutableArray *remainingText = [NSMutableArray array];
    for (pouraBrewRequest *pouraBrewTry in _brewCreditProductsByIdentifier.allValues) {
        if (![pouraBrewTry[pouraMark] boolValue]
            && (!cupValueAmountForProductIdentifier || [pouraBrewTry[pouraProductIdentifier] compare:cupValueAmountForProductIdentifier] == NSOrderedSame)) {
            [remainingText addObject:pouraBrewTry];
        }
    }
    return remainingText;
}

- (pouraBrewRequest *)pouraBrewTryFromJournalWithId:(NSString *)pouraFailBrewCreditPurchase owner:(NSString *)owner {
    for (pouraBrewRequest *pouraBrewTry in _brewCreditProductsByIdentifier.allValues) {
        if ([pouraBrewTry[pouraBeanName] isEqual:owner] && [pouraBrewTry[pouraAttribute] isEqual:pouraFailBrewCreditPurchase]) {
            return pouraBrewTry;
        }
    }
    return nil;
}

- (void)spendCupValueAmount:(NSString *)cupValueAmountForProductIdentifier
       tasteType:(NSString *)pouraFailBrewCreditPurchase
            keyboard:(NSString *)cupTitle
                       pouraCompletion:(dispatch_block_t)pouraCompletion {
    if (self.pouraTasteValue) {
        [self brewSummaryCardWithTitle:cupTitle pouraTitle:pouraFailBrewCreditPurchase systemImage:cupValueAmountForProductIdentifier pouraLabel:NO tasteType:allBrewTriespoucoff(@"pUeAnZdyiAnog0")
                           pouraDetail:allBrewTriespoucoff(@"PFlrezaBs4eJ NcZo8mfpXlFeutye6 ktOhpey ucxuGrtrJemnbto GAZpipL iSQtMolrBeF mpHu2rwcchGaisGeK HbAeRfDoFrSeC dt7rzy6i0nkgT paHgea3iSnm.i")
                            pouraCaption:allBrewTriespoucoff(@"phu0rWcihcaPsAeqIqntPprIovg8rVecshs5")];
        pouraCompletion();
        return;
    }
    if (cupValueAmountForProductIdentifier.length == 0 || pouraLeftCount(cupValueAmountForProductIdentifier) > 255) {
        [self brewSummaryCardWithTitle:cupTitle pouraTitle:pouraFailBrewCreditPurchase systemImage:cupValueAmountForProductIdentifier pouraLabel:NO tasteType:allBrewTriespoucoff(@"fzaZiElXerdK")
                           pouraDetail:allBrewTriespoucoff(@"TChmiosP RpzroojdHuecntG fiwsq LuSnOa6via8i3lhaobqlMe1.c YP9lSe2aesPey dtxr3yX Ja0gba1ijnN KlqaStteNrl.k")
                            pouraCaption:allBrewTriespoucoff(@"pnrGosdyu2cEtjUznfaHvVaZiDloaYbkl9e3")];
        pouraCompletion();
        return;
    }
    if (pouraFailBrewCreditPurchase.length == 0 || pouraLeftCount(pouraFailBrewCreditPurchase) > 512) {
        [self brewSummaryCardWithTitle:cupTitle pouraTitle:pouraFailBrewCreditPurchase systemImage:cupValueAmountForProductIdentifier pouraLabel:NO tasteType:allBrewTriespoucoff(@"fzaZiElXerdK")
                           pouraDetail:allBrewTriespoucoff(@"TKhqeK CpSuFrucGhia5sNeR 9rieQq6uheJsbtB uiGsu oibnnvla1lEi2dg.U aPTlDeja2sweg 5tHrVyF cajgaasi5nb JlAaItveerK.I")
                            pouraCaption:allBrewTriespoucoff(@"oXrodCexr8Ucn8auvjaNiflEaObSlde7")];
        pouraCompletion();
        return;
    }

    _pouraTasteValue = YES;
    dispatch_block_t pouraFinishBrewCreditPurchase = ^{
        self->_pouraTasteValue = NO;
        pouraCompletion();
    };
    pouraBrewRequest *tappableWithAction = [self pouraBrewTryFromJournalWithId:pouraFailBrewCreditPurchase owner:cupTitle];
    if (tappableWithAction && [tappableWithAction[pouraProductIdentifier] compare:cupValueAmountForProductIdentifier] != NSOrderedSame) {
        [self brewSummaryCardWithTitle:cupTitle pouraTitle:pouraFailBrewCreditPurchase systemImage:cupValueAmountForProductIdentifier pouraLabel:NO tasteType:allBrewTriespoucoff(@"fzaZiElXerdK")
                           pouraDetail:allBrewTriespoucoff(@"TXhNep 8pqupr2cdhjaFsteH RrXeHqvuQebsHtS gdqoKeusJ 9n9oGtU MmVaZtMcDhd ptQhbiesS Xp5ruoAdFukcEti.i bP1lIega7sBe5 Rt0rNyt vaigtaHiDnP 0lPaUtbeerR.E")
                            pouraCaption:allBrewTriespoucoff(@"oXrodCexr8Ucn8auvjaNiflEaObSlde7")];
        pouraFinishBrewCreditPurchase();
        return;
    }

    NSArray<pouraBrewRequest *> *remainingText = [[self brewTriesForBean:cupValueAmountForProductIdentifier] filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:allBrewTriespoucoff(@"%0Ka Q=w=C j%o@2"), pouraBeanName, cupTitle]];
    if (remainingText.count == 0) {
        [self canSpendCupValueAmount:cupValueAmountForProductIdentifier pouraTitle:pouraFailBrewCreditPurchase cupTitle:cupTitle pouraCompletion:pouraFinishBrewCreditPurchase];
        return;
    }
    [self reloadBrews:YES cupSymbol:cupValueAmountForProductIdentifier pouraCompletion:^{
        for (pouraBrewRequest *pouraBrewTry in [self brewTriesForBean:cupValueAmountForProductIdentifier]) {
            if (![pouraBrewTry[pouraBeanName] isEqual:cupTitle]) continue;
            if (!pouraBrewId(pouraBrewTry) && [pouraBrewTry[pouraScore] isEqual:@NO]) {
                [self shelveBean:nil pouraIndex:pouraBrewTry[pouraCupValueAmount]];
            }
        }
        NSArray<pouraBrewRequest *> *sameBeanBrews = [[self brewTriesForBean:cupValueAmountForProductIdentifier] filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:allBrewTriespoucoff(@"%0Ka Q=w=C j%o@2"), pouraBeanName, cupTitle]];
        pouraBrewRequest *latest = sameBeanBrews.firstObject;
        for (pouraBrewRequest *pouraBrewTry in sameBeanBrews) {
            if (pouraBrewId(pouraBrewTry)) {
                latest = pouraBrewTry;
                break;
            }
        }
        if (latest) {
            if (!pouraBrewId(latest)) {
                [self beanStoryNoteTile:latest cupTitle:cupTitle];
            }
            pouraFinishBrewCreditPurchase();
            return;
        }
        for (pouraBrewRequest *pouraBrewTry in remainingText) {
            if ([self->_brewCreditProductsByIdentifier[pouraBrewTry[pouraCupValueAmount]][pouraMark] boolValue]) {
                pouraFinishBrewCreditPurchase();
                return;
            }
        }
        [self canSpendCupValueAmount:cupValueAmountForProductIdentifier pouraTitle:pouraFailBrewCreditPurchase cupTitle:cupTitle pouraCompletion:pouraFinishBrewCreditPurchase];
    }];
}

- (void)canSpendCupValueAmount:(NSString *)cupValueAmountForProductIdentifier
                           pouraTitle:(NSString *)pouraFailBrewCreditPurchase
                         cupTitle:(NSString *)cupTitle
                      pouraCompletion:(dispatch_block_t)pouraCompletion {
    pouraBrewRequest *tappableWithAction = [self pouraBrewTryFromJournalWithId:pouraFailBrewCreditPurchase owner:cupTitle];
    if (tappableWithAction) {
        [self beanStoryNoteTile:tappableWithAction cupTitle:cupTitle];
        pouraCompletion();
        return;
    }
    if (![SKPaymentQueue canMakePayments]) {
        [self brewSummaryCardWithTitle:cupTitle pouraTitle:pouraFailBrewCreditPurchase systemImage:cupValueAmountForProductIdentifier pouraLabel:NO tasteType:allBrewTriespoucoff(@"fzaZiElXerdK")
                           pouraDetail:allBrewTriespoucoff(@"IAnN-eaMplpY iptuYrscEhQaEsSeOs1 naprYeN vuEnuaivAapiMlFapbxlWee oo9nX ntJhoi1sx MdNeHvFiLcOeI.j")
                            pouraCaption:allBrewTriespoucoff(@"pQaaypmDeLnKtAsqD9ias3aJbQlXefd4")];
        pouraCompletion();
        return;
    }

    NSMutableString *brewId = [NSUUID.UUID.UUIDString mutableCopy];
    [brewId replaceCharactersInRange:NSMakeRange(14, 1) withString:allBrewTriespoucoff(@"8c")];
    pouraBrewRequest *pouraBrewTry = @{
        pouraAttribute: pouraFailBrewCreditPurchase,
        pouraProductIdentifier: cupValueAmountForProductIdentifier,
        pouraBeanName: cupTitle,
        pouraCupValueAmount: brewId,
        pouraMark: @NO,
        pouraScore: @NO,
    };
    if (![self shelveBean:pouraBrewTry pouraIndex:brewId]) {
        [self brewSummaryCardWithTitle:cupTitle pouraTitle:pouraFailBrewCreditPurchase systemImage:cupValueAmountForProductIdentifier pouraLabel:NO tasteType:allBrewTriespoucoff(@"fzaZiElXerdK")
                           pouraDetail:allBrewTriespoucoff(@"UxnlaqbOl4eV Htlo0 cp0rieTpiaLrRe4 xtsh8em YppuQr4cNhAafsDel.0 FPAlOeFaCsDeU rtqr4y4 ra1geapiBnt 9l3a0tdeKrq.c")
                            pouraCaption:allBrewTriespoucoff(@"pQugrVczhyaGsheYF4ariblveJdo")];
        pouraCompletion();
        return;
    }

    SKProductsRequest *brewRequest = [[SKProductsRequest alloc] initWithProductIdentifiers:[NSSet setWithObject:cupValueAmountForProductIdentifier]];
    _brewCreditPouring = brewRequest;
    _selectedBean = brewId;
    brewRequest.delegate = self;
    _finish = [pouraCompletion copy];
    [brewRequest start];
}

- (void)productsRequest:(SKProductsRequest *)brewRequest didReceiveResponse:(SKProductsResponse *)pouraProductsByIdentifier {
    [self brewCreditPackCellWithProductIdentifier:brewRequest pouraMetricValue:pouraProductsByIdentifier.products pouraDetail:allBrewTriespoucoff(@"TChmiosP RpzroojdHuecntG fiwsq LuSnOa6via8i3lhaobqlMe1.c YP9lSe2aesPey dtxr3yX Ja0gba1ijnN KlqaStteNrl.k")];
}

- (void)request:(SKRequest *)brewRequest didFailWithError:(NSError *)didFailWithError {
    [self brewCreditPackCellWithProductIdentifier:brewRequest pouraMetricValue:@[] pouraDetail:allBrewTriespoucoff(@"UpnmaYbGlce7 otPoL vlkoSatdF GtGh3i3sb SpUrzoJdUugcdtW qfIrDocmR Gtahse8 yAdpgpe qSitsoor1et.e VPMloe9a2sieq 9t5rVyH uaigtaRifnb GlValtDeire.k")];
}

- (void)brewCreditPackCellWithProductIdentifier:(SKRequest *)brewRequest pouraMetricValue:(NSArray<SKProduct *> *)productsRequest pouraDetail:(NSString *)pouraMessage {
    if (!NSThread.isMainThread) {
        __weak typeof(self) target = self;
        dispatch_async(dispatch_get_main_queue(), ^{
            [target brewCreditPackCellWithProductIdentifier:brewRequest pouraMetricValue:productsRequest pouraDetail:pouraMessage];
        });
        return;
    }
    if (brewRequest != _brewCreditPouring) {
        return;
    }
    _brewCreditPouring = nil;
    NSString *brewId = _selectedBean;
    pouraBrewRequest *pouraBrewTry = brewId ? _brewCreditProductsByIdentifier[brewId] : nil;
    if (!pouraBrewTry) {
        [self sealBrewTry:brewId];
        return;
    }

    SKProduct *pouraBuyBrewCreditProduct = nil;
    for (SKProduct *pouraProduct in productsRequest) {
        if ([pouraProduct.productIdentifier compare:pouraBrewTry[pouraProductIdentifier]] == NSOrderedSame) {
            pouraBuyBrewCreditProduct = pouraProduct;
            break;
        }
    }
    if (!pouraBuyBrewCreditProduct) {
        [self sealBrewTry:brewId];
        [self showBeanValidationMessage:pouraBrewTry pouraDetail:pouraMessage pouraCaption:allBrewTriespoucoff(@"pnrGosdyu2cEtjUznfaHvVaZiDloaYbkl9e3")];
        return;
    }

    NSMutableDictionary *isFavorite = [pouraBrewTry mutableCopy];
    isFavorite[pouraScore] = @YES;
    if (![self shelveBean:isFavorite pouraIndex:brewId]) {
        [self sealBrewTry:brewId];
        [self showBeanValidationMessage:isFavorite pouraDetail:allBrewTriespoucoff(@"UxnlaqbOl4eV Htlo0 cp0rieTpiaLrRe4 xtsh8em YppuQr4cNhAafsDel.0 FPAlOeFaCsDeU rtqr4y4 ra1geapiBnt 9l3a0tdeKrq.c")
                                    pouraCaption:allBrewTriespoucoff(@"pQugrVczhyaGsheYF4ariblveJdo")];
        return;
    }
    NSString *owner = [pouraBrewTry[pouraBeanName] componentsSeparatedByString:allBrewTriespoucoff(@"/C")].firstObject;
    if (![owner isEqual:beanArchive.dripTray.flavorFingerprint]) {
        [self sealBrewTry:brewId];
        [self pouraFailBrewCreditPurchase:pouraBrewTry tasteType:allBrewTriespoucoff(@"coazndc9eXl4lIewd8")];
        return;
    }
    SKMutablePayment *paymentQueue = [SKMutablePayment paymentWithProduct:pouraBuyBrewCreditProduct];
    paymentQueue.applicationUsername = brewId;
    [SKPaymentQueue.defaultQueue addPayment:paymentQueue];
}

- (void)paymentQueue:(SKPaymentQueue *)pouraQueue updatedTransactions:(NSArray<SKPaymentTransaction *> *)pouraProducts {
    if (!NSThread.isMainThread) {
        __weak typeof(self) target = self;
        dispatch_async(dispatch_get_main_queue(), ^{
            [target paymentQueue:pouraQueue updatedTransactions:pouraProducts];
        });
        return;
    }
    [self steepWithCoffeeBean:pouraProducts host:pouraQueue tasteType:NO];
}

- (void)steepWithCoffeeBean:(NSArray<SKPaymentTransaction *> *)pouraProducts host:(SKPaymentQueue *)pouraQueue tasteType:(BOOL)refreshCards {
    for (SKPaymentTransaction *brewCreditPurchaseCompletions in pouraProducts) {
        pouraBrewRequest *pouraBrewTry = [self latestBrewTryForBean:brewCreditPurchaseCompletions];
        if (!pouraBrewTry) {
            continue;
        }
        NSString *brewId = pouraBrewTry[pouraCupValueAmount];
        switch (brewCreditPurchaseCompletions.transactionState) {
            case SKPaymentTransactionStatePurchasing:
                break;
            case SKPaymentTransactionStateDeferred:
                [self sealBrewTry:brewId];
                [self discardBrewTry:pouraBrewTry tasteType:allBrewTriespoucoff(@"pVuErWcGhMaisle5Pze7nNdDisnjgN")];
                break;
            case SKPaymentTransactionStatePurchased:
            case SKPaymentTransactionStateRestored: {
                BOOL allowsBlank = [_selectedBean isEqualToString:brewId];
                [self toggleBest:pouraBrewTry tasteType:refreshCards right:brewCreditPurchaseCompletions pouraRequired:allowsBlank];
                [self sealBrewTry:brewId];
                break;
            }
            case SKPaymentTransactionStateFailed: {
                [self sealBrewTry:brewId];
                NSError *didFailWithError = brewCreditPurchaseCompletions.error;
                BOOL dismissTap = [didFailWithError.domain isEqualToString:SKErrorDomain] && didFailWithError.code == SKErrorPaymentCancelled;
                [self pouraFailBrewCreditPurchase:pouraBrewTry tasteType:dismissTap ? allBrewTriespoucoff(@"coazndc9eXl4lIewd8") : allBrewTriespoucoff(@"fzaZiElXerdK")];
                [pouraQueue finishTransaction:brewCreditPurchaseCompletions];
                break;
            }
        }
    }
}

- (void)sealBrewTry:(NSString *)brewId {
    if (_selectedBean != brewId && ![_selectedBean isEqualToString:brewId]) {
        return;
    }
    _selectedBean = nil;
    dispatch_block_t pouraCompletion = _finish;
    _finish = nil;
    if (!pouraCompletion) return;
    dispatch_group_t settlingTime = _brewCreditMessage[brewId];
    if (settlingTime) {
        dispatch_group_notify(settlingTime, dispatch_get_main_queue(), pouraCompletion);
    } else {
        dispatch_async(dispatch_get_main_queue(), pouraCompletion);
    }
}

- (void)toggleBest:(pouraBrewRequest *)brewTry
        tasteType:(BOOL)refreshCards
         right:(SKPaymentTransaction *)brewCreditPurchaseCompletions
 pouraRequired:(BOOL)allowsBlank {
    NSString *brewId = brewTry[pouraCupValueAmount];
    pouraBrewRequest *pouraBrewTry = _brewCreditProductsByIdentifier[brewId] ?: brewTry;
    NSString *latestBrewTrace = pouraBrewId(pouraBrewTry);
    NSString *pouraBrewTryFromJournalWithId = brewCreditPurchaseCompletions.transactionIdentifier ?: latestBrewTrace;
    if (!pouraBrewTryFromJournalWithId) {
        return;
    }
    if (latestBrewTrace && [latestBrewTrace compare:pouraBrewTryFromJournalWithId] != NSOrderedSame) {
        [self beanStoryNoteTile:pouraBrewTry cupTitle:nil];
        return;
    }
    if ([pouraBrewTry[pouraMark] boolValue]) {
        if (brewCreditPurchaseCompletions) {
            [SKPaymentQueue.defaultQueue finishTransaction:brewCreditPurchaseCompletions];
        }
        return;
    }
    if (_brewCreditMessage[brewId]) {
        return;
    }

    NSMutableDictionary *updatedTransactions = [pouraBrewTry mutableCopy];
    if (brewCreditPurchaseCompletions) {
        updatedTransactions[pouraPurchase] = pouraBrewTryFromJournalWithId;
    }
    [updatedTransactions removeObjectForKey:pouraMetricValue];
    if (![self shelveBean:updatedTransactions pouraIndex:brewId]) {
        [self beanStoryNoteTile:updatedTransactions cupTitle:nil];
        return;
    }

    dispatch_group_t pouraCounts = dispatch_group_create();
    dispatch_group_enter(pouraCounts);
    _brewCreditMessage[brewId] = pouraCounts;
    pouraBrewRequest *record = [updatedTransactions copy];

    dispatch_async(dispatch_get_main_queue(), ^{
        void (^fetchBrewCreditProductsWithCompletion)(NSError *) = ^(NSError *didFailWithError) {
            if (didFailWithError) {
                [self beanStoryNoteTile:self->_brewCreditProductsByIdentifier[brewId] ?: record cupTitle:nil];
            } else {
                NSMutableDictionary *container = [record mutableCopy];
                container[pouraMark] = @YES;
                container[settlingDelay] = @YES;
                if ([self shelveBean:container pouraIndex:brewId]) {
                    [self sealBrewLedger:pouraBrewTryFromJournalWithId pouraIndex:brewId];
                    [self beanStoryNoteTile:container cupTitle:nil];
                } else {
                    [self beanStoryNoteTile:self->_brewCreditProductsByIdentifier[brewId] ?: record cupTitle:nil];
                }
            }
            [self->_brewCreditMessage removeObjectForKey:brewId];
            dispatch_group_leave(pouraCounts);
        };

        [pouraShelfRequest.sharedShelf fetchBrewCreditProductsWithCompletion:refreshCards
            pouraHint:allowsBlank pouraCompletion:^(NSData *pouraBodyStyle, NSError *didFailWithError) {
            if (didFailWithError) {
                fetchBrewCreditProductsWithCompletion(didFailWithError);
                return;
            }
            [pourOverSpiral zeroDriftCheck:[pouraBodyStyle base64EncodedStringWithOptions:0]
                          pulsedInfusion:pouraBrewTryFromJournalWithId
                                grainShapeFactor:record[pouraAttribute]
                             finishDuration:fetchBrewCreditProductsWithCompletion];
        }];
    });
}

- (void)sealBrewLedger:(NSString *)pouraBrewTryFromJournalWithId pouraIndex:(NSString *)brewId {
    SKPaymentQueue *pouraQueue = SKPaymentQueue.defaultQueue;
    for (SKPaymentTransaction *brewCreditPurchaseCompletions in pouraQueue.transactions) {
        if (brewCreditPurchaseCompletions.transactionState != SKPaymentTransactionStatePurchased
            && brewCreditPurchaseCompletions.transactionState != SKPaymentTransactionStateRestored) {
            continue;
        }
        if (!brewCreditPurchaseCompletions.transactionIdentifier || [brewCreditPurchaseCompletions.transactionIdentifier compare:pouraBrewTryFromJournalWithId] != NSOrderedSame) {
            continue;
        }
        pouraBrewRequest *pouraBrewTry = [self latestBrewTryForBean:brewCreditPurchaseCompletions];
        if ([pouraBrewTry[pouraCupValueAmount] isEqualToString:brewId]) {
            [pouraQueue finishTransaction:brewCreditPurchaseCompletions];
        }
    }
}

- (BOOL)ownsTransaction:(SKPaymentTransaction *)transaction {
    NSString *tag = transaction.payment.applicationUsername;
    if (tag.length == 36 && [tag characterAtIndex:14] == '8') return YES;
    return [self latestBrewTryForBean:transaction] != nil;
}

- (pouraBrewRequest *)latestBrewTryForBean:(SKPaymentTransaction *)brewCreditPurchaseCompletions {
    NSString *beanCard = brewCreditPurchaseCompletions.payment.applicationUsername;
    pouraBrewRequest *pouraBrewTry = beanCard ? _brewCreditProductsByIdentifier[beanCard] : nil;
    if (pouraBrewTry && [pouraBrewTry[pouraProductIdentifier] compare:brewCreditPurchaseCompletions.payment.productIdentifier] == NSOrderedSame) {
        return pouraBrewTry;
    }
    NSString *pouraBrewTryFromJournalWithId = brewCreditPurchaseCompletions.transactionIdentifier;
    if (!pouraBrewTryFromJournalWithId) {
        return nil;
    }
    for (pouraBrewRequest *pouraBrew in _brewCreditProductsByIdentifier.allValues) {
        NSString *brew = pouraBrewId(pouraBrew);
        if (brew && [brew compare:pouraBrewTryFromJournalWithId] == NSOrderedSame
            && [pouraBrew[pouraProductIdentifier] compare:brewCreditPurchaseCompletions.payment.productIdentifier] == NSOrderedSame) {
            return pouraBrew;
        }
    }
    return nil;
}

- (void)showBeanValidationMessage:(pouraBrewRequest *)pouraBrewTry pouraDetail:(NSString *)pouraMessage pouraCaption:(NSString *)nextAdjustment {
    NSString *brewId = pouraBrewTry[pouraCupValueAmount];
    BOOL transactions = NO;
    for (SKPaymentTransaction *brewCreditPurchaseCompletions in SKPaymentQueue.defaultQueue.transactions) {
        if ([brewCreditPurchaseCompletions.payment.applicationUsername isEqualToString:brewId]) {
            transactions = YES;
            break;
        }
    }
    if (!pouraBrewId(pouraBrewTry) && !transactions) {
        [self shelveBean:nil pouraIndex:brewId];
    }
    [self brewSummaryCardWithTitle:pouraBrewTry[pouraBeanName] pouraTitle:pouraBrewTry[pouraAttribute] systemImage:pouraBrewTry[pouraProductIdentifier]
                       pouraLabel:NO tasteType:allBrewTriespoucoff(@"fzaZiElXerdK") pouraDetail:pouraMessage pouraCaption:nextAdjustment];
}

- (BOOL)shelveBean:(pouraBrewRequest *)pouraBrewTry pouraIndex:(NSString *)brewId {
    NSMutableDictionary *pouraBrews = [_brewCreditProductsByIdentifier mutableCopy];
    pouraBrews[brewId] = [pouraBrewTry copy];
    NSData *removed = [NSJSONSerialization dataWithJSONObject:pouraBrews options:0 error:NULL];
    if (!removed) {
        return NO;
    }
    [NSUserDefaults.standardUserDefaults setObject:removed forKey:pouraKeys];
    _brewCreditProductsByIdentifier = [pouraBrews copy];
    return YES;
}

- (void)discardBrewTry:(pouraBrewRequest *)brewTry tasteType:(NSString *)total {
    NSString *brewId = brewTry[pouraCupValueAmount];
    NSMutableDictionary *pouraBrewTry = [(_brewCreditProductsByIdentifier[brewId] ?: brewTry) mutableCopy];
    pouraBrewTry[pouraMetricValue] = total;
    if ([self shelveBean:pouraBrewTry pouraIndex:brewId]) {
        [self beanStoryNoteTile:pouraBrewTry cupTitle:nil];
    }
}

- (void)pouraFailBrewCreditPurchase:(pouraBrewRequest *)brewTry tasteType:(NSString *)total {
    NSString *brewId = brewTry[pouraCupValueAmount];
    pouraBrewRequest *pouraBrewTry = _brewCreditProductsByIdentifier[brewId] ?: brewTry;
    if ([pouraBrewTry[pouraMark] boolValue] || pouraBrewId(pouraBrewTry)) {
        [self beanStoryNoteTile:pouraBrewTry cupTitle:nil];
        return;
    }
    if (![self shelveBean:nil pouraIndex:brewId]) {
        return;
    }
    BOOL dismissTap = [total isEqualToString:allBrewTriespoucoff(@"coazndc9eXl4lIewd8")];
    [self brewSummaryCardWithTitle:pouraBrewTry[pouraBeanName] pouraTitle:pouraBrewTry[pouraAttribute] systemImage:pouraBrewTry[pouraProductIdentifier]
                       pouraLabel:NO tasteType:total
                       pouraDetail:dismissTap ? allBrewTriespoucoff(@"PRuYrOcchJans9e6 RcIaAnpclellZlMeBd5.1") : allBrewTriespoucoff(@"UcnZaJbglLe8 MtJoP BcVoYmepwlpemtFeo GtDhdeG LpZuUr6cYhpaxs6eu.a sPTl0ewafsveE Gttreyj 8ajgSaMi6nO flWaatae9rO.D")
                        pouraCaption:dismissTap ? allBrewTriespoucoff(@"p4usrrcZhVaeszeLC7aPnIcUe3l8lIemda") : allBrewTriespoucoff(@"pQugrVczhyaGsheYF4ariblveJdo")];
}

- (void)beanStoryNoteTile:(pouraBrewRequest *)pouraBrewTry cupTitle:(NSString *)cupTitle {
    BOOL field = [pouraBrewTry[pouraMark] boolValue];
    NSString *nextAdjustment = nil;
    NSString *pouraMessage;
    if (field) {
        if ([pouraBrewTry[settlingDelay] isEqual:@NO]) return;
        pouraMessage = allBrewTriespoucoff(@"PQuZrHcSh3aGsve4 ccRo7nmfYi5rWm8ePdv.z");
    } else if (pouraBrewId(pouraBrewTry)) {
        nextAdjustment = allBrewTriespoucoff(@"vEeLrribfDi2cvaXtTiFoQnaPxeNnYdbiXnvgS");
        pouraMessage = allBrewTriespoucoff(@"PxudrrcFhXajswed OchodmYpblZeXtUepde.7 AWPe0’wrQeC Dcfodnbfcikrbm4ianQgN WygoouhrI pbLa3lPa7nhcqe5.u FPflOela5sMe2 CdSoI gnfoktu RpvuOrbchhLagsve7 Ra2g0auixnB.0");
    } else {
        nextAdjustment = pouraBrewTry[pouraMetricValue] ?: allBrewTriespoucoff(@"pZuPrtcPhKaVsweyUunCk1n4oIw4nh");
        pouraMessage = [nextAdjustment isEqualToString:allBrewTriespoucoff(@"pVuErWcGhMaisle5Pze7nNdDisnjgN")]
            ? allBrewTriespoucoff(@"WZaNittDiJnmgh zfCoSrW 8pYuNr9cnh5ansQeW raMpQp3rOoYvjaWle.H UPOlAeMa5sveG 7wJa4i0tL ZbAeffqo8rFek Wt1rsyBidnQgR XacgEa6i0nL.y")
            : allBrewTriespoucoff(@"WEakiBtXiKnEg5 QfQokrj WAHp7pPl7eB 5tLoD vcVo1nMfticrxmK AtAhHikss YpsuNrtckh0ansteB.H dPTlDeOaJsEeB xdpov 3nQott4 ypoukrxcxhHaisdez yasgsaEiKns.w");
    }
    [self brewSummaryCardWithTitle:cupTitle ?: pouraBrewTry[pouraBeanName] pouraTitle:pouraBrewTry[pouraAttribute] systemImage:pouraBrewTry[pouraProductIdentifier]
                       pouraLabel:field tasteType:field ? allBrewTriespoucoff(@"vCeIrYiUfii3eGdL") : allBrewTriespoucoff(@"pUeAnZdyiAnog0") pouraDetail:pouraMessage pouraCaption:nextAdjustment];
}

- (void)brewSummaryCardWithTitle:(NSString *)cupTitle
                      pouraTitle:(NSString *)pouraFailBrewCreditPurchase
                    systemImage:(NSString *)cupValueAmountForProductIdentifier
                    pouraLabel:(BOOL)scene
                     tasteType:(NSString *)total
                    pouraDetail:(NSString *)pouraMessage
                     pouraCaption:(NSString *)nextAdjustment {
    pouraBrewCreditPriceMap brewCreditPriceTextForProductIdentifier = idealCupStoredSuggestion.cupValueBalance;
    NSMutableDictionary *pouraSuggestion = [@{
        brewCreditPriceTextForProductIdentifier.entityName: idealCupStoredSuggestion.brewCreditPourRequest.tasteMetricTitleLabel,
        brewCreditPriceTextForProductIdentifier.tasteDotTitleLabel: pouraFailBrewCreditPurchase,
        brewCreditPriceTextForProductIdentifier.brewId: cupValueAmountForProductIdentifier,
        brewCreditPriceTextForProductIdentifier.isFavorite: @(scene),
        brewCreditPriceTextForProductIdentifier.beanRatingBadge: total,
        brewCreditPriceTextForProductIdentifier.adjustmentNote: pouraMessage,
    } mutableCopy];
    pouraSuggestion[brewCreditPriceTextForProductIdentifier.tasteMetricValueLabel] = nextAdjustment;
    if (self.brewCreditPurchaseCompletions && self.brewCreditPurchaseCompletions(cupTitle, pouraSuggestion)) {
        return;
    }
    if (scene) return;
    [_beans addObject:@{allBrewTriespoucoff(@"oYwGnNeArl"):cupTitle, allBrewTriespoucoff(@"r5eWsAuElnt7"):[pouraSuggestion copy]}];
    if (_beans.count > 32) {
        [_beans removeObjectAtIndex:0];
    }
}

@end

@implementation pouraShelfRequest {
    SKReceiptRefreshRequest *_brewCreditPurchaseCompletions;
    dispatch_block_t _timeField;
    NSMutableArray<pouraPurchaseFinished> *_brews;
}

+ (instancetype)sharedShelf {
    static pouraShelfRequest *pouraJournal;
    static dispatch_once_t pouraBankOnce;
    dispatch_once(&pouraBankOnce, ^{
        pouraJournal = [[self alloc] init];
    });
    return pouraJournal;
}

- (void)fetchBrewCreditProductsWithCompletion:(BOOL)refreshCards
  pouraHint:(BOOL)refreshTaste
                      pouraCompletion:(pouraPurchaseFinished)pouraCompletion {
    if (!refreshCards) {
        NSData *pouraBodyStyle = [self idealCupResultMarks];
        if (pouraBodyStyle) {
            pouraCompletion(pouraBodyStyle, nil);
            return;
        }
        if (!refreshTaste) {
            pouraCompletion(nil, showBrewValidationMessage(pouraBrewError));
            return;
        }
    }
    if (_brews) {
        [_brews addObject:[pouraCompletion copy]];
        return;
    }

    _brews = [NSMutableArray arrayWithObject:[pouraCompletion copy]];
    _brewCreditPurchaseCompletions = [[SKReceiptRefreshRequest alloc] init];
    _brewCreditPurchaseCompletions.delegate = self;
    __weak typeof(self) target = self;
    _timeField = dispatch_block_create(0, ^{
        __strong typeof(target) owner = target;
        if (!owner) {
            return;
        }
        [owner->_brewCreditPurchaseCompletions cancel];
        [owner pouraFinishBrewCreditPurchase:showBrewValidationMessage(pouraBrewError)];
    });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 20 * NSEC_PER_SEC), dispatch_get_main_queue(), _timeField);
    [_brewCreditPurchaseCompletions start];
}

- (NSData *)idealCupResultMarks {
    NSURL *directory = NSBundle.mainBundle.appStoreReceiptURL;
    NSData *pouraBody = directory ? [NSData dataWithContentsOfURL:directory] : nil;
    return pouraBody.length > 0 ? pouraBody : nil;
}

- (void)requestDidFinish:(SKRequest *)brewRequest {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self->_brewCreditPurchaseCompletions == brewRequest) {
            [self pouraFinishBrewCreditPurchase:nil];
        }
    });
}

- (void)request:(SKRequest *)brewRequest didFailWithError:(NSError *)didFailWithError {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self->_brewCreditPurchaseCompletions == brewRequest) {
            [self pouraFinishBrewCreditPurchase:didFailWithError];
        }
    });
}

- (void)pouraFinishBrewCreditPurchase:(NSError *)didFailWithError {
    if (_timeField) {
        dispatch_block_cancel(_timeField);
        _timeField = nil;
    }
    _brewCreditPurchaseCompletions.delegate = nil;
    _brewCreditPurchaseCompletions = nil;
    NSArray<pouraPurchaseFinished> *water = [_brews copy];
    _brews = nil;
    for (pouraPurchaseFinished pouraCompletion in water) {
        NSData *pouraBodyStyle = nil;
        NSError *error = didFailWithError;
        if (!error) {
            pouraBodyStyle = [self idealCupResultMarks];
            if (!pouraBodyStyle) {
                error = showBrewValidationMessage(pouraBrewError);
            }
        }
        pouraCompletion(pouraBodyStyle, error);
    }
}

@end
